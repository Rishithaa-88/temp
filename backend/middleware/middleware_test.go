package middleware

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestLoggingMiddleware(t *testing.T) {
	nextHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
	})

	handlerToTest := LoggingMiddleware(nextHandler)

	req := httptest.NewRequest("GET", "http://testing", nil)
	rr := httptest.NewRecorder()

	handlerToTest.ServeHTTP(rr, req)

	if status := rr.Code; status != http.StatusOK {
		t.Errorf("LoggingMiddleware broke request, status: %v", status)
	}
}

func TestCORSMiddleware(t *testing.T) {
	nextHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
	})

	handlerToTest := CORSMiddleware(nextHandler)

	req := httptest.NewRequest("OPTIONS", "http://testing", nil)
	rr := httptest.NewRecorder()

	handlerToTest.ServeHTTP(rr, req)

	if rr.Header().Get("Access-Control-Allow-Origin") != "*" {
		t.Errorf("CORS headers missing")
	}

	if status := rr.Code; status != http.StatusOK {
		t.Errorf("OPTIONS request should return 200 OK, got: %v", status)
	}
}

func TestRecoveryMiddleware(t *testing.T) {
	nextHandler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		panic("testing panic")
	})

	handlerToTest := RecoveryMiddleware(nextHandler)

	req := httptest.NewRequest("GET", "http://testing", nil)
	rr := httptest.NewRecorder()

	handlerToTest.ServeHTTP(rr, req)

	if status := rr.Code; status != http.StatusInternalServerError {
		t.Errorf("RecoveryMiddleware should catch panic and return 500, got: %v", status)
	}
}
