import soundfile as sf
import noisereduce as nr
import pyloudnorm as pyln
import numpy as np
import torch
import whisper
import os


class WhisperService:
    def __init__(self):
        # Auto-detect CUDA GPU (RTX 3050)
        import torch
        self.device = "cuda" if torch.cuda.is_available() else "cpu"
        print(f"🎮 Whisper using device: {self.device}")
        if self.device == "cuda":
            print(f"   GPU: {torch.cuda.get_device_name(0)}")
            print(f"   VRAM: {torch.cuda.get_device_properties(0).total_memory / 1e9:.2f} GB")
        
        # Load model on detected device
        model_name = os.getenv("WHISPER_MODEL", "small")
        print(f"📦 Loading Whisper model: {model_name}")
        self.model = whisper.load_model(model_name, device=self.device)
        print(f"✅ Whisper ready on {self.device}")

        print("Whisper model loaded.")

    async def preprocess_audio(self, audio_path: str) -> str:
        """
        Uses ffmpeg to trim (max 180s) and normalize audio.
        Returns path to processed file.
        Runs in thread to avoid blocking event loop.
        """
        import asyncio
        return await asyncio.to_thread(self._preprocess_audio_sync, audio_path)

    def _preprocess_audio_sync(self, audio_path: str) -> str:
        """Synchronous implementation of preprocessing"""
        try:
            import subprocess
            from pathlib import Path
            
            p_audio = Path(audio_path)
            trimmed_path = p_audio.with_suffix(".trimmed.wav")
            
            # Use ffmpeg to trim, resample to 16k, mono, and loudnorm
            cmd = [
                "ffmpeg", "-y", "-i", str(p_audio),
                "-t", "180", 
                "-ar", "16000", 
                "-ac", "1", 
                "-af", "loudnorm=I=-16:LRA=11:TP=-1.5",
                str(trimmed_path)
            ]
            
            # Run silently
            subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            
            return str(trimmed_path)
            
        except Exception as e:
            print(f"FFmpeg Preprocessing Failed: {e}. Using original file.")
            return audio_path

    async def transcribe(self, audio_path: str) -> dict:
        """
        Transcribes audio file and returns text + metadata.
        Non-blocking wrapper around heavy model execution.
        """
        import asyncio
        return await asyncio.to_thread(self._transcribe_sync, audio_path)

    def _transcribe_sync(self, audio_path: str) -> dict:
        """Synchronous implementation of transcription"""
        if not os.path.exists(audio_path):
            raise FileNotFoundError(f"Audio file not found: {audio_path}")

        # Note: We call the synchronous preprocess helper here if needed, 
        # but since we are already in a thread (called by transcribe wrapper), 
        # we can call the sync version directly.
        # However, typically sanitize/preprocess is done before.
        # Let's call the sync version since we are in a thread.
        final_path = self._preprocess_audio_sync(audio_path)

        # Transcribe with GPU optimization
        result = self.model.transcribe(
            final_path,
            fp16=(self.device == "cuda")
        )
        
        # Cleanup
        if final_path != audio_path and os.path.exists(final_path):
            os.remove(final_path)
        
        return {
            "text": result["text"].strip(),
            "language": result["language"],
            "duration": result["segments"][-1]["end"] if result["segments"] else 0.0
        }

# Global instance
whisper_service = WhisperService()
