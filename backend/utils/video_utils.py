"""
Video processing utilities for Mode 2
Handles audio extraction from video files for holistic analysis
"""
import subprocess
import os
from pathlib import Path


def extract_audio_from_video(video_path: str, output_dir: str = "uploads") -> str:
    """
    Extract audio track from video file using ffmpeg.
    
    Args:
        video_path: Path to input video file
        output_dir: Directory to save extracted audio
        
    Returns:
        Path to extracted audio file (WAV format for Whisper)
        
    Raises:
        RuntimeError: If ffmpeg extraction fails
    """
    # Create output path
    video_name = Path(video_path).stem
    audio_output = os.path.join(output_dir, f"{video_name}_audio.wav")
    
    # FFmpeg command to extract audio
    # - Convert to mono 16kHz WAV (optimal for Whisper)
    # - Use PCM 16-bit encoding
    cmd = [
        'ffmpeg',
        '-i', video_path,          # Input video
        '-vn',                     # No video
        '-acodec', 'pcm_s16le',    # Audio codec: PCM 16-bit
        '-ar', '16000',            # Sample rate: 16kHz (Whisper optimal)
        '-ac', '1',                # Audio channels: 1 (mono)
        '-y',                      # Overwrite output file
        audio_output
    ]
    
    try:
        # Run ffmpeg
        result = subprocess.run(
            cmd,
            check=True,
            capture_output=True,
            text=True
        )
        
        # Verify output exists
        if not os.path.exists(audio_output):
            raise RuntimeError("Audio extraction succeeded but output file not found")
            
        print(f"✅ Audio extracted: {audio_output}")
        return audio_output
        
    except subprocess.CalledProcessError as e:
        error_msg = f"FFmpeg extraction failed: {e.stderr}"
        print(f"❌ {error_msg}")
        raise RuntimeError(error_msg)
    except Exception as e:
        error_msg = f"Audio extraction error: {str(e)}"
        print(f"❌ {error_msg}")
        raise RuntimeError(error_msg)


def cleanup_temp_audio(audio_path: str) -> None:
    """
    Clean up temporary audio file after processing.
    
    Args:
        audio_path: Path to audio file to delete
    """
    try:
        if os.path.exists(audio_path):
            os.remove(audio_path)
            print(f"🗑️ Cleaned up: {audio_path}")
    except Exception as e:
        print(f"⚠️ Failed to cleanup {audio_path}: {e}")
