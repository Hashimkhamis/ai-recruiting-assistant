"""
AI-based candidate scoring using Gemini.

This module provides functionality to score candidates against job postings
using Google's Gemini model, with disk-based caching to avoid redundant API calls.
"""

import json
import os
import re
from datetime import datetime
from pathlib import Path
from typing import Optional

import google.generativeai as genai
from pydantic import ValidationError

from .schemas import ScoreResultV1, ScoringReason, BucketType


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
    print(f"[ai_scoring] Gemini configured with key: {api_key[:10]}...")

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
    """
    Load and validate a cached score if it exists and ALL configuration matches.
    
    Cache HIT requires:
    1) jobProfileHash matches current job_profile_hash
    2) model_name matches current MODEL_NAME
    3) prompt_version == "score_candidate_v1"
    4) schema_version == "v1"
    
    If any value missing or mismatched => cache MISS (rescore needed).
    """
    if not cache_path.exists():
        return None
    
    try:
        with open(cache_path, "r", encoding="utf-8") as f:
            data = json.load(f)
        
        # Check 1: jobProfileHash (top-level)
        cached_hash = data.get("jobProfileHash")
        if cached_hash != job_profile_hash:
            print(f"Cache miss: jobProfileHash changed (cached={cached_hash}, current={job_profile_hash})")
            return None
        
        # Check 2: model_name must match current MODEL_NAME
        cached_model = data.get("model_name")
        if cached_model != MODEL_NAME:
            print(f"Cache miss: model_name changed (cached={cached_model}, current={MODEL_NAME})")
            return None
        
        # Check 3: prompt_version must be "score_candidate_v1"
        cached_prompt = data.get("prompt_version")
        if cached_prompt != "score_candidate_v1":
            print(f"Cache miss: prompt_version changed (cached={cached_prompt}, current=score_candidate_v1)")
            return None
        
        # Check 4: schema_version must be "v1"
        cached_schema = data.get("schema_version")
        if cached_schema != "v1":
            print(f"Cache miss: schema_version changed (cached={cached_schema}, current=v1)")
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
    _ensure_gemini_configured()  # Lazy init - ensures API key is loaded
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


# ============================================================================
# DETERMINISTIC GUARDRAILS
# ============================================================================

# Bucket-score alignment ranges (hard rules from rubric)
BUCKET_SCORE_RANGES = {
    BucketType.PASS: (70, 100),
    BucketType.REVIEW: (40, 69),
    BucketType.REJECT: (0, 39),
}


def apply_score_guardrails(score: ScoreResultV1) -> ScoreResultV1:
    """
    Apply deterministic guardrails to ensure AI output matches stated rubric.
    
    Rules enforced:
    1. Bucket-score alignment: clamp score into bucket's valid range
    2. Reasons non-empty: inject fallback if no reasons provided
    3. Confidence sanity: cap at 0.6 if missing_info has 5+ items
    
    Args:
        score: The validated ScoreResultV1 from AI or fallback
        
    Returns:
        ScoreResultV1 with guardrails applied (may be mutated or new instance)
    """
    # Get mutable copy of data
    data = score.model_dump()
    
    # Rule 1: Bucket-score alignment (clamp score to bucket's range)
    bucket = score.bucket
    min_score, max_score = BUCKET_SCORE_RANGES[bucket]
    original_score = data["overall_score"]
    clamped_score = max(min_score, min(max_score, original_score))
    if clamped_score != original_score:
        print(f"Guardrail: clamped score {original_score} -> {clamped_score} for bucket {bucket.value}")
    data["overall_score"] = clamped_score
    
    # Rule 2: Reasons non-empty (inject fallback if missing)
    if not data.get("reasons") or len(data["reasons"]) == 0:
        print("Guardrail: injecting fallback reason (reasons was empty)")
        data["reasons"] = [{
            "claim": "Unable to provide detailed reasoning; please review the application manually.",
            "evidence": ["The AI could not generate a complete assessment for this candidate."]
        }]
    
    # Rule 3: Confidence sanity (cap if many missing_info items)
    missing_info = data.get("missing_info") or []
    if len(missing_info) >= 5 and data["confidence"] > 0.6:
        print(f"Guardrail: capping confidence {data['confidence']} -> 0.6 (missing_info count: {len(missing_info)})")
        data["confidence"] = 0.6
    
    return ScoreResultV1.model_validate(data)


def cleanup_techy_language(score: ScoreResultV1) -> ScoreResultV1:
    """
    Post-process AI output to remove code-like phrasing from evidence/claims.
    
    This is a safety net in case the prompt fails to produce clean output.
    Rewrites common technical patterns into recruiter-friendly language.
    
    Args:
        score: The ScoreResultV1 after guardrails
        
    Returns:
        ScoreResultV1 with cleaned up text (may be mutated or new instance)
    """
    # Patterns to rewrite (case-insensitive matching, but preserve case in replacement)
    REPLACEMENTS = [
        # CandidateProfile patterns
        (r"CandidateProfile\s+skills\s+array\s+includes[:\s]*", "Form: Skills include "),
        (r"candidate_profile\s+skills\s+includes[:\s]*", "Form: Skills include "),
        (r"CandidateProfile\s+languages\s+array\s+includes[:\s]*", "Form: Languages include "),
        (r"candidate_profile\s+languages\s+includes[:\s]*", "Form: Languages include "),
        (r"CandidateProfile\s+([a-zA-Z_]+)\s+(?:array\s+)?(?:includes|contains|has)[:\s]*", r"Form: \1 includes "),
        (r"candidate_profile\.([a-zA-Z_]+)\s+(?:includes|contains)[:\s]*", r"Form: \1 includes "),
        
        # resume_text_excerpt patterns
        (r"resume_text_excerpt\s+does\s+not\s+(?:explicitly\s+)?mention[:\s]*", "CV: No mention of "),
        (r"resume_text_excerpt\s+mentions[:\s]*", "CV: "),
        (r"resume_text_excerpt\s+(?:includes|contains|shows)[:\s]*", "CV: "),
        (r"resume_text\s+does\s+not\s+mention[:\s]*", "CV: No mention of "),
        
        # evidence_snippets patterns
        (r"evidence_snippets\s+(?:includes|contains|shows)[:\s]*", "CV: "),
        (r"Snippet[:\s]+", "CV: "),
        
        # job_profile patterns
        (r"job_profile\s+must\s+(?:includes|requires)[:\s]*", "Job: Requires "),
        (r"JobProfile\s+must[:\s]*", "Job: Requires "),
        
        # Generic array/object cleanup
        (r"\barray\s+includes[:\s]*", "includes "),
        (r"\barray\s+contains[:\s]*", "includes "),
        (r"\bskills\s+array[:\s]*", "skills: "),
        (r"\blanguages\s+array[:\s]*", "languages: "),
    ]
    
    def clean_text(text: str) -> str:
        """Apply all replacements to a single text string."""
        if not text:
            return text
        result = text
        for pattern, replacement in REPLACEMENTS:
            result = re.sub(pattern, replacement, result, flags=re.IGNORECASE)
        return result
    
    def clean_evidence(evidence) -> list:
        """Clean evidence which can be string or list of strings."""
        if isinstance(evidence, str):
            return [clean_text(evidence)]
        elif isinstance(evidence, list):
            return [clean_text(e) if isinstance(e, str) else str(e) for e in evidence]
        return evidence
    
    # Get mutable copy of data
    data = score.model_dump()
    
    # Clean up reasons
    if data.get("reasons"):
        for reason in data["reasons"]:
            if "claim" in reason:
                reason["claim"] = clean_text(reason["claim"])
            if "evidence" in reason:
                reason["evidence"] = clean_evidence(reason["evidence"])
    
    # Clean up missing_info
    if data.get("missing_info"):
        data["missing_info"] = [clean_text(item) for item in data["missing_info"]]
    
    return ScoreResultV1.model_validate(data)


def verify_evidence(
    score: ScoreResultV1,
    candidate_profile: dict,
    evidence_snippets: Optional[list[str]] = None
) -> ScoreResultV1:
    """
    Verify that evidence strings are grounded in actual candidate data.
    
    Checks each evidence string against:
    1. resume_text_excerpt (if available)
    2. evidence_snippets (if provided)
    3. JSON serialization of candidate_profile (fallback)
    
    Unverified evidence is flagged in red_flags (does not change bucket/score).
    
    Args:
        score: The ScoreResultV1 after guardrails applied
        candidate_profile: The candidate profile dict (may include resume_text_excerpt)
        evidence_snippets: Optional list of evidence snippets from CV
        
    Returns:
        ScoreResultV1 with red_flags populated for unverified evidence
    """
    data = score.model_dump()
    red_flags = list(data.get("red_flags") or [])
    
    # Get searchable text sources
    resume_text = candidate_profile.get("resume_text_excerpt", "") or ""
    snippets = evidence_snippets or []
    profile_json = json.dumps(candidate_profile, ensure_ascii=False).lower()
    
    # If no resume text available, add a single flag and skip verification
    if not resume_text.strip():
        red_flags.append("CV text unavailable; evidence could not be verified.")
        data["red_flags"] = red_flags
        return ScoreResultV1.model_validate(data)
    
    # Build combined searchable corpus (lowercase for case-insensitive matching)
    resume_lower = resume_text.lower()
    snippets_lower = [s.lower() for s in snippets]
    
    # Check each evidence string in each reason
    for i, reason in enumerate(data.get("reasons") or []):
        evidence_list = reason.get("evidence") or []
        if isinstance(evidence_list, str):
            evidence_list = [evidence_list]
        
        for ev in evidence_list:
            ev_lower = ev.strip().lower()
            if not ev_lower:
                continue
            
            # Check if evidence appears in any source
            found = False
            
            # 1. Check resume_text_excerpt
            if ev_lower in resume_lower:
                found = True
            
            # 2. Check evidence_snippets
            if not found:
                for snippet in snippets_lower:
                    if ev_lower in snippet or snippet in ev_lower:
                        found = True
                        break
            
            # 3. Check profile JSON (fallback)
            if not found and ev_lower in profile_json:
                found = True
            
            # If not found anywhere, add red flag
            if not found:
                truncated = ev[:80] + "..." if len(ev) > 80 else ev
                flag = f"Unverified evidence in reason #{i+1}: '{truncated}'"
                if flag not in red_flags:  # Avoid duplicates
                    red_flags.append(flag)
                    print(f"Evidence verification: {flag}")
    
    data["red_flags"] = red_flags
    return ScoreResultV1.model_validate(data)


def attach_audit_metadata(score: ScoreResultV1, job_profile_hash: str) -> ScoreResultV1:
    """
    Attach audit metadata to a score result for transparency and demo credibility.
    
    Args:
        score: The ScoreResultV1 after all guardrails and verification
        job_profile_hash: The hash of the job profile used for scoring
        
    Returns:
        ScoreResultV1 with audit metadata populated
    """
    data = score.model_dump()
    data["model_name"] = MODEL_NAME
    data["prompt_version"] = "score_candidate_v1"
    data["schema_version"] = "v1"
    data["scored_at"] = datetime.now().isoformat()
    data["job_profile_hash"] = job_profile_hash
    return ScoreResultV1.model_validate(data)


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
                claim="AI scoring is temporarily unavailable; please review this application manually.",
                evidence=["The system could not generate a verified score for this candidate."]
            )
            score = ScoreResultV1(
                bucket=BucketType.REVIEW,
                overall_score=50,
                confidence=0.2,
                reasons=[fallback_reason],
                missing_info=["Automated assessment unavailable - manual review required"]
            )
            # Apply guardrails to fallback score
            score = apply_score_guardrails(score)
            # Skip evidence verification - we use improvement_areas instead of red_flags now
            score = cleanup_techy_language(score)
            score = attach_audit_metadata(score, job_profile_hash)
            _save_score(cache_path, score, job_profile_hash)
            print(f"Fallback score cached: bucket=REVIEW, score={score.overall_score}")
            return score
    
    # Step 5: Apply guardrails, cleanup language, attach metadata, cache and return
    score = apply_score_guardrails(score)
    # Skip evidence verification - we use improvement_areas instead of red_flags now
    score = cleanup_techy_language(score)
    score = attach_audit_metadata(score, job_profile_hash)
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
