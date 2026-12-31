@echo off
rem Puts a "Habit Tracker" icon on your desktop, ready to pin. Run again if you move this folder.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make-shortcut.ps1"
if errorlevel 1 (echo Something went wrong, see above.) else (echo Done. Habit Tracker is on your desktop.)
pause
