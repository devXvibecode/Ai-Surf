from fastapi import APIRouter
from pydantic import BaseModel

from ...config import settings as app_settings

router = APIRouter()


class SettingsResponse(BaseModel):
    app_name: str
    active_ai_provider: str
    debug: bool


class SettingsUpdate(BaseModel):
    active_ai_provider: str | None = None
    openai_api_key: str | None = None
    anthropic_api_key: str | None = None
    nvidia_api_key: str | None = None
    nvidia_model: str | None = None


@router.get("/settings", response_model=SettingsResponse)
async def get_settings():
    return SettingsResponse(
        app_name=app_settings.app_name,
        active_ai_provider=app_settings.active_ai_provider,
        debug=app_settings.debug,
    )


@router.put("/settings")
async def update_settings(update: SettingsUpdate):
    if update.active_ai_provider is not None:
        app_settings.active_ai_provider = update.active_ai_provider
    if update.openai_api_key is not None:
        app_settings.openai_api_key = update.openai_api_key
    if update.anthropic_api_key is not None:
        app_settings.anthropic_api_key = update.anthropic_api_key
    if update.nvidia_api_key is not None:
        app_settings.nvidia_api_key = update.nvidia_api_key
    if update.nvidia_model is not None:
        app_settings.nvidia_model = update.nvidia_model
    return {"status": "ok"}
