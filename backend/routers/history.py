from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.future import select
from sqlalchemy import func
from typing import List
from database import get_db
from models import Session
# We need a proper Pydantic schema for the response, let's define a simple one inline or import
from pydantic import BaseModel
from datetime import datetime
from routers.auth import get_current_user

router = APIRouter(prefix="/api/history", tags=["History"])

class SessionHistoryItem(BaseModel):
    id: int
    mode: str
    created_at: datetime
    duration_seconds: float
    overall_score: float | None
    transcript: str | None
    feedback: str | None
    stats: dict | None

    
    class Config:
        orm_mode = True

class SessionListItem(BaseModel):
    """Lightweight model for history list (no large text fields)."""
    id: int
    mode: str
    created_at: datetime
    overall_score: float | None
    # stats included for quick metrics display
    stats: dict | None
    
    class Config:
        orm_mode = True

@router.get("/list", response_model=List[SessionListItem])
async def get_history_list(
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Get lightweight history list for fast loading.
    Excludes large text fields: transcript, feedback.
    """
    user_id = current_user["user_id"]
    result = await db.execute(
        select(
            Session.id,
            Session.mode,
            Session.created_at,
            Session.overall_score,
            Session.stats
        ).where(Session.user_id == user_id).order_by(Session.created_at.desc())
    )
    rows = result.all()
    return [
        {
            "id": row.id,
            "mode": row.mode,
            "created_at": row.created_at,
            "overall_score": row.overall_score,
            "stats": row.stats
        }
        for row in rows
    ]

@router.get("/", response_model=List[SessionHistoryItem])
async def get_history(
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    user_id = current_user["user_id"]
    result = await db.execute(select(Session).where(Session.user_id == user_id).order_by(Session.created_at.desc()))
    sessions = result.scalars().all()
    return sessions

@router.get("/stats")
async def get_history_stats(
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Get enhanced stats for dashboard with per-mode breakdown.
    """
    try:
        user_id = current_user["user_id"]
        
        # Fetch all sessions for detailed calculations
        result = await db.execute(
            select(Session)
            .where(Session.user_id == user_id)
            .order_by(Session.created_at.desc())
        )
        sessions = result.scalars().all()
        
        # Separate by mode
        mode1_sessions = [s for s in sessions if s.mode == "mode1"]
        mode2_sessions = [s for s in sessions if s.mode == "mode2"]
        
        # Mode 1 detailed stats
        mode1_count = len(mode1_sessions)
        mode1_scores = [s.overall_score for s in mode1_sessions if s.overall_score is not None]
        mode1_avg_score = sum(mode1_scores) / len(mode1_scores) if mode1_scores else 0.0
        mode1_last_score = mode1_scores[0] if mode1_scores else None
        
        # Mode 2 detailed stats
        mode2_count = len(mode2_sessions)
        mode2_scores = [s.overall_score for s in mode2_sessions if s.overall_score is not None]
        mode2_avg_score = sum(mode2_scores) / len(mode2_scores) if mode2_scores else 0.0
        mode2_last_score = mode2_scores[0] if mode2_scores else None
        
        # Total sessions
        total_count = len(sessions)
        
        return {
            "total_sessions": total_count,
            "mode1_count": mode1_count,
            "mode2_count": mode2_count,
            "mode1_avg_score": round(mode1_avg_score, 1),
            "mode2_avg_score": round(mode2_avg_score, 1),
            "mode1_last_score": round(mode1_last_score, 1) if mode1_last_score else None,
            "mode2_last_score": round(mode2_last_score, 1) if mode2_last_score else None,
            "mode2_avg_wpm": 120.0,  # Placeholder for compatibility
            "status": "ok"
        }
    except Exception as e:
        print(f"Error calculating stats: {e}")
        return {
            "total_sessions": 0,
            "mode1_count": 0,
            "mode2_count": 0,
            "mode1_avg_score": 0.0,
            "mode2_avg_score": 0.0,
            "mode1_last_score": None,
            "mode2_last_score": None,
            "mode2_avg_wpm": 0.0,
            "status": "error",
            "detail": str(e)
        }

@router.get("/{session_id}")
async def get_session_detail(
    session_id: int, 
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    user_id = current_user["user_id"]
    result = await db.execute(select(Session).filter(Session.id == session_id, Session.user_id == user_id))
    session = result.scalar_one_or_none()
    if not session:
        raise HTTPException(status_code=404, detail="Session not found")
    return session

@router.delete("/{session_id}", status_code=204)
async def delete_history_item(
    session_id: int,
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Delete a specific history session.
    """
    user_id = current_user["user_id"]
    result = await db.execute(select(Session).filter(Session.id == session_id, Session.user_id == user_id))
    session = result.scalar_one_or_none()
    
    if not session:
        raise HTTPException(status_code=404, detail="Session not found")
        
    await db.delete(session)
    await db.commit()
    return None
