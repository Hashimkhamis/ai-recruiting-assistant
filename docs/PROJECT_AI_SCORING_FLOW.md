# AI Scoring Flow (Gemini)

> Generated: 2026-01-11  
> Scope: Gemini API integration, scoring pipeline, caching

---

## 1. Gemini API Integration

### 1.1 File Locations

| File | Purpose |
|------|---------|
| `utils/ai_scoring.py` | Core scoring logic, Gemini calls, caching |
| `utils/schemas.py` | Pydantic models for score validation |
| `prompts/score_candidate_v1.md` | Prompt template |
| `backend/main.py` | Entry point (`score_applicant()` wrapper) |

### 1.2 API Configuration

**Location:** `utils/ai_scoring.py` lines 1-32

```python
import google.generativeai as genai

# API key loaded from environment
genai.configure(api_key=os.environ.get("GOOGLE_API_KEY", ""))

# Model settings
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,
    "top_p": 0.95,
    "max_output_tokens": 2048,
}
```

**Env var:** `GOOGLE_API_KEY`  
**Loaded:** At module import time via `os.environ.get()`  
**Fallback:** Empty string (will fail on first call)

### 1.3 Gemini Call Function

**Location:** `utils/ai_scoring.py` lines 117-123

```python
def _call_gemini(prompt: str) -> str:
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text
```

---

## 2. Prompt Templates

### 2.1 Template File

**Path:** `prompts/score_candidate_v1.md`

### 2.2 Placeholders

| Placeholder | Replaced With |
|-------------|---------------|
| `{{JOB_TEXT}}` | Formatted job posting string |
| `{{CANDIDATE_PROFILE}}` | JSON-serialized candidate dict |
| `{{#EVIDENCE_SNIPPETS}}...{{/EVIDENCE_SNIPPETS}}` | Optional block (removed if no evidence) |
| `{{EVIDENCE_SNIPPETS}}` | Bullet list of evidence strings |

### 2.3 Prompt Loading

**Location:** `utils/ai_scoring.py` lines 35-75

```python
def _load_prompt_template() -> str:
    prompt_path = PROMPTS_DIR / "score_candidate_v1.md"
    return prompt_path.read_text(encoding="utf-8")

def _build_prompt(job_text, candidate_profile, evidence_snippets=None):
    template = _load_prompt_template()
    prompt = template.replace("{{JOB_TEXT}}", job_text)
    prompt = prompt.replace("{{CANDIDATE_PROFILE}}", json.dumps(candidate_profile, indent=2))
    # Evidence block handled via regex
```

**Note:** Template is re-read from disk on every call (no in-memory caching).

### 2.4 Scoring Rubric Summary

From `prompts/score_candidate_v1.md`:

| Bucket | Criteria | Score Range |
|--------|----------|-------------|
| `PASS` | Meets ALL hard requirements with evidence | 70-100 |
| `REVIEW` | Unclear/missing info, needs human judgment | 40-69 |
| `REJECT` | Definitively fails a hard requirement | 0-39 |

**Confidence levels:**
- High (0.8-1.0): Clear evidence for all claims
- Medium (0.5-0.79): Some inference required
- Low (0.0-0.49): Significant uncertainty

**Key rules:**
- Missing info → REVIEW (not PASS)
- Every reason must cite evidence
- No invented facts

---

## 3. Scoring Functions

### 3.1 Main Scoring Function

**Location:** `utils/ai_scoring.py` lines 147-197

```python
def score_candidate(
    job_id: str,
    candidate_id: str,
    job_text: str,
    candidate_profile: dict,
    evidence_snippets: Optional[list[str]] = None
) -> ScoreResultV1:
```

**Inputs:**

| Parameter | Type | Source |
|-----------|------|--------|
| `job_id` | str | Job's `id` field |
| `candidate_id` | str | Applicant's `id` field |
| `job_text` | str | Formatted job posting (built in `score_applicant`) |
| `candidate_profile` | dict | Subset of applicant fields |
| `evidence_snippets` | list[str] | Optional (currently unused) |

**Output:** `ScoreResultV1` (Pydantic model)

### 3.2 Backend Wrapper

**Location:** `backend/main.py` lines 408-466

```python
async def score_applicant(job: Dict, applicant: Dict, resume_path: Path) -> Optional[Dict]:
```

**Job text construction:**
```python
job_text = f"""
Title: {job.get('title', '')}
Department: {job.get('department', '')}
Location: {job.get('location', '')}
Type: {job.get('type', '')}
Salary: {job.get('salary', '')}

Description:
{job.get('description', '')}

Requirements:
{chr(10).join('- ' + r for r in job.get('requirements', []))}
"""
```

**Candidate profile construction:**
```python
candidate_profile = {
    "name": applicant.get("name", ""),
    "email": applicant.get("email", ""),
    "experience": applicant.get("experience", ""),
    "education": applicant.get("education", ""),
    "skills": applicant.get("skills", []),
    "languages": applicant.get("languages", []),
    "location": applicant.get("location", ""),
    "currentCompany": applicant.get("currentCompany", ""),
    "coverLetter": applicant.get("coverLetter", ""),
}
```

**Note:** `resume_path` is passed but NOT used — CV content is not extracted.

### 3.3 Batch Scoring

**Location:** `utils/ai_scoring.py` lines 222-258

```python
def score_candidates_batch(
    job_id: str,
    job_text: str,
    candidates: list[tuple[str, dict]],
    evidence_map: Optional[dict[str, list[str]]] = None
) -> dict[str, ScoreResultV1]:
```

**Not currently called** from any endpoint.

---

## 4. Parsing & Validation

### 4.1 Response Extraction

**Location:** `utils/ai_scoring.py` lines 106-115

```python
def _extract_json_from_response(text: str) -> dict:
    text = text.strip()
    # Try markdown code block first
    json_match = re.search(r"```(?:json)?\s*([\s\S]*?)```", text)
    if json_match:
        text = json_match.group(1).strip()
    return json.loads(text)
```

### 4.2 Pydantic Schema

**Location:** `utils/schemas.py`

```python
class BucketType(str, Enum):
    PASS = "PASS"
    REVIEW = "REVIEW"
    REJECT = "REJECT"

class ScoringReason(BaseModel):
    claim: str
    evidence: str

class ScoreResultV1(BaseModel):
    bucket: BucketType              # PASS | REVIEW | REJECT
    overall_score: int              # 0-100 (validated)
    confidence: float               # 0.0-1.0 (validated, rounded to 2 decimals)
    reasons: List[ScoringReason]    # claim + evidence pairs
    missing_info: List[str]         # what was unclear/missing
```

### 4.3 Validation Flow

```
Gemini response text
    │
    ▼
_extract_json_from_response()  →  dict
    │
    ▼
ScoreResultV1.model_validate(dict)
    │
    ├── Success → return ScoreResultV1
    │
    └── Failure → retry with fix prompt
```

---

## 5. Retry Behavior

### 5.1 Retry Logic

**Location:** `utils/ai_scoring.py` lines 189-215

**Trigger:** `json.JSONDecodeError` or Pydantic validation failure

**Retry count:** 1 (single retry)

**Fix prompt template:**
```python
def _fix_json_prompt(invalid_json: str, error_message: str) -> str:
    return f"""The following JSON is invalid...
Error: {error_message}
Invalid JSON: {invalid_json}
Required schema: [describes expected fields]
Please fix the JSON..."""
```

### 5.2 Double Failure Behavior

```python
except Exception as retry_error:
    raise ValueError(
        f"Failed to parse AI response after retry: {retry_error}\n"
        f"Original response: {response_text[:500]}..."
    )
```

**Result:** Exception propagates up → caught in `score_applicant()` → returns `None`

---

## 6. Caching

### 6.1 Cache Location

**Directory:** `data/scores/{job_id}/{candidate_id}.json`

**Example:** `data/scores/1/b297221b.json`

### 6.2 Cache Key

**Formula:** `{job_id}/{candidate_id}.json`

**NOT included in key:**
- Prompt version
- Job text hash
- Candidate profile hash

**Risk:** If job requirements change, cached scores are still returned.

### 6.3 Cache Flow

**Location:** `utils/ai_scoring.py` lines 78-103

```python
def _get_cache_path(job_id: str, candidate_id: str) -> Path:
    return SCORES_DIR / job_id / f"{candidate_id}.json"

def _load_cached_score(cache_path: Path) -> Optional[ScoreResultV1]:
    if not cache_path.exists():
        return None
    data = json.load(...)
    return ScoreResultV1.model_validate(data)

def _save_score(cache_path: Path, score: ScoreResultV1):
    cache_path.parent.mkdir(parents=True, exist_ok=True)
    json.dump(score.model_dump(), ...)
```

**Check order:**
1. Check cache → return if valid
2. Call Gemini → validate → cache → return

---

## 7. Persistence to Applicant

### 7.1 Field Name

**Field:** `applicant_data["aiScore"]`

### 7.2 Structure Stored

```python
{
    "bucket": result.bucket.value,        # "PASS" | "REVIEW" | "REJECT"
    "overall_score": result.overall_score, # int
    "confidence": result.confidence,       # float
    "reasons": [{"claim": ..., "evidence": ...}],
    "missing_info": [...]
}
```

### 7.3 Write Flow

**Location:** `backend/main.py` lines 336-360

```
score_applicant() returns dict or None
    │
    ▼
applicant_data["aiScore"] = ai_score  (or None on failure)
    │
    ▼
applicants.append(applicant_data)
save_applicants(applicants)  →  Write data/applicants.json
```

---

## 8. Known Risks & Inconsistencies

### 8.1 Job Text Rebuilt Every Call

```python
# backend/main.py score_applicant()
job_text = f"""Title: {job.get('title')}..."""
```

- Job dict is passed fresh each time
- If job updated between applicants, they get different scoring contexts
- No versioning of job requirements

### 8.2 Cache Staleness

- Cache key = `job_id/candidate_id`
- No hash of job text or prompt version
- **Risk:** Editing job requirements does NOT invalidate cached scores

### 8.3 Resume Content Ignored

```python
async def score_applicant(job, applicant, resume_path: Path):
    # resume_path is received but NEVER read
    # Only applicant form fields are sent to Gemini
```

**Impact:** CV/resume content not analyzed, only metadata fields.

### 8.4 Requirements Parsing

```python
# Job requirements as list
job.get('requirements', [])  # Already a list from JSON
```

**Relatively safe** — requirements stored as JSON array, not comma-separated.

### 8.5 Crash Risk in Apply Endpoint

```python
# backend/main.py lines 341-346
try:
    ai_score = await score_applicant(job, applicant_data, file_path)
    applicant_data["aiScore"] = ai_score
except Exception as e:
    logging.error(f"AI scoring failed: {e}")
    applicant_data["aiScore"] = None
```

**Protected:** AI failure → `aiScore = None`, application still saved.

### 8.6 API Key Failure Mode

```python
genai.configure(api_key=os.environ.get("GOOGLE_API_KEY", ""))
```

- Missing key → empty string → API call fails at runtime
- No startup validation

### 8.7 Prompt Template Not Cached

```python
def _load_prompt_template() -> str:
    return prompt_path.read_text(encoding="utf-8")  # Disk read every call
```

**Minor impact** for demo, but inefficient at scale.

---

## 9. Data Flow Diagram

```
POST /api/jobs/{job_id}/apply
    │
    ▼
score_applicant(job, applicant_data, resume_path)
    │
    ├─► Build job_text from job dict
    ├─► Build candidate_profile from applicant fields
    │
    ▼
score_candidate(job_id, candidate_id, job_text, candidate_profile)
    │
    ├─► Check cache: data/scores/{job_id}/{candidate_id}.json
    │       │
    │       ├─► HIT: return cached ScoreResultV1
    │       │
    │       └─► MISS: continue
    │
    ├─► _load_prompt_template()  →  Read prompts/score_candidate_v1.md
    ├─► _build_prompt()          →  Inject job_text + candidate_profile
    │
    ├─► _call_gemini(prompt)     →  Gemini API (gemini-2.0-flash)
    │
    ├─► _extract_json_from_response()
    ├─► ScoreResultV1.model_validate()
    │       │
    │       ├─► Success: cache + return
    │       └─► Failure: retry once with fix prompt
    │               │
    │               ├─► Success: cache + return
    │               └─► Failure: raise ValueError
    │
    ▼
Return to score_applicant()
    │
    ├─► Convert to dict format
    └─► Return (or None on exception)
```

---

## 10. Quick Reference

| Item | Value |
|------|-------|
| Model | `gemini-2.0-flash` |
| Env var | `GOOGLE_API_KEY` |
| Temperature | 0.1 |
| Max tokens | 2048 |
| Cache dir | `data/scores/{job_id}/` |
| Retry count | 1 |
| Failure mode | `aiScore = None` (graceful) |
