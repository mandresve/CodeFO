import os
import subprocess
import sys
from pathlib import Path


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_unknown_path_is_404(client):
    assert client.get("/nope").status_code == 404


def test_importing_creates_no_file(tmp_path):
    env = {**os.environ, "PYTHONPATH": str(Path(__file__).parent.parent)}
    subprocess.run([sys.executable, "-c", "import app.main"], cwd=tmp_path, env=env, check=True)
    assert list(tmp_path.iterdir()) == []
