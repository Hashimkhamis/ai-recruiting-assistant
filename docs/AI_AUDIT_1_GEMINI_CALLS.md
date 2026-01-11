# AI Audit 1: Gemini Call Sites & Configuration

## Summary

- **Total Gemini call sites**: 2 modules with `_call_gemini()` functions
- **Model used**: `gemini-2.0-flash` (both modules)
- **API key**: `GOOGLE_API_KEY` environment variable

---

## Call Site 1: Candidate Scoring

### Location
- **File**: `utils/ai_scoring.py`
- **Function**: `_call_gemini(prompt: str) -> str`
- **Called by**: `score_candidate()` (lines 206, 217, 222)

### Configuration
```python
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,
    "top_p": 0.95,
    "max_output_tokens": 2048,
}
```

### API Key Loading
```python
genai.configure(api_key=os.environ.get("GOOGLE_API_KEY", ""))
```
- Loaded once at module import (line 21)
- Falls back to empty string if not set (will fail at runtime)

### Core Call Implementation
```python
def _call_gemini(prompt: str) -> str:
    """Call Gemini API and return the response text."""
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text
```

### Input Sent
- **Prompt template**: `prompts/score_candidate_v1.md`
- **Injected variables**:
  - `{{JOB_PROFILE}}` → JSON-serialized job profile dict (must/good/nice/notes)
  - `{{CANDIDATE_PROFILE}}` → JSON-serialized candidate dict
  - `{{EVIDENCE_SNIPPETS}}` → Optional bullet list (conditional block)

### Expected Output
- **Format**: Raw JSON (may be wrapped in markdown code blocks)
- **Schema**: `ScoreResultV1`
  - `bucket`: "PASS" | "REVIEW" | "REJECT"
  - `overall_score`: int 0-100
  - `confidence`: float 0.0-1.0
  - `reasons`: array of {claim, evidence}
  - `missing_info`: array of strings

### Call Flow
1. `score_candidate()` builds prompt via `_build_prompt()`
2. Calls `_call_gemini(prompt)`
3. Parses response via `_extract_json_from_response()`
4. Validates via `ScoreResultV1.model_validate()`
5. On failure: retry with fix prompt, then fallback to REVIEW bucket

---

## Call Site 2: Job Profile Analysis

### Location
- **File**: `utils/job_analysis.py`
- **Function**: `_call_gemini(prompt: str) -> str`
- **Called by**: `analyze_job_profile()` (lines 105, 114)

### Configuration
```python
MODEL_NAME = "gemini-2.0-flash"
GENERATION_CONFIG = {
    "temperature": 0.1,
    "top_p": 0.95,
    "max_output_tokens": 1024,  # Lower than scoring
}
```

### API Key Loading
```python
genai.configure(api_key=os.environ.get("GOOGLE_API_KEY", ""))
```
- Same pattern as ai_scoring.py (line 20)

### Core Call Implementation
```python
def _call_gemini(prompt: str) -> str:
    """Call Gemini API and return response text."""
    model = genai.GenerativeModel(
        model_name=MODEL_NAME,
        generation_config=GENERATION_CONFIG
    )
    response = model.generate_content(prompt)
    return response.text
```

### Input Sent
- **Prompt template**: `prompts/analyze_job_v1.md`
- **Injected variables**:
  - `{{JOB_TEXT}}` → Full job posting text (title, dept, location, description, requirements)

### Expected Output
- **Format**: Raw JSON (may be wrapped in markdown code blocks)
- **Schema**: `JobProfileV1`
  - `must`: array of strings (hard requirements)
  - `good`: array of strings (preferences)
  - `nice`: array of strings (bonuses)
  - `notes`: string
  - `version`: "v1"

### Call Flow
1. `analyze_job_profile()` builds prompt via `_build_job_analysis_prompt()`
2. Calls `_call_gemini(prompt)`
3. Parses response via `_extract_json_from_response()`
4. Validates via `JobProfileV1.model_validate()`
5. On failure: retry with fix prompt, then fallback to empty profile

---

## Callers (Backend Integration)

### `backend/main.py` → `create_job()` (line 239)
- Calls `analyze_job_profile(full_job_text)`
- Stores result in `job["jobProfile"]` and `job["jobProfileHash"]`

### `backend/main.py` → `update_job()` (line 295)
- Calls `analyze_job_profile(full_job_text)`
- Re-generates profile on job update

### `backend/main.py` → `score_applicant()` (line 582)
- Calls `score_candidate(job_id, candidate_id, job_profile, job_profile_hash, candidate_profile)`
- Also may call `analyze_job_profile()` for legacy jobs (line 542)

---

## Configuration Comparison

| Setting | ai_scoring.py | job_analysis.py |
|---------|---------------|-----------------|
| Model | gemini-2.0-flash | gemini-2.0-flash |
| Temperature | 0.1 | 0.1 |
| Top P | 0.95 | 0.95 |
| Max Tokens | 2048 | 1024 |

---

## Key Observations

1. **Duplicate `_call_gemini()`**: Both modules define their own identical function
2. **Duplicate config**: `genai.configure()` called twice (once per module import)
3. **Low temperature (0.1)**: Deterministic outputs for consistent scoring
4. **No streaming**: Uses synchronous `generate_content()`
5. **No safety settings**: Uses Gemini defaults
6. **No retry on API errors**: Only retries on JSON parse/validation failures

---

## Prompt Templates

| Template | Location | Purpose |
|----------|----------|---------|
| `score_candidate_v1.md` | `prompts/` | Candidate scoring with structured job profile |
| `analyze_job_v1.md` | `prompts/` | Job requirement extraction |

---

## Error Handling

### ai_scoring.py
- Catches `json.JSONDecodeError` and `ValidationError`
- Retries once with fix prompt
- Falls back to REVIEW bucket with confidence=0.2

### job_analysis.py
- Catches `json.JSONDecodeError` and generic `Exception`
- Retries once with fix prompt
- Falls back to empty `JobProfileV1`
