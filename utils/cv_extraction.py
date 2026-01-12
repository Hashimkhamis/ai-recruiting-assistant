"""
CV Text Extraction Utility

Extracts text from PDF and DOCX resume files for AI scoring.
"""

import logging
import re
from pathlib import Path
from typing import Optional

# Maximum characters to extract (hard limit)
MAX_CHARS = 12000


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
    
    if not file_path or not file_path.exists():
        logging.warning(f"CV extraction: file not found: {file_path}")
        return ""
    
    suffix = file_path.suffix.lower()
    
    try:
        if suffix == ".pdf":
            text = _extract_pdf(file_path)
        elif suffix == ".docx":
            text = _extract_docx(file_path)
        elif suffix == ".doc":
            # Legacy .doc format not supported without additional tools
            logging.warning(f"CV extraction: .doc format not supported: {file_path}")
            return ""
        else:
            logging.warning(f"CV extraction: unsupported format: {suffix}")
            return ""
        
        # Normalize and truncate
        text = _normalize_text(text)
        if len(text) > MAX_CHARS:
            text = text[:MAX_CHARS]
            logging.info(f"CV extraction: truncated to {MAX_CHARS} chars")
        
        return text
        
    except Exception as e:
        logging.warning(f"CV extraction failed for {file_path}: {e}")
        return ""


def _extract_pdf(file_path: Path) -> str:
    """Extract text from PDF, trying pdfplumber first, then PyPDF2."""
    
    # Try pdfplumber (preferred - better text extraction)
    try:
        import pdfplumber
        text_parts = []
        with pdfplumber.open(file_path) as pdf:
            for page in pdf.pages:
                page_text = page.extract_text()
                if page_text:
                    text_parts.append(page_text)
        return "\n\n".join(text_parts)
    except ImportError:
        pass  # pdfplumber not installed, try fallback
    except Exception as e:
        logging.warning(f"pdfplumber extraction failed: {e}, trying fallback")
    
    # Fallback to PyPDF2
    try:
        from PyPDF2 import PdfReader
        reader = PdfReader(file_path)
        text_parts = []
        for page in reader.pages:
            page_text = page.extract_text()
            if page_text:
                text_parts.append(page_text)
        return "\n\n".join(text_parts)
    except ImportError:
        pass  # PyPDF2 not installed, try fallback
    except Exception as e:
        logging.warning(f"PyPDF2 extraction failed: {e}, trying fallback")
    
    # Final fallback: pdfminer.six
    try:
        from pdfminer.high_level import extract_text
        return extract_text(file_path)
    except ImportError:
        logging.warning("No PDF extraction library available (pdfplumber, PyPDF2, or pdfminer)")
        return ""
    except Exception as e:
        logging.warning(f"pdfminer extraction failed: {e}")
        return ""


def _extract_docx(file_path: Path) -> str:
    """Extract text from DOCX file."""
    try:
        from docx import Document
        doc = Document(str(file_path))
        paragraphs = [p.text for p in doc.paragraphs if p.text.strip()]
        return "\n\n".join(paragraphs)
    except ImportError:
        logging.warning("python-docx not installed, cannot extract DOCX")
        return ""
    except Exception as e:
        logging.warning(f"DOCX extraction failed: {e}")
        return ""


def _normalize_text(text: str) -> str:
    """Normalize extracted text for cleaner AI input."""
    if not text:
        return ""
    
    # Replace Windows line endings
    text = text.replace("\r\n", "\n")
    text = text.replace("\r", "\n")
    
    # Collapse multiple spaces (but preserve single spaces)
    text = re.sub(r"[ \t]+", " ", text)
    
    # Collapse multiple blank lines to max 2
    text = re.sub(r"\n{3,}", "\n\n", text)
    
    # Strip leading/trailing whitespace from each line
    lines = [line.strip() for line in text.split("\n")]
    text = "\n".join(lines)
    
    # Strip overall
    text = text.strip()
    
    return text


def extract_evidence_snippets(resume_text: str, max_snippets: int = 25) -> list[str]:
    """
    Extract meaningful evidence snippets from resume text.
    
    These snippets can be used by the AI to cite specific resume content.
    Prioritizes certificate/training lines, then experience/project lines.
    
    Args:
        resume_text: The full extracted resume text
        max_snippets: Maximum number of snippets to return
        
    Returns:
        List of non-empty lines with length 20-200 characters
    """
    if not resume_text:
        return []
    
    # Keywords for high-priority lines (certificates, training, courses)
    TRAINING_KEYWORDS = [
        "certificate", "certification", "certified", "course", "training",
        "datacamp", "coursera", "udemy", "bootcamp", "udacity", "linkedin learning",
        "google certificate", "aws certified", "azure certified", "associate",
        "professional certificate", "completion", "credential"
    ]
    
    # Keywords for experience/project lines
    EXPERIENCE_KEYWORDS = [
        "experience", "project", "developed", "built", "created", "managed",
        "led", "implemented", "designed", "analyzed", "responsible for",
        "worked on", "contributed", "delivered", "achievement"
    ]
    
    lines = resume_text.split("\n")
    
    # Categorize lines
    training_lines = []  # High priority
    experience_lines = []  # Medium priority  
    other_lines = []  # Low priority
    
    for i, line in enumerate(lines):
        line = line.strip()
        # Keep lines that are meaningful (20-200 chars)
        if not (20 <= len(line) <= 200):
            continue
            
        line_lower = line.lower()
        
        # Check for training/certificate keywords
        is_training = any(kw in line_lower for kw in TRAINING_KEYWORDS)
        
        # Check for experience keywords
        is_experience = any(kw in line_lower for kw in EXPERIENCE_KEYWORDS)
        
        if is_training:
            training_lines.append(line)
            # Also include nearby context lines (1 above, 1 below) if they're meaningful
            if i > 0:
                prev_line = lines[i-1].strip()
                if 20 <= len(prev_line) <= 200 and prev_line not in training_lines:
                    training_lines.append(prev_line)
            if i < len(lines) - 1:
                next_line = lines[i+1].strip()
                if 20 <= len(next_line) <= 200 and next_line not in training_lines:
                    training_lines.append(next_line)
        elif is_experience:
            experience_lines.append(line)
        else:
            other_lines.append(line)
    
    # Deduplicate while preserving order
    seen = set()
    def dedupe(lst):
        result = []
        for item in lst:
            if item not in seen:
                seen.add(item)
                result.append(item)
        return result
    
    training_lines = dedupe(training_lines)
    experience_lines = dedupe(experience_lines)
    other_lines = dedupe(other_lines)
    
    # Build final list: training first, then experience, then other
    snippets = []
    
    # Add training lines (up to 8)
    snippets.extend(training_lines[:8])
    
    # Add experience lines (up to 10)
    remaining = max_snippets - len(snippets)
    snippets.extend(experience_lines[:min(10, remaining)])
    
    # Fill remaining with other lines
    remaining = max_snippets - len(snippets)
    snippets.extend(other_lines[:remaining])
    
    return snippets[:max_snippets]
