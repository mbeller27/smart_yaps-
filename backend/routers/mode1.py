from fastapi import APIRouter, UploadFile, File, HTTPException, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select  # CRITICAL: Required for line 48
from database import get_db
from models import Session
from schemas import Mode1AnalysisResponse
from services.whisper_service import whisper_service
from services.llm_service import llm_service
from services.analysis_service import analysis_service
from services.pocketbase_service import pocketbase_service
from routers.auth import get_current_user
import shutil
import os
import uuid
import asyncio

router = APIRouter(prefix="/api/mode1", tags=["Mode 1"])

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

from services.analysis_service import analysis_service

# ... (imports)

@router.post("/analyze", response_model=Mode1AnalysisResponse)
async def analyze_audio(
    file: UploadFile = File(...), 
    db: AsyncSession = Depends(get_db),
    current_user: dict = Depends(get_current_user)
):
    # 1. Save File
    file_ext = file.filename.split(".")[-1]
    filename = f"{uuid.uuid4()}.{file_ext}"
    file_path = os.path.join(UPLOAD_DIR, filename)
    
    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to save file: {e}")

    try:
        # 2-3. PARALLEL OPTIMIZATION: Run Whisper + Previous Session fetch simultaneously
        print("[Mode1] Starting parallel processing (Whisper + DB query)...")
        user_id = current_user["user_id"]
        
        # Run these tasks in parallel to save time
        whisper_task = whisper_service.transcribe(file_path)
        prev_session_task = db.execute(
            select(Session)
            .where(Session.mode == "mode1", Session.user_id == user_id)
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
        print(f"[Mode1] Transcription complete: {len(transcript)} chars")

        # VALIDATION: Check for meaningful speech
        # Filter out empty/too short transcripts or hallucinations
        clean_text = transcript.strip()
        if len(clean_text) < 5 or clean_text.lower() in ["you", "thank you", "bye"]:
             print(f"[Mode1] ⚠️ Rejected: Transcript too short or hallucination ('{clean_text}')")
             raise HTTPException(
                 status_code=400, 
                 detail="No speech detected. Please speak clearly."
             )

        # 4. Analyze Content (Filler Words)
        filler_count = analysis_service.count_filler_words(transcript)
        print(f"[Mode1] Detected {filler_count} filler words")
        
        # Extract previous session data for progressive feedback
        prev_session_data = prev_session.scalar_one_or_none()
        prev_filler_count = None
        if prev_session_data and prev_session_data.stats:
            prev_filler_count = prev_session_data.stats.get("filler_word_count")
            if prev_filler_count is not None:
                print(f"[Mode1] Previous filler count: {prev_filler_count} (progressive feedback enabled)")

        # 5. LLM Analysis with progressive feedback
        print("[Mode1] Generating AI feedback...")
        feedback = await llm_service.analyze_mode1(transcript, filler_count, prev_filler_count)
        
        # 6. Calculate Overall Score (ratio-based, not absolute count)
        word_count = len(transcript.split())
        filler_ratio = filler_count / max(word_count, 1) if word_count > 0 else 0
        
        # More forgiving calculation: 100 - (filler_ratio * 100)
        # Example: 10 filler words in 100 words = 10% ratio = 90 score
        base_score = 100
        penalty = filler_ratio * 100  # Percentage-based penalty
        overall_score = max(60, min(100, base_score - penalty))  # Min 60 (not 50)
        
        print(f"[Mode1] Score calculation: {filler_count}/{word_count} words = {filler_ratio:.1%} ratio → score {overall_score}")

        # 7. Save to Database
        db_session = Session(
            mode="mode1",
            user_id=current_user["user_id"],
            audio_path=file_path,
            transcript=transcript,
            feedback=feedback,
            duration_seconds=float(duration),
            stats={"filler_word_count": filler_count},
            overall_score=overall_score
        )
        db.add(db_session)
        await db.commit()
        await db.refresh(db_session)

        await db.refresh(db_session)

        # 8. Trigger Notification
        try:
            print(f"[Mode1] Triggering notification for user {current_user['user_id']}")
            await pocketbase_service.create_notification(
                token=current_user["token"],
                user_id=current_user["user_id"],
                title="Analisis Selesai",
                message=f"Sesi Latihan Suara Anda (Skor: {overall_score}) telah siap!",
                type="success",
                metadata={"sessionId": db_session.id}
            )
        except Exception as notif_error:
            print(f"[Mode1] ⚠️ Notification failed: {notif_error}")

        # 9. Return Response
        return Mode1AnalysisResponse(
            transcript=transcript,
            feedback=feedback,
            filler_word_count=filler_count,
            duration_seconds=duration
        )

    except Exception as e:
        import traceback
        error_details = traceback.format_exc()
        print(f"[Mode1] ❌ ERROR:\n{error_details}")
        
        # Cleanup uploaded file on error
        try:
            if 'file_path' in locals() and os.path.exists(file_path):
                os.remove(file_path)
                print(f"[Mode1] 🗑️ Cleaned up file after error: {file_path}")
        except Exception as cleanup_err:
            print(f"[Mode1] ⚠️ Cleanup warning: {cleanup_err}")
        
        raise HTTPException(
            status_code=500,
            detail="Failed to analyze audio. Please check file format and try again."
        )
    
    finally:
        # Always cleanup uploaded file (success or failure)
        try:
            if 'file_path' in locals() and os.path.exists(file_path):
                os.remove(file_path)
                print(f"[Mode1] 🗑️ Cleaned up temporary file: {file_path}")
        except Exception as cleanup_err:
            print(f"[Mode1] ⚠️ Cleanup warning: {cleanup_err}")
