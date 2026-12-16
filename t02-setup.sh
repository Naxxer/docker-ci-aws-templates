#!/usr/bin/env bash
# T-02: FastAPI example app + tests (REQ-A1)
# Usage (from the root of the repo):  bash t02-setup.sh
set -euo pipefail

APP_DIR="apps/python-api"

if [ ! -d .git ] || [ ! -d "$APP_DIR" ]; then
  echo "ERROR: run this from the repo root (needs .git and $APP_DIR)." >&2
  exit 1
fi
if [ -e "$APP_DIR/app/main.py" ]; then
  echo "ERROR: $APP_DIR/app/main.py already exists. Aborting to avoid overwriting." >&2
  exit 1
fi

rm -f "$APP_DIR/.gitkeep"
mkdir -p "$APP_DIR/app" "$APP_DIR/tests"

# --- app package ---------------------------------------------------------
touch "$APP_DIR/app/__init__.py"

cat > "$APP_DIR/app/storage.py" <<'EOF'
"""Item storage.

In-memory implementation used for tests and the first version of the app.
It will be replaced by a PostgreSQL implementation (same interface) when
docker-compose is added.
"""


class InMemoryItemStore:
    def __init__(self) -> None:
        self._items: list[dict] = []
        self._next_id = 1

    def add(self, name: str, quantity: int) -> dict:
        item = {"id": self._next_id, "name": name, "quantity": quantity}
        self._items.append(item)
        self._next_id += 1
        return item

    def list(self) -> list[dict]:
        return list(self._items)

    def reset(self) -> None:
        self._items.clear()
        self._next_id = 1
EOF

cat > "$APP_DIR/app/main.py" <<'EOF'
from fastapi import FastAPI
from pydantic import BaseModel, Field

from .storage import InMemoryItemStore

app = FastAPI(title="starter-api", version="0.1.0")
store = InMemoryItemStore()


class ItemIn(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    quantity: int = Field(ge=0)


class Item(ItemIn):
    id: int


@app.get("/health")
def health() -> dict:
    return {"status": "ok"}


@app.get("/items", response_model=list[Item])
def list_items() -> list[dict]:
    return store.list()


@app.post("/items", response_model=Item, status_code=201)
def create_item(item: ItemIn) -> dict:
    return store.add(item.name, item.quantity)
EOF

# --- tests ---------------------------------------------------------------
cat > "$APP_DIR/tests/test_api.py" <<'EOF'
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
EOF

# --- config and dependencies --------------------------------------------
cat > "$APP_DIR/pytest.ini" <<'EOF'
[pytest]
pythonpath = .
testpaths = tests
EOF

cat > "$APP_DIR/requirements.txt" <<'EOF'
fastapi==0.115.0
uvicorn==0.30.6
EOF

cat > "$APP_DIR/requirements-dev.txt" <<'EOF'
-r requirements.txt
pytest==8.3.3
httpx==0.27.2
EOF

echo
echo "Done. Files created under $APP_DIR:"
find "$APP_DIR" -type f | sort
echo
echo "Verify with:"
echo "  cd $APP_DIR"
echo "  python3 -m venv .venv && source .venv/bin/activate"
echo "  pip install -r requirements-dev.txt"
echo "  pytest -v"
