# MVP Status Report: Recruiting Bot AI Scoring

**Date:** January 11, 2026  
**Purpose:** Inventory of current implementation vs MVP requirements for lecture demo

---

## Executive Summary

The core AI scoring infrastructure is **complete and functional**. The main gap is a **UI/backend interface mismatch** — the backend returns rich scoring data, but the frontend expects a simple number.

**Estimated effort to fix:** ~1 hour

---

## MVP Story We Want to Tell

1. HR creates/selects a **specific job posting** (with real job description text)
2. An applicant CV is uploaded to that job
3. Generative AI:
   - ~~extracts structured data~~ (uses form fields instead — acceptable for MVP)
   - **scores the candidate against that job** ✅
   - produces **reasoning** and **evidence** ✅
4. The system shows a ranked list of candidates for that job with:
   - score ⚠️ (data exists, UI can't read it)
   - bucket (PASS/REVIEW/REJECT) ⚠️ (data exists, UI doesn't display)
   - top reasons ⚠️ (data exists, UI doesn't display)
5. Adding a new candidate:
   - does **not** change old candidates' stored results ✅ (caching works)
   - the new one is inserted into the ranking based on its score ⚠️ (ranking logic incomplete)

---

## Component Inventory

### Summary Table

| Component | Status | Details |
|-----------|--------|---------|
| **A) Data Inputs** | ✅ Done | Job posting text, CV upload |
| **B) CV Extraction** | ⚠️ Partial | Uses form data, not PDF extraction |
| **C) AI Scoring** | ✅ Done | `utils/ai_scoring.py` complete |
| **D) Prompt Template** | ✅ Done | `prompts/score_candidate_v1.md` |
| **E) Validation** | ✅ Done | Pydantic + retry logic |
| **F) Caching** | ✅ Done | `data/scores/{job_id}/{candidate_id}.json` |
| **G) Ranking Logic** | ⚠️ Partial | Sorts by numeric score, missing bucket priority |
| **H) Integration** | ✅ Done | Scoring called on CV upload |

---

## Detailed Component Analysis

### A) Data Inputs — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| Job Posting text | ✅ | `data/jobs.json` with full description |
| CV upload | ✅ | Saved to `uploads/` with UUID filename |
| CV text extraction | ⚠️ | Uses form fields only, not PDF parsing |

**Note:** We're not extracting text from the uploaded PDF — we use form fields (experience, skills, etc.). This is sufficient for MVP demo.

---

### B) CV Extraction — ⚠️ PARTIAL (Acceptable for MVP)

| What | Status | Notes |
|------|--------|-------|
| Structured CandidateProfile | ✅ | Built from form fields in `backend/main.py` |
| PDF text extraction | ❌ | Not implemented |
| Skills parsing | ✅ | From comma-separated form input |

**Verdict:** Works for MVP. Candidate profile is built from form input, not AI extraction from PDF.

---

### C) AI Scoring — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| `score_candidate()` function | ✅ | `utils/ai_scoring.py` lines 152-219 |
| Gemini API call | ✅ | Uses `gemini-2.0-flash` model |
| Returns structured JSON | ✅ | `ScoreResultV1` with bucket/score/reasons |
| Batch scoring support | ✅ | `score_candidates_batch()` also exists |

**Implementation details:**
- Temperature: 0.1 (deterministic)
- Max tokens: 2048
- Includes retry logic with JSON fix prompt

---

### D) Prompt Template — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| Prompt file on disk | ✅ | `prompts/score_candidate_v1.md` |
| JSON-only instruction | ✅ | "Output ONLY the JSON object" |
| Bucket decision rules | ✅ | PASS/REVIEW/REJECT with score ranges |
| Evidence citation rules | ✅ | "Every reason must cite evidence" |
| Template injection | ✅ | `{{JOB_TEXT}}`, `{{CANDIDATE_PROFILE}}` |

**Scoring rules in prompt:**
- PASS: 70-100 (clearly meets ALL hard requirements)
- REVIEW: 40-69 (unclear, missing info, needs judgment)
- REJECT: 0-39 (definitively fails a hard requirement)

---

### E) Validation — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| Pydantic schema | ✅ | `utils/schemas.py` — `ScoreResultV1` |
| Retry on invalid JSON | ✅ | `utils/ai_scoring.py` lines 203-214 |
| Fallback to REVIEW | ❌ | Raises exception instead |

**Minor gap:** On double failure, it raises `ValueError` instead of falling back to a safe REVIEW bucket. Low priority fix.

---

### F) Caching — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| File-based cache | ✅ | `data/scores/{job_id}/{candidate_id}.json` |
| Cache check before API | ✅ | `utils/ai_scoring.py` lines 188-192 |
| Cache save after scoring | ✅ | `utils/ai_scoring.py` lines 216-217 |

**Behavior:**
- Same candidate + same job = same cached result
- New candidates don't affect existing scores
- Cache persists across server restarts

---

### G) Ranking Logic — ⚠️ PARTIAL

| What | Status | Location |
|------|--------|----------|
| Sort by AI score | ✅ | `HRJobsManagementWithApplicants.tsx` line 575-576 |
| Bucket priority (PASS > REVIEW > REJECT) | ❌ | Not implemented |
| UI displays score | ⚠️ | Expects number, backend sends object |

**Current implementation:**
```typescript
comparison = (a.aiScore || 0) - (b.aiScore || 0);
```

**Should be:**
```typescript
// 1. Bucket order: PASS > REVIEW > REJECT
// 2. Then by score descending within bucket
```

---

### H) Integration — ✅ COMPLETE

| What | Status | Location |
|------|--------|----------|
| Score on ingestion | ✅ | `backend/main.py` lines 335-340 |
| Import from utils | ✅ | Dynamic import with fallback |
| Score stored on applicant | ✅ | `applicant_data["aiScore"]` saved |

**Flow:**
1. Applicant submits form + CV
2. Backend saves file to `uploads/`
3. Backend calls `score_applicant()` → `score_candidate()`
4. AI returns `ScoreResultV1`
5. Result saved to applicant record and cache

---

## 🔴 Critical Gaps to Fix

### 1. UI Interface Mismatch (BLOCKING)

**Problem:** Backend returns rich object, UI expects simple number.

**Backend returns:**
```python
{
    "bucket": "PASS",
    "overall_score": 85,
    "confidence": 0.9,
    "reasons": [
        {"claim": "Has 5+ years React", "evidence": "Profile states..."}
    ],
    "missing_info": ["Cloud experience unclear"]
}
```

**UI expects:**
```typescript
interface Applicant {
  aiScore?: number; // Simple number 0-100
}
```

**Fix options:**
1. Update UI interface to handle rich object
2. OR flatten in backend response (lose reasons/bucket)

**Recommendation:** Option 1 — update UI to use full data

---

### 2. Bucket Display Missing

**Problem:** UI doesn't show PASS/REVIEW/REJECT badges.

**Current UI:**
```tsx
{selectedApplicant.aiScore >= 90 ? "Excellent Match" : 
 selectedApplicant.aiScore >= 80 ? "Good Match" :
 selectedApplicant.aiScore >= 70 ? "Fair Match" : "Needs Review"}
```

**Should display:** The actual AI-determined bucket, not inferred from number.

---

### 3. Reasons/Evidence Not Displayed

**Problem:** AI returns detailed reasons with evidence, but UI doesn't show them.

**Available data:**
```json
{
  "reasons": [
    {
      "claim": "Candidate has relevant Python experience",
      "evidence": "Profile states '4 years of Python development'"
    }
  ]
}
```

**Current UI:** Only shows score number and generic match label.

---

### 4. Ranking Doesn't Use Buckets

**Problem:** Sorting only considers numeric score, not bucket classification.

**Current:** A REVIEW candidate with score 69 ranks above a PASS candidate with score 70.

**Should be:** All PASS candidates first, then REVIEW, then REJECT — sorted by score within each bucket.

---

## File Structure Reference

```
recruiting-akquise-bot/
├── backend/
│   ├── __init__.py
│   └── main.py              # FastAPI server + scoring integration
├── utils/
│   ├── __init__.py
│   ├── ai_scoring.py        # ✅ Gemini scoring + caching
│   └── schemas.py           # ✅ Pydantic models (ScoreResultV1)
├── prompts/
│   └── score_candidate_v1.md # ✅ Scoring prompt template
├── data/
│   ├── jobs.json            # Job postings storage
│   ├── applicants.json      # Applicant records (created on first apply)
│   └── scores/              # ✅ Score cache directory (empty until first score)
├── uploads/                 # CV file storage
└── src/app/components/
    └── HRJobsManagementWithApplicants.tsx  # ⚠️ Needs interface update
```

---

## Recommended Action Plan

### Priority 1: Fix Interface Mismatch (~30 min)

**File:** `src/app/components/HRJobsManagementWithApplicants.tsx`

1. Update `Applicant` interface:
```typescript
interface AIScore {
  bucket: "PASS" | "REVIEW" | "REJECT";
  overall_score: number;
  confidence: number;
  reasons: Array<{ claim: string; evidence: string }>;
  missing_info: string[];
}

interface Applicant {
  // ... existing fields
  aiScore?: AIScore;  // Changed from number
}
```

2. Update all `aiScore` references to use `aiScore?.overall_score`

---

### Priority 2: Add Bucket Badge (~15 min)

Add visual badge showing PASS/REVIEW/REJECT:
```tsx
<Badge variant={
  applicant.aiScore?.bucket === "PASS" ? "success" :
  applicant.aiScore?.bucket === "REVIEW" ? "warning" : "destructive"
}>
  {applicant.aiScore?.bucket}
</Badge>
```

---

### Priority 3: Display Reasons (~20 min)

In applicant detail view, add:
```tsx
{applicant.aiScore?.reasons.map((reason, i) => (
  <div key={i}>
    <p className="font-medium">{reason.claim}</p>
    <p className="text-sm text-gray-500">Evidence: {reason.evidence}</p>
  </div>
))}
```

---

### Priority 4: Fix Ranking (~10 min)

Update sort logic:
```typescript
const bucketOrder = { PASS: 0, REVIEW: 1, REJECT: 2 };

sorted.sort((a, b) => {
  const bucketA = a.aiScore?.bucket || "REVIEW";
  const bucketB = b.aiScore?.bucket || "REVIEW";
  
  if (bucketA !== bucketB) {
    return bucketOrder[bucketA] - bucketOrder[bucketB];
  }
  return (b.aiScore?.overall_score || 0) - (a.aiScore?.overall_score || 0);
});
```

---

## Environment Setup

### Required Environment Variable
```bash
export GOOGLE_API_KEY="your-gemini-api-key"
```

### Start Backend
```bash
cd recruiting-akquise-bot
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001
```

### Start Frontend
```bash
npm run dev
```

---

## What Works Today (End-to-End)

1. ✅ HR creates a job posting
2. ✅ Applicant fills form + uploads CV
3. ✅ Backend calls Gemini AI for scoring
4. ✅ Score is validated and cached
5. ⚠️ UI receives score but can't display it (interface mismatch)

---

## Questions for Discussion

1. Should we implement PDF text extraction for richer candidate profiles, or is form data sufficient?
2. Do we want to add a "Rescore" button for HR to manually trigger re-evaluation?
3. Should we implement the fallback-to-REVIEW logic for API failures?
4. Any UI/UX preferences for displaying the scoring reasons?

---

*Generated from codebase analysis on January 11, 2026*
