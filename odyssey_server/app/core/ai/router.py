from typing import AsyncIterator
from ...config import settings
from .provider import AiProvider
from .providers.openai import OpenAiProvider
from .providers.nvidia import NvidiaNimProvider


_provider_instance: AiProvider | None = None


def get_provider() -> AiProvider:
    global _provider_instance
    if _provider_instance is not None:
        return _provider_instance

    provider_name = settings.active_ai_provider
    if provider_name == "openai":
        _provider_instance = OpenAiProvider(api_key=settings.openai_api_key)
    elif provider_name == "nvidia":
        _provider_instance = NvidiaNimProvider(
            api_key=settings.nvidia_api_key,
            model=settings.nvidia_model,
        )
    else:
        _provider_instance = OpenAiProvider(api_key=settings.openai_api_key)

    return _provider_instance


def set_provider(provider: AiProvider) -> None:
    global _provider_instance
    _provider_instance = provider


async def complete(
    prompt: str,
    history: list[dict[str, str]] | None = None,
) -> str:
    provider = get_provider()
    return await provider.complete(prompt=prompt, history=history)


async def complete_stream(
    prompt: str,
    history: list[dict[str, str]] | None = None,
) -> AsyncIterator[str]:
    provider = get_provider()
    async for chunk in provider.complete_stream(prompt=prompt, history=history):
        yield chunk
