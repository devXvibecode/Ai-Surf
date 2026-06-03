import json
from typing import AsyncIterator

import httpx

from ..provider import AiProvider

SUPPORTED_MODELS = {
    "nvidia/nemotron-3-super-120b-a12b",
    "meta/llama-3.3-70b-instruct",
    "mistralai/mistral-small-4-119b",
    "deepseek-ai/deepseek-r1",
}


class NvidiaNimProvider(AiProvider):
    def __init__(
        self,
        api_key: str,
        model: str = "nvidia/nemotron-3-super-120b-a12b",
    ):
        if model not in SUPPORTED_MODELS:
            msg = (
                f"Unsupported NVIDIA model '{model}'. "
                f"Supported: {', '.join(sorted(SUPPORTED_MODELS))}"
            )
            raise ValueError(msg)
        self._api_key = api_key
        self._model = model
        self._base_url = "https://integrate.api.nvidia.com/v1"

    @property
    def name(self) -> str:
        return f"NVIDIA NIM ({self._model.split('/')[-1]})"

    def _headers(self) -> dict[str, str]:
        return {
            "Authorization": f"Bearer {self._api_key}",
            "Content-Type": "application/json",
        }

    def _build_messages(
        self,
        prompt: str,
        history: list[dict[str, str]] | None = None,
    ) -> list[dict[str, str]]:
        messages: list[dict[str, str]] = []
        if history:
            messages.extend(history)
        messages.append({"role": "user", "content": prompt})
        return messages

    async def complete(
        self,
        prompt: str,
        history: list[dict[str, str]] | None = None,
    ) -> str:
        messages = self._build_messages(prompt, history)
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{self._base_url}/chat/completions",
                headers=self._headers(),
                json={
                    "model": self._model,
                    "messages": messages,
                    "stream": False,
                    "max_tokens": 2048,
                },
                timeout=60,
            )
            response.raise_for_status()
            data = response.json()
        return data["choices"][0]["message"]["content"]

    async def complete_stream(
        self,
        prompt: str,
        history: list[dict[str, str]] | None = None,
    ) -> AsyncIterator[str]:
        messages = self._build_messages(prompt, history)
        async with httpx.AsyncClient() as client:
            async with client.stream(
                "POST",
                f"{self._base_url}/chat/completions",
                headers=self._headers(),
                json={
                    "model": self._model,
                    "messages": messages,
                    "stream": True,
                    "max_tokens": 2048,
                },
                timeout=120,
            ) as response:
                response.raise_for_status()
                async for line in response.aiter_lines():
                    if line.startswith("data: "):
                        payload = line[6:].strip()
                        if payload == "[DONE]":
                            break
                        try:
                            chunk = json.loads(payload)
                            choices = chunk.get("choices", [])
                            if choices:
                                delta = choices[0].get("delta", {})
                                content = delta.get("content")
                                if content:
                                    yield content
                        except (json.JSONDecodeError, KeyError):
                            continue
