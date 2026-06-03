from abc import ABC, abstractmethod
from typing import AsyncIterator


class AiProvider(ABC):
    @property
    @abstractmethod
    def name(self) -> str:
        ...

    @abstractmethod
    async def complete(
        self,
        prompt: str,
        history: list[dict[str, str]] | None = None,
    ) -> str:
        ...

    @abstractmethod
    async def complete_stream(
        self,
        prompt: str,
        history: list[dict[str, str]] | None = None,
    ) -> AsyncIterator[str]:
        ...

        yield  # pragma: no cover
