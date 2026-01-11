"""
AI-based candidate scoring using Gemini.

This module provides functionality to score candidates against job postings
using Google's Gemini model, with disk-based caching to avoid redundant API calls.
"""

import json
import os
import re
from pathlib import Path
from typing import Optional

import google.generativeai as genai
from pydantic import ValidationError

from .schemas import ScoreResultV1, ScoringReason, BucketType


# Configure Gemini - uses GOOGLE_API_KEY from environment
genai.configure(api_key=os.environ.get("GOOGLE_API_KEY", ""))

# Default model configuration
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,
    "top_p": 0.95,
    "max_output_tokens": 2048,
}

# Paths
PROJECT_ROOT = Path(__file__).parent.parent
PROMPTS_DIR = PROJECT_ROOT / "prompts"
SCORES_DIR = PROJECT_ROOT / "data" / "scores"


def _load_prompt_template() -> str:
    """Load the scoring prompt template from disk."""
    prompt_path = PROMPTS_DIR / "score_candidate_v1.md"
    if not prompt_path.exists():
        raise FileNotFoundError(f"Prompt template not found: {prompt_path}")
    return prompt_path.read_text(encoding="utf-8")


def _build_prompt(
    job_profile: dict,
    candidate_profile: dict,
    evidence_snippets: Optional[list[str]] = None
) -> str:
    """Build the full prompt by injecting job profile and candidate profile."""
    template = _load_prompt_template()
    
    # Inject job profile as formatted JSON
    job_profile_json = json.dumps(job_profile, indent=2, ensure_ascii=False)
    prompt = template.replace("{{JOB_PROFILE}}", job_profile_json)
    
    # Inject candidate profile as formatted JSON
    profile_json = json.dumps(candidate_profile, indent=2, ensure_ascii=False)
    prompt = prompt.replace("{{CANDIDATE_PROFILE}}", profile_json)
    
    # Handle evidence snippets (optional section)
    if evidence_snippets:
        snippets_text = "\n".join(f"- {snippet}" for snippet in evidence_snippets)
        # Replace the conditional block with the content
        prompt = re.sub(
            r"\{\{#EVIDENCE_SNIPPETS\}\}(.*?)\{\{/EVIDENCE_SNIPPETS\}\}",
            lambda m: m.group(1).replace("{{EVIDENCE_SNIPPETS}}", snippets_text),
            prompt,
            flags=re.DOTALL
        )
    else:
        # Remove the entire conditional block if no evidence
        prompt = re.sub(
            r"\{\{#EVIDENCE_SNIPPETS\}\}.*?\{\{/EVIDENCE_SNIPPETS\}\}",
            "",
            prompt,
            flags=re.DOTALL
        )
    
    return prompt


def _get_cache_path(job_id: str, candidate_id: str) -> Path:
    """Get the cache file path for a given job/candidate pair."""
    job_dir = SCORES_DIR / job_id
    return job_dir / f"{candidate_id}.json"


def _load_cached_score(cache_path: Path, job_profile_hash: str) -> Optional[ScoreResultV1]:
    """Load and validate a cached score if it exists and hash matches."""
    if not cache_path.exists():
        return None
    
    try:
        with open(cache_path, "r", encoding="utf-8") as f:
            data = json.load(f)
        
        # Check if cached score has matching jobProfileHash
        cached_hash = data.get("jobProfileHash")
        if cached_hash != job_profile_hash:
            print(f"Cache miss: jobProfileHash changed (cached={cached_hash}, current={job_profile_hash})")
            return None
        
        return ScoreResultV1.model_validate(data)
    except (json.JSONDecodeError, Exception) as e:
        print(f"Warning: Invalid cached score at {cache_path}: {e}")
        return None


def _save_score(cache_path: Path, score: ScoreResultV1, job_profile_hash: str) -> None:
    """Save a validated score to disk with job profile hash."""
    cache_path.parent.mkdir(parents=True, exist_ok=True)
    data = score.model_dump()
    data["jobProfileHash"] = job_profile_hash
    with open(cache_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)


def _extract_json_from_response(text: str) -> dict:
    """Extract JSON from model response, handling potential markdown wrapping."""
    text = text.strip()
    
    # Try to find JSON in code blocks first
    json_match = re.search(r"```(?:json)?\s*([\s\S]*?)```", text)
    if json_match:
        text = json_match.group(1).strip()
    
    # Parse the JSON
    return json.loads(text)


def _call_gemini(prompt: str) -> str:
    """Call Gemini API and return the response text."""
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text


def _fix_json_prompt(invalid_json: str, error_message: str) -> str:
    """Create a prompt to fix invalid JSON."""
    return f"""The following JSON is invalid and does not match the required schema.

Error: {error_message}

Invalid JSON:
```json
{invalid_json}
```

Required schema:
- bucket: must be exactly "PASS", "REVIEW", or "REJECT"
- overall_score: integer from 0 to 100
- confidence: float from 0.0 to 1.0
- reasons: array of objects with "claim" and "evidence" string fields
- missing_info: array of strings

Please fix the JSON to match this schema. Output ONLY the corrected JSON, no other text."""


def score_candidate(
    job_id: str,
    candidate_id: str,
    job_profile: dict,
    job_profile_hash: str,
    candidate_profile: dict,
    evidence_snippets: Optional[list[str]] = None
) -> ScoreResultV1:
    """
    Score a candidate against a job profile using AI.
    
    This function:
    1. Checks for a cached score and returns it if valid (and hash matches)
    2. Calls Gemini to generate a new score if not cached or hash changed
    3. Validates the response against ScoreResultV1 schema
    4. Retries once with a fix prompt if validation fails
    5. Returns fallback REVIEW score if retry also fails (never raises)
    6. Caches and returns the validated result with job profile hash
    
    Args:
        job_id: Unique identifier for the job posting
        candidate_id: Unique identifier for the candidate
        job_profile: Structured job profile (must/good/nice/notes)
        job_profile_hash: Hash of the job profile for cache invalidation
        candidate_profile: Structured candidate profile as a dictionary
        evidence_snippets: Optional list of additional evidence snippets
        
    Returns:
        ScoreResultV1: Validated scoring result (or fallback REVIEW on failure)
        
    Raises:
        FileNotFoundError: If the prompt template is not found
    """
    # Step 1: Check cache (with hash validation)
    cache_path = _get_cache_path(job_id, candidate_id)
    cached_score = _load_cached_score(cache_path, job_profile_hash)
    if cached_score is not None:
        print(f"Using cached score for job={job_id}, candidate={candidate_id}")
        return cached_score
    
    # Step 2: Build prompt and call Gemini
    prompt = _build_prompt(job_profile, candidate_profile, evidence_snippets)
    
    print(f"Scoring candidate={candidate_id} for job={job_id}...")
    response_text = _call_gemini(prompt)
    
    # Step 3: Parse and validate response
    try:
        response_data = _extract_json_from_response(response_text)
        score = ScoreResultV1.model_validate(response_data)
    except (json.JSONDecodeError, ValidationError) as e:
        # Step 4: Retry with fix prompt
        print(f"First attempt failed ({e}), retrying with fix prompt...")
        fix_prompt = _fix_json_prompt(response_text, str(e))
        retry_response = _call_gemini(fix_prompt)
        
        try:
            retry_data = _extract_json_from_response(retry_response)
            score = ScoreResultV1.model_validate(retry_data)
        except (json.JSONDecodeError, ValidationError) as retry_error:
            # Step 4b: Return fallback instead of raising
            print(f"Retry also failed ({retry_error}). Returning fallback REVIEW score.")
            fallback_reason = ScoringReason(
                claim="AI scoring failed; manual review recommended.",
                evidence=["Gemini output could not be validated against schema."]
            )
            score = ScoreResultV1(
                bucket=BucketType.REVIEW,
                overall_score=50,
                confidence=0.2,
                reasons=[fallback_reason],
                missing_info=["AI scoring unavailable"]
            )
            _save_score(cache_path, score, job_profile_hash)
            print(f"Fallback score cached: bucket=REVIEW, score=50")
            return score
    
    # Step 5: Cache and return
    _save_score(cache_path, score, job_profile_hash)
    print(f"Score saved: bucket={score.bucket.value}, score={score.overall_score}")
    
    return score


# Convenience function for batch processing
def score_candidates_batch(
    job_id: str,
    job_profile: dict,
    job_profile_hash: str,
    candidates: list[tuple[str, dict]],  # List of (candidate_id, profile) tuples
    evidence_map: Optional[dict[str, list[str]]] = None
) -> dict[str, ScoreResultV1]:
    """
    Score multiple candidates for the same job.
    
    Args:
        job_id: Unique identifier for the job posting
        job_profile: Structured job profile (must/good/nice/notes)
        job_profile_hash: Hash for cache invalidation
        candidates: List of (candidate_id, candidate_profile) tuples
        evidence_map: Optional dict mapping candidate_id to evidence snippets
        
    Returns:
        Dict mapping candidate_id to ScoreResultV1
    """
    results = {}
    evidence_map = evidence_map or {}
    
    for candidate_id, profile in candidates:
        evidence = evidence_map.get(candidate_id)
        try:
            score = score_candidate(
                job_id=job_id,
                candidate_id=candidate_id,
                job_profile=job_profile,
                job_profile_hash=job_profile_hash,
                candidate_profile=profile,
                evidence_snippets=evidence
            )
            results[candidate_id] = score
        except Exception as e:
            print(f"Error scoring candidate {candidate_id}: {e}")
            # Continue with other candidates
    
    return results
