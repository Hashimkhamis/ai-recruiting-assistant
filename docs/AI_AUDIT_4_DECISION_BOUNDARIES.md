# AI Audit 4: Decision Boundaries

## Summary

This document maps which decisions are made by AI vs deterministic code, identifies where AI output affects user-visible outcomes, and lists the key "levers" that could change AI behavior.

---

## 1. Responsibility Boundary Table

### AI Responsibilities

| Decision | Location | Input | Output |
|----------|----------|-------|--------|
| **Job profile extraction** | `job_analysis.py` | Job text (title, desc, requirements) | `must`/`good`/`nice` arrays |
| **Candidate bucket assignment** | Gemini via `ai_scoring.py` | JobProfile + CandidateProfile | PASS / REVIEW / REJECT |
| **Numeric score (0-100)** | Gemini via `ai_scoring.py` | JobProfile + CandidateProfile | Integer |
| **Confidence level** | Gemini via `ai_scoring.py` | JobProfile + CandidateProfile | Float 0.0-1.0 |
| **Scoring reasons** | Gemini via `ai_scoring.py` | JobProfile + CandidateProfile | Array of {claim, evidence} |
| **Missing info detection** | Gemini via `ai_scoring.py` | JobProfile + CandidateProfile | Array of strings |

### Deterministic Responsibilities

| Decision | Location | Logic |
|----------|----------|-------|
| **HR status workflow** | Backend + Frontend | HR manually sets: new → reviewing → interview → offer → hired/rejected |
| **Applicant sorting** | Frontend `HRJobsManagementWithApplicants.tsx` | Sort by bucket (PASS > REVIEW > REJECT), then by score desc |
| **Cache validity** | `ai_scoring.py` | Hash comparison: `cached_hash == current_hash` |
| **Cache storage path** | `ai_scoring.py` | `data/scores/{job_id}/{candidate_id}.json` |
| **Fallback on AI failure** | `ai_scoring.py` | Fixed: bucket=REVIEW, score=50, confidence=0.2 |
| **Schema validation** | Pydantic models | Enforce types, ranges, required fields |
| **Evidence normalization** | `ScoringReason` validator | String → List conversion |
| **Confidence rounding** | `ScoreResultV1` validator | Round to 2 decimals |
| **Job profile hash** | `job_analysis.py` | SHA256 of canonical JSON (first 16 chars) |
| **Suggested skills** | Frontend mock function | Keyword-based mapping (NOT AI) |

---

## 2. AI Decision Points Affecting User-Visible Outcomes

### 2.1 Bucket Shown to HR

**Source**: `aiScore.bucket` from Gemini

**Display**:
- Badge color: PASS (green), REVIEW (yellow), REJECT (red)
- Text: "PASS", "REVIEW", "REJECT"

**Location**: `HRJobsManagementWithApplicants.tsx` lines 1081-1091

**Fallback**: Missing aiScore → defaults to "REVIEW"

### 2.2 Score Shown to HR

**Source**: `aiScore.overall_score` from Gemini

**Display**: "{score}/100" with large purple text

**Location**: `HRJobsManagementWithApplicants.tsx` line 1078

**Fallback**: Missing aiScore → defaults to 0

### 2.3 Ranking/Sorting

**Logic** (deterministic, but uses AI values):
```
1. Sort by bucket: PASS (0) > REVIEW (1) > REJECT (2)
2. Within same bucket: higher score first (descending)
```

**Code**: `HRJobsManagementWithApplicants.tsx` lines 603-620

**Note**: Sorting logic is deterministic; AI provides the values being sorted.

### 2.4 Reasons Displayed

**Source**: `aiScore.reasons[]` from Gemini

**Display**: List of claim + evidence in expandable section

**Fallback on AI failure**: Single reason: "AI scoring failed; manual review recommended."

### 2.5 Confidence Displayed

**Source**: `aiScore.confidence` from Gemini

**Display**: "AI Certainty: {confidence}%" below bucket badge

**Location**: `HRJobsManagementWithApplicants.tsx` lines 1092-1096

### 2.6 What Is Stored and Reused

| Storage | AI Data Included | Reuse Pattern |
|---------|------------------|---------------|
| `applicants.json` | Full aiScore object | Displayed on every load |
| `data/scores/{job}/{cand}.json` | Full aiScore + jobProfileHash | Cache hit avoids re-scoring |
| `jobs.json` | jobProfile, jobProfileHash | Used for all future scoring of this job |

---

## 3. System Assumptions About AI Output

### Hard Constraints (Enforced by Pydantic)

| Field | Constraint | Enforcement |
|-------|------------|-------------|
| `bucket` | Must be "PASS", "REVIEW", or "REJECT" | `BucketType` enum validation |
| `overall_score` | Integer 0-100 | `Field(ge=0, le=100)` |
| `confidence` | Float 0.0-1.0 | `Field(ge=0.0, le=1.0)` |
| `reasons` | List of objects with claim + evidence | `List[ScoringReason]` |
| `evidence` | String or array of strings | Union type + normalizer |

### Soft Constraints (Requested in Prompt, Not Enforced)

| Rule | Prompt Location | Actually Enforced? |
|------|-----------------|-------------------|
| PASS score 70-100 | `score_candidate_v1.md` line 30 | ❌ No |
| REVIEW score 40-69 | `score_candidate_v1.md` line 31 | ❌ No |
| REJECT score 0-39 | `score_candidate_v1.md` line 32 | ❌ No |
| Evidence must cite source | `score_candidate_v1.md` line 45 | ❌ No |
| No invented facts | `score_candidate_v1.md` line 44 | ❌ No |
| At least 1 reason | `score_candidate_v1.md` line 97 | ❌ No (empty array allowed) |

### Implicit Assumptions

1. **AI respects bucket-score alignment** - Prompt says PASS=70-100, but code doesn't enforce
2. **Evidence is meaningful** - No validation that evidence actually matches claim
3. **Missing info is complete** - No verification that AI identified all gaps
4. **Deterministic-enough** - Low temperature (0.1) provides consistency, but not guaranteed
5. **JobProfile is accurate** - No human review of extracted must/good/nice

---

## 4. Key "Levers" for Changing AI Behavior

### Lever 1: Scoring Rubric in Prompt

**Current**: Bucket rules, score ranges, confidence guidelines in `score_candidate_v1.md`

**What could change**:
- Different bucket thresholds
- Weight `good` items more heavily
- Stricter/looser REVIEW criteria
- Different confidence calibration

### Lever 2: JobProfile Richness

**Current**: Must/good/nice arrays + notes

**What could change**:
- Add weights to requirements (e.g., must[0] is more critical than must[2])
- Add "dealbreakers" vs "strong requirements"
- Include salary expectations, location preferences
- Add experience level ranges

### Lever 3: Candidate Profile Richness

**Current**: Form fields only (experience, education, skills, languages, coverLetter)

**What could change**:
- Include extracted CV text
- Include parsed resume sections
- Add work history details
- Include references or portfolio content

### Lever 4: CV Text Extraction

**Current**: NOT included - only form-submitted data

**What could change**:
- Parse PDF/DOCX and send full text
- Extract structured sections (work history, education)
- Send key quotes from CV as evidence snippets

### Lever 5: Deterministic Guardrails

**Current**: None - AI bucket/score used directly

**What could change**:
- Override AI bucket if score contradicts (e.g., score 80 but bucket REJECT → force PASS)
- Cap confidence when missing_info is large
- Force REVIEW if certain fields empty
- Minimum reasons count enforcement

### Lever 6: Temperature and Model

**Current**: `temperature=0.1`, `gemini-2.0-flash`

**What could change**:
- Lower temperature for more determinism
- Different model (e.g., gemini-pro for quality)
- Multiple calls + voting for consistency

### Lever 7: Consistency Method

**Current**: Low temperature + jobProfileHash caching

**What could change**:
- Call N times and take median score
- Self-consistency prompting
- Chain-of-thought with verification step
- Human-in-the-loop for edge cases

### Lever 8: Prompt Structure

**Current**: Single-shot JSON generation

**What could change**:
- Multi-step: analyze → score → format
- Few-shot examples in prompt
- Separate prompts for bucket vs score vs reasons
- Structured output mode (if model supports)

### Lever 9: Evidence Validation

**Current**: AI self-reports evidence, no verification

**What could change**:
- Post-process: check that evidence strings exist in input
- Highlight exact matches in UI
- Flag unverifiable claims

### Lever 10: Fallback Behavior

**Current**: Fixed REVIEW/50/0.2 on AI failure

**What could change**:
- Different fallback bucket based on partial data
- Surface error to HR with explanation
- Queue for re-scoring later
- Human review queue for failures

---

## 5. Data Flow: AI vs Deterministic

```
┌─────────────────────────────────────────────────────────────────────┐
│                        JOB CREATION                                 │
├─────────────────────────────────────────────────────────────────────┤
│ [DETERMINISTIC] HR enters job details via form                      │
│       ↓                                                             │
│ [AI] analyze_job_profile() extracts must/good/nice                  │
│       ↓                                                             │
│ [DETERMINISTIC] compute_job_profile_hash() → SHA256                 │
│       ↓                                                             │
│ [DETERMINISTIC] Store in jobs.json                                  │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                      APPLICATION                                    │
├─────────────────────────────────────────────────────────────────────┤
│ [DETERMINISTIC] Applicant submits form + resume                     │
│       ↓                                                             │
│ [DETERMINISTIC] Check cache: hash match?                            │
│       ↓ (miss)                                                      │
│ [AI] score_candidate() → bucket, score, confidence, reasons         │
│       ↓                                                             │
│ [DETERMINISTIC] Validate via Pydantic                               │
│       ↓                                                             │
│ [DETERMINISTIC] Cache to data/scores/                               │
│       ↓                                                             │
│ [DETERMINISTIC] Store aiScore in applicants.json                    │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                      HR REVIEW                                      │
├─────────────────────────────────────────────────────────────────────┤
│ [DETERMINISTIC] Load applicants from JSON                           │
│       ↓                                                             │
│ [DETERMINISTIC] Sort by bucket → score (using AI values)            │
│       ↓                                                             │
│ [DETERMINISTIC] Display bucket badge, score, reasons                │
│       ↓                                                             │
│ [DETERMINISTIC] HR manually changes status (workflow)               │
│       ↓                                                             │
│ [DETERMINISTIC] Status saved to applicants.json                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 6. Summary: Current AI Integration Posture

| Aspect | Current State |
|--------|---------------|
| **AI scope** | Job profiling + candidate scoring only |
| **HR workflow** | Fully manual (AI is advisory) |
| **Sorting** | Deterministic using AI values |
| **Guardrails** | Schema validation only (no bucket-score enforcement) |
| **Consistency** | Low temperature + hash-based caching |
| **Fallback** | Fixed REVIEW/50/0.2 (never null) |
| **CV parsing** | Not implemented (form data only) |
| **Human override** | HR status is independent of AI bucket |
