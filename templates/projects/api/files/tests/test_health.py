from pathlib import Path


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_unknown_path_is_404(client):
    assert client.get("/nope").status_code == 404


def test_importing_creates_no_file(client, tmp_path):
    assert not (tmp_path / "test.db").exists()
    assert not (Path.cwd() / "app.db").exists()
