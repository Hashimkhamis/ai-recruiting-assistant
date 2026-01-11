# AI Audit 2: Prompts, Placeholders & Schemas

## Summary

- **Prompt files**: 2 (`analyze_job_v1.md`, `score_candidate_v1.md`)
- **Pydantic schemas**: 4 (`BucketType`, `ScoringReason`, `ScoreResultV1`, `JobProfileV1`)
- **Key validator**: Evidence normalized from string → list

---

## Prompt 1: Job Profile Analysis

### File
`prompts/analyze_job_v1.md`

### Purpose
Extracts structured requirements from a job posting text, categorizing them into must/good/nice tiers for consistent candidate scoring.

### Placeholders

| Placeholder | Description |
|-------------|-------------|
| `{{JOB_TEXT}}` | Full job posting text (title, department, location, description, requirements) |

### Required Output Shape
```json
{
  "must": ["string"],
  "good": ["string"],
  "nice": ["string"],
  "notes": "string",
  "version": "v1"
}
```

### Key Rules
- **DO NOT invent** requirements not present in text
- "required" / "must have" → `must`
- "preferred" / "ideally" → `good`
- "bonus" / "nice to have" → `nice`
- When in doubt → `good` (not `must`)
- Keep items concise (one line each)
- Unclear items → `notes`

---

## Prompt 2: Candidate Scoring

### File
`prompts/score_candidate_v1.md`

### Purpose
Scores a candidate against a structured JobProfile, producing a bucket classification (PASS/REVIEW/REJECT) with evidence-backed reasons.

### Placeholders

| Placeholder | Description |
|-------------|-------------|
| `{{JOB_PROFILE}}` | JSON-serialized JobProfileV1 (must/good/nice/notes) |
| `{{CANDIDATE_PROFILE}}` | JSON-serialized candidate data (name, experience, skills, etc.) |
| `{{#EVIDENCE_SNIPPETS}}...{{/EVIDENCE_SNIPPETS}}` | Conditional block for additional evidence (optional) |

### Required Output Shape
```json
{
  "bucket": "PASS" | "REVIEW" | "REJECT",
  "overall_score": 0-100,
  "confidence": 0.0-1.0,
  "reasons": [
    { "claim": "string", "evidence": "string | [strings]" }
  ],
  "missing_info": ["string"]
}
```

### Key Rules

#### Bucket Assignment
| Bucket | Criteria |
|--------|----------|
| PASS | Candidate clearly meets ALL `must` requirements with evidence |
| REVIEW | Any `must` unclear, missing info, or needs human judgment |
| REJECT | Candidate definitively fails a `must` requirement |

#### Score Ranges
| Bucket | Score Range |
|--------|-------------|
| PASS | 70-100 |
| REVIEW | 40-69 |
| REJECT | 0-39 |

#### Confidence Levels
| Level | Range | Meaning |
|-------|-------|---------|
| High | 0.8-1.0 | Clear evidence for all claims |
| Medium | 0.5-0.79 | Some inference required |
| Low | 0.0-0.49 | Significant uncertainty |

#### Critical Rules
1. **DO NOT invent facts** - only use explicitly stated information
2. **Every reason must cite evidence** - quote or reference source text
3. **Missing info is NOT a pass** - put in `missing_info` array
4. **Be specific** - no vague claims like "seems qualified"
5. **Conservative scoring** - lean toward REVIEW when uncertain

#### Conservative Scoring Guidelines
- Missing/unverifiable `must` → REVIEW (not PASS)
- Partial matches on `must` → REVIEW
- Clear skill gaps on `must` → REJECT
- Ambiguous experience → REVIEW
- `good`/`nice` items cannot override missing `must`

---

## Pydantic Schemas

### Location
`utils/schemas.py`

---

### BucketType (Enum)

```
PASS   - Candidate meets requirements
REVIEW - Needs human review
REJECT - Does not meet requirements
```

---

### ScoringReason (BaseModel)

| Field | Type | Description |
|-------|------|-------------|
| `claim` | `str` | The scoring finding |
| `evidence` | `Union[str, List[str]]` | Quote(s) from candidate/job profile |

**Validator**: `normalize_evidence` - converts string → list for consistency

---

### ScoreResultV1 (BaseModel)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `bucket` | `BucketType` | PASS/REVIEW/REJECT | Classification bucket |
| `overall_score` | `int` | 0-100 | Numeric score |
| `confidence` | `float` | 0.0-1.0 | AI confidence level |
| `reasons` | `List[ScoringReason]` | (optional empty) | Evidence-backed reasons |
| `missing_info` | `List[str]` | (optional empty) | Missing information |

**Validators**:
- `round_confidence` - rounds to 2 decimal places

---

### JobProfileV1 (BaseModel)

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `must` | `List[str]` | `[]` | Hard requirements |
| `good` | `List[str]` | `[]` | Strong preferences |
| `nice` | `List[str]` | `[]` | Bonus items |
| `notes` | `str` | `""` | Additional notes |
| `version` | `str` | `"v1"` | Schema version |

---

## Normalizers & Validators

### Evidence Normalization

**Location**: `ScoringReason.normalize_evidence`

**Behavior**: 
- Input: `"single string"` → Output: `["single string"]`
- Input: `["a", "b"]` → Output: `["a", "b"]` (unchanged)

**Purpose**: Ensures frontend always receives evidence as array, regardless of how AI outputs it.

```python
@field_validator('evidence')
@classmethod
def normalize_evidence(cls, v):
    if isinstance(v, str):
        return [v]
    return v
```

### Confidence Rounding

**Location**: `ScoreResultV1.round_confidence`

**Behavior**: Rounds confidence to 2 decimal places

```python
@field_validator('confidence')
@classmethod
def round_confidence(cls, v):
    return round(v, 2)
```

### Score Constraints

**Location**: `ScoreResultV1.overall_score` field definition

**Behavior**: Pydantic enforces `ge=0, le=100`

---

## Prompt ↔ Schema Mapping

| Prompt Output | Validated By |
|---------------|--------------|
| `analyze_job_v1.md` → JSON | `JobProfileV1.model_validate()` |
| `score_candidate_v1.md` → JSON | `ScoreResultV1.model_validate()` |

---

## Fix Prompts (Retry Logic)

Both modules have inline fix prompts for invalid JSON:

### ai_scoring.py fix prompt
- Reminds AI of schema: bucket, overall_score, confidence, reasons, missing_info
- Requests corrected JSON only

### job_analysis.py fix prompt  
- Reminds AI of schema: must, good, nice, notes, version
- Requests corrected JSON only
