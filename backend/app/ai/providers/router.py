import logging

from ...config import settings
from .base import AIProvider
from .claude_provider import ClaudeProvider
from .gemini_provider import GeminiProvider
from .openai_provider import OpenAIProvider

logger = logging.getLogger("ai.provider_router")

_PROVIDERS: dict[str, AIProvider] = {
    "openai": OpenAIProvider(),
    "gemini": GeminiProvider(),
    "claude": ClaudeProvider(),
}


class ProviderRouter:
    async def complete(self, prompt: str, *, max_tokens: int = 300) -> tuple[str, str]:
        order = [settings.default_ai_provider] + [
            name for name in _PROVIDERS if name != settings.default_ai_provider
        ]

        last_error: Exception | None = None
        for name in order:
            provider = _PROVIDERS[name]
            try:
                text = await provider.complete(prompt, max_tokens=max_tokens)
                return text, name
            except Exception as e:  # noqa: BLE001 - deliberate: try the next provider on ANY failure
                logger.warning("Provider %s failed: %s", name, e)
                last_error = e
                continue

        raise RuntimeError(f"All AI providers failed: {last_error}")


provider_router = ProviderRouter()