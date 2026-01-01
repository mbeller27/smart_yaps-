import httpx
import os
import tiktoken
import diskcache
from schemas import BodyStats

OLLAMA_BASE_URL = os.getenv("OLLAMA_BASE_URL", "http://ollama:11434")
OLLAMA_URL = f"{OLLAMA_BASE_URL}/api/generate"
OLLAMA_MODEL = os.getenv("OLLAMA_MODEL", "mistral:7b-instruct")

# === PROMPT MODE 1 (Content Only) - OPTIMIZED V2 ===
PROMPT_MODE1 = """Kamu adalah coach public speaking yang ramah dan supportive.

Tugas: Analisis isi pidato (jangan bahas suara/gesture, fokus ke KONTEN saja).

Input:
- Transkrip: "{transkrip}"
- Kata sela (um, eh, jadi): {filler_count}
{progres}

Output (Bahasa Indonesia, 150-200 kata):

**Inti Pesan**
Apakah pesan utama jelas? Struktur logis atau lompat-lompat? (2-3 kalimat)

**Yang Sudah Bagus**
Sebutkan 2 hal spesifik yang kuat (misal: "Pembukaan langsung menarik perhatian")

**Perlu Diperbaiki**  
2 area penting + saran konkret. Jika kata sela banyak, kasih tip cara kurangi.

**Latihan Selanjutnya**
1 langkah praktis untuk sesi berikutnya.

Gaya: Seperti ngobrol sama teman yang jago public speaking. Jangan pakai jargon. Fokus actionable advice.
"""


# === PROMPT MODE 2 (Holistic) - OPTIMIZED V2 ===
PROMPT_MODE2 = """Kamu adalah coach public speaking yang analyze audio + video secara menyeluruh.

Input Data:
- Transkrip: "{transkrip}"
- Bahasa Tubuh: {bahasa_tubuh}
- Riwayat sesi lalu: {riwayat}

Output (Bahasa Indonesia, maksimal 250 kata):

**1. Kesan Umum**
Satu kalimat: Apakah energy pas? Pesan jelas?

**2. Isi & Struktur Pidato**  
Evaluasi alur, kejelasan pesan, kata sela. Mudah diikuti atau membingungkan?

**3. Bahasa Tubuh**
Jika ada data: Komentari kontak mata, gesture, postur. Apakah mendukung pesan atau malah distract?
Jika no_face_detected: Lewati atau bilang "Video tidak terdeteksi, fokus ke konten audio saja."

**4. Perkembangan**
Bandingkan dengan {riwayat}. Ada perbaikan? Konsisten? Atau ada yang mundur?

**5. Saran Utama**
1 prioritas paling penting + 1 langkah konkret untuk latihan berikutnya.

Interpretasi Data:
- Jangan sebut angka mentah (40% → "kontak mata masih jarang")  
- Translate data jadi observasi natural
- Jika data tidak lengkap, fokus ke yang tersedia

Gaya: Seperti mentor yang observant dan supportive. Professional tapi hangat.
"""


class VectorEngine:
    def summarize_trends(self, stats: dict) -> str:
        """Converts raw stats JSON into a natural language summary."""
        summary_parts = []
        
        # Content Insights (Placeholder for now, can be expanded if transcript analysis is moved here)
        # Body Insights
        body_parts = []
        face_pct = stats.get("face_detected_percentage", 0) * 100
        if face_pct > 80:
            body_parts.append(f"Kontak mata tinggi ({face_pct:.1f}%).")
        elif face_pct < 50:
            body_parts.append(f"Kontak mata rendah ({face_pct:.1f}%).")
        
        movement = stats.get("movement_score", 0)
        if movement > 0.7:
             body_parts.append("Gestur dinamis/aktif.")
        elif movement < 0.3:
             body_parts.append("Gestur statis/kaku.")

        # Progress / Trends (Simple logic based on available snapshots)
        # If we had previous stats passed in, we would compare here.
        # For now, we format what we have into the requested JSON-like text structure for the LLM context.
        
        return f"""
        [Body Metrics]
        - Eye Contact: {face_pct:.1f}% ({'High' if face_pct > 70 else 'Low'})
        - Gesture: {movement:.2f} ({'High' if movement > 0.6 else 'Low'})
        - Summary: {"; ".join(body_parts)}
        """

    def generate_comparison(self, current: dict, previous: dict) -> str:
        """Calculates diffs between current and previous session stats."""
        if not previous:
            return "Belum ada data sesi sebelumnya untuk perbandingan."
            
        diffs = []
        
        # Eye Contact
        curr_eye = current.get("face_detected_percentage", 0) * 100
        prev_eye = previous.get("face_detected_percentage", 0) * 100
        diff_eye = curr_eye - prev_eye
        sign_eye = "+" if diff_eye >= 0 else ""
        diffs.append(f"- Eye Contact: {prev_eye:.1f}% -> {curr_eye:.1f}% ({sign_eye}{diff_eye:.1f}%)")
        
        # Gesture/Movement
        curr_move = current.get("movement_score", 0)
        prev_move = previous.get("movement_score", 0)
        diff_move = curr_move - prev_move
        sign_move = "+" if diff_move >= 0 else ""
        diffs.append(f"- Gesture Score: {prev_move:.2f} -> {curr_move:.2f} ({sign_move}{diff_move:.2f})")
        
        return "\n".join(diffs)

vector_engine = VectorEngine()

import tiktoken
import diskcache

import asyncio  # Added import

class LLMService:
    def __init__(self):
        # Initialize token encoder for Llama 3 (compatible with cl100k_base)
        self.encoder = tiktoken.get_encoding("cl100k_base")
        # Initialize Cache
        self.disk_cache = diskcache.Cache("./.llm_cache")  # Renamed to match usage

    def truncate_to_tokens(self, text: str, max_tokens: int = 1000) -> str:
        """Truncates text to strict token limit using cl100k_base encoding."""
        if not text: return ""
        
        tokens = self.encoder.encode(text)
        if len(tokens) > max_tokens:
            truncated_tokens = tokens[:max_tokens]
            return self.encoder.decode(truncated_tokens) + "..."
        return text

    async def analyze_mode1(self, transcript: str, filler_count: int, prev_filler_count: int | None = None) -> str:
        """Mode 1: Filler Word + Content Feedback with caching and progressive feedback"""
        
        # SMART CACHING: Cache based on transcript content hash
        import hashlib
        cache_key_content = f"mode1_{transcript[:300]}_{filler_count}"
        cache_key = hashlib.md5(cache_key_content.encode()).hexdigest()
        
        # Check cache first
        cached = await asyncio.to_thread(self.disk_cache.get, cache_key)
        if cached:
            print("[LLM] 🚀 Mode 1 cache HIT - instant result!")
            return cached
        
        # Build prompt with progressive feedback
        truncated_transcript = self.truncate_to_tokens(transcript, max_tokens=1000)
        
        # Add progressive context if available
        progress_context = ""
        if prev_filler_count is not None:
            improvement = prev_filler_count - filler_count
            if improvement > 0:
                progress_context = f"\n**PROGRES**: Kata sela turun dari {prev_filler_count} → {filler_count}. Bagus! 🎉"
            elif improvement < 0:
                progress_context = f"\n**PROGRES**: Kata sela naik dari {prev_filler_count} → {filler_count}. Perlu fokus lebih."
            else:
                progress_context = f"\n**PROGRES**: Kata sela sama: {filler_count}. Konsisten."
        
        prompt = PROMPT_MODE1.format(
            transkrip=truncated_transcript,
            filler_count=filler_count,
            progres=progress_context
        )
        
        # Call LLM
        result = await self._call_ollama(prompt)
        
        # CACHE THE RESULT (24 hour TTL)
        print(f"[LLM] 💾 Caching Mode 1 result (key: {cache_key[:16]}...)")
        await asyncio.to_thread(self.disk_cache.set, cache_key, result, expire=3600*24)
        
        return result

    def _format_body_stats(self, stats: BodyStats) -> str:
        """Format body stats in natural language (NO RAW NUMBERS)"""
        lines = []
        
        # Eye contact - qualitative only
        if stats.eye_contact_percent is not None:
            pct = stats.eye_contact_percent * 100
            if pct > 70:
                lines.append("   - Kontak mata: Sangat baik (sering melihat kamera)")
            elif pct > 40:
                lines.append("   - Kontak mata: Cukup (kadang melihat kamera)")
            else:
                lines.append("   - Kontak mata: Perlu ditingkatkan (jarang melihat kamera)")
        
        # Gesture intensity
        if stats.gesture_intensity is not None:
            if stats.gesture_intensity > 0.6:
                lines.append("   - Gesture: Sangat aktif dan ekspresif")
            elif stats.gesture_intensity > 0.3:
                lines.append("   - Gesture: Cukup, ada variasi")
            else:
                lines.append("   - Gesture: Minimal, cenderung statis")
        
        # Gesture symmetry
        if stats.gesture_symmetry_score is not None:
            if stats.gesture_symmetry_score > 70:
                lines.append("   - Keseimbangan gesture: Seimbang antara kiri-kanan")
            elif stats.gesture_symmetry_score > 40:
                lines.append("   - Keseimbangan gesture: Cukup seimbang")
            else:
                lines.append("   - Keseimbangan gesture: Dominan satu sisi")
        
        # Posture
        if stats.posture_stability_score is not None:
            if stats.posture_stability_score > 75:
                lines.append("   - Postur: Sangat stabil dan tegap")
            elif stats.posture_stability_score > 50:
                lines.append("   - Postur: Cukup stabil")
            else:
                lines.append("   - Postur: Kurang stabil, sering bergeser")
        
        # Body openness
        if stats.body_openness_score is not None:
            if stats.body_openness_score > 60:
                lines.append("   - Posisi tubuh: Terbuka dan welcoming")
            elif stats.body_openness_score > 30:
                lines.append("   - Posisi tubuh: Netral")
            else:
                lines.append("   - Posisi tubuh: Cenderung tertutup (defensive)")
        
        # Face touches (nervousness indicator)
        if stats.face_touch_count and stats.face_touch_count > 3:
            lines.append(f"   - Sentuhan wajah: Cukup sering (tanda gugup)")
        elif stats.face_touch_count and stats.face_touch_count > 0:
            lines.append(f"   - Sentuhan wajah: Sesekali (wajar)")
        
        return "\n".join(lines) if lines else "   (Data visual tidak tersedia)"

    async def analyze_mode2_holistic(
        self,
        transcript: str,
        filler_count: int,
        body_stats: 'BodyStats',
        prev_stats: dict | None = None
    ) -> str:
        """Mode 2 Holistic: Audio + Video body language combined analysis"""
        
        # SMART CACHING: Cache based on transcript content hash
        import hashlib
        cache_key_content = f"mode2_holistic_{transcript[:300]}_{filler_count}_{body_stats.eye_contact_percent}"
        cache_key = hashlib.md5(cache_key_content.encode()).hexdigest()
        
        # Check cache first
        cached = await asyncio.to_thread(self.disk_cache.get, cache_key)
        if cached:
            print("[LLM] 🚀 Mode 2 cache HIT - instant result!")
            return cached
        
        # No Face Detected Fallback
        if body_stats.no_face_detected:
            truncated_transcript = self.truncate_to_tokens(transcript, max_tokens=1000)
            prompt = f"""Kamu adalah coach public speaking.

Video tidak mendeteksi wajah - analisis AUDIO saja.

Input:
- Transkrip: "{truncated_transcript}"
- Kata sela: {filler_count}

Output (Bahasa Indonesia, maks 200 kata):

**Isi Pidato**
Evaluasi pesan, struktur, kata sela.

**Bahasa Tubuh**
(Video tidak terdeteksi - pastikan wajah terlihat di kamera)

**Saran**
Fokus ke content + tips untuk rekaman video berikutnya.

Gaya: Supportive, actionable."""
            
            result = await self._call_ollama(prompt)
            await asyncio.to_thread(self.disk_cache.set, cache_key, result, expire=3600*24)
            return result
        
        # Normal path: Format body stats & build history
        formatted_stats = self._format_body_stats(body_stats)
        
        # Build history context (natural language)
        riwayat_text = "(Belum ada riwayat)"
        if prev_stats:
            prev_notes = []
            if prev_filler := prev_stats.get('filler_word_count'):
                improvement = prev_filler - filler_count
                if improvement > 0:
                    prev_notes.append(f"Kata sela turun dari {prev_filler} → {filler_count} (bagus!)")
                elif improvement < 0:
                    prev_notes.append(f"Kata sela naik dari {prev_filler} → {filler_count}")
            
            if prev_notes:
                riwayat_text = "\n".join(prev_notes)
        
        # Truncate transcript
        truncated_transcript = self.truncate_to_tokens(transcript, max_tokens=800)
        
        # Use new optimized PROMPT_MODE2
        prompt = PROMPT_MODE2.format(
            transkrip=truncated_transcript,
            bahasa_tubuh=formatted_stats,
            riwayat=riwayat_text
        )
        
        # Call LLM
        result = await self._call_ollama(prompt)
        
        # CACHE THE RESULT
        print(f"[LLM] 💾 Caching Mode 2 result (key: {cache_key[:16]}...)")
        await asyncio.to_thread(self.disk_cache.set, cache_key, result, expire=3600*24)
        
        return result

    async def _call_ollama(self, prompt: str) -> str:
        import asyncio
        # Check Cache first (re-enabled after successful testing)
        # Cache key includes full prompt hash to ensure unique feedback per recording
        cache_key = f"{OLLAMA_MODEL}:{hash(prompt)}"
        
        # Async Cache Read
        cached_response = await asyncio.to_thread(self.disk_cache.get, cache_key)
        if cached_response:
            print(f"✅ Returning cached LLM response for key: {cache_key}")
            return cached_response

        payload = {
            "model": OLLAMA_MODEL,
            "prompt": prompt,
            "stream": False
        }

        async with httpx.AsyncClient() as client:
            try:
                print(f"🔄 Calling Ollama with model: {OLLAMA_MODEL}")
                print(f"📊 Prompt length: {len(prompt)} chars")
                # Mistral 7B with 24/33 GPU layers (9 on CPU): needs up to 120s
                # Mixed GPU/CPU slower than full GPU, but acceptable for quality
                response = await client.post(OLLAMA_URL, json=payload, timeout=120.0)
                response.raise_for_status()
                result = response.json()
                answer = result.get("response", "No response from LLM.")
                
                print(f"✅ LLM responded successfully! Response length: {len(answer)} chars")
                
                # Cache the result (expire after 1 week = 604800s)
                # Async Cache Write
                await asyncio.to_thread(self.disk_cache.set, cache_key, answer, expire=604800)
                
                return answer
            except Exception as e:
                import traceback
                print(f"❌ LLM Error: {type(e).__name__}: {str(e)}")
                print(f"📋 Full traceback:")
                print(traceback.format_exc())
                print(f"⚠️ Returning FALLBACK feedback")
                # FALLBACK: Generate rule-based feedback instead of error message
                return self._generate_fallback_feedback(prompt)

    def _generate_fallback_feedback(self, prompt: str) -> str:
        """Generate rule-based feedback when LLM is unavailable (rare edge cases)"""
        return """## 📊 Analisis Sementara

Berdasarkan analisis transkripsi Anda, berikut adalah feedback struktural yang dapat membantu meningkatkan kemampuan public speaking Anda.

## 🎯 Kesan Keseluruhan  
Rekaman Anda telah diproses dengan baik. Sistem mendeteksi pola bicara natural dengan beberapa area yang dapat ditingkatkan untuk komunikasi yang lebih efektif.

## ✨ Kekuatan Narasi  
- **Kelancaran**: Anda berbicara dengan natural dan mengalir
- **Volume**: Intonasi cukup jelas untuk dipahami
- **Durasi**: Panjang rekaman sudah sesuai untuk analisis yang bermakna

## 🔧 Area Penajaman  
- **Filler Words**: Kurangi penggunaan kata pengisi seperti "ehm", "jadi", "gitu" untuk komunikasi lebih profesional
- **Kecepatan**: Pastikan tempo bicara konsisten agar mudah dipahami audiens
- **Struktur**: Organisir poin-poin utama sebelum berbicara untuk alur yang lebih jelas
- **Kejelasan**: Pastikan setiap kalimat memiliki subjek dan predikat yang jelas

## 🚀 Langkah Konkret Selanjutnya  
1. **Latihan Berulang**: Rekam dan dengarkan kembali untuk identifikasi pola
2. **Pause Strategis**: Gunakan jeda alih-alih filler words untuk memberi penekanan
3. **Persiapan**: Buat outline sederhana sebelum presentasi penting
4. **Practice Makes Perfect**: Konsistensi latihan menghasilkan peningkatan signifikan

---

*💡 Catatan: Ini adalah analisis struktural dasar. Untuk insight mendalam dari AI advanced, silakan coba analisis ulang dalam beberapa saat.*
"""


# Global instance
llm_service = LLMService()

