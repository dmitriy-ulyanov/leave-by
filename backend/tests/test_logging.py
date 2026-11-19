import logging

import pytest

from app.logging_config import mask_email
from app.main import app


@pytest.fixture(autouse=True)
def capture(caplog):
    caplog.set_level(logging.DEBUG, logger="leave_by")
    return caplog


def records(caplog, name):
    return [r for r in caplog.records if r.name.startswith(name)]


def test_request_is_logged_with_status_and_request_id(client, caplog):
    response = client.get("/health")
    request_id = response.headers["X-Request-ID"]
    http_logs = [r for r in records(caplog, "leave_by") if "GET /health" in r.getMessage()]
    assert http_logs, caplog.text
    assert "-> 200" in http_logs[0].getMessage()
    assert http_logs[0].request_id == request_id


def test_client_supplied_request_id_is_kept(client):
    response = client.get("/health", headers={"X-Request-ID": "abc123"})
    assert response.headers["X-Request-ID"] == "abc123"


def test_unauthorized_request_is_logged_as_warning(client, caplog):
    client.get("/api/trips")
    entry = next(r for r in caplog.records if "GET /api/trips" in r.getMessage())
    assert entry.levelno == logging.WARNING
    assert "-> 401" in entry.getMessage()


def test_failed_login_masks_email_and_hides_password(client, caplog):
    client.post("/api/auth/login", json={"email": "david@contoh.com", "password": "rahasia-banget-123"})
    text = caplog.text
    assert "Masuk gagal" in text
    assert "d***@contoh.com" in text
    assert "david@" not in text
    assert "rahasia-banget-123" not in text


def test_token_never_appears_in_logs(client, auth, caplog):
    token = auth["Authorization"].split(" ", 1)[1]
    client.get("/api/trips", headers=auth)
    assert token not in caplog.text


def test_successful_login_is_logged_with_user_id_only(client, caplog):
    client.post("/api/auth/register", json={"name": "David", "email": "d@contoh.com", "password": "rahasia123"})
    caplog.clear()
    client.post("/api/auth/login", json={"email": "d@contoh.com", "password": "rahasia123"})
    text = caplog.text
    assert "Masuk berhasil (user=" in text
    assert "rahasia123" not in text
    assert "d@contoh.com" not in text


def test_invalid_token_is_logged_with_reason(client, caplog):
    client.get("/api/auth/me", headers={"Authorization": "Bearer ngawur"})
    assert "Token ditolak (" in caplog.text


def test_unhandled_error_returns_json_with_request_id_and_is_logged(client, caplog):
    def boom():
        raise RuntimeError("sengaja gagal")

    app.add_api_route("/__boom", boom)
    response = client.get("/__boom")
    assert response.status_code == 500
    body = response.json()
    assert body["detail"] == "Terjadi kesalahan pada server"
    assert body["requestId"] == response.headers["X-Request-ID"]
    errors = [r for r in caplog.records if r.levelno == logging.ERROR]
    assert errors and errors[0].exc_info is not None
    assert "sengaja gagal" in caplog.text


def test_mask_email():
    assert mask_email("david@contoh.com") == "d***@contoh.com"
    assert mask_email("bukan-email") == "***"
