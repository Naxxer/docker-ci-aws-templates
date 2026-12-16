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
