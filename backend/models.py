from sqlalchemy import Column, Integer, String, Float, Text, JSON, DateTime, Boolean
from sqlalchemy.sql import func
from database import Base

class Session(Base):
    __tablename__ = "sessions"

    id = Column(Integer, primary_key=True, index=True)
    mode = Column(String, index=True) # "mode1", "mode2"
    
    # Metadata
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    duration_seconds = Column(Float, default=0.0)
    title = Column(String, nullable=True) # Generated title (e.g. "Public Speaking #1")
    
    # Content
    audio_path = Column(String, nullable=True) # Local path or blob storage key
    transcript = Column(Text, nullable=True)
    
    # Analysis
    feedback = Column(Text, nullable=True) # Full LLM feedback (Markdown)
    stats = Column(JSON, nullable=True) # JSONB for flexible metrics (WPM, Face stats, etc.)
    
    # Mode 2 Scores (Optional, could be in JSON but specific columns are faster for agg)
    overall_score = Column(Float, nullable=True)
    body_language_score = Column(Float, nullable=True)
    
    # User context
    user_id = Column(String, nullable=True) # PocketBase ID is string
    # user_id = Column(String, default="local_user") # OLD


class Notification(Base):
    __tablename__ = "notifications"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(String, nullable=False, index=True)
    type = Column(String, nullable=False)  # 'session_complete', 'achievement', 'tip', 'reminder'
    title = Column(String, nullable=False)
    message = Column(Text, nullable=False)
    icon = Column(String, nullable=True)  # emoji or icon name
    is_read = Column(Boolean, default=False, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)
    meta_data = Column(JSON, nullable=True)  # FIXED: metadata is reserved word

