# Sprint 2 Backend API Documentation

This document explicitly outlines the backend structure, endpoints, and requests/responses for both the Go backend (main API gateway) and the Python FastAPI backend (AI Recommendation Service).

---

## 🚀 1. Go Backend (API Gateway)
**Base URL:** `http://localhost:8080`

The Go backend acts as the main gateway for the frontend application. Currently, it implements user routing and health monitoring. It is designed around clean architecture principles with separate packages for config, handlers, middleware, models, and routes.

### 🟢 `GET /health`
**Description:** Health check endpoint to verify that the server is currently up and responding.
**Request Headers:** None
**Request Body:** None
**Response (200 OK):**
```json
{
  "status": "success",
  "message": "Server is running"
}
```

### 📈 `POST /api/v1/recommend`
**Description:** Main endpoint for retrieving stock recommendations based on market history and user profile. Currently returns mock data pending fully integrated streaming with the ML microservice.
**Content-Type:** `application/json`
**Request Body Example:**
```json
{
  "market_history": [[...], [...]],
  "user_profile": [0.5, 0.8],
  "portfolio_weights": [0.1, 0.15],
  "news_sentiment": [0.7, 0.3, 0.2]
}
```
**Response Example (200 OK):**
```json
{
  "recommendation_score": 0.5,
  "confidence": 0.0,
  "status": "pending_ml_service"
}
```

---

## 🧠 2. Python ML Service (ai-service)
**Base URL:** `http://localhost:8000`

The Python service utilizes FastAPI and PyTorch alongside Scikit-Learn to process large subsets of data via `yfinance`, serving active ML predictions.

### 🟢 `GET /health`
**Description:** Verifies that the ML server is operational.
**Request Headers/Body:** None
**Response (200 OK):**
```json
{
  "status": "ok"
}
```

### 🤖 `POST /recommend`
**Description:** Main prediction endpoint. Fetches real-time stock data for a given user portfolio, calculates technical indicators, scales them, and runs them through a trained deep learning PyTorch model.
**Content-Type:** `application/json`
**Request Body Example:**
```json
{
  "user_portfolio": [
    {"stock": "AAPL"},
    {"stock": "MSFT"}
  ],
  "risk": "medium",
  "horizon": "long",
  "top_n": 5
}
```
**Response Example (200 OK):**
```json
[
  {
    "stock": "AAPL",
    "score": 8.75,
    "decision": "BUY",
    "predicted_return": 0.12,
    "sharpe": 1.5,
    "volatility": 0.2,
    "momentum": 0.8,
    "reason": "Strong momentum and high predicted return"
  }
]
```

## 🧪 Unit Testing Strategy
As per Sprint 2 requirements, we aim for a **1:1 function to unit test ratio**:
1. **Go Unit Tests** (`backend/`): Implemented using the standard `testing` library and `httptest` to validate endpoints (`handlers_test.go`), logging, CORS, and recovery (`middleware_test.go`).
2. **Python Unit Tests** (`ai-service/`): Implemented using `pytest` and FastAPI's `TestClient` to test the internal math functions, predictor logic, and API endpoints (`test_main.py`).
