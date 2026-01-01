@echo off
TITLE SmartYaps Backend Runner
echo ========================================================
echo   SMARTYAPS BACKEND AUTO-LAUNCHER
echo   (Python FastAPI + PocketBase + PostgreSQL)
echo ========================================================
echo.

echo [1/3] Stopping existing containers...
docker-compose down

echo.
echo [2/3] Building and Starting Backend...
docker-compose up -d --build

echo.
echo [3/3] Backend Started! 
echo.
echo    - Python API: http://localhost:8000/docs
echo    - PocketBase: http://localhost:8090/_/
echo.
echo Multi-container logs are streaming below. Press Ctrl+C to stop viewing logs (Backend will keep running).
echo ========================================================
echo.

docker-compose logs -f psc_backend
