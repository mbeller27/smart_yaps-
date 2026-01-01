# SmartYaps - Public Speaking Coach (Dockerized)

Privacy-first Public Speaking Coach using Local AI (Ollama + Whisper) and Flutter.

## Architecture
- **Frontend**: Flutter (Android)
- **Backend**: FastAPI (Python)
- **Database**: PostgreSQL
- **AI**: Ollama (LLaMA 3.2) + Whisper (Offline)

## Prerequisites
- Docker & Docker Compose
- Flutter SDK (for Frontend)

## Quick Start (Backend)

1.  **Start Services**:
    ```bash
    docker-compose up --build -d
    ```
    This will start:
    - Backend (Port 8000)
    - PostgreSQL (Port 5432)
    - Ollama (Port 11434)

2.  **Pull AI Model**:
    Once Ollama is running, you need to pull the model inside the container (or on your host if mapped):
    ```bash
    docker exec -it psc_ollama ollama pull llama3.2:3b
    ```

## Quick Start (Frontend)

1.  **Configure IP**:
    Open `lib/data/services/api_service.dart`.
    - If using **Emulator**: leave as `http://10.0.2.2:8000`.
    - If using **Physical Device**: Change `10.0.2.2` to your PC's LAN IP (e.g., `192.168.1.10`).

2.  **Run Development**:
    ```bash
    flutter run
    ```

3.  **Build Release APK**:
    ```bash
    flutter build apk --release
    ```
    Output: `build/app/outputs/flutter-apk/app-release.apk`

## Troubleshooting
- **Database Connection**: Ensure the `db` service is healthy.
- **Microphone**: Check Android emulator permissions.
- **Ollama**: Ensure you have enough RAM/VRAM.
