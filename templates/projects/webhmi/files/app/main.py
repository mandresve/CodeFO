"""The server on the computer that has the board. It gives the page and the last reading."""
from pathlib import Path

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles

from app.checksum import body_of
from app.simulated import SimulatedBoard

PUBLIC = Path(__file__).resolve().parent.parent / "public"


def create_app(board=None) -> FastAPI:
    """Build the app. Without a board it uses a simulated one."""
    board = board or SimulatedBoard()
    latest = {"ms": None, "value": None}
    application = FastAPI(title="@NAME@")

    @application.get("/health")
    async def health():
        """Is it alive?"""
        return {"status": "ok"}

    @application.get("/api/latest")
    async def get_latest():
        """The last reading; the value is in thousandths. Both are null before the first one."""
        for line in board.read_lines():
            body = body_of(line)
            if body is not None and body.startswith("T,"):
                _, ms, value = body.split(",")
                latest.update(ms=int(ms), value=int(value))
        return latest

    application.mount("/", StaticFiles(directory=PUBLIC, html=True))
    return application


app = create_app()
