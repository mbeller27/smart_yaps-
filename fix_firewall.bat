
@echo off
echo Attempting to add Firewall Rules for SmartYaps (Ports 8000, 8090)...
echo.
echo Please click "Yes" on the User Account Control (UAC) prompt that appears.
echo.
powershell -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command New-NetFirewallRule -DisplayName \"SmartYaps Backend\" -Direction Inbound -LocalPort 8000,8090 -Protocol TCP -Action Allow; Write-Host \"Rules Added! Press Enter to exit...\"; Read-Host'"
echo.
echo If no window appeared or an error occurred, please manually run PowerShell as Administrator.
pause
