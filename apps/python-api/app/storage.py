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
