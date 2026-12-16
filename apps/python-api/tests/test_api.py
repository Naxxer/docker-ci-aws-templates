import pytest
from fastapi.testclient import TestClient

from app.main import app, store


@pytest.fixture(autouse=True)
def clean_store():
    store.reset()
    yield
    store.reset()


client = TestClient(app)


def test_health_returns_200_and_json():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_create_item_returns_201_and_the_item():
    response = client.post("/items", json={"name": "widget", "quantity": 3})
    assert response.status_code == 201
    assert response.json() == {"id": 1, "name": "widget", "quantity": 3}


def test_list_items_returns_created_items():
    client.post("/items", json={"name": "widget", "quantity": 3})
    client.post("/items", json={"name": "gadget", "quantity": 1})
    response = client.get("/items")
    assert response.status_code == 200
    assert [item["name"] for item in response.json()] == ["widget", "gadget"]


def test_create_item_rejects_invalid_payload():
    response = client.post("/items", json={"name": "", "quantity": -1})
    assert response.status_code == 422
