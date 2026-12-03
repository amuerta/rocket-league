import pytest
from fastapi.testclient import TestClient

from api import app

client = TestClient(app)


def test_success():
    response = client.post("/shipping", json={
        "weight": 2,
        "destination": "orbit"
    })

    assert response.status_code == 200
    assert response.json() == {"shipping_cost": 9}


def test_business_rule_error():
    response = client.post("/shipping", json={
        "weight": 2,
        "destination": "mars",
        "express": True
    })

    assert response.status_code == 400
    assert response.json()["detail"] == "International express is unavailable"


@pytest.mark.parametrize("data", [
    {"weight": -1, "destination": "orbit"},
    {"weight": 100, "destination": "orbit"},
    {"weight": 2, "destination": "DROP TABLE users"},
])
def test_invalid_input(data):
    response = client.post("/shipping", json=data)

    assert response.status_code == 422
    assert "Traceback" not in response.text


def test_health():
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_error_has_no_traceback():
    response = client.post("/shipping", json={
        "weight": 2,
        "destination": "mars",
        "express": True
    })

    assert "Traceback" not in response.text
