# Backend API Reference

## Overview

The Recruiting Bot backend is built with **FastAPI** (Python), providing a RESTful API for job management, applicant processing, and AI-powered candidate scoring. The API serves as the bridge between the React frontend and the AI scoring engine.

---

## Table of Contents

1. [Base Configuration](#base-configuration)
2. [API Endpoints Overview](#api-endpoints-overview)
3. [Jobs API](#jobs-api)
4. [Applicants API](#applicants-api)
5. [Application Submission](#application-submission)
6. [AI Rescoring](#ai-rescoring)
7. [File Serving](#file-serving)
8. [Health & Root](#health--root)
9. [Request/Response Examples](#requestresponse-examples)
10. [Error Handling](#error-handling)
11. [CORS Configuration](#cors-configuration)
12. [Data Persistence](#data-persistence)

---

## Base Configuration

### Server Details

| Setting | Value |
|---------|-------|
| Framework | FastAPI |
| Server | Uvicorn (ASGI) |
| Default Port | 8001 |
| API Docs | `http://localhost:8001/docs` |
| OpenAPI Schema | `http://localhost:8001/openapi.json` |

### Starting the Server

```bash
# Development mode with auto-reload
python -m uvicorn backend.main:app --reload --port 8001

# Production mode
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8001
```

### Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `GOOGLE_API_KEY` | Yes (for AI) | Gemini API key for AI scoring |

---

## API Endpoints Overview

### Jobs Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/jobs` | List all jobs |
| `GET` | `/api/jobs/{job_id}` | Get single job |
| `POST` | `/api/jobs` | Create new job |
| `PUT` | `/api/jobs/{job_id}` | Update job |
| `DELETE` | `/api/jobs/{job_id}` | Delete job |

### Applicants Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/api/applicants` | List all applicants (grouped) |
| `GET` | `/api/jobs/{job_id}/applicants` | List job applicants |
| `POST` | `/api/jobs/{job_id}/apply` | Submit application |
| `PATCH` | `/api/jobs/{job_id}/applicants/{applicant_id}/status` | Update status |
| `POST` | `/api/jobs/{job_id}/applicants/{applicant_id}/rescore` | Force AI rescore |

### Utility Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `GET` | `/` | Root endpoint |
| `GET` | `/api/health` | Health check |
| `GET` | `/uploads/{filename}` | Serve uploaded files |

---

## Jobs API

### GET /api/jobs

Retrieve all job postings.

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `visible_only` | boolean | `false` | Filter to only visible jobs |

**Response:**

```json
{
  "jobs": [
    {
      "id": "74a60061",
      "title": "Senior Frontend Developer",
      "department": "Engineering",
      "location": "Berlin, Germany",
      "type": "Full-time",
      "status": "active",
      "postedDate": "2026-01-05",
      "applicants": 3,
      "description": "We're looking for...",
      "requirements": [
        "5+ years React experience",
        "TypeScript proficiency"
      ],
      "salary": "€70,000 - €90,000",
      "visibleToApplicants": true,
      "suggestedSkills": ["React", "TypeScript", "CSS"],
      "requiredLanguages": [
        {"language": "German", "proficiency": "B2"},
        {"language": "English", "proficiency": "C1"}
      ],
      "jobProfile": {
        "must": ["5+ years React experience", "TypeScript proficiency"],
        "good": ["Testing framework experience"],
        "nice": ["AWS knowledge"],
        "notes": "",
        "version": "v1"
      },
      "jobProfileHash": "a1b2c3d4e5f67890",
      "jobProfileUpdatedAt": "2026-01-05T10:30:00"
    }
  ]
}
```

---

### GET /api/jobs/{job_id}

Retrieve a single job by ID.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |

**Response:** Single job object (same structure as above)

**Errors:**

| Status | Description |
|--------|-------------|
| 404 | Job not found |

---

### POST /api/jobs

Create a new job posting. Triggers AI job profile analysis.

**Request Body:**

```json
{
  "title": "Senior Frontend Developer",
  "department": "Engineering",
  "location": "Berlin, Germany",
  "type": "Full-time",
  "status": "active",
  "description": "We're looking for an experienced developer...",
  "requirements": [
    "5+ years React experience",
    "TypeScript proficiency",
    "Experience with testing frameworks"
  ],
  "salary": "€70,000 - €90,000",
  "visibleToApplicants": true,
  "suggestedSkills": ["React", "TypeScript"],
  "requiredLanguages": [
    {"language": "German", "proficiency": "B2"}
  ]
}
```

**Processing:**

1. Generate unique ID (8-char UUID)
2. Set `postedDate` to current date
3. **Call Gemini AI** to analyze job and extract `jobProfile`
4. Compute `jobProfileHash` for cache invalidation
5. Save to `data/jobs.json`

**Response:**

```json
{
  "job": {
    "id": "74a60061",
    "title": "Senior Frontend Developer",
    "jobProfile": {
      "must": [...],
      "good": [...],
      "nice": [...]
    },
    "jobProfileHash": "a1b2c3d4e5f67890",
    "jobProfileUpdatedAt": "2026-01-12T10:30:00",
    ...
  }
}
```

---

### PUT /api/jobs/{job_id}

Update an existing job. Re-triggers AI job profile analysis.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |

**Request Body:** Same as POST (full job object)

**Processing:**

1. Preserve original ID and applicant count
2. **Re-analyze job profile** with Gemini AI
3. Update `jobProfileHash` (invalidates cached scores)
4. Save to `data/jobs.json`

**Response:** Updated job object

**Errors:**

| Status | Description |
|--------|-------------|
| 404 | Job not found |

---

### DELETE /api/jobs/{job_id}

Delete a job and all its applicants.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |

**Processing:**

1. Remove job from `jobs.json`
2. Remove all applicants with matching `jobId` from `applicants.json`

**Response:**

```json
{
  "message": "Job 'Senior Frontend Developer' deleted"
}
```

**Errors:**

| Status | Description |
|--------|-------------|
| 404 | Job not found |

---

## Applicants API

### GET /api/applicants

Retrieve all applicants grouped by job ID.

**Response:**

```json
{
  "applicants": {
    "74a60061": [
      {
        "id": "e3dba0ce",
        "jobId": "74a60061",
        "name": "Max Mustermann",
        "email": "max@example.com",
        "status": "new",
        "aiScore": {
          "bucket": "PASS",
          "overall_score": 78,
          "confidence": 0.85,
          "reasons": [...]
        }
      }
    ],
    "another-job-id": [...]
  }
}
```

---

### GET /api/jobs/{job_id}/applicants

Retrieve applicants for a specific job.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |

**Response:**

```json
{
  "applicants": [
    {
      "id": "e3dba0ce",
      "jobId": "74a60061",
      "name": "Max Mustermann",
      "email": "max@example.com",
      "phone": "+49 123 456789",
      "status": "new",
      "appliedDate": "2026-01-10",
      "resume": "d126ff2f-9508-4ab8-afb7-d483a652df16.pdf",
      "coverLetter": "I am excited to apply...",
      "experience": "5 years as frontend developer...",
      "education": "B.Sc. Computer Science",
      "skills": ["React", "TypeScript", "Node.js"],
      "location": "Berlin",
      "linkedin": "https://linkedin.com/in/max",
      "portfolio": "https://max.dev",
      "currentCompany": "TechCorp GmbH",
      "expectedSalary": "€75,000",
      "noticePeriod": "3 months",
      "languages": [
        {"language": "German", "proficiency": "C2"},
        {"language": "English", "proficiency": "C1"}
      ],
      "aiScore": {
        "bucket": "PASS",
        "overall_score": 78,
        "confidence": 0.85,
        "reasons": [
          {
            "claim": "Candidate has 5+ years React experience",
            "evidence": ["CV: 'Senior React Developer (2019-2024)'"]
          }
        ],
        "missing_info": [],
        "improvement_areas": [],
        "model_name": "gemini-2.0-flash",
        "prompt_version": "score_candidate_v1",
        "scored_at": "2026-01-10T14:30:00"
      },
      "cvEvidenceSnippets": [
        "Senior React Developer at TechCorp (2019-2024)",
        "Led migration to TypeScript across 50+ components"
      ],
      "resumeTextExcerpt": "Max Mustermann\nSenior Frontend Developer..."
    }
  ]
}
```

---

### PATCH /api/jobs/{job_id}/applicants/{applicant_id}/status

Update an applicant's HR workflow status.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |
| `applicant_id` | string | Applicant unique identifier |

**Request Body:**

```json
{
  "status": "reviewing"
}
```

**Valid Status Values:**

| Status | Description |
|--------|-------------|
| `new` | Just applied |
| `reviewing` | Under HR review |
| `interview` | Scheduled for interview |
| `offer` | Offer extended |
| `hired` | Accepted offer |
| `rejected` | Not proceeding |

**Response:**

```json
{
  "message": "Status updated",
  "applicant": { ... }
}
```

**Errors:**

| Status | Description |
|--------|-------------|
| 400 | Invalid status value |
| 404 | Applicant not found |

---

## Application Submission

### POST /api/jobs/{job_id}/apply

Submit a job application with resume upload. Triggers AI scoring.

**Content-Type:** `multipart/form-data`

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |

**Form Fields:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | Applicant full name |
| `email` | string | Yes | Email address |
| `phone` | string | Yes | Phone number |
| `resume` | file | Yes | Resume file (PDF/DOCX) |
| `coverLetter` | string | No | Cover letter text |
| `experience` | string | No | Experience summary |
| `education` | string | No | Education background |
| `skills` | string | No | Comma-separated skills |
| `location` | string | No | Current location |
| `linkedin` | string | No | LinkedIn URL |
| `portfolio` | string | No | Portfolio URL |
| `currentCompany` | string | No | Current employer |
| `expectedSalary` | string | No | Salary expectation |
| `noticePeriod` | string | No | Notice period |
| `languages` | string | No | JSON array of languages |

**Languages JSON Format:**

```json
[
  {"language": "German", "proficiency": "C2"},
  {"language": "English", "proficiency": "C1"}
]
```

**Processing Flow:**

```
1. Validate job exists
2. Validate file (extension: pdf/docx, size: <10MB)
3. Save resume to uploads/{uuid}.{ext}
4. Extract text from CV (pdfplumber/python-docx)
5. Extract evidence snippets (20-25 key lines)
6. Build candidate profile
7. Call AI scoring engine
8. Save applicant to applicants.json
9. Increment job applicant count
10. Return result with AI score
```

**Response:**

```json
{
  "message": "Application submitted successfully",
  "applicantId": "e3dba0ce",
  "jobId": "74a60061",
  "jobTitle": "Senior Frontend Developer",
  "resume": "d126ff2f-9508-4ab8-afb7-d483a652df16.pdf",
  "aiScore": {
    "bucket": "PASS",
    "overall_score": 78,
    "confidence": 0.85,
    "reasons": [...],
    "missing_info": [],
    "model_name": "gemini-2.0-flash",
    "scored_at": "2026-01-10T14:30:00"
  }
}
```

**Errors:**

| Status | Description |
|--------|-------------|
| 400 | Invalid file type (only PDF/DOCX) |
| 400 | File too large (>10MB) |
| 404 | Job not found |
| 500 | File save failed |

---

## AI Rescoring

### POST /api/jobs/{job_id}/applicants/{applicant_id}/rescore

Force a fresh AI evaluation, bypassing the cache.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `job_id` | string | Job unique identifier |
| `applicant_id` | string | Applicant unique identifier |

**Processing Flow:**

```
1. Load job and validate exists
2. Load applicant and validate exists + belongs to job
3. Re-extract CV text from saved resume file
4. Re-extract evidence snippets
5. DELETE cached score file (data/scores/{job_id}/{applicant_id}.json)
6. Call AI scoring engine (generates fresh score)
7. Update applicant record with new aiScore
8. Update cvEvidenceSnippets and resumeTextExcerpt
9. Save to applicants.json
10. Return new score
```

**Response:**

```json
{
  "message": "rescored",
  "jobId": "74a60061",
  "applicantId": "e3dba0ce",
  "aiScore": {
    "bucket": "REVIEW",
    "overall_score": 62,
    "confidence": 0.70,
    "reasons": [...],
    "missing_info": ["Years of TypeScript experience not specified"],
    "model_name": "gemini-2.0-flash",
    "prompt_version": "score_candidate_v1",
    "scored_at": "2026-01-12T15:45:00"
  }
}
```

**Errors:**

| Status | Description |
|--------|-------------|
| 404 | Job not found |
| 404 | Applicant not found for this job |
| 500 | AI scoring failed |

---

## File Serving

### GET /uploads/{filename}

Serve uploaded resume files.

**Path Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `filename` | string | UUID filename (e.g., `d126ff2f-9508-4ab8-afb7-d483a652df16.pdf`) |

**Response:** File download (binary)

**Errors:**

| Status | Description |
|--------|-------------|
| 404 | File not found |

**Note:** Files are also served via FastAPI's `StaticFiles` mount at `/uploads`.

---

## Health & Root

### GET /

Root endpoint with API information.

**Response:**

```json
{
  "message": "Recruiting Bot API",
  "version": "1.0.0",
  "docs": "/docs"
}
```

### GET /api/health

Health check endpoint.

**Response:**

```json
{
  "status": "healthy",
  "timestamp": "2026-01-12T15:30:00.123456"
}
```

---

## Request/Response Examples

### Create Job with cURL

```bash
curl -X POST http://localhost:8001/api/jobs \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Backend Developer",
    "department": "Engineering",
    "location": "Remote",
    "type": "Full-time",
    "status": "active",
    "description": "Building scalable APIs...",
    "requirements": ["Python experience", "FastAPI or Django"],
    "salary": "€60,000 - €80,000",
    "visibleToApplicants": true
  }'
```

### Submit Application with cURL

```bash
curl -X POST http://localhost:8001/api/jobs/74a60061/apply \
  -F "name=Max Mustermann" \
  -F "email=max@example.com" \
  -F "phone=+49 123 456789" \
  -F "skills=Python,FastAPI,PostgreSQL" \
  -F "experience=5 years backend development" \
  -F "location=Berlin" \
  -F "languages=[{\"language\":\"German\",\"proficiency\":\"C2\"}]" \
  -F "resume=@/path/to/resume.pdf"
```

### Update Applicant Status with cURL

```bash
curl -X PATCH http://localhost:8001/api/jobs/74a60061/applicants/e3dba0ce/status \
  -H "Content-Type: application/json" \
  -d '{"status": "interview"}'
```

### Force Rescore with cURL

```bash
curl -X POST http://localhost:8001/api/jobs/74a60061/applicants/e3dba0ce/rescore
```

---

## Error Handling

### Error Response Format

```json
{
  "detail": "Error message describing what went wrong"
}
```

### HTTP Status Codes

| Code | Meaning |
|------|---------|
| 200 | Success |
| 201 | Created (implicit with 200 in this API) |
| 400 | Bad Request (invalid input) |
| 404 | Not Found |
| 500 | Internal Server Error |

### Common Error Scenarios

| Scenario | Status | Detail |
|----------|--------|--------|
| Job not found | 404 | "Job not found" |
| Applicant not found | 404 | "Applicant not found" |
| Invalid file type | 400 | "Only PDF and DOCX files are allowed" |
| File too large | 400 | "File too large (max 10MB)" |
| Invalid status | 400 | "Invalid status. Must be one of: [...]" |
| AI scoring failed | 500 | "AI scoring failed: [error]" |
| Rescore failed | 500 | "Rescore failed: [error]" |

---

## CORS Configuration

The API allows cross-origin requests from frontend development servers:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",   # Vite dev server
        "http://localhost:3000",   # Alternative React port
        "http://127.0.0.1:5173"
    ],
    allow_credentials=True,
    allow_methods=["*"],           # GET, POST, PUT, DELETE, PATCH, OPTIONS
    allow_headers=["*"],
)
```

---

## Data Persistence

### Storage Files

| File | Purpose | Format |
|------|---------|--------|
| `data/jobs.json` | All job postings | JSON array |
| `data/applicants.json` | All applicants | JSON array |
| `data/scores/{job_id}/{cand_id}.json` | Cached AI scores | JSON object |
| `uploads/{uuid}.{ext}` | Resume files | Binary (PDF/DOCX) |

### Jobs Data Structure

```json
[
  {
    "id": "74a60061",
    "title": "...",
    "department": "...",
    "location": "...",
    "type": "...",
    "status": "active",
    "postedDate": "2026-01-05",
    "applicants": 3,
    "description": "...",
    "requirements": ["...", "..."],
    "salary": "...",
    "visibleToApplicants": true,
    "suggestedSkills": ["...", "..."],
    "requiredLanguages": [{"language": "...", "proficiency": "..."}],
    "jobProfile": {"must": [...], "good": [...], "nice": [...], "notes": "", "version": "v1"},
    "jobProfileHash": "a1b2c3d4e5f67890",
    "jobProfileUpdatedAt": "2026-01-05T10:30:00"
  }
]
```

### Applicants Data Structure

```json
[
  {
    "id": "e3dba0ce",
    "jobId": "74a60061",
    "name": "...",
    "email": "...",
    "phone": "...",
    "status": "new",
    "appliedDate": "2026-01-10",
    "resume": "uuid.pdf",
    "coverLetter": "...",
    "experience": "...",
    "education": "...",
    "skills": ["...", "..."],
    "location": "...",
    "linkedin": "...",
    "portfolio": "...",
    "currentCompany": "...",
    "expectedSalary": "...",
    "noticePeriod": "...",
    "languages": [{"language": "...", "proficiency": "..."}],
    "aiScore": { ... },
    "cvEvidenceSnippets": ["...", "..."],
    "resumeTextExcerpt": "..."
  }
]
```

---

## Related Documentation

- [Architecture Overview](./ARCHITECTURE.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [Data Models & Schemas](./DATA_MODELS.md)
- [Deployment & Setup](./DEPLOYMENT_SETUP.md)

---

*Last Updated: January 2026*
