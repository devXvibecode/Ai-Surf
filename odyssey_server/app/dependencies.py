from fastapi import Request
from .config import settings


def get_settings(request: Request) -> Settings:
    return request.app.state.settings
