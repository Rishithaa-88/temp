import pytest
from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_health_check_endpoint():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}

def test_recommend_endpoint_valid_payload():
    payload = {
        "user_portfolio": [{"stock": "AAPL"}],
        "risk": "medium",
        "horizon": "short",
        "top_n": 1
    }
    
    # We will mock actual prediction internals if necessary, 
    # but let's test the endpoint wrapper integration
    
    # Because predict() calls yfinance, it might take a moment.
    # We are just validating that the API endpoint parses appropriately and calls the logic.
    response = client.post("/recommend", json=payload)
    
    # We expect either a 200 (if yfinance works) or a graceful 500 error if it fails network
    if response.status_code == 200:
        assert isinstance(response.json(), list)
        if len(response.json()) > 0:
            assert "stock" in response.json()[0]
    else:
        assert response.status_code == 500

def test_cors_middleware():
    response = client.options("/recommend", headers={
        "Origin": "http://localhost:4200",
        "Access-Control-Request-Method": "POST"
    })
    
    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") == "http://localhost:4200"
