import json
from pathlib import Path

NOTEBOOKS = sorted((Path(__file__).parent.parent / "notebooks").rglob("*.ipynb"))


def test_notebooks_are_committed_without_outputs():
    """An output can hold somebody's data, and makes every diff unreadable. Fix: sh notebook.sh clean"""
    dirty = []
    for path in NOTEBOOKS:
        if ".ipynb_checkpoints" in path.parts:
            continue
        cells = json.loads(path.read_text(encoding="utf-8"))["cells"]
        if any(cell.get("outputs") or cell.get("execution_count") for cell in cells):
            dirty.append(path.name)
    assert dirty == []
