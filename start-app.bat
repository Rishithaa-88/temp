@echo off
echo ==========================================================
echo Starting WealthScope Application (Frontend + Go Backend + AI Backend)
echo ==========================================================

:: 1. Setup and start Python ML Backend
echo [1/3] Setting up Machine Learning Backend...
cd stock-backend\ml_service

:: Create virtual environment if it doesn't exist
if not exist "..\..\.venv" (
    echo Creating Python virtual environment...
    python -m venv ..\..\.venv
)

:: Activate the virtual environment
call ..\..\.venv\Scripts\activate.bat

:: Install python dependencies
echo Installing Python dependencies...
pip install -r requirements.txt

:: Start backend in a new window so it runs concurrently
echo Starting FastAPI ML Service on port 8000...
start "Backend ML Service" cmd /c "uvicorn main:app --host 0.0.0.0 --reload --port 8000"

:: 2. Setup and start Go Backend
echo [2/3] Setting up Go Backend...
cd ..\
echo Installing Go dependencies...
go mod tidy
echo Starting Go Server on port 8080...
start "Go Backend Service" cmd /c "go run main.go"

:: 3. Setup and start Angular Frontend
echo [3/3] Returning to project root to start Frontend...
cd ..\

:: Install node dependencies if not present
if not exist "node_modules" (
    echo Installing Node dependencies...
    npm install
)

echo Starting Angular Frontend...
echo ==========================================================
echo All services are starting!
echo Portfolio ^& Auth API:  http://localhost:8080
echo AI Recommendation API: http://localhost:8000
echo Frontend Application:  http://localhost:4200
echo Close the terminals to stop the servers.
echo ==========================================================

:: Start frontend in this window
npm start
