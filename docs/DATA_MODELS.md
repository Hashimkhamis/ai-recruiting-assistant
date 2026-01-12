# Data Models & Schemas

## Overview

This document defines all data models and schemas used throughout the Recruiting Bot system. The schemas ensure data consistency between the frontend (TypeScript), backend (Python/Pydantic), and AI responses (JSON).

---

## Table of Contents

1. [Schema Architecture](#schema-architecture)
2. [Backend Pydantic Models](#backend-pydantic-models)
3. [Frontend TypeScript Interfaces](#frontend-typescript-interfaces)
4. [AI Response Schemas](#ai-response-schemas)
5. [Data Flow & Transformations](#data-flow--transformations)
6. [Validation Rules](#validation-rules)
7. [Schema Versioning](#schema-versioning)

---

## Schema Architecture

### Data Flow Through the System

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              FRONTEND (TypeScript)                          │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     TypeScript Interfaces                            │   │
│  │  - JobPosting                                                        │   │
│  │  - Applicant                                                         │   │
│  │  - AIScoreObject                                                     │   │
│  │  - ApplicationFormData                                               │   │
│  │  - Language                                                          │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              JSON over HTTP
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              BACKEND (Python)                               │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     Pydantic Models (API Layer)                      │   │
│  │  - JobPosting (BaseModel)                                            │   │
│  │  - Applicant (BaseModel)                                             │   │
│  │  - ApplicantStatusUpdate (BaseModel)                                 │   │
│  │  - Language (BaseModel)                                              │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                                      │                                      │
│                              Internal Processing                            │
│                                      │                                      │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     Pydantic Models (AI Layer)                       │   │
│  │  - ScoreResultV1 (AI scoring output)                                │   │
│  │  - JobProfileV1 (Job analysis output)                               │   │
│  │  - ScoringReason (Evidence-backed claims)                           │   │
│  │  - BucketType (PASS/REVIEW/REJECT enum)                             │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                              JSON Storage
                                      │
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              DATA LAYER (JSON Files)                        │
│  - data/jobs.json                                                          │
│  - data/applicants.json                                                    │
│  - data/scores/{job_id}/{candidate_id}.json                                │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Backend Pydantic Models

### Location: `utils/schemas.py`

### BucketType (Enum)

Classification bucket for AI scoring results.

```python
from enum import Enum

class BucketType(str, Enum):
    """Classification bucket for candidate scoring."""
    PASS = "PASS"      # Candidate meets requirements
    REVIEW = "REVIEW"  # Needs human review
    REJECT = "REJECT"  # Does not meet requirements
```

**Usage:**
- Determines the color/badge shown in the UI
- Maps to score ranges (PASS: 70-100, REVIEW: 40-69, REJECT: 0-39)
- Used in guardrails to validate bucket-score consistency

---

### ScoringReason (BaseModel)

A single AI-generated reason with supporting evidence.

```python
from pydantic import BaseModel, Field, field_validator
from typing import List, Union

class ScoringReason(BaseModel):
    """A single reason with supporting evidence."""
    
    claim: str = Field(
        ..., 
        description="The scoring claim or finding"
    )
    
    evidence: Union[str, List[str]] = Field(
        ..., 
        description="Direct quote(s) or reference(s) from candidate profile"
    )
    
    @field_validator('evidence')
    @classmethod
    def normalize_evidence(cls, v):
        """Normalize evidence to always be a list of strings."""
        if isinstance(v, str):
            return [v]
        return v
```

**Example:**
```json
{
  "claim": "Candidate has 5+ years React experience",
  "evidence": [
    "CV: 'Senior React Developer at TechCorp (2019-2024)'",
    "Form: Skills include React, TypeScript"
  ]
}
```

**Validator Behavior:**
- Input: `"single string"` → Output: `["single string"]`
- Input: `["a", "b"]` → Output: `["a", "b"]` (unchanged)

---

### ScoreResultV1 (BaseModel)

Complete AI scoring result with audit metadata.

```python
from typing import List, Optional
from datetime import datetime

class ScoreResultV1(BaseModel):
    """Schema for AI-generated candidate scoring results."""
    
    # Core scoring fields
    bucket: BucketType = Field(
        ..., 
        description="Classification: PASS, REVIEW, or REJECT"
    )
    
    overall_score: int = Field(
        ..., 
        ge=0, 
        le=100, 
        description="Score from 0-100"
    )
    
    confidence: float = Field(
        ..., 
        ge=0.0, 
        le=1.0, 
        description="Confidence level from 0 to 1"
    )
    
    reasons: List[ScoringReason] = Field(
        default_factory=list,
        description="List of reasons with claim and evidence"
    )
    
    missing_info: List[str] = Field(
        default_factory=list,
        description="Information missing or unclear in candidate profile"
    )
    
    red_flags: List[str] = Field(
        default_factory=list,
        description="Deprecated - kept for backward compatibility"
    )
    
    improvement_areas: List[str] = Field(
        default_factory=list,
        description="Areas where candidate could improve"
    )
    
    # Audit metadata
    model_name: Optional[str] = Field(
        default=None, 
        description="AI model used for scoring"
    )
    
    prompt_version: Optional[str] = Field(
        default=None, 
        description="Prompt template version"
    )
    
    schema_version: str = Field(
        default="v1", 
        description="Schema version for this result"
    )
    
    scored_at: Optional[str] = Field(
        default=None, 
        description="ISO datetime when score was generated"
    )
    
    job_profile_hash: Optional[str] = Field(
        default=None, 
        description="Hash of job profile used for scoring"
    )
    
    @field_validator('confidence')
    @classmethod
    def round_confidence(cls, v):
        """Round confidence to 2 decimal places."""
        return round(v, 2)
```

**Complete Example:**
```json
{
  "bucket": "REVIEW",
  "overall_score": 62,
  "confidence": 0.75,
  "reasons": [
    {
      "claim": "Candidate has React experience",
      "evidence": ["CV: '3 years React development'"]
    },
    {
      "claim": "TypeScript experience unclear",
      "evidence": ["Form: Skills do not include TypeScript"]
    }
  ],
  "missing_info": [
    "Years of TypeScript experience not specified",
    "Testing framework experience unclear"
  ],
  "red_flags": [],
  "improvement_areas": [
    "Gain TypeScript certification",
    "Add testing framework experience"
  ],
  "model_name": "gemini-2.0-flash",
  "prompt_version": "score_candidate_v1",
  "schema_version": "v1",
  "scored_at": "2026-01-12T14:30:00.123456",
  "job_profile_hash": "a1b2c3d4e5f67890"
}
```

---

### JobProfileV1 (BaseModel)

Structured job requirements extracted by AI.

```python
class JobProfileV1(BaseModel):
    """Structured job profile extracted from job posting."""
    
    must: List[str] = Field(
        default_factory=list,
        description="Hard requirements - must have"
    )
    
    good: List[str] = Field(
        default_factory=list,
        description="Strong preferences - good to have"
    )
    
    nice: List[str] = Field(
        default_factory=list,
        description="Nice to have - bonus points"
    )
    
    notes: str = Field(
        default="",
        description="Additional notes or unclear items"
    )
    
    version: str = Field(
        default="v1",
        description="Schema version"
    )
```

**Example:**
```json
{
  "must": [
    "5+ years React experience",
    "TypeScript proficiency",
    "Experience building production applications"
  ],
  "good": [
    "Experience with testing frameworks (Jest, Cypress)",
    "CI/CD pipeline experience",
    "Agile/Scrum experience"
  ],
  "nice": [
    "AWS or cloud platform experience",
    "Open source contributions",
    "Technical blog or speaking experience"
  ],
  "notes": "",
  "version": "v1"
}
```

---

### API Layer Models (backend/main.py)

#### Language

```python
class Language(BaseModel):
    language: str
    proficiency: str  # A1, A2, B1, B2, C1, C2
```

#### JobPosting

```python
class JobPosting(BaseModel):
    """Matches JobPosting interface in frontend."""
    
    id: Optional[str] = None
    title: str
    department: str
    location: str
    type: str                    # Full-time, Part-time, Contract
    status: str = "active"       # active, paused, closed
    postedDate: Optional[str] = None
    applicants: int = 0
    description: str
    requirements: Union[str, List[str]] = []  # Normalized to list
    salary: str
    visibleToApplicants: bool = True
    suggestedSkills: Optional[List[str]] = None
    requiredLanguages: Optional[List[Language]] = None
```

#### Applicant

```python
class Applicant(BaseModel):
    """Matches Applicant interface in frontend."""
    
    id: Optional[str] = None
    name: str
    email: str
    phone: str
    status: str = "new"          # new, reviewing, interview, offer, hired, rejected
    appliedDate: Optional[str] = None
    resume: str = ""
    coverLetter: str = ""
    experience: str = ""
    education: str = ""
    skills: List[str] = []
    location: str = ""
    linkedin: Optional[str] = None
    portfolio: Optional[str] = None
    currentCompany: Optional[str] = None
    expectedSalary: Optional[str] = None
    noticePeriod: Optional[str] = None
    languages: Optional[List[Language]] = None
    jobId: Optional[str] = None
    aiScore: Optional[Dict[str, Any]] = None
```

#### ApplicantStatusUpdate

```python
class ApplicantStatusUpdate(BaseModel):
    status: str
```

---

## Frontend TypeScript Interfaces

### Location: `src/app/services/api.ts` and `src/app/context/JobsContext.tsx`

### Language

```typescript
export interface Language {
  language: string;
  proficiency: string;  // A1, A2, B1, B2, C1, C2
}

export type LanguageProficiency = "A1" | "A2" | "B1" | "B2" | "C1" | "C2";
```

### JobPosting

```typescript
export interface JobPosting {
  id: string;
  title: string;
  department: string;
  location: string;
  type: string;
  status: string;
  postedDate: string;
  applicants: number;
  description: string;
  requirements: string[];
  salary: string;
  visibleToApplicants: boolean;
  suggestedSkills?: string[];
  requiredLanguages?: Language[];
  
  // AI-generated fields (not in form, populated by backend)
  jobProfile?: {
    must: string[];
    good: string[];
    nice: string[];
    notes: string;
    version: string;
  };
  jobProfileHash?: string;
  jobProfileUpdatedAt?: string;
}
```

### Applicant

```typescript
export interface Applicant {
  id: string;
  name: string;
  email: string;
  phone: string;
  status: "new" | "reviewing" | "interview" | "offer" | "hired" | "rejected";
  appliedDate: string;
  resume: string;
  coverLetter: string;
  experience: string;
  education: string;
  skills: string[];
  location: string;
  linkedin?: string;
  portfolio?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  languages?: Language[];
  jobId?: string;
  aiScore?: AIScoreObject;
  
  // CV extraction data
  cvEvidenceSnippets?: string[];
  resumeTextExcerpt?: string;
}
```

### AIScoreObject

```typescript
type Bucket = "PASS" | "REVIEW" | "REJECT";

interface ScoringReason {
  claim: string;
  evidence: string | string[];
}

interface AIScoreObject {
  bucket: Bucket;
  overall_score: number;
  confidence: number;
  reasons: ScoringReason[];
  missing_info: string[];
  red_flags?: string[];
  improvement_areas?: string[];
  
  // Audit metadata
  model_name?: string;
  prompt_version?: string;
  schema_version?: string;
  scored_at?: string;
  job_profile_hash?: string;
}

// Legacy support: aiScore can be number or object
type AIScore = number | AIScoreObject;
```

### ApplicationFormData

```typescript
export interface ApplicationFormData {
  name: string;
  email: string;
  phone: string;
  coverLetter: string;
  experience: string;
  education: string;
  skills: string[];
  linkedin?: string;
  portfolio?: string;
  currentCompany?: string;
  expectedSalary?: string;
  noticePeriod?: string;
  location: string;
  resumeFile?: File;
  languages?: Language[];
}
```

### JobsContext Type

```typescript
interface JobsContextType {
  jobs: JobPosting[];
  applicants: Record<string, Applicant[]>;
  addJob: (job: JobPosting) => Promise<void>;
  updateJob: (jobId: string, updates: Partial<JobPosting>) => Promise<void>;
  deleteJob: (jobId: string) => Promise<void>;
  addApplication: (jobId: string, applicant: Applicant) => void;
  updateApplicantStatus: (
    jobId: string, 
    applicantId: string, 
    status: Applicant["status"]
  ) => void;
  updateApplicant: (
    jobId: string, 
    applicantId: string, 
    updates: Partial<Applicant>
  ) => void;
}
```

---

## AI Response Schemas

### Job Analysis Response (analyze_job_v1.md)

**AI Output Format:**
```json
{
  "must": ["requirement 1", "requirement 2"],
  "good": ["preference 1", "preference 2"],
  "nice": ["bonus 1"],
  "notes": "Any unclear items or observations",
  "version": "v1"
}
```

**Validation:** `JobProfileV1.model_validate(response_data)`

---

### Candidate Scoring Response (score_candidate_v1.md)

**AI Output Format:**
```json
{
  "bucket": "PASS" | "REVIEW" | "REJECT",
  "overall_score": 0-100,
  "confidence": 0.0-1.0,
  "reasons": [
    {
      "claim": "Finding description",
      "evidence": "Quote or reference" | ["Multiple", "quotes"]
    }
  ],
  "missing_info": ["Item 1", "Item 2"],
  "improvement_areas": ["Suggestion 1", "Suggestion 2"]
}
```

**Validation:** `ScoreResultV1.model_validate(response_data)`

---

## Data Flow & Transformations

### Job Creation Flow

```
Frontend Form → API Request → Backend Processing → Storage
     │                             │                  │
     │  {                          │                  │
     │    title,                   │                  │
     │    department,              │ + AI Analysis    │
     │    location,            ────┼──────────────►  jobs.json
     │    requirements[],          │                  │
     │    ...                      │  + jobProfile    │
     │  }                          │  + jobProfileHash│
     │                             │                  │
```

### Application Submission Flow

```
Frontend Form + File → API Request → Backend Processing → Storage
      │                                    │                 │
      │  FormData:                         │                 │
      │    name, email, skills, etc.       │ + CV Extraction │
      │    resume: File             ───────┼────────────────► applicants.json
      │                                    │ + AI Scoring    │
      │                                    │   └► aiScore    │
      │                                    │                 │
      │                                    │              scores/
      │                                    └──────────────► {job}/{cand}.json
```

### Score Retrieval Flow

```
Cache Check → Cache Hit? → Return Cached
     │              │
     │              NO
     │              │
     ▼              ▼
AI Scoring → Validation → Guardrails → Cache → Return
```

---

## Validation Rules

### Score Constraints

| Field | Type | Min | Max | Notes |
|-------|------|-----|-----|-------|
| `overall_score` | int | 0 | 100 | Enforced by Pydantic |
| `confidence` | float | 0.0 | 1.0 | Rounded to 2 decimals |

### Bucket-Score Alignment

| Bucket | Min Score | Max Score |
|--------|-----------|-----------|
| PASS | 70 | 100 |
| REVIEW | 40 | 69 |
| REJECT | 0 | 39 |

**Guardrail:** If AI returns misaligned bucket/score, score is clamped.

### Status Values

| Entity | Valid Values |
|--------|--------------|
| Job Status | `active`, `paused`, `closed` |
| Applicant Status | `new`, `reviewing`, `interview`, `offer`, `hired`, `rejected` |

### Language Proficiency Levels

Valid CEFR levels: `A1`, `A2`, `B1`, `B2`, `C1`, `C2`

### File Constraints

| Constraint | Value |
|------------|-------|
| Allowed extensions | `.pdf`, `.docx`, `.doc` |
| Max file size | 10 MB |
| Max CV text extraction | 12,000 characters |
| Max evidence snippets | 25 items |

---

## Schema Versioning

### Current Versions

| Schema | Version | Location |
|--------|---------|----------|
| ScoreResultV1 | `v1` | `utils/schemas.py` |
| JobProfileV1 | `v1` | `utils/schemas.py` |
| score_candidate prompt | `score_candidate_v1` | `prompts/score_candidate_v1.md` |
| analyze_job prompt | `analyze_job_v1` | `prompts/analyze_job_v1.md` |

### Cache Validation Fields

A cached score is valid only if all these match:

```python
{
  "jobProfileHash": current_job_profile_hash,
  "model_name": "gemini-2.0-flash",
  "prompt_version": "score_candidate_v1",
  "schema_version": "v1"
}
```

### Version Upgrade Strategy

When upgrading schemas:

1. Create new versioned schema (e.g., `ScoreResultV2`)
2. Update prompt version string (e.g., `score_candidate_v2`)
3. Old cached scores automatically invalidate (version mismatch)
4. All candidates get re-scored with new logic

---

## JSON Storage Schemas

### jobs.json

```json
[
  {
    "id": "string (8-char UUID)",
    "title": "string",
    "department": "string",
    "location": "string",
    "type": "string",
    "status": "active|paused|closed",
    "postedDate": "YYYY-MM-DD",
    "applicants": "number",
    "description": "string",
    "requirements": ["string"],
    "salary": "string",
    "visibleToApplicants": "boolean",
    "suggestedSkills": ["string"] | null,
    "requiredLanguages": [{"language": "string", "proficiency": "string"}] | null,
    "jobProfile": {
      "must": ["string"],
      "good": ["string"],
      "nice": ["string"],
      "notes": "string",
      "version": "v1"
    } | null,
    "jobProfileHash": "string (16-char hex)" | null,
    "jobProfileUpdatedAt": "ISO datetime" | null
  }
]
```

### applicants.json

```json
[
  {
    "id": "string (8-char UUID)",
    "jobId": "string",
    "name": "string",
    "email": "string",
    "phone": "string",
    "status": "new|reviewing|interview|offer|hired|rejected",
    "appliedDate": "YYYY-MM-DD",
    "resume": "string (UUID filename)",
    "coverLetter": "string",
    "experience": "string",
    "education": "string",
    "skills": ["string"],
    "location": "string",
    "linkedin": "string" | null,
    "portfolio": "string" | null,
    "currentCompany": "string" | null,
    "expectedSalary": "string" | null,
    "noticePeriod": "string" | null,
    "languages": [{"language": "string", "proficiency": "string"}] | null,
    "aiScore": {
      "bucket": "PASS|REVIEW|REJECT",
      "overall_score": "number (0-100)",
      "confidence": "number (0.0-1.0)",
      "reasons": [{"claim": "string", "evidence": ["string"]}],
      "missing_info": ["string"],
      "red_flags": ["string"],
      "improvement_areas": ["string"],
      "model_name": "string",
      "prompt_version": "string",
      "schema_version": "string",
      "scored_at": "ISO datetime",
      "job_profile_hash": "string"
    } | null,
    "cvEvidenceSnippets": ["string"] | null,
    "resumeTextExcerpt": "string" | null
  }
]
```

### Score Cache (data/scores/{job_id}/{candidate_id}.json)

```json
{
  "bucket": "PASS|REVIEW|REJECT",
  "overall_score": "number",
  "confidence": "number",
  "reasons": [...],
  "missing_info": [...],
  "red_flags": [...],
  "improvement_areas": [...],
  "model_name": "gemini-2.0-flash",
  "prompt_version": "score_candidate_v1",
  "schema_version": "v1",
  "scored_at": "ISO datetime",
  "job_profile_hash": "string",
  "jobProfileHash": "string (duplicate for cache validation)"
}
```

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [Backend API Reference](./BACKEND_API.md)
- [CV Extraction System](./CV_EXTRACTION.md)

---

*Last Updated: January 2026*
