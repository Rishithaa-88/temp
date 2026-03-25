#!/bin/bash
# start-app.sh - Setup and run the ML backend, Go backend, and Angular frontend

echo "=========================================================="
echo "🚀 Starting WealthScope Application (Frontend + AI Backend)"
echo "=========================================================="

# 1. Setup and start Python ML Backend
echo "📦 Setting up Machine Learning Backend..."
cd stock-backend/ml_service || exit

# Create virtual environment if it doesn't exist
if [ ! -d "../../.venv" ]; then
    echo "Creating Python virtual environment..."
    python3 -m venv ../../.venv
fi

# Activate virtual environment
source ../../.venv/bin/activate

# Install dependencies
echo "Installing Python dependencies..."
pip install -r requirements.txt

# Start backend in the background
echo "🟢 Starting FastAPI ML Service on port 8000..."
uvicorn main:app --host 0.0.0.0 --reload --port 8000 &
BACKEND_PID=$!
echo "Backend running with PID: $BACKEND_PID"

# 2. Setup and start Go Backend
echo "📦 Setting up Go Backend..."
cd ../ || exit
echo "Installing Go dependencies..."
go mod tidy
echo "🟢 Starting Go Server on port 8080..."
go run main.go &
GO_BACKEND_PID=$!
echo "Go Backend running with PID: $GO_BACKEND_PID"

# 3. Setup and start Angular Frontend
echo "📦 Returning to project root to start Frontend..."
cd ../

# Install node dependencies if not present
if [ ! -d "node_modules" ]; then
    echo "Installing Node dependencies..."
    npm install
fi

echo "🟢 Starting Angular Frontend..."
npm start &
FRONTEND_PID=$!
echo "Frontend running with PID: $FRONTEND_PID"

echo "=========================================================="
echo "✅ All services are starting!"
echo "Portfolio & Auth API:  http://localhost:8080"
echo "AI Recommendation API: http://localhost:8000"
echo "Frontend Application:  http://localhost:4200"
echo "Press [CTRL+C] at any time to stop all servers."
echo "=========================================================="

# Wait for both processes
wait
