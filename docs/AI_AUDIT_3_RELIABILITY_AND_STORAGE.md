# AI Audit 3: Reliability, Validation, Caching & Storage

## Summary

- **Retry attempts**: 1 retry per pipeline (scoring and job analysis)
- **Fallback behavior**: Always returns valid object, never raises
- **Cache location**: `data/scores/{job_id}/{candidate_id}.json`
- **Cache invalidation**: Based on `jobProfileHash` comparison
- **Storage locations**: 3 (applicants.json, scores cache, jobs.json)

---

## 1. AI Scoring Pipeline (Step-by-Step)

### Location
`utils/ai_scoring.py` → `score_candidate()`

### Pipeline Flow

```
┌─────────────────────────────────────────────────────────────┐
│ 1. CHECK CACHE                                              │
│    - Path: data/scores/{job_id}/{candidate_id}.json         │
│    - Compare jobProfileHash (cached vs current)             │
│    - If match → return cached ScoreResultV1                 │
│    - If mismatch or missing → continue                      │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│ 2. BUILD PROMPT                                             │
│    - Load template: prompts/score_candidate_v1.md           │
│    - Inject {{JOB_PROFILE}} ← JSON.dumps(job_profile)       │
│    - Inject {{CANDIDATE_PROFILE}} ← JSON.dumps(candidate)   │
│    - Optionally inject {{EVIDENCE_SNIPPETS}}                │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│ 3. CALL GEMINI                                              │
│    - Model: gemini-2.0-flash                                │
│    - Config: temp=0.1, top_p=0.95, max_tokens=2048          │
│    - Returns: raw text (may have markdown wrapper)          │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│ 4. EXTRACT JSON                                             │
│    - Strip markdown code blocks (```json...```)             │
│    - json.loads() the content                               │
└─────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────┐
│ 5. VALIDATE (Pydantic)                                      │
│    - ScoreResultV1.model_validate(data)                     │
│    - Catches: json.JSONDecodeError, ValidationError         │
└─────────────────────────────────────────────────────────────┘
                    ↓ success              ↓ failure
┌───────────────────────────┐    ┌────────────────────────────┐
│ 6a. CACHE & RETURN        │    │ 6b. RETRY (once)           │
│     - Save to cache       │    │     - Build fix prompt     │
│     - Return ScoreResultV1│    │     - Call Gemini again    │
└───────────────────────────┘    │     - Re-extract + validate│
                                 └────────────────────────────┘
                                          ↓ success    ↓ failure
                                 ┌────────────────┐  ┌──────────────────┐
                                 │ Cache & return │  │ 7. FALLBACK      │
                                 └────────────────┘  │   bucket=REVIEW  │
                                                     │   score=50       │
                                                     │   confidence=0.2 │
                                                     │   Cache & return │
                                                     └──────────────────┘
```

### Retry Logic

**When triggered**:
- `json.JSONDecodeError` during JSON extraction
- `pydantic.ValidationError` during schema validation

**Retry count**: Exactly 1 retry

**Fix prompt content**:
- Shows the invalid JSON
- Shows the error message
- Reminds of required schema
- Requests corrected JSON only

### Fallback Behavior

On double failure (first attempt + retry both fail):

```python
ScoreResultV1(
    bucket=BucketType.REVIEW,
    overall_score=50,
    confidence=0.2,
    reasons=[ScoringReason(
        claim="AI scoring failed; manual review recommended.",
        evidence=["Gemini output could not be validated against schema."]
    )],
    missing_info=["AI scoring unavailable"]
)
```

- Fallback IS cached (prevents repeated failures)
- Never raises exception to caller

---

## 2. Job Analysis Pipeline

### Location
`utils/job_analysis.py` → `analyze_job_profile()`

### Pipeline Flow
Similar to scoring:
1. Build prompt from `analyze_job_v1.md` + `{{JOB_TEXT}}`
2. Call Gemini (same model, max_tokens=1024)
3. Extract JSON
4. Validate via `JobProfileV1.model_validate()`
5. On failure: retry once with fix prompt
6. On double failure: return empty fallback profile

### Fallback Behavior

```python
JobProfileV1(
    must=[],
    good=[],
    nice=[],
    notes="Job analysis failed; empty profile.",
    version="v1"
)
```

---

## 3. Caching System

### Cache Path Structure

```
data/scores/
└── {job_id}/
    └── {candidate_id}.json
```

**Example**: `data/scores/1/b297221b.json`

### Cache Key Inputs

| Input | Source |
|-------|--------|
| `job_id` | `job.get("id")` |
| `candidate_id` | `applicant.get("id")` |

### Cache File Contents

Cached score includes all `ScoreResultV1` fields plus `jobProfileHash`:

```json
{
  "bucket": "REJECT",
  "overall_score": 20,
  "confidence": 0.9,
  "reasons": [...],
  "missing_info": [...],
  "jobProfileHash": "a1b2c3d4e5f67890"
}
```

### Cache Invalidation Rules

**Hash comparison in `_load_cached_score()`**:

```python
cached_hash = data.get("jobProfileHash")
if cached_hash != job_profile_hash:
    print(f"Cache miss: jobProfileHash changed")
    return None  # Forces re-scoring
```

**Invalidation triggers**:
- Job requirements updated → new hash → cache miss
- Job description changed → new hash → cache miss
- Cached file missing `jobProfileHash` → treated as cache miss

### Legacy Cache Files

Files missing `jobProfileHash` field:
- `data.get("jobProfileHash")` returns `None`
- Compared against current hash (never matches `None`)
- Result: **cache miss**, re-scoring triggered
- New cache file will include `jobProfileHash`

---

## 4. Storage Locations

### 4.1 Applicants Storage

**File**: `data/applicants.json`

**Field**: `applicant["aiScore"]`

**Content**: Transformed from `ScoreResultV1`:

```json
{
  "id": "b297221b",
  "jobId": "1",
  "name": "Hashim Khamis",
  ...
  "aiScore": {
    "bucket": "REJECT",
    "overall_score": 20,
    "confidence": 0.9,
    "reasons": [
      { "claim": "...", "evidence": "..." }
    ],
    "missing_info": ["..."]
  }
}
```

**Note**: `aiScore` does NOT include `jobProfileHash` (only in cache files)

### 4.2 Score Cache Storage

**Directory**: `data/scores/{job_id}/`

**Files**: `{candidate_id}.json`

**Content**: Full `ScoreResultV1` + `jobProfileHash`

```json
{
  "bucket": "REJECT",
  "overall_score": 20,
  "confidence": 0.9,
  "reasons": [...],
  "missing_info": [...],
  "jobProfileHash": "a1b2c3d4e5f67890"
}
```

### 4.3 Jobs Storage (JobProfile)

**File**: `data/jobs.json`

**Fields added when job has AI profile**:
- `job["jobProfile"]` - structured requirements
- `job["jobProfileHash"]` - SHA256 hash (16 chars)
- `job["jobProfileUpdatedAt"]` - ISO timestamp

**Current state** (from actual data): Jobs without `jobProfile` are legacy jobs.

---

## 5. Example JSON Snippets

### JobProfile Object

```json
{
  "must": [
    "5+ years of professional React experience",
    "Strong proficiency in TypeScript"
  ],
  "good": [
    "Experience with testing frameworks",
    "CI/CD knowledge"
  ],
  "nice": [
    "Open source contributions"
  ],
  "notes": "",
  "version": "v1"
}
```

### aiScore Object

```json
{
  "bucket": "REJECT",
  "overall_score": 20,
  "confidence": 0.9,
  "reasons": [
    {
      "claim": "Candidate lacks required React experience",
      "evidence": ["Profile skills: python, Java, JS"]
    },
    {
      "claim": "Missing TypeScript proficiency",
      "evidence": ["Job requires TypeScript; not listed in skills"]
    }
  ],
  "missing_info": [
    "Years of experience with specific technologies not specified"
  ]
}
```

---

## 6. Backend Integration Points

### When AI Scoring Runs

**Endpoint**: `POST /api/jobs/{job_id}/apply`

**Flow in `backend/main.py`**:
1. Create applicant record
2. Call `score_applicant(job, applicant_data, file_path)`
3. Store result in `applicant_data["aiScore"]`
4. Save to `applicants.json`

### Legacy Job Handling

**In `score_applicant()`**:

```python
missing_profile = not job.get("jobProfile") or not job.get("jobProfileHash")

if missing_profile:
    # Generate profile via analyze_job_profile()
    # Persist to jobs.json for stability
    # Continue with scoring
```

---

## 7. Data Flow Summary

```
Job Created/Updated
        ↓
analyze_job_profile() → JobProfileV1
        ↓
Store in jobs.json: jobProfile, jobProfileHash, jobProfileUpdatedAt
        
Application Submitted
        ↓
score_applicant() checks job.jobProfile
        ↓ (if missing)
Generate + persist jobProfile to jobs.json
        ↓
score_candidate() with jobProfile + hash
        ↓
Check cache: data/scores/{job_id}/{candidate_id}.json
        ↓ (miss or hash mismatch)
Call Gemini → validate → cache → return
        ↓
Store in applicant["aiScore"]
        ↓
Save to applicants.json
```
