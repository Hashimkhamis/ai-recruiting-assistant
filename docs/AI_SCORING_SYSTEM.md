# AI Scoring System - Complete Technical Documentation

## Overview

The AI Scoring System is the **core feature** of the Recruiting Bot, using Google's Gemini 2.0 Flash model to evaluate job applicants against structured job requirements. This document provides comprehensive technical documentation of the entire AI pipeline, from job profile extraction to candidate scoring with evidence-backed reasoning.

---

## Table of Contents

1. [System Design Philosophy](#system-design-philosophy)
2. [AI Pipeline Architecture](#ai-pipeline-architecture)
3. [Job Profile Extraction](#job-profile-extraction)
4. [Candidate Scoring Engine](#candidate-scoring-engine)
5. [Prompt Engineering](#prompt-engineering)
6. [Response Parsing & Validation](#response-parsing--validation)
7. [Guardrails System](#guardrails-system)
8. [Caching Strategy](#caching-strategy)
9. [Evidence Verification](#evidence-verification)
10. [Error Handling & Fallbacks](#error-handling--fallbacks)
11. [Gemini API Integration](#gemini-api-integration)
12. [Performance Considerations](#performance-considerations)
13. [Audit Trail & Transparency](#audit-trail--transparency)

---

## System Design Philosophy

### Core Principles

The AI scoring system is built on four fundamental principles:

#### 1. Profile Once, Score Consistently

```
Traditional Approach:          Our Approach:
┌─────────────┐               ┌─────────────┐
│ Job Posting │               │ Job Posting │
└──────┬──────┘               └──────┬──────┘
       │                             │
       ▼                             ▼
┌─────────────┐               ┌─────────────┐
│   AI Call   │ ← Per each    │ AI Analysis │ ← Once per job
│ (interpret  │   candidate   │ (extract    │
│  job text)  │               │  profile)   │
└──────┬──────┘               └──────┬──────┘
       │                             │
       ▼                             ▼
┌─────────────┐               ┌─────────────┐
│   Score     │               │ JobProfile  │ ← Stored
└─────────────┘               │ (must/good/ │
                              │  nice)      │
                              └──────┬──────┘
                                     │
                   ┌─────────────────┼─────────────────┐
                   ▼                 ▼                 ▼
              ┌─────────┐       ┌─────────┐       ┌─────────┐
              │Candidate│       │Candidate│       │Candidate│
              │    1    │       │    2    │       │    N    │
              └─────────┘       └─────────┘       └─────────┘
                   │                 │                 │
                   ▼                 ▼                 ▼
              ┌─────────┐       ┌─────────┐       ┌─────────┐
              │ Score   │       │ Score   │       │ Score   │
              │ against │       │ against │       │ against │
              │ SAME    │       │ SAME    │       │ SAME    │
              │ profile │       │ profile │       │ profile │
              └─────────┘       └─────────┘       └─────────┘
```

**Why This Matters:**
- Ensures all candidates are evaluated against identical criteria
- Prevents AI from interpreting job requirements differently each time
- Reduces API calls and costs
- Enables cache invalidation when requirements change

#### 2. Evidence-Based Reasoning

Every AI claim must be grounded in actual candidate data:

```json
{
  "claim": "Candidate has 5+ years React experience",
  "evidence": ["CV: 'Senior React Developer at TechCorp (2019-2024)'"]
}
```

**Never acceptable:**
```json
{
  "claim": "Candidate seems qualified",
  "evidence": []  // ❌ No evidence = untrustworthy
}
```

#### 3. Conservative Uncertainty Handling

```
Certainty Level          →    AI Response
─────────────────────────────────────────────
Clear evidence exists    →    PASS / REJECT
Information missing      →    REVIEW (not PASS)
Ambiguous / unclear      →    REVIEW
Partial match            →    REVIEW
```

The AI is instructed to default to `REVIEW` when uncertain, letting humans make the final call.

#### 4. Human-in-the-Loop

```
┌─────────────────────────────────────────────────────────┐
│                    AI Output                             │
│  bucket: PASS/REVIEW/REJECT                             │
│  score: 0-100                                           │
│  reasons: [...]                                          │
│  ↓                                                       │
│  ADVISORY ONLY - Does NOT change HR workflow            │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│                   HR Decision                            │
│  status: new → reviewing → interview → offer → hired    │
│                                                         │
│  HR can: - Accept AI recommendation                     │
│          - Override AI with different status            │
│          - Request rescore                              │
│          - Ignore AI completely                         │
└─────────────────────────────────────────────────────────┘
```

---

## AI Pipeline Architecture

### Complete Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         JOB CREATION / UPDATE                                │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  [Job Form Data]                                                            │
│       │                                                                     │
│       ▼                                                                     │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Build Full Job Text                           │                          │
│  │ - Title, Department, Location, Type          │                          │
│  │ - Description                                 │                          │
│  │ - Requirements (bullet points)               │                          │
│  │ - Salary                                      │                          │
│  └──────────────────────┬───────────────────────┘                          │
│                         │                                                   │
│                         ▼                                                   │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Load Prompt Template                          │                          │
│  │ prompts/analyze_job_v1.md                    │                          │
│  │                                               │                          │
│  │ Inject: {{JOB_TEXT}}                         │                          │
│  └──────────────────────┬───────────────────────┘                          │
│                         │                                                   │
│                         ▼                                                   │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Call Gemini API                               │                          │
│  │ Model: gemini-2.0-flash                      │                          │
│  │ Temperature: 0.1 (deterministic)             │                          │
│  └──────────────────────┬───────────────────────┘                          │
│                         │                                                   │
│                         ▼                                                   │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Parse & Validate Response                     │                          │
│  │ - Extract JSON from markdown                 │                          │
│  │ - Validate against JobProfileV1              │                          │
│  │ - Retry once if invalid                      │                          │
│  └──────────────────────┬───────────────────────┘                          │
│                         │                                                   │
│                         ▼                                                   │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Compute Profile Hash                          │                          │
│  │ SHA256(canonical_json)[:16]                  │                          │
│  └──────────────────────┬───────────────────────┘                          │
│                         │                                                   │
│                         ▼                                                   │
│  ┌──────────────────────────────────────────────┐                          │
│  │ Store with Job                                │                          │
│  │ job.jobProfile = {...}                       │                          │
│  │ job.jobProfileHash = "abc123..."             │                          │
│  │ job.jobProfileUpdatedAt = ISO datetime       │                          │
│  └──────────────────────────────────────────────┘                          │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────────────────┐
│                         APPLICATION SUBMISSION                               │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  [Application Form + Resume Upload]                                         │
│       │                                                                     │
│       ├─────────────────────────────────────────┐                          │
│       │                                         │                          │
│       ▼                                         ▼                          │
│  ┌──────────────────────┐              ┌──────────────────────┐            │
│  │ Save Resume File     │              │ Build Candidate      │            │
│  │ uploads/{uuid}.pdf   │              │ Profile              │            │
│  └──────────┬───────────┘              │ - name, email        │            │
│             │                          │ - skills[]           │            │
│             ▼                          │ - experience         │            │
│  ┌──────────────────────┐              │ - education          │            │
│  │ Extract CV Text      │              │ - languages[]        │            │
│  │ - pdfplumber (PDF)   │              │ - coverLetter        │            │
│  │ - python-docx (DOCX) │              └──────────┬───────────┘            │
│  │ - Max 12,000 chars   │                         │                        │
│  └──────────┬───────────┘                         │                        │
│             │                                      │                        │
│             ▼                                      │                        │
│  ┌──────────────────────┐                         │                        │
│  │ Extract Evidence     │                         │                        │
│  │ Snippets             │                         │                        │
│  │ - 20-25 key lines    │                         │                        │
│  │ - Certificates       │                         │                        │
│  │ - Experience items   │                         │                        │
│  └──────────┬───────────┘                         │                        │
│             │                                      │                        │
│             └───────────────┬─────────────────────┘                        │
│                             │                                               │
│                             ▼                                               │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │                      AI SCORING ENGINE                                │  │
│  │                                                                       │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 1. CHECK CACHE                                                  │  │  │
│  │  │    Path: data/scores/{job_id}/{candidate_id}.json              │  │  │
│  │  │                                                                 │  │  │
│  │  │    Cache HIT requires ALL:                                     │  │  │
│  │  │    ✓ File exists                                               │  │  │
│  │  │    ✓ jobProfileHash matches current                            │  │  │
│  │  │    ✓ model_name == "gemini-2.0-flash"                          │  │  │
│  │  │    ✓ prompt_version == "score_candidate_v1"                    │  │  │
│  │  │    ✓ schema_version == "v1"                                    │  │  │
│  │  │                                                                 │  │  │
│  │  │    If HIT → Return cached score                                │  │  │
│  │  │    If MISS → Continue to step 2                                │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 2. BUILD PROMPT                                                 │  │  │
│  │  │    Template: prompts/score_candidate_v1.md                     │  │  │
│  │  │                                                                 │  │  │
│  │  │    Inject:                                                      │  │  │
│  │  │    - {{JOB_PROFILE}} → JSON job profile                        │  │  │
│  │  │    - {{CANDIDATE_PROFILE}} → JSON candidate data               │  │  │
│  │  │    - {{EVIDENCE_SNIPPETS}} → CV excerpts (conditional)         │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 3. CALL GEMINI API                                              │  │  │
│  │  │    Model: gemini-2.0-flash                                     │  │  │
│  │  │    Temperature: 0.1                                             │  │  │
│  │  │    Max tokens: 2048                                             │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 4. PARSE RESPONSE                                               │  │  │
│  │  │    - Extract JSON from potential markdown wrapper              │  │  │
│  │  │    - Parse into dict                                           │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 5. VALIDATE AGAINST SCHEMA                                      │  │  │
│  │  │    Pydantic: ScoreResultV1.model_validate(data)                │  │  │
│  │  │                                                                 │  │  │
│  │  │    On failure → Retry once with fix prompt                     │  │  │
│  │  │    On double failure → Return fallback REVIEW score            │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 6. APPLY GUARDRAILS                                             │  │  │
│  │  │    a) Bucket-score alignment (clamp to valid range)            │  │  │
│  │  │    b) Non-empty reasons (inject fallback if needed)            │  │  │
│  │  │    c) Confidence cap (≤0.6 if 5+ missing_info items)           │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 7. CLEANUP TECHY LANGUAGE                                       │  │  │
│  │  │    Rewrite code-like phrases to HR-friendly language           │  │  │
│  │  │    "CandidateProfile skills array" → "Form: Skills include"    │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 8. ATTACH AUDIT METADATA                                        │  │  │
│  │  │    - model_name: "gemini-2.0-flash"                            │  │  │
│  │  │    - prompt_version: "score_candidate_v1"                      │  │  │
│  │  │    - schema_version: "v1"                                      │  │  │
│  │  │    - scored_at: ISO datetime                                   │  │  │
│  │  │    - job_profile_hash: current hash                            │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  │                             ▼                                         │  │
│  │  ┌────────────────────────────────────────────────────────────────┐  │  │
│  │  │ 9. SAVE TO CACHE                                                │  │  │
│  │  │    Path: data/scores/{job_id}/{candidate_id}.json              │  │  │
│  │  └────────────────────────────────────────────────────────────────┘  │  │
│  │                             │                                         │  │
│  └─────────────────────────────┼─────────────────────────────────────────┘  │
│                                │                                            │
│                                ▼                                            │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │ Return Score to Frontend                                              │  │
│  │ {bucket, overall_score, confidence, reasons[], missing_info[], ...}  │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Job Profile Extraction

### Purpose

Convert free-text job descriptions into structured, machine-readable requirements that ensure consistent candidate evaluation.

### Module Location

`utils/job_analysis.py`

### Input → Output

**Input:** Free-form job posting text
```
Title: Senior Frontend Developer
Department: Engineering
Location: Berlin, Germany

Description:
We're building the next generation of HR tools...

Requirements:
- 5+ years React experience
- Strong TypeScript skills
- Experience with testing frameworks
- Nice to have: AWS experience
```

**Output:** Structured JobProfileV1
```json
{
  "must": [
    "5+ years React experience",
    "Strong TypeScript skills"
  ],
  "good": [
    "Experience with testing frameworks"
  ],
  "nice": [
    "AWS experience"
  ],
  "notes": "",
  "version": "v1"
}
```

### Categorization Rules

| Text Pattern | Category |
|-------------|----------|
| "required", "must have", "mandatory" | `must` |
| "preferred", "ideally", emphasized skills | `good` |
| "bonus", "nice to have", "plus" | `nice` |
| Unclear or ambiguous | `notes` (or default to `good`) |

### Profile Hashing

```python
def compute_job_profile_hash(job_profile: JobProfileV1) -> str:
    """
    Compute SHA256 hash of job profile for cache invalidation.
    
    Returns first 16 characters of the hash.
    """
    canonical = json.dumps(
        job_profile.model_dump(),
        sort_keys=True,
        ensure_ascii=False
    )
    return hashlib.sha256(canonical.encode("utf-8")).hexdigest()[:16]
```

**Why Hash?**
- Detects when job requirements change
- Automatically invalidates cached scores
- Ensures candidates are re-scored against updated criteria

---

## Candidate Scoring Engine

### Module Location

`utils/ai_scoring.py`

### Main Function: `score_candidate()`

```python
def score_candidate(
    job_id: str,
    candidate_id: str,
    job_profile: dict,           # Must/good/nice requirements
    job_profile_hash: str,        # For cache validation
    candidate_profile: dict,      # Form data + resume text
    evidence_snippets: Optional[list[str]] = None
) -> ScoreResultV1:
```

### Candidate Profile Structure

```python
candidate_profile = {
    "name": "Max Mustermann",
    "email": "max@example.com",
    "experience": "5 years as software developer...",
    "education": "B.Sc. Computer Science, TU Berlin",
    "skills": ["Python", "React", "TypeScript"],
    "languages": [
        {"language": "German", "proficiency": "C2"},
        {"language": "English", "proficiency": "C1"}
    ],
    "location": "Berlin",
    "currentCompany": "TechCorp GmbH",
    "coverLetter": "I am excited to apply...",
    "resume_text_excerpt": "...extracted CV text (max 12K chars)..."
}
```

### Score Result Structure

```python
class ScoreResultV1(BaseModel):
    bucket: BucketType              # PASS, REVIEW, or REJECT
    overall_score: int              # 0-100
    confidence: float               # 0.0-1.0
    reasons: List[ScoringReason]    # Evidence-backed claims
    missing_info: List[str]         # Unverifiable information
    red_flags: List[str]            # Warnings (deprecated)
    improvement_areas: List[str]    # Suggestions for candidate
    
    # Audit metadata
    model_name: str                 # "gemini-2.0-flash"
    prompt_version: str             # "score_candidate_v1"
    schema_version: str             # "v1"
    scored_at: str                  # ISO datetime
    job_profile_hash: str           # Hash used for scoring
```

---

## Prompt Engineering

### Design Principles

1. **Explicit Output Format:** JSON schema clearly specified
2. **Conservative Defaults:** Lean toward REVIEW when uncertain
3. **Evidence Requirements:** Every claim must cite source
4. **No Hallucination:** Only use explicitly stated information
5. **Clear Rubric:** Bucket → score range mapping defined

### Prompt Structure (score_candidate_v1.md)

```markdown
# Candidate Scoring Prompt

## Role
You are an expert HR screener evaluating candidates...

## Inputs
- JobProfile: {{JOB_PROFILE}}
- CandidateProfile: {{CANDIDATE_PROFILE}}
{{#EVIDENCE_SNIPPETS}}
- Evidence Snippets:
{{EVIDENCE_SNIPPETS}}
{{/EVIDENCE_SNIPPETS}}

## Scoring Rubric

### Bucket Assignment
| Bucket | Criteria |
|--------|----------|
| PASS   | Meets ALL must requirements with clear evidence |
| REVIEW | Any must unclear, or needs human judgment |
| REJECT | Definitively fails a must requirement |

### Score Ranges
| Bucket | Score Range |
|--------|-------------|
| PASS   | 70-100 |
| REVIEW | 40-69 |
| REJECT | 0-39 |

## Critical Rules
1. DO NOT invent facts
2. Every reason must cite evidence
3. Missing info is NOT a pass
4. Be specific, not vague
5. Conservative: lean toward REVIEW

## Output Format
{JSON schema specification}
```

### Placeholder Injection

```python
def _build_prompt(
    job_profile: dict,
    candidate_profile: dict,
    evidence_snippets: Optional[list[str]] = None
) -> str:
    template = _load_prompt_template()
    
    # Inject job profile
    job_profile_json = json.dumps(job_profile, indent=2)
    prompt = template.replace("{{JOB_PROFILE}}", job_profile_json)
    
    # Inject candidate profile
    profile_json = json.dumps(candidate_profile, indent=2)
    prompt = template.replace("{{CANDIDATE_PROFILE}}", profile_json)
    
    # Handle conditional evidence snippets block
    if evidence_snippets:
        snippets_text = "\n".join(f"- {s}" for s in evidence_snippets)
        # Replace conditional block with content
        prompt = re.sub(
            r"\{\{#EVIDENCE_SNIPPETS\}\}(.*?)\{\{/EVIDENCE_SNIPPETS\}\}",
            lambda m: m.group(1).replace("{{EVIDENCE_SNIPPETS}}", snippets_text),
            prompt, flags=re.DOTALL
        )
    else:
        # Remove entire conditional block
        prompt = re.sub(
            r"\{\{#EVIDENCE_SNIPPETS\}\}.*?\{\{/EVIDENCE_SNIPPETS\}\}",
            "", prompt, flags=re.DOTALL
        )
    
    return prompt
```

---

## Response Parsing & Validation

### JSON Extraction

AI models may wrap JSON in markdown code blocks:

```python
def _extract_json_from_response(text: str) -> dict:
    """Extract JSON from model response, handling markdown wrapping."""
    text = text.strip()
    
    # Try to find JSON in code blocks
    json_match = re.search(r"```(?:json)?\s*([\s\S]*?)```", text)
    if json_match:
        text = json_match.group(1).strip()
    
    return json.loads(text)
```

### Pydantic Validation

```python
from pydantic import ValidationError

try:
    response_data = _extract_json_from_response(response_text)
    score = ScoreResultV1.model_validate(response_data)
except (json.JSONDecodeError, ValidationError) as e:
    # Retry with fix prompt
    ...
```

### Retry Logic with Fix Prompt

When validation fails, send a repair prompt:

```python
def _fix_json_prompt(invalid_json: str, error_message: str) -> str:
    return f"""The following JSON is invalid.

Error: {error_message}

Invalid JSON:
```json
{invalid_json}
```

Required schema:
- bucket: "PASS" | "REVIEW" | "REJECT"
- overall_score: 0-100
- confidence: 0.0-1.0
- reasons: [{{"claim": str, "evidence": str/list}}]
- missing_info: [str]

Fix the JSON. Output ONLY the corrected JSON."""
```

---

## Guardrails System

Deterministic post-processing ensures AI outputs are reliable:

### Rule 1: Bucket-Score Alignment

```python
BUCKET_SCORE_RANGES = {
    BucketType.PASS: (70, 100),
    BucketType.REVIEW: (40, 69),
    BucketType.REJECT: (0, 39),
}

def apply_score_guardrails(score: ScoreResultV1) -> ScoreResultV1:
    # Clamp score to bucket's valid range
    bucket = score.bucket
    min_score, max_score = BUCKET_SCORE_RANGES[bucket]
    clamped = max(min_score, min(max_score, score.overall_score))
```

**Example:**
- AI returns: `bucket=PASS, score=65` → Clamped to: `score=70`
- AI returns: `bucket=REJECT, score=50` → Clamped to: `score=39`

### Rule 2: Non-Empty Reasons

```python
if not score.reasons or len(score.reasons) == 0:
    score.reasons = [{
        "claim": "Unable to provide detailed reasoning; review manually.",
        "evidence": ["AI could not generate assessment."]
    }]
```

### Rule 3: Confidence Sanity

```python
# Cap confidence if too much missing information
if len(score.missing_info) >= 5 and score.confidence > 0.6:
    score.confidence = 0.6
```

---

## Caching Strategy

### Cache Structure

```
data/
└── scores/
    └── {job_id}/
        └── {candidate_id}.json
```

### Cache File Contents

```json
{
  "bucket": "REVIEW",
  "overall_score": 55,
  "confidence": 0.65,
  "reasons": [...],
  "missing_info": [...],
  "model_name": "gemini-2.0-flash",
  "prompt_version": "score_candidate_v1",
  "schema_version": "v1",
  "scored_at": "2026-01-12T14:30:00",
  "jobProfileHash": "a1b2c3d4e5f67890"
}
```

### Cache Validation Rules

A cached score is valid only if ALL conditions match:

| Field | Must Equal |
|-------|------------|
| `jobProfileHash` | Current job profile hash |
| `model_name` | `"gemini-2.0-flash"` |
| `prompt_version` | `"score_candidate_v1"` |
| `schema_version` | `"v1"` |

If any mismatch → Cache MISS → Rescore

### Force Rescore (Cache Bypass)

```python
# Delete cache file before scoring
cache_file = cache_dir / f"{applicant_id}.json"
if cache_file.exists():
    cache_file.unlink()
```

---

## Evidence Verification

### Purpose

Ensure AI-cited evidence actually exists in candidate data.

### Verification Sources

1. `resume_text_excerpt` - Full CV text
2. `evidence_snippets` - Pre-selected key lines
3. `candidate_profile` JSON - Form data

### Verification Logic

```python
def verify_evidence(score, candidate_profile, evidence_snippets):
    red_flags = []
    
    for reason in score.reasons:
        for evidence_item in reason.evidence:
            found = False
            
            # Check resume text
            if evidence_item.lower() in resume_text.lower():
                found = True
            
            # Check snippets
            for snippet in snippets:
                if evidence_item in snippet or snippet in evidence_item:
                    found = True
                    break
            
            # Check profile JSON
            if evidence_item.lower() in profile_json.lower():
                found = True
            
            if not found:
                red_flags.append(f"Unverified: '{evidence_item[:80]}...'")
    
    return red_flags
```

---

## Error Handling & Fallbacks

### Fallback Score

When AI fails completely, return a safe default:

```python
fallback_score = ScoreResultV1(
    bucket=BucketType.REVIEW,
    overall_score=50,
    confidence=0.2,
    reasons=[{
        "claim": "AI scoring temporarily unavailable",
        "evidence": ["Manual review required"]
    }],
    missing_info=["Automated assessment unavailable"]
)
```

### Error Scenarios

| Scenario | Handling |
|----------|----------|
| Gemini API timeout | Retry once, then fallback |
| Invalid JSON response | Send fix prompt, retry once |
| Schema validation fails | Send fix prompt, retry once |
| Double failure | Return fallback REVIEW score |
| Missing API key | Raise RuntimeError at startup |

---

## Gemini API Integration

### Configuration

```python
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,      # Low = deterministic
    "top_p": 0.95,
    "max_output_tokens": 2048,
}
```

### Lazy Initialization

```python
_gemini_configured = False

def _ensure_gemini_configured() -> None:
    global _gemini_configured
    if _gemini_configured:
        return
    
    api_key = os.environ.get("GOOGLE_API_KEY", "")
    if not api_key:
        raise RuntimeError("GOOGLE_API_KEY not set")
    
    genai.configure(api_key=api_key)
    _gemini_configured = True
```

### API Call

```python
def _call_gemini(prompt: str) -> str:
    _ensure_gemini_configured()
    
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text
```

---

## Performance Considerations

### Latency

| Operation | Typical Latency |
|-----------|-----------------|
| Job profile analysis | 2-4 seconds |
| Candidate scoring | 3-6 seconds |
| CV text extraction | 0.5-2 seconds |
| Cache lookup | <10 ms |

### Optimization Strategies

1. **Caching:** Avoid redundant API calls
2. **Low temperature:** More deterministic = faster
3. **Evidence snippets:** Reduce context size
4. **Profile once:** Job analysis only on create/update

---

## Audit Trail & Transparency

### Metadata Attached to Every Score

```json
{
  "model_name": "gemini-2.0-flash",
  "prompt_version": "score_candidate_v1",
  "schema_version": "v1",
  "scored_at": "2026-01-12T14:30:00.123456",
  "job_profile_hash": "a1b2c3d4e5f67890"
}
```

### Why This Matters

- **Reproducibility:** Know exactly what model/prompt produced the score
- **Debugging:** Track down issues to specific versions
- **Compliance:** Audit trail for AI-assisted decisions
- **Cache invalidation:** Automatic rescore when versions change

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [Data Models & Schemas](./DATA_MODELS.md)
- [CV Extraction System](./CV_EXTRACTION.md)
- [Backend API Reference](./BACKEND_API.md)

---

*Last Updated: January 2026*
