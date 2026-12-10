@echo off
rem Double-click to open the wiki in your browser. It rebuilds the site first when
rem anything changed since the last build. Close this window to stop the local server.
cd /d "%~dp0"
where Rscript >nul 2>nul || (echo R is not on PATH. Install R, or add its bin folder to PATH. & pause & exit /b 1)
Rscript natsec-wiki\R\deploy.R open
if errorlevel 1 pause
