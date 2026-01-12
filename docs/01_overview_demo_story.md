# Recruiting Bot — AI-Assisted Candidate Scoring

**Project Type:** University Lecture Demo  
**Updated:** January 12, 2026  
**Scope:** Local-only MVP demonstrating GenAI integration in HR workflows  
**Stack:** FastAPI (Python) + React (TypeScript) + Google Gemini 2.0 Flash

---

## Elevator Pitch

The **Recruiting Bot** is a web application that helps small and mid-sized companies screen job applicants more efficiently using AI. When a candidate applies, the system automatically extracts text from their CV, compares their qualifications against structured job requirements, and generates a classification (PASS/REVIEW/REJECT) with a numeric score, confidence level, and human-readable explanations citing specific evidence from the CV and application form. HR staff retain full control over hiring decisions — the AI only assists with the initial screening workload, providing transparent reasoning that HR can verify, challenge, or override at any time.

This addresses a real pain point for KMUs (kleine und mittlere Unternehmen): they lack the resources for dedicated recruiting teams or expensive ATS software, yet still need to process dozens or hundreds of applications per open position. Our solution demonstrates how GenAI can reduce manual screening time while maintaining accountability through explainable outputs.

---

## What We Demo in the Lecture

### Step-by-Step Demo Flow

1. **HR creates a job posting**
   - Fill in title, department, location, description, requirements, salary
   - On save, the backend calls Gemini to extract a **structured job profile** (must/good/nice requirements)
   - Job appears in the HR dashboard

2. **Job becomes visible to applicants**
   - HR toggles "Visible to Applicants" switch
   - Job now appears in the Applicant Portal

3. **Applicant submits an application**
   - Browse jobs, click "Apply"
   - Fill application form: name, email, skills, experience, education, languages
   - Upload CV (PDF or DOCX)
   - Submit

4. **Backend processes the application**
   - CV file saved to `uploads/` directory
   - CV text extracted (PDF → plain text)
   - Evidence snippets selected (key lines highlighting certificates, experience)
   - AI scoring called with: job profile + candidate profile + CV text + snippets

5. **AI generates a score**
   - **Bucket:** PASS, REVIEW, or REJECT
   - **Score:** 0–100 numeric value (guardrails enforce bucket-score alignment)
   - **Confidence:** 0.0–1.0 (capped if missing info is extensive)
   - **Reasons:** Detailed paragraphs with cited evidence (CV/Form/Job)
   - **Missing info / Improvement areas:** What gaps exist for HR to verify

6. **HR reviews candidates**
   - See applicant list with AI Match Score badges (green=PASS, yellow=REVIEW, red=REJECT)
   - Open applicant detail: view detailed reasons, evidence citations, improvement areas
   - View CV Evidence Snippets and Resume Text Excerpt
   - Click "Rescore with AI" to force fresh evaluation (bypasses cache)

7. **HR manages workflow (manual)**
   - Change applicant status: new → reviewing → interview → offer → hired/rejected
   - AI bucket is advisory; HR status is the actual workflow state

### Behind the Scenes (Mention Briefly)

- Scores are **cached** per job+candidate to avoid redundant API calls
- Cache is **invalidated** when job requirements change (hash-based)
- All AI outputs are **validated** against a Pydantic schema before display

---

## Core Features (MVP)

### AI Job Profile Extraction

- Runs once when HR creates or updates a job
- Converts free-text requirements into structured categories:
  - **must:** Hard requirements (candidate must meet)
  - **good:** Strong preferences (weighted heavily)
  - **nice:** Bonus items (minor positive weight)
- Stored with the job; ensures all applicants scored against identical criteria

### AI Candidate Scoring

**Scoring Philosophy:** GENEROUS — the AI looks for reasons to RECOMMEND candidates, not disqualify them. Give benefit of the doubt, count transferable skills, and only REJECT for clear dealbreakers.

**Inputs:**
- JobProfile (must/good/nice) — structured requirements
- Candidate form fields (skills, experience, education, languages, etc.)
- Resume text excerpt (first ~12K characters)
- CV evidence snippets (20–25 key lines prioritizing certificates/experience)

**Outputs:**
- `bucket`: PASS / REVIEW / REJECT
- `overall_score`: 0–100 (guardrails enforce alignment with bucket)
- `confidence`: 0.0–1.0 (capped at 0.6 if many missing items)
- `reasons`: Detailed paragraphs with evidence citations
- `improvement_areas`: What's keeping the candidate from a higher score

### Data Persistence

| Storage | Purpose |
|---------|---------|
| `data/jobs.json` | Job postings + jobProfile fields |
| `data/applicants.json` | Applications + aiScore + CV evidence |
| `data/scores/{job_id}/{candidate_id}.json` | Cached AI scores |
| `uploads/` | Uploaded CV files (UUID filenames) |

### HR Workflow Statuses

Separate from AI bucket — fully manual HR control:
- `new` → `reviewing` → `interview` → `offer` → `hired` / `rejected`

The AI suggests a bucket; HR decides the actual status.

---

## What We Intentionally Did NOT Do

### Out of Scope for Lecture Demo

| Feature | Why Excluded |
|---------|--------------|
| **Cloud deployment** | Demo runs locally; no infrastructure complexity |
| **User authentication** | Single-user demo; no login/roles needed |
| **Real database** | JSON files are sufficient; easy to inspect/reset |
| **Multi-user concurrency** | Not relevant for single-presenter demo |
| **Background job workers** | Scoring runs synchronously; fast enough for demo |
| **Perfect ATS parsing** | PDF extraction is "good enough"; edge cases ignored |
| **Fairness auditing** | Would require statistical analysis beyond demo scope |
| **GDPR compliance** | No consent tracking, data deletion flows |
| **Email notifications** | No SMTP setup; manual workflow only |

**Rationale:** These features add significant complexity without enhancing the core AI story. A production system would need them, but for a 20-minute lecture demo, they would distract from the GenAI integration patterns we want to showcase.

---

## Repository Map

### Backend (Python/FastAPI)

```
backend/
└── main.py          # All API routes: jobs CRUD, apply, rescore, uploads

utils/
├── ai_scoring.py    # Gemini scoring: prompt building, caching, guardrails
├── job_analysis.py  # Job profile extraction (must/good/nice)
├── cv_extraction.py # PDF/DOCX text extraction + snippet selection
└── schemas.py       # Pydantic models: ScoreResultV1, JobProfileV1
```

### Prompts

```
prompts/
├── score_candidate_v1.md   # Candidate scoring prompt (generous philosophy)
└── analyze_job_v1.md       # Job profile extraction prompt (must/good/nice)
```

### Data Storage

```
data/
├── jobs.json               # All job postings
├── applicants.json         # All applications (grouped by jobId)
└── scores/{job_id}/        # Cached scores per candidate

uploads/                    # Uploaded CV files
```

### Frontend (React/TypeScript)

```
src/app/
├── context/JobsContext.tsx                    # State management + API calls
└── components/
    ├── ApplicantJobsView.tsx                  # Job seeker portal
    └── HRJobsManagementWithApplicants.tsx     # HR dashboard
```

---

## Key "AI Story" Points

### 1. Reducing Repeated AI Work

- We **profile the job once** when it's created/updated
- All applicants for that job are scored against the **same structured criteria**
- Without this: every scoring call would re-interpret the job text differently

### 2. Making AI Outputs Trustworthy

| Mechanism | Purpose |
|-----------|---------|
| **Evidence citations** | Every claim must cite CV/Form/Job source |
| **Schema validation** | Pydantic enforces correct output structure |
| **Deterministic guardrails** | Bucket-score alignment (clamping), confidence caps, fallback reasons |
| **Evidence cleanup** | Post-processing removes code-like phrasing from AI output |
| **Evidence verification** | Validates that cited evidence actually exists in input |
| **Rescore button** | HR can always get a fresh evaluation |

### 3. Value for KMU/SMEs

- **Time savings:** Reduce initial screening from hours to minutes
- **Consistency:** Same criteria applied to all candidates
- **Transparency:** HR sees exactly why the AI scored a candidate
- **Control:** AI advises; HR decides

---

## Quick Run Instructions

### Prerequisites

- Python 3.9+ with virtual environment
- Node.js 18+
- Google Gemini API key

### Backend

```bash
cd recruiting-akquise-bot
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001
```

### Frontend

```bash
cd recruiting-akquise-bot
npm run dev
# Opens at http://localhost:5173
```

### Environment

Create `.env` file in project root:

```
GOOGLE_API_KEY=your-gemini-api-key-here
```

---

## Glossary

### JobProfile

Structured representation of job requirements extracted by AI:
- **must:** Hard requirements (candidate must meet all)
- **good:** Strong preferences (weighted heavily in scoring)
- **nice:** Bonus items (minor positive weight)

### CandidateProfile

Structured data from application form: name, email, skills, experience, education, languages, location, cover letter, etc.

### Evidence Snippets

Pre-selected meaningful lines (20–200 chars) from the CV text. Prioritizes certificates, training, and experience mentions. Makes it easy for AI to cite specific evidence.

### Bucket vs HR Status

| Concept | Controlled By | Values |
|---------|---------------|--------|
| **Bucket** | AI | PASS, REVIEW, REJECT |
| **HR Status** | Human | new, reviewing, interview, offer, hired, rejected |

The bucket is advisory; HR status is the actual workflow state.

### Cache / Rescore

- **Cache:** Scores stored per job+candidate to avoid redundant API calls
- **Rescore:** Button that deletes cache and forces fresh AI evaluation

Cache is automatically invalidated when job requirements change (detected via hash comparison).

---

## Summary for Slides

1. **Problem:** SMEs lack resources for efficient applicant screening
2. **Solution:** AI-assisted scoring with transparent, evidence-based explanations
3. **Key insight:** Profile the job once, score candidates consistently
4. **Trust mechanisms:** Evidence citations, validation, guardrails, rescore
5. **Human in the loop:** AI advises, HR decides
6. **Demo:** Create job → Apply → See AI score → Review reasons → Rescore

---

## Detailed Documentation

For comprehensive technical documentation, see:

- [ARCHITECTURE.md](./ARCHITECTURE.md) — System architecture & tech stack
- [AI_SCORING_SYSTEM.md](./AI_SCORING_SYSTEM.md) — Complete AI pipeline documentation
- [BACKEND_API.md](./BACKEND_API.md) — REST API reference
- [DATA_MODELS.md](./DATA_MODELS.md) — All data schemas
- [CV_EXTRACTION.md](./CV_EXTRACTION.md) — PDF/DOCX text extraction
- [FRONTEND_GUIDE.md](./FRONTEND_GUIDE.md) — React components & UI
- [USER_GUIDE.md](./USER_GUIDE.md) — End-user documentation
- [DEPLOYMENT_SETUP.md](./DEPLOYMENT_SETUP.md) — Installation & setup
