"""
FastAPI Backend for the Recruiting Bot
Integrates with the figma UI (React frontend)
"""

import os
import json
import uuid
import logging
from datetime import datetime
from pathlib import Path
from typing import Optional, List, Dict, Any

# Load environment variables from .env file - MUST be before any other imports that use env vars
from dotenv import load_dotenv
load_dotenv()

# Verify critical environment variables are loaded
_google_key = os.environ.get("GOOGLE_API_KEY", "")
if _google_key:
    print(f"[startup] GOOGLE_API_KEY loaded: {_google_key[:10]}...")
else:
    print("[startup] WARNING: GOOGLE_API_KEY not found in environment!")

from fastapi import FastAPI, File, UploadFile, Form, HTTPException, Query
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

# Setup logging
logging.basicConfig(
    filename='backend.log',
    level=logging.INFO,
    format='%(asctime)s %(levelname)s %(message)s'
)

# Initialize FastAPI app
app = FastAPI(
    title="Recruiting Bot API",
    description="Backend API for the Job Postings Management System",
    version="1.0.0"
)

# CORS middleware for React frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:3000", "http://127.0.0.1:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Ensure required directories exist
DATA_DIR = Path("data")
UPLOADS_DIR = Path("uploads")
DATA_DIR.mkdir(exist_ok=True)
UPLOADS_DIR.mkdir(exist_ok=True)

# Serve uploaded files
app.mount("/uploads", StaticFiles(directory=str(UPLOADS_DIR)), name="uploads")


# ============================================================================
# UTILITY FUNCTIONS
# ============================================================================

from typing import Union

def normalize_requirements(requirements: Union[str, List[str], None]) -> List[str]:
    """
    Normalize requirements input to List[str].
    
    Accepts:
    - List[str]: kept as-is (with whitespace-only items removed)
    - str: split by newlines, preserve bullets/symbols, strip whitespace, remove empty lines
    - None: returns empty list
    
    Returns: List[str] suitable for storage in jobs.json
    """
    if requirements is None:
        return []
    
    if isinstance(requirements, list):
        # Already a list - just filter out empty/whitespace-only items
        return [r for r in requirements if r and r.strip()]
    
    if isinstance(requirements, str):
        # Split by newlines, preserve bullets/symbols, strip each line, remove empty
        lines = requirements.split("\n")
        return [line.strip() for line in lines if line.strip()]
    
    # Fallback for unexpected types
    return []


# ============================================================================
# DATA MODELS - Matching the figma UI interfaces
# ============================================================================

class Language(BaseModel):
    language: str
    proficiency: str  # A1, A2, B1, B2, C1, C2


class JobPosting(BaseModel):
    """Matches JobPosting interface in JobsContext.tsx"""
    id: Optional[str] = None
    title: str
    department: str
    location: str
    type: str  # Full-time, Part-time, Contract
    status: str = "active"  # active, paused, closed
    postedDate: Optional[str] = None
    applicants: int = 0
    description: str
    requirements: Union[str, List[str]] = []  # Accept string or list, normalize on save
    salary: str
    visibleToApplicants: bool = True
    suggestedSkills: Optional[List[str]] = None
    requiredLanguages: Optional[List[Language]] = None


class Applicant(BaseModel):
    """Matches Applicant interface in JobsContext.tsx"""
    id: Optional[str] = None
    name: str
    email: str
    phone: str
    status: str = "new"  # new, reviewing, interview, offer, hired, rejected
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
    # Backend-specific fields
    jobId: Optional[str] = None
    aiScore: Optional[Dict[str, Any]] = None


class ApplicantStatusUpdate(BaseModel):
    status: str


# ============================================================================
# DATA PERSISTENCE (JSON Files - Demo Quality)
# ============================================================================

JOBS_FILE = DATA_DIR / "jobs.json"
APPLICANTS_FILE = DATA_DIR / "applicants.json"


def load_jobs() -> List[Dict]:
    """Load jobs from JSON file."""
    if not JOBS_FILE.exists():
        return []
    try:
        with open(JOBS_FILE, 'r', encoding='utf-8') as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError):
        return []


def save_jobs(jobs: List[Dict]):
    """Save jobs to JSON file."""
    with open(JOBS_FILE, 'w', encoding='utf-8') as f:
        json.dump(jobs, f, indent=2, ensure_ascii=False)


def load_applicants() -> List[Dict]:
    """Load applicants from JSON file."""
    if not APPLICANTS_FILE.exists():
        return []
    try:
        with open(APPLICANTS_FILE, 'r', encoding='utf-8') as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError):
        return []


def save_applicants(applicants: List[Dict]):
    """Save applicants to JSON file."""
    with open(APPLICANTS_FILE, 'w', encoding='utf-8') as f:
        json.dump(applicants, f, indent=2, ensure_ascii=False)


# ============================================================================
# JOB ENDPOINTS
# ============================================================================

@app.get("/api/jobs")
async def get_all_jobs(visible_only: bool = Query(False)):
    """Get all job postings."""
    jobs = load_jobs()
    if visible_only:
        jobs = [j for j in jobs if j.get("visibleToApplicants", True)]
    return {"jobs": jobs}


@app.get("/api/jobs/{job_id}")
async def get_job(job_id: str):
    """Get a specific job by ID."""
    jobs = load_jobs()
    job = next((j for j in jobs if str(j.get("id")) == str(job_id)), None)
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    return job


@app.post("/api/jobs")
async def create_job(job: JobPosting):
    """Create a new job posting."""
    jobs = load_jobs()
    
    job_dict = job.model_dump()
    job_dict["id"] = str(uuid.uuid4())[:8]  # Short ID
    job_dict["postedDate"] = datetime.now().strftime("%Y-%m-%d")
    job_dict["applicants"] = 0
    
    # Normalize requirements to List[str] for storage
    job_dict["requirements"] = normalize_requirements(job_dict.get("requirements"))
    
    # Analyze job profile using AI
    try:
        from utils.job_analysis import analyze_job_profile, compute_job_profile_hash
        
        # Build full job text for analysis (use normalized requirements)
        requirements_text = "\n".join(f"- {r}" for r in job_dict["requirements"])
        full_job_text = f"""Title: {job_dict.get('title', '')}
Department: {job_dict.get('department', '')}
Location: {job_dict.get('location', '')}
Type: {job_dict.get('type', '')}
Salary: {job_dict.get('salary', '')}

Description:
{job_dict.get('description', '')}

Requirements:
{requirements_text}
"""
        
        job_profile = analyze_job_profile(full_job_text)
        job_dict["jobProfile"] = job_profile.model_dump()
        job_dict["jobProfileHash"] = compute_job_profile_hash(job_profile)
        job_dict["jobProfileUpdatedAt"] = datetime.now().isoformat()
        logging.info(f"Job profile analyzed for job {job_dict['id']}")
    except Exception as e:
        logging.error(f"Job profile analysis failed: {e}")
        job_dict["jobProfile"] = None
        job_dict["jobProfileHash"] = None
        job_dict["jobProfileUpdatedAt"] = None
    
    jobs.append(job_dict)
    save_jobs(jobs)
    
    logging.info(f"Created job: {job_dict['id']} - {job_dict['title']}")
    return {"job": job_dict}


@app.put("/api/jobs/{job_id}")
async def update_job(job_id: str, job: JobPosting):
    """Update an existing job posting."""
    jobs = load_jobs()
    job_idx = next((i for i, j in enumerate(jobs) if str(j.get("id")) == str(job_id)), None)
    
    if job_idx is None:
        raise HTTPException(status_code=404, detail="Job not found")
    
    # Preserve ID and applicant count
    existing = jobs[job_idx]
    job_dict = job.model_dump()
    job_dict["id"] = job_id
    job_dict["applicants"] = existing.get("applicants", 0)
    job_dict["postedDate"] = existing.get("postedDate", datetime.now().strftime("%Y-%m-%d"))
    
    # Normalize requirements to List[str] for storage
    job_dict["requirements"] = normalize_requirements(job_dict.get("requirements"))
    
    # Re-analyze job profile using AI
    try:
        from utils.job_analysis import analyze_job_profile, compute_job_profile_hash
        
        # Build full job text for analysis (use normalized requirements)
        requirements_text = "\n".join(f"- {r}" for r in job_dict["requirements"])
        full_job_text = f"""Title: {job_dict.get('title', '')}
Department: {job_dict.get('department', '')}
Location: {job_dict.get('location', '')}
Type: {job_dict.get('type', '')}
Salary: {job_dict.get('salary', '')}

Description:
{job_dict.get('description', '')}

Requirements:
{requirements_text}
"""
        
        job_profile = analyze_job_profile(full_job_text)
        job_dict["jobProfile"] = job_profile.model_dump()
        job_dict["jobProfileHash"] = compute_job_profile_hash(job_profile)
        job_dict["jobProfileUpdatedAt"] = datetime.now().isoformat()
        logging.info(f"Job profile re-analyzed for job {job_id}")
    except Exception as e:
        logging.error(f"Job profile analysis failed: {e}")
        # Preserve existing profile on failure
        job_dict["jobProfile"] = existing.get("jobProfile")
        job_dict["jobProfileHash"] = existing.get("jobProfileHash")
        job_dict["jobProfileUpdatedAt"] = existing.get("jobProfileUpdatedAt")
    
    jobs[job_idx] = job_dict
    save_jobs(jobs)
    
    logging.info(f"Updated job: {job_id}")
    return job_dict


@app.delete("/api/jobs/{job_id}")
async def delete_job(job_id: str):
    """Delete a job posting and its applicants."""
    jobs = load_jobs()
    job_idx = next((i for i, j in enumerate(jobs) if str(j.get("id")) == str(job_id)), None)
    
    if job_idx is None:
        raise HTTPException(status_code=404, detail="Job not found")
    
    deleted = jobs.pop(job_idx)
    save_jobs(jobs)
    
    # Also remove applicants for this job
    applicants = load_applicants()
    applicants = [a for a in applicants if str(a.get("jobId")) != str(job_id)]
    save_applicants(applicants)
    
    logging.info(f"Deleted job: {job_id} - {deleted['title']}")
    return {"message": f"Job '{deleted['title']}' deleted"}


# ============================================================================
# APPLICANT ENDPOINTS
# ============================================================================

@app.get("/api/jobs/{job_id}/applicants")
async def get_job_applicants(job_id: str):
    """Get all applicants for a specific job."""
    applicants = load_applicants()
    job_applicants = [a for a in applicants if str(a.get("jobId")) == str(job_id)]
    return {"applicants": job_applicants}


@app.get("/api/applicants")
async def get_all_applicants():
    """Get all applicants grouped by job."""
    applicants = load_applicants()
    
    # Group by jobId
    grouped: Dict[str, List[Dict]] = {}
    for a in applicants:
        job_id = str(a.get("jobId", "unknown"))
        if job_id not in grouped:
            grouped[job_id] = []
        grouped[job_id].append(a)
    
    return {"applicants": grouped}


@app.post("/api/jobs/{job_id}/apply")
async def apply_to_job(
    job_id: str,
    name: str = Form(...),
    email: str = Form(...),
    phone: str = Form(...),
    coverLetter: str = Form(""),
    experience: str = Form(""),
    education: str = Form(""),
    skills: str = Form(""),  # Comma-separated
    location: str = Form(""),
    linkedin: Optional[str] = Form(None),
    portfolio: Optional[str] = Form(None),
    currentCompany: Optional[str] = Form(None),
    expectedSalary: Optional[str] = Form(None),
    noticePeriod: Optional[str] = Form(None),
    languages: Optional[str] = Form(None),  # JSON string
    resume: UploadFile = File(...)
):
    """Submit an application to a job."""
    
    # Validate job exists
    jobs = load_jobs()
    job = next((j for j in jobs if str(j.get("id")) == str(job_id)), None)
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    
    # Validate file
    if resume.filename:
        ext = resume.filename.lower().split('.')[-1]
        if ext not in ['pdf', 'docx', 'doc']:
            raise HTTPException(status_code=400, detail="Only PDF and DOCX files are allowed")
    
    # Save uploaded file
    original_filename = resume.filename or "document.pdf"
    unique_filename = f"{uuid.uuid4()}.{original_filename.split('.')[-1]}"
    file_path = UPLOADS_DIR / unique_filename
    
    try:
        contents = await resume.read()
        if len(contents) > 10 * 1024 * 1024:  # 10MB limit
            raise HTTPException(status_code=400, detail="File too large (max 10MB)")
        
        with open(file_path, "wb") as f:
            f.write(contents)
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to save file: {str(e)}")
    
    # Extract text from CV for AI scoring
    resume_text = ""
    evidence_snippets = []
    try:
        from utils.cv_extraction import extract_cv_text, extract_evidence_snippets
        resume_text = extract_cv_text(file_path)
        if resume_text:
            logging.info(f"Extracted {len(resume_text)} chars from resume")
            evidence_snippets = extract_evidence_snippets(resume_text, max_snippets=25)
            logging.info(f"Extracted {len(evidence_snippets)} evidence snippets")
        else:
            # Log warning with filename and extension when extraction returns empty
            logging.warning(f"CV extraction returned empty text for file: {file_path.name} (extension: {file_path.suffix})")
    except Exception as e:
        logging.warning(f"CV extraction failed: {e}")
    
    # Parse skills and languages
    skills_list = [s.strip() for s in skills.split(",") if s.strip()] if skills else []
    
    # Robust languages parsing
    languages_list = []
    if languages and languages.strip():
        try:
            parsed = json.loads(languages)
            if isinstance(parsed, list):
                for item in parsed:
                    if not isinstance(item, dict):
                        continue
                    # Accept both { language, proficiency } and { code, level }
                    lang = item.get("language") or item.get("code")
                    prof = item.get("proficiency") or item.get("level")
                    if lang and prof:
                        languages_list.append({
                            "language": str(lang).strip(),
                            "proficiency": str(prof).strip()
                        })
        except (json.JSONDecodeError, TypeError, ValueError) as e:
            logging.warning(f"Failed to parse languages JSON: {e}")
            languages_list = []
    
    # Create applicant record
    applicant_id = str(uuid.uuid4())[:8]
    applicant_data = {
        "id": applicant_id,
        "jobId": job_id,
        "name": name,
        "email": email,
        "phone": phone,
        "status": "new",
        "appliedDate": datetime.now().strftime("%Y-%m-%d"),
        "resume": unique_filename,
        "coverLetter": coverLetter,
        "experience": experience,
        "education": education,
        "skills": skills_list,
        "location": location,
        "linkedin": linkedin,
        "portfolio": portfolio,
        "currentCompany": currentCompany,
        "expectedSalary": expectedSalary,
        "noticePeriod": noticePeriod,
        "languages": languages_list,
        # CV extraction data for HR visibility
        "cvEvidenceSnippets": evidence_snippets,
        "resumeTextExcerpt": resume_text[:12000] if resume_text else "",
    }
    
    # Try AI scoring
    try:
        ai_score = await score_applicant(job, applicant_data, file_path, resume_text=resume_text)
        applicant_data["aiScore"] = ai_score
    except Exception as e:
        logging.error(f"AI scoring failed: {e}")
        applicant_data["aiScore"] = None
    
    # Save applicant
    applicants = load_applicants()
    applicants.append(applicant_data)
    save_applicants(applicants)
    
    # Update job applicant count
    job_idx = next(i for i, j in enumerate(jobs) if str(j.get("id")) == str(job_id))
    jobs[job_idx]["applicants"] = jobs[job_idx].get("applicants", 0) + 1
    save_jobs(jobs)
    
    logging.info(f"New application: {applicant_id} for job {job_id} from {name}")
    
    return {
        "message": "Application submitted successfully",
        "applicantId": applicant_id,
        "jobId": job_id,
        "jobTitle": job.get("title"),
        "resume": unique_filename,  # Return the UUID filename for frontend
        "aiScore": applicant_data.get("aiScore")
    }


@app.patch("/api/jobs/{job_id}/applicants/{applicant_id}/status")
async def update_applicant_status(job_id: str, applicant_id: str, update: ApplicantStatusUpdate):
    """Update an applicant's status."""
    valid_statuses = ["new", "reviewing", "interview", "offer", "hired", "rejected"]
    if update.status not in valid_statuses:
        raise HTTPException(status_code=400, detail=f"Invalid status. Must be one of: {valid_statuses}")
    
    applicants = load_applicants()
    applicant = next((a for a in applicants if str(a.get("id")) == str(applicant_id) and str(a.get("jobId")) == str(job_id)), None)
    
    if not applicant:
        raise HTTPException(status_code=404, detail="Applicant not found")
    
    applicant["status"] = update.status
    save_applicants(applicants)
    
    logging.info(f"Updated applicant {applicant_id} status to {update.status}")
    return {"message": "Status updated", "applicant": applicant}


@app.delete("/api/jobs/{job_id}/applicants/{applicant_id}")
async def delete_applicant(job_id: str, applicant_id: str):
    """Delete an applicant from a specific job."""
    applicants = load_applicants()
    applicant = next(
        (a for a in applicants if str(a.get("id")) == str(applicant_id) and str(a.get("jobId")) == str(job_id)), 
        None
    )
    
    if not applicant:
        raise HTTPException(status_code=404, detail="Applicant not found")
    
    # Remove applicant
    applicants = [a for a in applicants if not (str(a.get("id")) == str(applicant_id) and str(a.get("jobId")) == str(job_id))]
    save_applicants(applicants)
    
    # Update job applicant count
    jobs = load_jobs()
    job_idx = next((i for i, j in enumerate(jobs) if str(j.get("id")) == str(job_id)), None)
    if job_idx is not None:
        jobs[job_idx]["applicants"] = max(0, jobs[job_idx].get("applicants", 0) - 1)
        save_jobs(jobs)
    
    # Delete cache file if exists
    cache_dir = DATA_DIR / "scores" / str(job_id)
    cache_file = cache_dir / f"{applicant_id}.json"
    if cache_file.exists():
        try:
            cache_file.unlink()
            logging.info(f"Deleted cache file: {cache_file}")
        except Exception as e:
            logging.warning(f"Failed to delete cache file: {e}")
    
    # Delete resume file if exists
    resume_filename = applicant.get("resume", "")
    if resume_filename:
        resume_path = UPLOADS_DIR / resume_filename
        if resume_path.exists():
            try:
                resume_path.unlink()
                logging.info(f"Deleted resume file: {resume_path}")
            except Exception as e:
                logging.warning(f"Failed to delete resume file: {e}")
    
    logging.info(f"Deleted applicant: {applicant_id} from job {job_id}")
    return {"message": "Applicant deleted successfully", "applicantId": applicant_id}


@app.post("/api/jobs/{job_id}/applicants/{applicant_id}/rescore")
async def rescore_applicant(job_id: str, applicant_id: str):
    """
    Force a fresh AI rescore for an applicant.
    
    Bypasses cache by deleting the cache file before rescoring.
    Updates applicant's aiScore and persists to applicants.json.
    """
    logging.info(f"Rescore requested: job={job_id}, applicant={applicant_id}")
    
    # Load job
    jobs = load_jobs()
    job = next((j for j in jobs if str(j.get("id")) == str(job_id)), None)
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    
    # Load applicant
    applicants = load_applicants()
    applicant = next(
        (a for a in applicants if str(a.get("id")) == str(applicant_id) and str(a.get("jobId")) == str(job_id)), 
        None
    )
    if not applicant:
        raise HTTPException(status_code=404, detail="Applicant not found for this job")
    
    # Determine resume path
    resume_filename = applicant.get("resume", "")
    resume_path = UPLOADS_DIR / resume_filename if resume_filename else None
    
    # Extract resume text if file exists
    resume_text = ""
    evidence_snippets = []
    if resume_path and resume_path.exists():
        try:
            from utils.cv_extraction import extract_cv_text, extract_evidence_snippets
            resume_text = extract_cv_text(str(resume_path)) or ""
            if resume_text:
                logging.info(f"Extracted {len(resume_text)} chars from resume for rescore")
                evidence_snippets = extract_evidence_snippets(resume_text, max_snippets=25)
                logging.info(f"Extracted {len(evidence_snippets)} evidence snippets for rescore")
            else:
                logging.warning(f"CV extraction returned empty for rescore: {resume_filename}")
        except Exception as e:
            logging.warning(f"Failed to extract resume text for rescore: {e}")
            # Continue without resume text
    else:
        logging.info(f"Resume file not found for rescore: {resume_filename}")
    
    # Delete cache file to force fresh scoring
    cache_dir = DATA_DIR / "scores" / str(job_id)
    cache_file = cache_dir / f"{applicant_id}.json"
    if cache_file.exists():
        try:
            cache_file.unlink()
            logging.info(f"Deleted cache file: {cache_file}")
        except Exception as e:
            logging.warning(f"Failed to delete cache file: {e}")
    
    # Score the applicant
    try:
        ai_score = await score_applicant(job, applicant, resume_path or Path(""), resume_text=resume_text)
        
        if ai_score is None:
            raise HTTPException(
                status_code=500, 
                detail="AI scoring failed - module may not be available"
            )
        
        # Update applicant with new score AND refreshed CV data
        applicant["aiScore"] = ai_score
        applicant["cvEvidenceSnippets"] = evidence_snippets
        applicant["resumeTextExcerpt"] = resume_text[:12000] if resume_text else ""
        save_applicants(applicants)
        
        logging.info(f"Rescore complete: job={job_id}, applicant={applicant_id}, bucket={ai_score.get('bucket')}, score={ai_score.get('overall_score')}")
        
        return {
            "message": "rescored",
            "jobId": job_id,
            "applicantId": applicant_id,
            "aiScore": ai_score
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logging.error(f"Rescore failed: job={job_id}, applicant={applicant_id}, error={e}")
        raise HTTPException(status_code=500, detail=f"Rescore failed: {str(e)}")


@app.get("/api/uploads/{filename}")
async def get_uploaded_file(filename: str):
    """Serve uploaded resume files."""
    file_path = UPLOADS_DIR / filename
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="File not found")
    return FileResponse(str(file_path))


# ============================================================================
# AI SCORING INTEGRATION
# ============================================================================

async def score_applicant(job: Dict, applicant: Dict, resume_path: Path, resume_text: str = "") -> Optional[Dict]:
    """Score an applicant using AI with structured job profile."""
    try:
        # Try to import AI scoring module
        from utils.ai_scoring import score_candidate
        from utils.schemas import ScoreResultV1, JobProfileV1
        from utils.job_analysis import analyze_job_profile, compute_job_profile_hash
        from utils.cv_extraction import extract_evidence_snippets
        
        # Get job profile (or generate fallback if missing)
        job_profile = job.get("jobProfile")
        job_profile_hash = job.get("jobProfileHash")
        
        # Detect legacy case: missing jobProfile or jobProfileHash
        # Also detect effectively empty profile (all requirement arrays are empty)
        profile_is_empty = (
            not job_profile or 
            not job_profile_hash or
            (not job_profile.get("must") and not job_profile.get("good") and not job_profile.get("nice"))
        )
        
        if profile_is_empty:
            # Fallback: generate job profile on-the-fly for older jobs
            logging.info(f"Job {job.get('id')} missing jobProfile, generating...")
            requirements_text = "\n".join(f"- {r}" for r in job.get("requirements", []))
            full_job_text = f"""Title: {job.get('title', '')}
Department: {job.get('department', '')}
Location: {job.get('location', '')}
Type: {job.get('type', '')}
Salary: {job.get('salary', '')}

Description:
{job.get('description', '')}

Requirements:
{requirements_text}
"""
            try:
                profile_obj = analyze_job_profile(full_job_text)
                job_profile = profile_obj.model_dump()
                job_profile_hash = compute_job_profile_hash(profile_obj)
                
                # Persist the generated profile back to jobs.json for stability
                job_id = str(job.get("id", ""))
                if job_id:
                    jobs = load_jobs()
                    job_idx = next((i for i, j in enumerate(jobs) if str(j.get("id")) == job_id), None)
                    if job_idx is not None:
                        jobs[job_idx]["jobProfile"] = job_profile
                        jobs[job_idx]["jobProfileHash"] = job_profile_hash
                        jobs[job_idx]["jobProfileUpdatedAt"] = datetime.now().isoformat()
                        save_jobs(jobs)
                        logging.info(f"Persisted generated jobProfile for legacy job {job_id}")
                        
                        # Also update the in-memory job dict for this request
                        job["jobProfile"] = job_profile
                        job["jobProfileHash"] = job_profile_hash
                        job["jobProfileUpdatedAt"] = jobs[job_idx]["jobProfileUpdatedAt"]
                        
            except Exception as e:
                logging.error(f"Job profile generation failed: {e}")
                # Use transient fallback - DO NOT persist empty profiles to jobs.json
                # This way the next rescore attempt will re-try the AI analysis
                job_profile = {"must": [], "good": [], "nice": [], "notes": "Transient fallback - AI analysis failed", "version": "v1"}
                job_profile_hash = "transient_fallback_" + datetime.now().isoformat()  # Unique hash to prevent caching
        
        # Build candidate profile from applicant data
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
        
        # Add resume text if available (for AI to cite evidence)
        evidence_snippets = None
        if resume_text:
            candidate_profile["resume_text_excerpt"] = resume_text[:12000]
            evidence_snippets = extract_evidence_snippets(resume_text, max_snippets=25)
        
        # Validate we have a usable job profile
        has_requirements = (
            job_profile.get("must") or 
            job_profile.get("good") or 
            job_profile.get("nice")
        )
        if not has_requirements:
            logging.error(f"Cannot score - job profile has no requirements: {job_profile}")
            return None
        
        logging.info(f"Scoring with profile: must={len(job_profile.get('must', []))}, good={len(job_profile.get('good', []))}, nice={len(job_profile.get('nice', []))}")
        
        # Call AI scoring with job profile
        result: ScoreResultV1 = score_candidate(
            job_id=str(job.get("id", "")),
            candidate_id=str(applicant.get("id", "")),
            job_profile=job_profile,
            job_profile_hash=job_profile_hash,
            candidate_profile=candidate_profile,
            evidence_snippets=evidence_snippets
        )
        
        return {
            "bucket": result.bucket.value,
            "overall_score": result.overall_score,
            "confidence": result.confidence,
            "reasons": [{"claim": r.claim, "evidence": r.evidence} for r in result.reasons],
            "missing_info": result.missing_info,
            "red_flags": result.red_flags,  # Kept for backward compatibility
            "improvement_areas": result.improvement_areas,
            "model_name": result.model_name,
            "prompt_version": result.prompt_version,
            "schema_version": result.schema_version,
            "scored_at": result.scored_at,
            "job_profile_hash": result.job_profile_hash
        }
    
    except ImportError as e:
        logging.warning(f"AI scoring module not available: {e}")
        return None
    except Exception as e:
        logging.error(f"AI scoring error: {e}", exc_info=True)
        raise  # Re-raise to get full traceback


# ============================================================================
# ROOT & HEALTH
# ============================================================================

@app.get("/")
async def root():
    """Root endpoint."""
    return {
        "message": "Recruiting Bot API",
        "version": "1.0.0",
        "docs": "/docs"
    }


@app.get("/api/health")
async def health_check():
    """Health check endpoint."""
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}


# ============================================================================
# INITIALIZE SAMPLE DATA
# ============================================================================

def initialize_sample_data():
    """Initialize with sample data if empty."""
    if not JOBS_FILE.exists() or os.path.getsize(JOBS_FILE) == 0:
        # Sample jobs matching the figma UI mock data
        sample_jobs = [
            {
                "id": "1",
                "title": "Senior Frontend Developer",
                "department": "Engineering",
                "location": "San Francisco, CA, USA",
                "type": "Full-time",
                "status": "active",
                "postedDate": "2026-01-05",
                "applicants": 0,
                "description": "We're looking for an experienced Frontend Developer to join our engineering team.",
                "requirements": [
                    "5+ years of professional React experience",
                    "Strong proficiency in TypeScript and modern JavaScript",
                    "Expert knowledge of HTML5, CSS3, and responsive design"
                ],
                "salary": "$120,000 - $160,000",
                "visibleToApplicants": True,
                "suggestedSkills": ["React", "TypeScript", "JavaScript", "CSS", "HTML"]
            },
            {
                "id": "2",
                "title": "Product Manager",
                "department": "Product",
                "location": "Remote",
                "type": "Full-time",
                "status": "active",
                "postedDate": "2026-01-03",
                "applicants": 0,
                "description": "Lead product strategy and development for our core platform.",
                "requirements": [
                    "3+ years of product management experience",
                    "Technical background with understanding of software development",
                    "Strong analytical and data-driven decision making skills"
                ],
                "salary": "$110,000 - $145,000",
                "visibleToApplicants": True,
                "suggestedSkills": ["Product Strategy", "Agile", "Data Analysis"]
            }
        ]
        save_jobs(sample_jobs)
        logging.info("Initialized sample jobs data")


# Initialize on startup
initialize_sample_data()


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001, reload=True)
