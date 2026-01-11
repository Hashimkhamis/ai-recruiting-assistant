# Project Backend Flow

> Generated: 2026-01-11  
> Scope: Backend data flow only (excludes AI scoring, frontend, Gemini)

---

## 1. Project Structure (Backend-Relevant)

```
recruiting-akquise-bot/
├── backend/
│   ├── __init__.py
│   └── main.py            # FastAPI entry point (548 lines)
├── data/
│   ├── jobs.json          # Job postings storage
│   ├── applicants.json    # Applicant records storage
│   └── scores/            # (AI cache - out of scope)
├── uploads/               # Resume files (UUID-named)
├── requirements.txt       # Python dependencies
├── .env                   # Environment variables
└── .env.example           # Template
```

---

## 2. Backend Entry Point

**File:** [backend/main.py](../backend/main.py)

**Framework:** FastAPI  
**Port:** 8001  
**Start command:**
```bash
source .venv/bin/activate && python -m uvicorn backend.main:app --reload --port 8001
```

**CORS Origins:**
- `http://localhost:5173`
- `http://localhost:3000`
- `http://127.0.0.1:5173`

---

## 3. Data Persistence

### 3.1 JSON Files

| File | Purpose | Format |
|------|---------|--------|
| `data/jobs.json` | All job postings | `List[JobPosting]` |
| `data/applicants.json` | All applicants | `List[Applicant]` |

### 3.2 File Storage

| Directory | Purpose | Naming |
|-----------|---------|--------|
| `uploads/` | Resume PDFs/DOCXs | `{uuid}.{ext}` (original filename discarded) |

### 3.3 Persistence Functions

```python
# Location: backend/main.py lines 108-136

def load_jobs() -> List[Dict]        # Read data/jobs.json
def save_jobs(jobs: List[Dict])      # Write data/jobs.json
def load_applicants() -> List[Dict]  # Read data/applicants.json
def save_applicants(applicants)      # Write data/applicants.json
```

**Behavior:**
- Returns empty list if file missing or corrupt
- Writes with `indent=2`, `ensure_ascii=False`
- No locking mechanism (demo quality)

---

## 4. Job Creation/Edit Flow

### 4.1 Routes

| Method | Endpoint | Handler | Purpose |
|--------|----------|---------|---------|
| `GET` | `/api/jobs` | `get_all_jobs()` | List all jobs |
| `GET` | `/api/jobs/{job_id}` | `get_job()` | Get single job |
| `POST` | `/api/jobs` | `create_job()` | Create new job |
| `PUT` | `/api/jobs/{job_id}` | `update_job()` | Update existing |
| `DELETE` | `/api/jobs/{job_id}` | `delete_job()` | Delete job + applicants |

### 4.2 Create Job Flow

**Route:** `POST /api/jobs`  
**Handler:** `create_job(job: JobPosting)` (lines 163-177)

```
Request Body (JobPosting) 
    │
    ▼
load_jobs()  ──────────────►  Read data/jobs.json
    │
    ▼
Generate ID: uuid4()[:8]
Set postedDate: now()
Set applicants: 0
    │
    ▼
Append to jobs list
    │
    ▼
save_jobs()  ──────────────►  Write data/jobs.json
    │
    ▼
Return: job_dict
```

**Files touched:**
- READ: `data/jobs.json`
- WRITE: `data/jobs.json`

### 4.3 Update Job Flow

**Route:** `PUT /api/jobs/{job_id}`  
**Handler:** `update_job()` (lines 179-196)

```
Request: job_id + JobPosting body
    │
    ▼
load_jobs()  ──────────────►  Read data/jobs.json
    │
    ▼
Find job by ID (404 if not found)
    │
    ▼
Preserve: id, applicants count, postedDate
Overwrite: all other fields
    │
    ▼
save_jobs()  ──────────────►  Write data/jobs.json
    │
    ▼
Return: updated job_dict
```

### 4.4 Delete Job Flow

**Route:** `DELETE /api/jobs/{job_id}`  
**Handler:** `delete_job()` (lines 199-217)

```
Request: job_id
    │
    ▼
load_jobs()  ──────────────►  Read data/jobs.json
    │
    ▼
Find and remove job (404 if not found)
    │
    ▼
save_jobs()  ──────────────►  Write data/jobs.json
    │
    ▼
load_applicants()  ─────────►  Read data/applicants.json
    │
    ▼
Filter out applicants where jobId == deleted job
    │
    ▼
save_applicants()  ─────────►  Write data/applicants.json
    │
    ▼
Return: success message
```

**Files touched:**
- READ: `data/jobs.json`, `data/applicants.json`
- WRITE: `data/jobs.json`, `data/applicants.json`

**Note:** Resume files in `uploads/` are NOT deleted when job is deleted.

---

## 5. Applicant Apply Flow

### 5.1 Routes

| Method | Endpoint | Handler | Purpose |
|--------|----------|---------|---------|
| `GET` | `/api/jobs/{job_id}/applicants` | `get_job_applicants()` | List job's applicants |
| `GET` | `/api/applicants` | `get_all_applicants()` | All applicants (grouped) |
| `POST` | `/api/jobs/{job_id}/apply` | `apply_to_job()` | Submit application |
| `PATCH` | `/api/jobs/{job_id}/applicants/{applicant_id}/status` | `update_applicant_status()` | Change status |
| `GET` | `/api/uploads/{filename}` | `get_uploaded_file()` | Serve resume file |

### 5.2 Apply to Job Flow

**Route:** `POST /api/jobs/{job_id}/apply`  
**Handler:** `apply_to_job()` (lines 261-360)  
**Content-Type:** `multipart/form-data`

#### Request Parameters (Form Data)

| Field | Type | Required |
|-------|------|----------|
| `name` | string | ✓ |
| `email` | string | ✓ |
| `phone` | string | ✓ |
| `resume` | File | ✓ |
| `coverLetter` | string | |
| `experience` | string | |
| `education` | string | |
| `skills` | string | | (comma-separated)
| `location` | string | |
| `linkedin` | string | |
| `portfolio` | string | |
| `currentCompany` | string | |
| `expectedSalary` | string | |
| `noticePeriod` | string | |
| `languages` | string | | (JSON array)

#### Flow Diagram

```
POST /api/jobs/{job_id}/apply (multipart/form-data)
    │
    ▼
load_jobs()  ──────────────────►  Read data/jobs.json
    │
    ▼
Validate job exists (404 if not)
    │
    ▼
Validate file extension (.pdf, .docx, .doc only)
Validate file size (max 10MB)
    │
    ▼
Generate UUID filename: {uuid4()}.{ext}
    │
    ▼
Write file  ───────────────────►  uploads/{uuid}.pdf
    │
    ▼
Parse skills (split by comma)
Parse languages (JSON.parse)
    │
    ▼
Create applicant_data dict:
  - id: uuid4()[:8]
  - jobId: from URL
  - appliedDate: now()
  - resume: UUID filename (not original)
  - ... all form fields
    │
    ▼
[AI SCORING STEP - OUT OF SCOPE]
    │
    ▼
load_applicants()  ────────────►  Read data/applicants.json
Append applicant_data
save_applicants()  ────────────►  Write data/applicants.json
    │
    ▼
Increment job.applicants count
save_jobs()  ──────────────────►  Write data/jobs.json
    │
    ▼
Return: {
  message, applicantId, jobId, 
  jobTitle, resume (UUID filename), aiScore
}
```

**Files touched:**
- READ: `data/jobs.json`, `data/applicants.json`
- WRITE: `uploads/{uuid}.{ext}`, `data/applicants.json`, `data/jobs.json`

### 5.3 Update Applicant Status Flow

**Route:** `PATCH /api/jobs/{job_id}/applicants/{applicant_id}/status`  
**Handler:** `update_applicant_status()` (lines 363-380)

```
Request: { "status": "reviewing" }
    │
    ▼
Validate status in: [new, reviewing, interview, offer, hired, rejected]
    │
    ▼
load_applicants()  ─────────►  Read data/applicants.json
    │
    ▼
Find applicant by ID + jobId (404 if not found)
    │
    ▼
Update status field
    │
    ▼
save_applicants()  ─────────►  Write data/applicants.json
    │
    ▼
Return: updated applicant
```

### 5.4 Get Uploaded File Flow

**Route:** `GET /api/uploads/{filename}`  
**Handler:** `get_uploaded_file()` (lines 396-401)

Also served via static mount: `app.mount("/uploads", StaticFiles(...))`

---

## 6. Data Models

### 6.1 JobPosting (Pydantic)

```python
class JobPosting(BaseModel):
    id: Optional[str]           # Generated: uuid4()[:8]
    title: str
    department: str
    location: str
    type: str                   # Full-time, Part-time, Contract
    status: str = "active"      # active, paused, closed
    postedDate: Optional[str]   # Generated: YYYY-MM-DD
    applicants: int = 0         # Counter
    description: str
    requirements: List[str]
    salary: str
    visibleToApplicants: bool = True
    suggestedSkills: Optional[List[str]]
    requiredLanguages: Optional[List[Language]]
```

### 6.2 Applicant (Pydantic)

```python
class Applicant(BaseModel):
    id: Optional[str]           # Generated: uuid4()[:8]
    jobId: Optional[str]        # FK to job
    name: str
    email: str
    phone: str
    status: str = "new"         # new, reviewing, interview, offer, hired, rejected
    appliedDate: Optional[str]  # Generated: YYYY-MM-DD
    resume: str                 # UUID filename (e.g., "abc123.pdf")
    coverLetter: str
    experience: str
    education: str
    skills: List[str]
    location: str
    linkedin: Optional[str]
    portfolio: Optional[str]
    currentCompany: Optional[str]
    expectedSalary: Optional[str]
    noticePeriod: Optional[str]
    languages: Optional[List[Language]]
    aiScore: Optional[Dict]     # Populated by AI scoring
```

### 6.3 Language

```python
class Language(BaseModel):
    language: str       # e.g., "German"
    proficiency: str    # A1, A2, B1, B2, C1, C2
```

---

## 7. Sample Data

### jobs.json entry
```json
{
  "id": "1",
  "title": "Senior Frontend Developer",
  "department": "Engineering",
  "location": "San Francisco, CA, USA",
  "type": "Full-time",
  "status": "active",
  "postedDate": "2026-01-05",
  "applicants": 3,
  "description": "We're looking for...",
  "requirements": [
    "5+ years of professional React experience",
    "Strong proficiency in TypeScript..."
  ],
  "salary": "$120,000 - $160,000",
  "visibleToApplicants": true,
  "suggestedSkills": ["React", "TypeScript", "JavaScript"]
}
```

### applicants.json entry
```json
{
  "id": "b297221b",
  "jobId": "1",
  "name": "Hashim Khamis",
  "email": "user@example.com",
  "phone": "017656826611",
  "status": "new",
  "appliedDate": "2026-01-11",
  "resume": "b1b53963-ee99-4b57-8d43-b5cb90918774.pdf",
  "skills": ["python", "Java", "JS"],
  "languages": [{"language": "German", "proficiency": "C2"}],
  "aiScore": { ... }
}
```

---

## 8. Known Gaps / Unclear Areas

| Issue | Description |
|-------|-------------|
| No file cleanup | Deleting a job/applicant does NOT delete resume from `uploads/` |
| No transactions | JSON read/write has no locking; concurrent requests may cause data loss |
| ID collisions | `uuid4()[:8]` has low but non-zero collision risk |
| No validation | Email format, phone format not validated |
| Hardcoded paths | `DATA_DIR`, `UPLOADS_DIR` are relative to CWD |

---

## 9. Quick Reference

### Start Backend
```bash
cd "/Users/hashim/VS Code/recruiting-akquise-bot"
source .venv/bin/activate
python -m uvicorn backend.main:app --reload --port 8001
```

### API Docs
- Swagger UI: http://localhost:8001/docs
- ReDoc: http://localhost:8001/redoc

### Key Files
- Entry point: `backend/main.py`
- Jobs data: `data/jobs.json`
- Applicants data: `data/applicants.json`
- Resumes: `uploads/*.pdf`
