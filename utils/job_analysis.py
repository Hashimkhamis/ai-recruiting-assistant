"""
Job profile analysis using Gemini.

Extracts structured requirements from job postings to ensure
consistent scoring across all applicants for a given job.
"""

import hashlib
import json
import os
import re
from pathlib import Path

import google.generativeai as genai

from .schemas import JobProfileV1


# Lazy Gemini configuration - configured on first use, not at import time
# This ensures dotenv has loaded before we read GOOGLE_API_KEY
_gemini_configured = False


def _ensure_gemini_configured() -> None:
    """Configure Gemini API on first use. Raises RuntimeError if key is missing."""
    global _gemini_configured
    if _gemini_configured:
        return
    
    api_key = os.environ.get("GOOGLE_API_KEY", "")
    if not api_key:
        raise RuntimeError(
            "GOOGLE_API_KEY environment variable is not set. "
            "Make sure .env file exists and contains the key."
        )
    genai.configure(api_key=api_key)
    _gemini_configured = True
    print(f"[job_analysis] Gemini configured with key: {api_key[:10]}...")

# Model configuration
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,
    "top_p": 0.95,
    "max_output_tokens": 1024,
}

# Paths
PROJECT_ROOT = Path(__file__).parent.parent
PROMPTS_DIR = PROJECT_ROOT / "prompts"


def _load_job_analysis_prompt() -> str:
    """Load the job analysis prompt template."""
    prompt_path = PROMPTS_DIR / "analyze_job_v1.md"
    if not prompt_path.exists():
        raise FileNotFoundError(f"Prompt template not found: {prompt_path}")
    return prompt_path.read_text(encoding="utf-8")


def _build_job_analysis_prompt(job_text: str) -> str:
    """Build prompt by injecting job text."""
    template = _load_job_analysis_prompt()
    return template.replace("{{JOB_TEXT}}", job_text)


def _extract_json_from_response(text: str) -> dict:
    """Extract JSON from model response, handling markdown wrapping."""
    text = text.strip()
    
    # Try to find JSON in code blocks first
    json_match = re.search(r"```(?:json)?\s*([\s\S]*?)```", text)
    if json_match:
        text = json_match.group(1).strip()
    
    return json.loads(text)


def _call_gemini(prompt: str) -> str:
    """Call Gemini API and return response text."""
    _ensure_gemini_configured()  # Lazy init - ensures API key is loaded
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text


def _fix_json_prompt(invalid_json: str, error_message: str) -> str:
    """Create a prompt to fix invalid JSON."""
    return f"""The following JSON is invalid.

Error: {error_message}

Invalid JSON:
```json
{invalid_json}
```

Required schema:
- must: array of strings (hard requirements)
- good: array of strings (preferences)
- nice: array of strings (bonuses)
- notes: string
- version: string "v1"

Fix the JSON. Output ONLY the corrected JSON, no other text."""


def analyze_job_profile(job_text: str) -> JobProfileV1:
    """
    Analyze a job posting and extract structured requirements.
    
    Args:
        job_text: Full text of the job posting
        
    Returns:
        JobProfileV1 with categorized requirements
    """
    # Build and send prompt
    prompt = _build_job_analysis_prompt(job_text)
    
    try:
        response_text = _call_gemini(prompt)
        response_data = _extract_json_from_response(response_text)
        return JobProfileV1.model_validate(response_data)
    
    except (json.JSONDecodeError, Exception) as e:
        # Retry once with fix prompt
        print(f"Job analysis first attempt failed ({e}), retrying...")
        try:
            fix_prompt = _fix_json_prompt(response_text, str(e))
            retry_response = _call_gemini(fix_prompt)
            retry_data = _extract_json_from_response(retry_response)
            return JobProfileV1.model_validate(retry_data)
        except Exception as retry_error:
            # Return fallback on double failure
            print(f"Job analysis failed after retry: {retry_error}")
            return JobProfileV1(
                must=[],
                good=[],
                nice=[],
                notes="Job analysis failed; empty profile.",
                version="v1"
            )


def compute_job_profile_hash(job_profile: JobProfileV1) -> str:
    """
    Compute a hash of the job profile for cache invalidation.
    
    Args:
        job_profile: The job profile to hash
        
    Returns:
        SHA256 hash string (first 16 chars)
    """
    # Canonical JSON representation
    canonical = json.dumps(
        job_profile.model_dump(),
        sort_keys=True,
        ensure_ascii=False
    )
    return hashlib.sha256(canonical.encode("utf-8")).hexdigest()[:16]
