# System Architecture

## Overview

The Recruiting Bot is a full-stack web application designed to assist HR professionals in screening job applicants using AI-powered candidate scoring. The system combines a modern React frontend with a Python FastAPI backend, integrating Google's Gemini AI for intelligent candidate evaluation.

This document provides a comprehensive overview of the system architecture, technology stack, component interactions, and data flow patterns.

---

## Table of Contents

1. [High-Level Architecture](#high-level-architecture)
2. [Technology Stack](#technology-stack)
3. [Project Structure](#project-structure)
4. [Component Overview](#component-overview)
5. [Data Flow Patterns](#data-flow-patterns)
6. [API Architecture](#api-architecture)
7. [AI Integration Architecture](#ai-integration-architecture)
8. [State Management](#state-management)
9. [File Storage Architecture](#file-storage-architecture)
10. [Security Considerations](#security-considerations)
11. [Scalability Considerations](#scalability-considerations)

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              CLIENT LAYER                                    │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                    React Frontend (Vite + TypeScript)                │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────────────┐ │   │
│  │  │   HR Portal     │  │ Applicant Portal│  │   Shared Components  │ │   │
│  │  │  - Job CRUD     │  │  - Job Browser  │  │  - UI Components     │ │   │
│  │  │  - Applicant    │  │  - Application  │  │  - Form Elements     │ │   │
│  │  │    Management   │  │    Submission   │  │  - Data Display      │ │   │
│  │  │  - AI Score     │  │  - Search &     │  │                      │ │   │
│  │  │    Display      │  │    Filter       │  │                      │ │   │
│  │  └─────────────────┘  └─────────────────┘  └──────────────────────┘ │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                                      │ HTTP REST API
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              SERVER LAYER                                    │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                    FastAPI Backend (Python)                          │   │
│  │  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────────────┐ │   │
│  │  │  Job Endpoints  │  │Applicant Endpoints│ │   File Handling     │ │   │
│  │  │  - CRUD Ops     │  │  - Applications │  │  - Resume Upload    │ │   │
│  │  │  - Profile      │  │  - Status Mgmt  │  │  - Static Files     │ │   │
│  │  │    Analysis     │  │  - AI Scoring   │  │                      │ │   │
│  │  └─────────────────┘  └─────────────────┘  └──────────────────────┘ │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────┘
                                      │
                     ┌────────────────┼────────────────┐
                     │                │                │
                     ▼                ▼                ▼
┌──────────────────────┐  ┌──────────────────┐  ┌──────────────────────────┐
│    DATA LAYER        │  │   AI LAYER       │  │   FILE STORAGE           │
│  ┌────────────────┐  │  │  ┌────────────┐  │  │  ┌────────────────────┐  │
│  │  jobs.json     │  │  │  │  Google    │  │  │  │  uploads/          │  │
│  │  applicants.   │  │  │  │  Gemini    │  │  │  │  - PDF resumes     │  │
│  │    json        │  │  │  │  API       │  │  │  │  - DOCX files      │  │
│  │  scores/       │  │  │  └────────────┘  │  │  └────────────────────┘  │
│  │    (cache)     │  │  │                  │  │                          │
│  └────────────────┘  │  └──────────────────┘  └──────────────────────────┘
└──────────────────────┘
```

---

## Technology Stack

### Frontend

| Technology | Version | Purpose |
|------------|---------|---------|
| **React** | 18.3.1 | UI framework |
| **TypeScript** | Latest | Type safety |
| **Vite** | 6.3.5 | Build tool & dev server |
| **Tailwind CSS** | 4.1.12 | Utility-first styling |
| **Radix UI** | Various | Accessible component primitives |
| **Lucide React** | 0.487.0 | Icon library |
| **React Hook Form** | 7.55.0 | Form state management |
| **Sonner** | 2.0.3 | Toast notifications |
| **Recharts** | 2.15.2 | Data visualization |

### Backend

| Technology | Version | Purpose |
|------------|---------|---------|
| **Python** | 3.10+ | Runtime |
| **FastAPI** | 0.109.0+ | Web framework |
| **Uvicorn** | 0.27.0+ | ASGI server |
| **Pydantic** | 2.0.0+ | Data validation |
| **python-multipart** | 0.0.6+ | File uploads |

### AI & Document Processing

| Technology | Version | Purpose |
|------------|---------|---------|
| **Google Generative AI** | 0.3.0+ | Gemini API client |
| **pdfplumber** | 0.10.0+ | PDF text extraction |
| **PyPDF2** | 3.0.0+ | PDF fallback extraction |
| **python-docx** | 1.1.0+ | DOCX text extraction |

### Development Tools

| Tool | Purpose |
|------|---------|
| **npm/pnpm** | Frontend package management |
| **pip** | Python package management |
| **venv** | Python virtual environment |

---

## Project Structure

```
recruiting-akquise-bot/
├── backend/                    # FastAPI Backend
│   ├── __init__.py
│   └── main.py                 # Main API application (853 lines)
│
├── utils/                      # Python Utility Modules
│   ├── __init__.py
│   ├── ai_scoring.py           # AI candidate scoring (582 lines)
│   ├── cv_extraction.py        # Resume text extraction (245 lines)
│   ├── job_analysis.py         # Job profile extraction
│   └── schemas.py              # Pydantic data models
│
├── src/                        # React Frontend
│   ├── main.tsx                # React entry point
│   ├── vite-env.d.ts           # Vite type declarations
│   └── app/
│       ├── App.tsx             # Main application component
│       ├── components/         # React components
│       │   ├── ApplicantJobsView.tsx      # Job seeker portal (1025 lines)
│       │   ├── HRJobsManagementWithApplicants.tsx  # HR portal (2584 lines)
│       │   ├── MultiSelectSkills.tsx      # Skills selector
│       │   ├── figma/          # Figma-generated components
│       │   └── ui/             # shadcn/ui components (40+ files)
│       ├── context/
│       │   └── JobsContext.tsx # Global state management
│       ├── lib/
│       │   ├── de_cities.ts    # German cities data
│       │   └── languages.ts    # Language codes & labels
│       └── services/
│           └── api.ts          # API client service
│
├── data/                       # Data Storage
│   ├── jobs.json               # Job postings database
│   ├── applicants.json         # Applicant database
│   └── scores/                 # AI score cache
│       └── {job_id}/
│           └── {candidate_id}.json
│
├── uploads/                    # Resume File Storage
│   └── {uuid}.{ext}            # Uploaded resume files
│
├── prompts/                    # AI Prompt Templates
│   ├── analyze_job_v1.md       # Job analysis prompt
│   └── score_candidate_v1.md   # Candidate scoring prompt
│
├── docs/                       # Documentation
│   ├── 01_overview_demo_story.md
│   ├── AI_AUDIT_*.md           # AI system audit docs
│   └── PROJECT_*.md            # Technical documentation
│
├── styles/                     # CSS Styles
│   ├── fonts.css
│   ├── index.css
│   ├── tailwind.css
│   └── theme.css
│
├── examples/                   # Example Code
│   └── integration_example.py
│
├── guidelines/                 # Project Guidelines
│   └── Guidelines.md
│
├── package.json                # Frontend dependencies
├── requirements.txt            # Backend dependencies
├── vite.config.ts              # Vite configuration
├── postcss.config.mjs          # PostCSS configuration
└── README.md                   # Project readme
```

---

## Component Overview

### Frontend Components

#### Core Application Components

| Component | File | Purpose |
|-----------|------|---------|
| `App` | `App.tsx` | Root component with view switcher |
| `JobsProvider` | `JobsContext.tsx` | Global state provider |
| `HRJobsManagementWithApplicants` | `HRJobsManagementWithApplicants.tsx` | Full HR dashboard |
| `ApplicantJobsView` | `ApplicantJobsView.tsx` | Job seeker portal |

#### UI Component Library

The project uses **shadcn/ui** components built on Radix UI primitives:

- **Layout:** `Card`, `Separator`, `ScrollArea`, `Collapsible`
- **Forms:** `Input`, `Textarea`, `Select`, `Checkbox`, `Switch`, `Label`
- **Feedback:** `Dialog`, `AlertDialog`, `Toast`, `Badge`
- **Navigation:** `Tabs`, `DropdownMenu`, `Menubar`
- **Data Display:** `Table`, `Avatar`, `Progress`

### Backend Modules

| Module | File | Purpose |
|--------|------|---------|
| **Main API** | `backend/main.py` | FastAPI application with all endpoints |
| **AI Scoring** | `utils/ai_scoring.py` | Gemini-based candidate evaluation |
| **CV Extraction** | `utils/cv_extraction.py` | PDF/DOCX text extraction |
| **Job Analysis** | `utils/job_analysis.py` | Job profile extraction |
| **Schemas** | `utils/schemas.py` | Pydantic models |

---

## Data Flow Patterns

### Job Creation Flow

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  HR Portal   │────▶│  POST /jobs  │────▶│  Job Analysis│────▶│  Save Job    │
│  (Form)      │     │  (FastAPI)   │     │  (Gemini AI) │     │  (JSON)      │
└──────────────┘     └──────────────┘     └──────────────┘     └──────────────┘
                                                │
                                                ▼
                                         ┌──────────────┐
                                         │ JobProfile   │
                                         │ - must[]     │
                                         │ - good[]     │
                                         │ - nice[]     │
                                         └──────────────┘
```

### Application Submission Flow

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│  Applicant   │────▶│  POST /apply │────▶│  Save Resume │
│  Portal      │     │  (FastAPI)   │     │  (uploads/)  │
└──────────────┘     └──────────────┘     └──────────────┘
                                                │
                     ┌──────────────────────────┼──────────────────────────┐
                     ▼                          ▼                          ▼
              ┌──────────────┐          ┌──────────────┐          ┌──────────────┐
              │  CV Text     │          │  Evidence    │          │  AI Scoring  │
              │  Extraction  │─────────▶│  Snippets    │─────────▶│  (Gemini)    │
              └──────────────┘          └──────────────┘          └──────────────┘
                                                                        │
                                                                        ▼
                                                                 ┌──────────────┐
                                                                 │ ScoreResult  │
                                                                 │ - bucket     │
                                                                 │ - score      │
                                                                 │ - reasons    │
                                                                 └──────────────┘
```

### AI Scoring Cache Flow

```
┌────────────────────┐
│  Score Request     │
│  (job_id, cand_id) │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐     ┌──────────────────────────────────────┐
│  Check Cache       │────▶│  Cache Hit?                          │
│  scores/{job_id}/  │     │  - File exists?                      │
│  {cand_id}.json    │     │  - jobProfileHash matches?           │
└────────────────────┘     │  - model_name matches?               │
          │                │  - prompt_version matches?           │
          │                └──────────────────────────────────────┘
          │                         │                    │
          │                    NO   │               YES  │
          │                         ▼                    ▼
          │               ┌──────────────────┐  ┌──────────────────┐
          │               │  Call Gemini AI  │  │  Return Cached   │
          │               │  Generate Score  │  │  Score Result    │
          │               └─────────┬────────┘  └──────────────────┘
          │                         │
          │                         ▼
          │               ┌──────────────────┐
          │               │  Apply Guardrails│
          │               │  Save to Cache   │
          │               └──────────────────┘
          │                         │
          └─────────────────────────┘
```

---

## API Architecture

### RESTful Design Principles

The API follows REST conventions:

- **Resource-based URLs:** `/api/jobs`, `/api/applicants`
- **HTTP Methods:** GET, POST, PUT, DELETE
- **JSON Payloads:** Request and response bodies are JSON
- **Status Codes:** Standard HTTP status codes (200, 201, 400, 404, 500)

### Endpoint Categories

| Category | Base Path | Purpose |
|----------|-----------|---------|
| Jobs | `/api/jobs` | Job posting CRUD operations |
| Applicants | `/api/applicants` | Applicant management |
| Applications | `/api/jobs/{id}/apply` | Application submission |
| File Serving | `/uploads` | Static file serving for resumes |

### CORS Configuration

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

---

## AI Integration Architecture

### Gemini API Integration

The system uses Google's Gemini 2.0 Flash model for:

1. **Job Profile Analysis:** Extracting structured requirements from job descriptions
2. **Candidate Scoring:** Evaluating candidates against job profiles

### Model Configuration

```python
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,      # Low temperature for consistent outputs
    "top_p": 0.95,
    "max_output_tokens": 2048,
}
```

### Prompt Engineering

Prompts are stored as Markdown templates in the `prompts/` directory:

- `analyze_job_v1.md` - Job profile extraction prompt
- `score_candidate_v1.md` - Candidate scoring prompt

Templates use placeholder syntax for variable injection:
- `{{JOB_PROFILE}}` - JSON job profile
- `{{CANDIDATE_PROFILE}}` - JSON candidate data
- `{{#EVIDENCE_SNIPPETS}}...{{/EVIDENCE_SNIPPETS}}` - Conditional blocks

### Guardrails System

Post-processing rules ensure AI outputs are reliable:

1. **Bucket-Score Alignment:** Score clamped to bucket range
2. **Non-Empty Reasons:** Fallback reason if AI returns empty
3. **Confidence Cap:** Limited when missing_info is extensive

---

## State Management

### Frontend State (React Context)

```typescript
interface JobsContextType {
  jobs: JobPosting[];
  applicants: Record<string, Applicant[]>;
  addJob: (job: JobPosting) => Promise<void>;
  updateJob: (jobId: string, updates: Partial<JobPosting>) => Promise<void>;
  deleteJob: (jobId: string) => Promise<void>;
  addApplication: (jobId: string, applicant: Applicant) => void;
  updateApplicantStatus: (jobId: string, applicantId: string, status: Status) => void;
}
```

### Backend State (JSON Files)

| File | Purpose | Update Frequency |
|------|---------|------------------|
| `jobs.json` | Job postings | On job CRUD operations |
| `applicants.json` | All applicants | On application/status changes |
| `scores/{job}/{cand}.json` | AI score cache | On scoring (cached indefinitely) |

---

## File Storage Architecture

### Resume Storage

- **Location:** `uploads/` directory
- **Naming:** UUID-based filenames (`{uuid}.pdf`)
- **Supported Formats:** PDF, DOCX, DOC
- **Size Limit:** 10MB per file
- **Access:** Served via FastAPI static files mount

### Score Cache Storage

- **Location:** `data/scores/{job_id}/{candidate_id}.json`
- **Invalidation:** Hash-based (jobProfileHash comparison)
- **Metadata:** model_name, prompt_version, schema_version, scored_at

---

## Security Considerations

### Current Implementation (Demo-Quality)

| Aspect | Status | Notes |
|--------|--------|-------|
| Authentication | ❌ None | Demo assumes trusted users |
| Authorization | ❌ None | No role-based access |
| Input Validation | ✅ Pydantic | Server-side validation |
| File Validation | ✅ Basic | Extension + size checks |
| SQL Injection | ✅ N/A | No SQL database |
| XSS Prevention | ✅ React | Built-in escaping |
| CORS | ⚠️ Open | Localhost origins only |

### Recommendations for Production

1. Add JWT-based authentication
2. Implement role-based access (HR vs Applicant)
3. Add rate limiting for AI endpoints
4. Encrypt sensitive applicant data
5. Implement audit logging
6. Use environment-specific CORS origins

---

## Scalability Considerations

### Current Limitations

- **Single-file JSON storage:** Not suitable for high volume
- **Synchronous AI calls:** Blocking during scoring
- **No horizontal scaling:** Single-instance design
- **In-memory state:** No persistence layer

### Scaling Path

| Stage | Changes Required |
|-------|------------------|
| **Small Scale** | Current implementation works |
| **Medium Scale** | Replace JSON with SQLite/PostgreSQL |
| **Large Scale** | Add Redis caching, async AI calls, load balancing |
| **Enterprise** | Kubernetes deployment, managed database, AI request queuing |

---

## Integration Points

### External Services

| Service | Integration | Purpose |
|---------|-------------|---------|
| Google Gemini | REST API | AI model inference |

### Internal Integrations

| From | To | Method |
|------|-----|--------|
| Frontend | Backend | REST API (fetch) |
| Backend | AI Scoring | Python module import |
| Backend | CV Extraction | Python module import |
| Backend | File System | Direct I/O |

---

## Related Documentation

- [Backend API Reference](./BACKEND_API.md)
- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [Frontend Guide](./FRONTEND_GUIDE.md)
- [Data Models](./DATA_MODELS.md)
- [Deployment & Setup](./DEPLOYMENT_SETUP.md)

---

*Last Updated: January 2026*
