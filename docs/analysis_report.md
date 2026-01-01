# SmartYaps Project Analysis

## 1. Project Overview
**SmartYaps** is a public speaking coaching application that uses local AI (Ollama + Whisper) for privacy-first feedback. It consists of a Flutter mobile frontend and a Python FastAPI backend, orchestrated via Docker.

## 2. Architecture Analysis

### Frontend (Flutter)
- **Structure**: Follows a Clean Architecture pattern (`presentation`, `domain`, `data`).
- **State Management**: Uses `setState` and `SharedPreferences` for simple state (auth). Not using a heavy provider like Riverpod/Bloc yet, which is fine for this scale.
- **API Communication**: Centralized in `ApiService` (`lib/data/services/api_service.dart`).
- **Authentication**: Proxies login/register to PocketBase via the Python Backend. Stores `auth_token` and `user_id` locally.

### Backend (FastAPI)
- **Role**: Acts as a proxy/middleware between the App and AI services/PocketBase.
- **AI Integration**:
    - **Whisper**: Used locally (implied by `openai-whisper` dependency) for speech-to-text.
    - **Ollama**: External service (Docker container) for text generation.
- **Database**:
    - **PostgreSQL**: Likely used for vector store or internal backend logic (referenced in `database.py`).
    - **PocketBase**: Used for User Management and Session History storage (`setup_pocketbase.py`). This dual-database setup (Postgres + PB) adds complexity. Verify if Postgres is strictly needed if PB handles data.

### Infrastructure (Docker)
- **Services**: `backend`, `db` (Postgres), `pocketbase`, `ollama`.
- **Networking**: Custom bridge network `psc_network`.
- **GPU Support**: Configured for Ollama but currently commented out in `docker-compose.yml`.

## 3. Key Observations & Issues

### ⚠️ Critical/Security
1.  **Hardcoded Credentials**:
    - `backend/setup_pocketbase.py` contains hardcoded admin credentials (`admin@smartyaps.com` / `admin123456`).
    - `backend/main.py` has a default API Key fallback (`psc_local_key_123`).
    - **Recommendation**: Move these to `.env` variables immediately.
2.  **Auth Fallback**:
    - `ApiService.saveMode2Session` falls back to `"unknown_user"` if `user_id` is missing. This could lead to orphaned data that shouldn't exist in a secured app.

### ⚡ Performance & Reliability
1.  **Mode 1 Timeouts**:
    - `ApiService` enforces a **3-minute timeout** on `analyzeAudioMode1`.
    - **Risk**: Whisper transcription + LLaMA inference on CPU (or weak GPU) can easily exceed 3 minutes for longer audio files, causing the "Client Timeout" errors users previously reported.
    - **Recommendation**: Switch to an asynchronous job queue (e.g., upload -> return ID -> poll status) or use WebSockets for real-time progress.
2.  **Dependencies**:
    - `requirements.txt` includes `torch` with CUDA 11.8 URLs, which is good for NVIDIA GPUs. Ensure the host machine has compatible drivers.

### 🛠 Code Quality
1.  **PocketBase Integration**:
    - The backend uses `httpx` and raw REST calls in `setup_pocketbase.py` to configure PB. This is functional but brittle compared to using the official Python client (though the official client is beta).
    - **Redundancy**: Authentication logic is duplicated between `auth.py` (implied router) and `setup_pocketbase.py`.

## 4. Recommendations

### Immediate Fixes
- [ ] **Externalize Secrets**: Remove hardcoded passwords from Python files.
- [ ] **Fix Mode 2 Save**: Ensure `user_id` is strictly required.

### Structural Improvements
- [ ] **Async Processing for Mode 1**: Implement a background task system (e.g., using `FastAPI BackgroundTasks`) so the frontend doesn't hang/timeout waiting for AI.
- [ ] **Consolidate DB**: If PocketBase can store everything, consider removing the separate PostgreSQL container to save resources, unless Vector Search (pgvector) is specifically required.

### Future Polish
- [ ] **UI Feedback**: Add a "Processing..." progress bar for long AI tasks in the Frontend.
