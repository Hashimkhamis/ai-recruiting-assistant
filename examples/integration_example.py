"""
Example integration showing how to call score_candidate in an ingestion flow.

This snippet demonstrates where and how to integrate AI scoring into
the existing application/candidate processing pipeline.
"""

from utils.ai_scoring import score_candidate
from utils.schemas import ScoreResultV1, BucketType


def process_application(
    job_id: str,
    candidate_id: str,
    job_posting: dict,
    candidate_profile: dict
) -> dict:
    """
    Process a candidate application with AI scoring.
    
    This function should be called once per (job_id, candidate_id) pair
    during the application ingestion flow. The score_candidate function
    handles caching internally - if a score already exists, it returns
    the cached result without calling the AI.
    
    Args:
        job_id: Unique job posting ID
        candidate_id: Unique candidate ID  
        job_posting: The job posting data (must contain 'description' field)
        candidate_profile: Extracted candidate profile from CV
        
    Returns:
        dict with application data including the AI score
    """
    # Extract the job text from the posting
    job_text = job_posting.get("description", "")
    if not job_text:
        job_text = f"""
        Title: {job_posting.get('title', 'Unknown')}
        Requirements: {job_posting.get('requirements', [])}
        Description: {job_posting.get('summary', 'No description available')}
        """
    
    # Call AI scoring (automatically cached)
    # This will:
    # 1. Return cached score if exists at ./data/scores/{job_id}/{candidate_id}.json
    # 2. Call Gemini and cache result if not
    score_result: ScoreResultV1 = score_candidate(
        job_id=job_id,
        candidate_id=candidate_id,
        job_text=job_text,
        candidate_profile=candidate_profile,
        evidence_snippets=None  # Optional: pass extracted CV snippets
    )
    
    # Build the application response
    return {
        "job_id": job_id,
        "candidate_id": candidate_id,
        "candidate_profile": candidate_profile,
        "ai_score": {
            "bucket": score_result.bucket.value,
            "overall_score": score_result.overall_score,
            "confidence": score_result.confidence,
            "reasons": [
                {"claim": r.claim, "evidence": r.evidence}
                for r in score_result.reasons
            ],
            "missing_info": score_result.missing_info,
        },
        "status": "scored"
    }


# ============================================================
# INTEGRATION POINT EXAMPLE
# ============================================================
# 
# In your existing ingestion/application flow, add the scoring call
# after extracting the candidate profile. Example:
#
# ```python
# # In your existing application handler (e.g., api/routes.py or similar)
# 
# @app.post("/api/applications/{job_id}")
# async def submit_application(job_id: str, cv_file: UploadFile):
#     # Step 1: Extract candidate ID (existing logic)
#     candidate_id = generate_candidate_id(cv_file)
#     
#     # Step 2: Extract profile from CV (existing logic)
#     cv_text = extract_text_from_pdf(cv_file)
#     candidate_profile = extract_profile_with_gemini(cv_text)
#     
#     # Step 3: Get job posting (existing logic)
#     job_posting = get_job_posting(job_id)
#     
#     # Step 4: NEW - Score the candidate
#     from utils.ai_scoring import score_candidate
#     
#     score = score_candidate(
#         job_id=job_id,
#         candidate_id=candidate_id,
#         job_text=job_posting["description"],
#         candidate_profile=candidate_profile
#     )
#     
#     # Step 5: Store/return result with score
#     return {
#         "candidate_id": candidate_id,
#         "bucket": score.bucket.value,
#         "score": score.overall_score,
#         "profile": candidate_profile
#     }
# ```


if __name__ == "__main__":
    # Demo usage
    import os
    
    # Ensure API key is set
    if not os.environ.get("GOOGLE_API_KEY"):
        print("Warning: GOOGLE_API_KEY not set. Set it before running.")
        print("export GOOGLE_API_KEY='your-api-key-here'")
        exit(1)
    
    # Example job posting
    example_job = {
        "title": "Senior Python Developer",
        "description": """
        We are looking for a Senior Python Developer with:
        
        MUST HAVE:
        - 5+ years of Python experience
        - Experience with Django or FastAPI
        - Strong SQL knowledge
        - Fluent in English (B2+)
        
        NICE TO HAVE:
        - Docker/Kubernetes experience
        - Cloud experience (AWS/GCP/Azure)
        - Machine Learning background
        """
    }
    
    # Example candidate profile (as extracted from CV)
    example_candidate = {
        "name": "Max Mustermann",
        "email": "max@example.com",
        "total_years_experience": 6,
        "skills": [
            {"name": "Python", "years": 5, "proficiency": "expert"},
            {"name": "Django", "years": 4, "proficiency": "advanced"},
            {"name": "PostgreSQL", "years": 3, "proficiency": "intermediate"},
            {"name": "Docker", "years": 2, "proficiency": "intermediate"}
        ],
        "languages": [
            {"language": "German", "level": "native"},
            {"language": "English", "level": "C1"}
        ],
        "education": [
            {"degree": "M.Sc. Computer Science", "institution": "TU Munich", "year": 2018}
        ]
    }
    
    result = process_application(
        job_id="job-001",
        candidate_id="candidate-001",
        job_posting=example_job,
        candidate_profile=example_candidate
    )
    
    print("\n=== Scoring Result ===")
    print(f"Bucket: {result['ai_score']['bucket']}")
    print(f"Score: {result['ai_score']['overall_score']}")
    print(f"Confidence: {result['ai_score']['confidence']}")
    print("\nReasons:")
    for r in result['ai_score']['reasons']:
        print(f"  - {r['claim']}")
        print(f"    Evidence: {r['evidence']}")
    if result['ai_score']['missing_info']:
        print("\nMissing Info:")
        for m in result['ai_score']['missing_info']:
            print(f"  - {m}")
