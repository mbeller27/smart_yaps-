@echo off
TITLE SmartYaps Tunnel (Ngrok)
cd /d "%~dp0"
echo Starting Ngrok Tunnel for Port 8000...
echo.
echo PENTING:
echo 1. Copy link URL "Forwarding" (contoh: https://xxxx.ngrok-free.app)
echo 2. Buka Aplikasi HP -> Halaman Login -> Klik Setting (Icon Gear Pojok Kanan Atas)
echo 3. Masukkan link tersebut (tanpa https://) lalu Save.
echo.
".\ngrok.exe" http 8000
pause
