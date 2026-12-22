from fastapi.testclient import TestClient

from app.main import create_app
from app.simulated import SimulatedBoard


class Clock:
    now = 0.0

    def __call__(self):
        return self.now


def test_health():
    response = TestClient(create_app()).get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_latest():
    clock = Clock()
    client = TestClient(create_app(SimulatedBoard(clock)))
    assert client.get("/api/latest").json() == {"ms": None, "value": None}
    clock.now = 1.5
    assert client.get("/api/latest").json() == {"ms": 1500, "value": 20000}
    assert client.get("/api/latest").json() == {"ms": 1500, "value": 20000}


def test_the_page_is_served():
    client = TestClient(create_app())
    page = client.get("/")
    assert page.status_code == 200
    assert "@NAME@" in page.text
    assert client.get("/main.js").status_code == 200
    assert client.get("/style.css").status_code == 200
