@echo off
rem Opens the tracker in its own window. Your data lives in "habit-tracker-data", next to this folder.
set "PAGE=%~dp0index.html"
for %%I in ("%~dp0..\habit-tracker-data") do set "DATA=%%~fI"
start "" msedge --app="file:///%PAGE:\=/%" --user-data-dir="%DATA%" --no-first-run --window-size=520,900
