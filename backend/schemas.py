from pydantic import BaseModel
from typing import List, Optional

class Mode1AnalysisResponse(BaseModel):
    transcript: str
    feedback: str  # Markdown formatted feedback from LLM
    filler_word_count: int
    duration_seconds: float

class HealthCheckResponse(BaseModel):
    status: str
    service: str

# Mode 2 Response Schema
class Mode2AnalysisResponse(BaseModel):
    transcript: str
    feedback: str
    body_language_score: float
    overall_score: float

# Mode 3 Schemas
class VectorStats(BaseModel):
    face_detected_percentage: float
    avg_head_rotation_y: float
    movement_score: float

from pydantic import Field, model_validator
class BodyStats(BaseModel):
    """Full body language statistics per utama.txt architecture"""
    schema_version: int = Field(default=2, alias="version")
    no_face_detected: bool = False
    
    # Eye contact
    eye_contact_percent: Optional[float] = Field(default=None, ge=0.0, le=1.0)
    avg_head_rotation_y: Optional[float] = Field(default=0.0)
    
    # Gesture metrics
    gesture_intensity: Optional[float] = Field(default=None, ge=0.0, le=1.0)
    gesture_symmetry_score: Optional[int] = Field(default=None, ge=0, le=100)
    
    # Posture metrics
    posture_stability_score: Optional[int] = Field(default=None, ge=0, le=100)
    body_openness_score: Optional[int] = Field(default=None, ge=0, le=100)
    
    # Nervousness indicator
    face_touch_count: Optional[int] = Field(default=0, ge=0)

    model_config = {"populate_by_name": True}

    @model_validator(mode="after")
    def validate_no_face(self):
        if self.no_face_detected:
            # If no face is detected, body metrics should be None
            self.eye_contact_percent = None
            self.gesture_intensity = None
            self.gesture_symmetry_score = None
            self.posture_stability_score = None
            self.body_openness_score = None
        return self


# Auth Schemas
class UserBase(BaseModel):
    username: str

class UserCreate(UserBase):
    email: str
    password: str

class User(UserBase):
    id: int
    class Config:
        orm_mode = True

class Token(BaseModel):
    access_token: str
    token_type: str
    record: Optional[dict] = None


# Session Handling Schemas
from enum import Enum
class SessionMode(str, Enum):
    PRACTICE = "practice"
    LIVE = "live"

class SessionRequest(BaseModel):
    mode: SessionMode
    metadata: dict

class TokenData(BaseModel):
    username: Optional[str] = None

class UserUpdate(BaseModel):
    name: Optional[str] = None
    # Email update might be restricted, but let's include it
    email: Optional[str] = None

class PasswordChange(BaseModel):
    old_password: str
    new_password: str
    new_password_confirm: str
