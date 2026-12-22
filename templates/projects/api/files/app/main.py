"""The app. It builds the FastAPI application and keeps the database path in app.state.db_path."""
import os
from typing import Optional

from fastapi import FastAPI


def create_app(db_path: Optional[str] = None) -> FastAPI:
    """Build the app. Nothing is opened or created: the store opens the database, per call."""
    if db_path is None:
        db_path = os.environ.get("APP_DB") or "app.db"
    application = FastAPI(title="@NAME@")
    application.state.db_path = db_path

    @application.get("/health")
    def health():
        """Is it alive?"""
        return {"status": "ok"}

    return application


app = create_app()
