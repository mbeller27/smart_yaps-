from fastapi import APIRouter, UploadFile, File, Form, HTTPException, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from database import get_db
from models import Session
from schemas import Mode2AnalysisResponse, VectorStats
from services.whisper_service import whisper_service
from services.llm_service import llm_service
from services.analysis_service import analysis_service  # Import instance
from services.pocketbase_service import pocketbase_service
from routers.auth import get_current_user
from utils.video_utils import extract_audio_from_video, cleanup_temp_audio
import shutil
import os
import uuid
import json
import asyncio

router = APIRouter(prefix="/api/mode2", tags=["Mode 2 - Holistic"])

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

@router.post("/analyze", response_model=Mode2AnalysisResponse)
async def analyze_holistic_session(
    file: UploadFile = File(...),
    stats: str = Form(...),
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    """
    Mode 2: Face & Voice Holistic Analysis
    Combines audio transcription + filler detection + video face/body analysis
    for comprehensive public speaking feedback
    """
    audio_path = None  # Track for cleanup
    
    try:
        # 1. Validate Stats
        try:
            stats_dict = json.loads(stats)
            from schemas import BodyStats
            validated_metrics = BodyStats(**stats_dict) 
        except Exception as e:
            raise HTTPException(status_code=400, detail=f"Invalid stats JSON: {e}")

        # 2. Save Video File
        file_ext = file.filename.split(".")[-1]
        filename = f"mode2_{uuid.uuid4()}.{file_ext}"
        file_path = os.path.join(UPLOAD_DIR, filename)
        
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # 3. Extract Audio from Video
        print("[Mode2] Extracting audio from video...")
        audio_path = await asyncio.to_thread(extract_audio_from_video, file_path, UPLOAD_DIR)
        
        # 4 & 5. PARALLEL OPTIMIZATION: Run Whisper + Previous Session fetch simultaneously
        print("[Mode2] Starting parallel processing (Whisper + DB query)...")
        user_id = current_user["user_id"]
        
        # Run these tasks in parallel to save time
        whisper_task = whisper_service.transcribe(audio_path)
        prev_session_task = db.execute(
            select(Session)
            .where(Session.mode == "mode2", Session.user_id == user_id)
            .order_by(Session.created_at.desc())
            .limit(1)
        )
        
        # Wait for both to complete
        transcription_result, prev_session = await asyncio.gather(
            whisper_task,
            prev_session_task
        )
        
        transcript = transcription_result["text"]
        duration = transcription_result["duration"]
        print(f"[Mode2] Transcription complete: {len(transcript)} chars")
        
        # 6. Count Filler Words (fast operation)
        filler_count = analysis_service.count_filler_words(transcript)
        print(f"[Mode2] Filler words detected: {filler_count}")
        
        # Extract previous session data
        prev_session_data = prev_session.scalar_one_or_none()
        prev_stats = None
        if prev_session_data and prev_session_data.stats:
             prev_stats = prev_session_data.stats

        # 7. LLM Holistic Analysis (Audio + Video combined)
        print("[Mode2] Generating holistic AI feedback...")
        feedback = await llm_service.analyze_mode2_holistic(
            transcript=transcript,
            filler_count=filler_count,
            body_stats=validated_metrics,
            prev_stats=prev_stats
        )
        
        # 8. Calculate Holistic Score (Content + Visual)
        eye_contact = stats_dict.get("eye_contact_percent", 0) or 0
        gesture_symmetry = stats_dict.get("gesture_symmetry_score", 50) or 50
        posture_stability = stats_dict.get("posture_stability_score", 50) or 50
        body_openness = stats_dict.get("body_openness_score", 50) or 50
        face_touches = stats_dict.get("face_touch_count", 0) or 0
        
        # Content score (based on filler words)
        word_count = len(transcript.split()) if transcript else 0
        filler_ratio = filler_count / max(word_count, 1) if word_count > 0 else 0
        content_score = max(0, 100 - (filler_ratio * 500))  # Penalize high filler ratio
        content_score = min(100, content_score)
        
        # Visual score: weighted average of body metrics
        face_touch_penalty = min(face_touches * 2, 20)  # Max 20 point penalty
        visual_score = (
            (eye_contact * 100 * 0.3) +  # Eye contact is 0-1, convert to 0-100
            (gesture_symmetry * 0.25) +
            (posture_stability * 0.25) +
            (body_openness * 0.2)
        ) - face_touch_penalty
        visual_score = max(0, min(100, visual_score))
        
        # Holistic score: 40% content, 60% visual
        overall_score = (content_score * 0.4) + (visual_score * 0.6)
        overall_score = round(overall_score, 2)
        
        # 9. Add metrics to stats
        stats_dict["filler_word_count"] = filler_count
        stats_dict["content_score"] = round(content_score, 2)
        stats_dict["visual_score"] = round(visual_score, 2)
        stats_dict["word_count"] = word_count
        
        # 10. Save to DB
        db_session = Session(
            mode="mode2",
            user_id=user_id,
            audio_path=file_path,
            transcript=transcript,
            feedback=feedback,
            duration_seconds=float(duration),
            stats=stats_dict,
            overall_score=overall_score,
            body_language_score=visual_score  # Compatibility
        )
        db.add(db_session)
        await db.commit()
        await db.refresh(db_session)

        # 11. Trigger Notification
        try:
            print(f"[Mode2] Triggering notification for user {user_id}")
            await pocketbase_service.create_notification(
                token=current_user["token"],
                user_id=user_id,
                title="Analisis Visual Selesai",
                message=f"Sesi Latihan Visual Anda (Skor: {overall_score}) telah siap!",
                type="success",
                metadata={"sessionId": db_session.id}
            )
        except Exception as notif_error:
             print(f"[Mode2] ⚠️ Notification failed: {notif_error}")

        # 12. Cleanup temp audio file
        cleanup_temp_audio(audio_path)
        
        print(f"[Mode2] Mode 2 holistic analysis complete! Score: {overall_score}")
        
        return Mode2AnalysisResponse(
            transcript=transcript,
            feedback=feedback,
            body_language_score=visual_score,
            overall_score=overall_score
        )

    except Exception as e:
        import traceback
        error_details = traceback.format_exc()
        print(f"[Mode2] ❌ ERROR:\n{error_details}")
        
        # Cleanup files on error
        try:
            if audio_path:
                cleanup_temp_audio(audio_path)
            if 'file_path' in locals() and os.path.exists(file_path):
                os.remove(file_path)
                print(f"[Mode2] 🗑️ Cleaned up video file after error")
        except Exception as cleanup_err:
            print(f"[Mode2] ⚠️ Cleanup warning: {cleanup_err}")
        
        raise HTTPException(
            status_code=500,
            detail="Failed to analyze video. Please check file format and try again."
        )
    
    finally:
        # Always cleanup uploaded video file (audio already cleaned at line 150)
        try:
            if 'file_path' in locals() and os.path.exists(file_path):
                os.remove(file_path)
                print(f"[Mode2] 🗑️ Cleaned up video file: {file_path}")
        except Exception as cleanup_err:
            print(f"[Mode2] ⚠️ Cleanup warning: {cleanup_err}")
