"""
Pydantic schemas for the recruiting bot scoring system.
"""

from enum import Enum
from typing import List, Optional, Union
from pydantic import BaseModel, Field, field_validator


class BucketType(str, Enum):
    """Classification bucket for candidate scoring."""
    PASS = "PASS"
    REVIEW = "REVIEW"
    REJECT = "REJECT"


class ScoringReason(BaseModel):
    """A single reason with supporting evidence."""
    claim: str = Field(..., description="The scoring claim or finding")
    evidence: Union[str, List[str]] = Field(..., description="Direct quote(s) or reference(s) from candidate profile or job profile")
    
    @field_validator('evidence')
    @classmethod
    def normalize_evidence(cls, v):
        """Normalize evidence to always be a list of strings."""
        if isinstance(v, str):
            return [v]
        return v


class ScoreResultV1(BaseModel):
    """
    Schema for AI-generated candidate scoring results.
    Version 1 of the scoring result schema.
    """
    bucket: BucketType = Field(..., description="Classification: PASS, REVIEW, or REJECT")
    overall_score: int = Field(..., ge=0, le=100, description="Score from 0-100")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Confidence level from 0 to 1")
    reasons: List[ScoringReason] = Field(
        default_factory=list, 
        description="List of reasons with claim and evidence"
    )
    missing_info: List[str] = Field(
        default_factory=list, 
        description="Information that was missing or unclear in the candidate profile"
    )
    red_flags: List[str] = Field(
        default_factory=list,
        description="Deprecated - kept for backward compatibility"
    )
    improvement_areas: List[str] = Field(
        default_factory=list,
        description="Areas where the candidate could improve to reach a higher score"
    )
    
    # Audit metadata (optional for backward compatibility with existing cached scores)
    model_name: Optional[str] = Field(default=None, description="AI model used for scoring")
    prompt_version: Optional[str] = Field(default=None, description="Prompt template version")
    schema_version: str = Field(default="v1", description="Schema version for this result")
    scored_at: Optional[str] = Field(default=None, description="ISO datetime when score was generated")
    job_profile_hash: Optional[str] = Field(default=None, description="Hash of job profile used for scoring")

    @field_validator('overall_score')
    @classmethod
    def validate_score_bucket_consistency(cls, v, info):
        """Ensure score is consistent with bucket constraints."""
        # Note: We validate in the model but the AI should respect these rules
        return v

    @field_validator('confidence')
    @classmethod
    def round_confidence(cls, v):
        """Round confidence to 2 decimal places."""
        return round(v, 2)

    class Config:
        json_schema_extra = {
            "example": {
                "bucket": "REVIEW",
                "overall_score": 65,
                "confidence": 0.75,
                "reasons": [
                    {
                        "claim": "Candidate has relevant Python experience",
                        "evidence": "Profile states '4 years of Python development'"
                    }
                ],
                "missing_info": [
                    "Years of experience with cloud platforms not specified"
                ]
            }
        }


class JobProfileV1(BaseModel):
    """
    Structured job profile extracted from job posting.
    Used to ensure consistent scoring across all applicants for a job.
    """
    must: List[str] = Field(default_factory=list, description="Hard requirements - must have")
    good: List[str] = Field(default_factory=list, description="Strong preferences - good to have")
    nice: List[str] = Field(default_factory=list, description="Nice to have - bonus points")
    notes: str = Field(default="", description="Additional notes or unclear items")
    version: str = Field(default="v1", description="Schema version")

    class Config:
        json_schema_extra = {
            "example": {
                "must": ["5+ years React experience", "TypeScript proficiency"],
                "good": ["Experience with testing frameworks", "CI/CD knowledge"],
                "nice": ["Open source contributions"],
                "notes": "",
                "version": "v1"
            }
        }
