from typing import Protocol


class AIProvider(Protocol):
    name: str
    async def complete(self, prompt: str, *, max_tokens: int = 300) -> str: ...
    