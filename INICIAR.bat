@echo off
cd /d "%~dp0"
where node >nul 2>nul || (echo Instale Node.js 22.13 ou superior. & pause & exit /b 1)
start "E9 Imoveis" cmd /k node server.js
timeout /t 3 /nobreak >nul
start "" http://localhost:3000
