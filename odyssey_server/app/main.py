from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .api.v1 import chat
from .api.v1 import settings as settings_router
from .api.ws import chat_stream
from .config import settings
from .db.database import init_db


@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.settings = settings
    await init_db()
    yield


app = FastAPI(
    title=settings.app_name,
    version="0.1.0-dev",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins.split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(chat.router, prefix="/api/v1", tags=["chat"])
app.include_router(settings_router.router, prefix="/api/v1", tags=["settings"])
app.include_router(chat_stream.router, prefix="/api/v1", tags=["chat-stream"])


@app.get("/health")
async def health():
    return {"status": "ok", "app": settings.app_name, "version": "0.1.0-dev"}
