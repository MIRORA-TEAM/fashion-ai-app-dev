@echo off
REM ── Mirora Chatbot-RAG Server Launcher ──────────────────────────────────
REM Run this from the chatbot-rag directory.

echo.
echo  ╔══════════════════════════════════════════╗
echo  ║   Mirora AI Stylist — Chatbot RAG        ║
echo  ╚══════════════════════════════════════════╝
echo.

REM Check for .env file
if not exist ".env" (
    echo [!] No .env file found. Copying from .env.example ...
    copy .env.example .env
    echo [!] Please edit .env and set your GEMINI_API_KEY before running.
    pause
    exit /b 1
)

REM Activate venv if present
if exist "venv\Scripts\activate.bat" (
    call venv\Scripts\activate.bat
)

echo [1/3] Installing dependencies ...
pip install -r requirements.txt --quiet 2>nul

echo [2/3] Starting Chatbot-RAG server on port 8001 ...
echo       Press Ctrl+C to stop.
echo.

python main.py
