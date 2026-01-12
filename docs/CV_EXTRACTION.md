# CV Extraction System

## Overview

The CV Extraction system is a critical component that bridges uploaded resume files and the AI scoring engine. It extracts text from PDF and DOCX files, normalizes the content, and identifies key evidence snippets that the AI can cite when making scoring decisions.

This document covers the complete CV extraction pipeline, supported formats, text processing algorithms, and integration with the AI scoring system.

---

## Table of Contents

1. [System Purpose](#system-purpose)
2. [Architecture](#architecture)
3. [Supported Formats](#supported-formats)
4. [Text Extraction Pipeline](#text-extraction-pipeline)
5. [Evidence Snippet Selection](#evidence-snippet-selection)
6. [Text Normalization](#text-normalization)
7. [Integration with AI Scoring](#integration-with-ai-scoring)
8. [Error Handling](#error-handling)
9. [Configuration & Limits](#configuration--limits)
10. [Library Dependencies](#library-dependencies)

---

## System Purpose

### Why CV Extraction Matters

The AI scoring system needs access to resume content to:

1. **Verify form claims:** Cross-reference skills/experience stated in the application form
2. **Find additional evidence:** Discover qualifications not mentioned in the form
3. **Cite specific sources:** Provide traceable evidence for scoring decisions
4. **Assess detail level:** Evaluate depth of experience descriptions

### Data Flow

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Resume Upload  │────▶│  Text Extraction │────▶│  AI Scoring     │
│  (PDF/DOCX)     │     │  (cv_extraction) │     │  Engine         │
└─────────────────┘     └────────┬────────┘     └─────────────────┘
                                 │
                    ┌────────────┼────────────┐
                    │            │            │
                    ▼            ▼            ▼
             ┌───────────┐ ┌───────────┐ ┌───────────┐
             │ Full Text │ │ Evidence  │ │ Stored    │
             │ Excerpt   │ │ Snippets  │ │ with      │
             │ (12K max) │ │ (25 max)  │ │ Applicant │
             └───────────┘ └───────────┘ └───────────┘
```

---

## Architecture

### Module Location

`utils/cv_extraction.py`

### Core Functions

| Function | Purpose |
|----------|---------|
| `extract_cv_text(file_path)` | Main entry point - extracts text from resume file |
| `extract_evidence_snippets(text, max_snippets)` | Selects key lines for AI citation |
| `_extract_pdf(file_path)` | PDF-specific extraction |
| `_extract_docx(file_path)` | DOCX-specific extraction |
| `_normalize_text(text)` | Cleans and normalizes extracted text |

### Module Constants

```python
MAX_CHARS = 12000  # Maximum characters to extract from CV
```

---

## Supported Formats

### PDF Files (.pdf)

**Primary Library:** pdfplumber (best quality)
**Fallback Libraries:** PyPDF2, pdfminer.six

```python
def _extract_pdf(file_path: Path) -> str:
    """Extract text from PDF with fallback chain."""
    
    # Try 1: pdfplumber (preferred)
    try:
        import pdfplumber
        with pdfplumber.open(file_path) as pdf:
            text_parts = [page.extract_text() for page in pdf.pages]
        return "\n\n".join(filter(None, text_parts))
    except ImportError:
        pass  # Not installed
    except Exception:
        pass  # Extraction failed
    
    # Try 2: PyPDF2 (fallback)
    try:
        from PyPDF2 import PdfReader
        reader = PdfReader(file_path)
        text_parts = [page.extract_text() for page in reader.pages]
        return "\n\n".join(filter(None, text_parts))
    except ImportError:
        pass
    except Exception:
        pass
    
    # Try 3: pdfminer.six (last resort)
    try:
        from pdfminer.high_level import extract_text
        return extract_text(file_path)
    except ImportError:
        logging.warning("No PDF library available")
        return ""
```

**PDF Extraction Quality Comparison:**

| Library | Quality | Speed | Notes |
|---------|---------|-------|-------|
| pdfplumber | Excellent | Slower | Best for complex layouts |
| PyPDF2 | Good | Fast | May miss some formatting |
| pdfminer.six | Good | Slowest | Most compatible |

---

### DOCX Files (.docx)

**Library:** python-docx

```python
def _extract_docx(file_path: Path) -> str:
    """Extract text from DOCX file."""
    try:
        from docx import Document
        doc = Document(str(file_path))
        paragraphs = [p.text for p in doc.paragraphs if p.text.strip()]
        return "\n\n".join(paragraphs)
    except ImportError:
        logging.warning("python-docx not installed")
        return ""
    except Exception as e:
        logging.warning(f"DOCX extraction failed: {e}")
        return ""
```

**DOCX Extraction Notes:**
- Extracts paragraph text only
- Tables and images are not extracted (text content only)
- Headers/footers may be missed
- Maintains paragraph structure with double newlines

---

### Legacy DOC Files (.doc)

**Status:** Not supported without additional tools

```python
elif suffix == ".doc":
    logging.warning(f"CV extraction: .doc format not supported: {file_path}")
    return ""
```

**Workaround:** Users should convert .doc files to .docx or PDF before uploading.

---

## Text Extraction Pipeline

### Main Entry Point

```python
def extract_cv_text(file_path) -> str:
    """
    Extract text from a resume file (PDF or DOCX).
    
    Args:
        file_path: Path to the resume file (Path object or string)
        
    Returns:
        Extracted text (normalized, truncated to MAX_CHARS), or "" on failure
    """
    # Accept both string and Path
    if isinstance(file_path, str):
        file_path = Path(file_path)
    
    # Validate file exists
    if not file_path or not file_path.exists():
        logging.warning(f"CV extraction: file not found: {file_path}")
        return ""
    
    suffix = file_path.suffix.lower()
    
    try:
        # Route to appropriate extractor
        if suffix == ".pdf":
            text = _extract_pdf(file_path)
        elif suffix == ".docx":
            text = _extract_docx(file_path)
        elif suffix == ".doc":
            logging.warning(f".doc format not supported")
            return ""
        else:
            logging.warning(f"Unsupported format: {suffix}")
            return ""
        
        # Normalize and truncate
        text = _normalize_text(text)
        if len(text) > MAX_CHARS:
            text = text[:MAX_CHARS]
            logging.info(f"CV truncated to {MAX_CHARS} chars")
        
        return text
        
    except Exception as e:
        logging.warning(f"CV extraction failed: {e}")
        return ""
```

### Pipeline Steps

```
┌─────────────────┐
│  File Input     │
│  (PDF/DOCX)     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Format Check   │
│  (.pdf/.docx)   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Library-Based  │
│  Extraction     │
│  (pdfplumber/   │
│   python-docx)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Normalize      │
│  - Line endings │
│  - Whitespace   │
│  - Blank lines  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Truncate       │
│  (max 12K chars)│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Return Text    │
└─────────────────┘
```

---

## Evidence Snippet Selection

### Purpose

Evidence snippets are pre-selected meaningful lines from the CV that the AI can easily cite when making scoring decisions. This serves several purposes:

1. **Reduces prompt size:** Instead of the full 12K chars, AI gets focused 20-25 lines
2. **Improves citation accuracy:** AI can copy-paste exact lines as evidence
3. **Prioritizes relevant content:** Training/certificates ranked higher than generic text

### Selection Algorithm

```python
def extract_evidence_snippets(resume_text: str, max_snippets: int = 25) -> list[str]:
    """
    Extract meaningful evidence snippets from resume text.
    
    Prioritization:
    1. Training/Certificate lines (highest priority)
    2. Experience/Project lines (medium priority)
    3. Other meaningful lines (lowest priority)
    
    Returns:
        List of non-empty lines with length 20-200 characters
    """
```

### Keyword Categories

**Training/Certificate Keywords (Highest Priority):**
```python
TRAINING_KEYWORDS = [
    "certificate", "certification", "certified", "course", "training",
    "datacamp", "coursera", "udemy", "bootcamp", "udacity", "linkedin learning",
    "google certificate", "aws certified", "azure certified", "associate",
    "professional certificate", "completion", "credential"
]
```

**Experience/Project Keywords (Medium Priority):**
```python
EXPERIENCE_KEYWORDS = [
    "experience", "project", "developed", "built", "created", "managed",
    "led", "implemented", "designed", "analyzed", "responsible for",
    "worked on", "contributed", "delivered", "achievement"
]
```

### Selection Process

```python
# Step 1: Split into lines
lines = resume_text.split("\n")

# Step 2: Filter by length (20-200 chars = meaningful lines)
meaningful_lines = [l for l in lines if 20 <= len(l.strip()) <= 200]

# Step 3: Categorize by keywords
training_lines = []   # High priority
experience_lines = [] # Medium priority
other_lines = []      # Low priority

for line in meaningful_lines:
    line_lower = line.lower()
    
    if any(kw in line_lower for kw in TRAINING_KEYWORDS):
        training_lines.append(line)
        # Also grab context (line above/below)
    elif any(kw in line_lower for kw in EXPERIENCE_KEYWORDS):
        experience_lines.append(line)
    else:
        other_lines.append(line)

# Step 4: Build final list with priority ordering
snippets = []
snippets.extend(training_lines[:8])      # Up to 8 training lines
snippets.extend(experience_lines[:10])   # Up to 10 experience lines
snippets.extend(other_lines[:remaining]) # Fill remaining slots

return snippets[:max_snippets]
```

### Example Output

**Input CV Text:**
```
Max Mustermann
Senior Frontend Developer

EXPERIENCE
Senior React Developer at TechCorp (2019-2024)
Led migration of legacy jQuery codebase to React
Implemented CI/CD pipeline with GitHub Actions
Mentored junior developers on TypeScript best practices

EDUCATION
B.Sc. Computer Science, TU Berlin (2015-2019)

CERTIFICATIONS
AWS Certified Solutions Architect Associate
Google Professional Cloud Developer
DataCamp Data Science Certificate
```

**Extracted Snippets:**
```python
[
    "AWS Certified Solutions Architect Associate",
    "Google Professional Cloud Developer",
    "DataCamp Data Science Certificate",
    "Senior React Developer at TechCorp (2019-2024)",
    "Led migration of legacy jQuery codebase to React",
    "Implemented CI/CD pipeline with GitHub Actions",
    "Mentored junior developers on TypeScript best practices",
    "B.Sc. Computer Science, TU Berlin (2015-2019)"
]
```

---

## Text Normalization

### Purpose

Raw extracted text often contains inconsistent formatting. Normalization ensures:
- Consistent line endings
- No excessive whitespace
- Clean input for AI processing

### Implementation

```python
def _normalize_text(text: str) -> str:
    """Normalize extracted text for cleaner AI input."""
    if not text:
        return ""
    
    # Step 1: Normalize line endings
    text = text.replace("\r\n", "\n")  # Windows → Unix
    text = text.replace("\r", "\n")     # Old Mac → Unix
    
    # Step 2: Collapse multiple spaces (preserve single spaces)
    text = re.sub(r"[ \t]+", " ", text)
    
    # Step 3: Collapse multiple blank lines to max 2
    text = re.sub(r"\n{3,}", "\n\n", text)
    
    # Step 4: Strip whitespace from each line
    lines = [line.strip() for line in text.split("\n")]
    text = "\n".join(lines)
    
    # Step 5: Strip overall leading/trailing whitespace
    text = text.strip()
    
    return text
```

### Before/After Example

**Before Normalization:**
```
Max Mustermann   

   Senior    Developer   


   EXPERIENCE   

  TechCorp   (2019-2024)   
```

**After Normalization:**
```
Max Mustermann

Senior Developer

EXPERIENCE

TechCorp (2019-2024)
```

---

## Integration with AI Scoring

### When CV Extraction is Called

1. **Application Submission (`/api/jobs/{job_id}/apply`):**
   ```python
   from utils.cv_extraction import extract_cv_text, extract_evidence_snippets
   
   resume_text = extract_cv_text(file_path)
   if resume_text:
       evidence_snippets = extract_evidence_snippets(resume_text, max_snippets=25)
   ```

2. **Rescore Request (`/api/jobs/{job_id}/applicants/{applicant_id}/rescore`):**
   ```python
   resume_text = extract_cv_text(str(resume_path)) or ""
   if resume_text:
       evidence_snippets = extract_evidence_snippets(resume_text, max_snippets=25)
   ```

### Data Stored with Applicant

```python
applicant_data = {
    # ... other fields ...
    "cvEvidenceSnippets": evidence_snippets,       # List of 25 key lines
    "resumeTextExcerpt": resume_text[:12000],      # Full text (truncated)
}
```

### How AI Uses the Data

**In Candidate Profile (sent to AI):**
```python
candidate_profile = {
    "name": "Max Mustermann",
    "skills": ["React", "TypeScript"],
    # ... other form fields ...
    "resume_text_excerpt": resume_text[:12000]  # Full CV text
}
```

**In Prompt (evidence snippets):**
```markdown
## Evidence Snippets
- AWS Certified Solutions Architect Associate
- Senior React Developer at TechCorp (2019-2024)
- Led migration of legacy jQuery codebase to React
...
```

### AI Citation Examples

The AI uses extracted text to cite evidence:

```json
{
  "claim": "Candidate has 5+ years React experience",
  "evidence": [
    "CV: 'Senior React Developer at TechCorp (2019-2024)'"
  ]
}
```

```json
{
  "claim": "Candidate has AWS certification",
  "evidence": [
    "CV: 'AWS Certified Solutions Architect Associate'"
  ]
}
```

---

## Error Handling

### Graceful Degradation

The CV extraction system is designed to never crash the application:

```python
try:
    resume_text = extract_cv_text(file_path)
    if resume_text:
        evidence_snippets = extract_evidence_snippets(resume_text)
    else:
        # Log warning, continue without CV data
        logging.warning(f"CV extraction returned empty for: {file_path}")
except Exception as e:
    logging.warning(f"CV extraction failed: {e}")
    resume_text = ""
    evidence_snippets = []
```

### Error Scenarios

| Scenario | Handling | Impact |
|----------|----------|--------|
| File not found | Return `""`, log warning | AI scores without CV data |
| Unsupported format | Return `""`, log warning | AI scores without CV data |
| Library not installed | Try fallback, then return `""` | Reduced extraction quality |
| Corrupted file | Return `""`, log warning | AI scores without CV data |
| Extraction exception | Catch, return `""` | AI scores without CV data |

### Logging

All extraction issues are logged:

```python
logging.warning(f"CV extraction: file not found: {file_path}")
logging.warning(f"CV extraction: .doc format not supported: {file_path}")
logging.warning(f"CV extraction failed for {file_path}: {error}")
logging.info(f"CV extraction: truncated to {MAX_CHARS} chars")
logging.info(f"Extracted {len(resume_text)} chars from resume")
logging.info(f"Extracted {len(evidence_snippets)} evidence snippets")
```

---

## Configuration & Limits

### Hard Limits

| Limit | Value | Reason |
|-------|-------|--------|
| Max CV text | 12,000 chars | Fits in AI context window |
| Max evidence snippets | 25 items | Balance between detail and prompt size |
| Snippet length | 20-200 chars | Filter out headers/single words |
| Training snippets | Up to 8 | Prioritize certifications |
| Experience snippets | Up to 10 | Prioritize work history |

### Tuning Recommendations

**For longer CVs:**
- Increase `MAX_CHARS` if AI context allows
- Increase `max_snippets` for more evidence options

**For technical roles:**
- Add domain-specific keywords to `TRAINING_KEYWORDS`
- Example: `"kubernetes", "terraform", "docker"`

**For management roles:**
- Add leadership keywords to `EXPERIENCE_KEYWORDS`
- Example: `"promoted", "p&l", "budget"`

---

## Library Dependencies

### Required in requirements.txt

```
# CV Extraction
python-docx>=1.1.0    # DOCX extraction
pdfplumber>=0.10.0    # PDF extraction (primary)
PyPDF2>=3.0.0         # PDF extraction (fallback)
```

### Optional Dependencies

```
pdfminer.six          # PDF extraction (last resort fallback)
```

### Installation Check

```python
# Check if libraries are available
try:
    import pdfplumber
    print("pdfplumber available")
except ImportError:
    print("pdfplumber not installed")

try:
    import docx
    print("python-docx available")
except ImportError:
    print("python-docx not installed")
```

---

## Performance Characteristics

### Typical Extraction Times

| File Type | File Size | Time |
|-----------|-----------|------|
| PDF (1 page) | ~50 KB | 0.2-0.5s |
| PDF (5 pages) | ~200 KB | 0.5-1.5s |
| DOCX (3 pages) | ~30 KB | 0.1-0.3s |

### Memory Usage

- pdfplumber loads entire PDF into memory
- For very large PDFs (>20 pages), consider page-by-page extraction
- DOCX extraction is generally lighter on memory

---

## Related Documentation

- [AI Scoring System](./AI_SCORING_SYSTEM.md)
- [Backend API Reference](./BACKEND_API.md)
- [Data Models & Schemas](./DATA_MODELS.md)
- [Architecture Overview](./ARCHITECTURE.md)

---

*Last Updated: January 2026*
