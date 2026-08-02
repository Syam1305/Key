import httpx

from ...config import settings


class OpenAIProvider:
    name = "openai"

    async def complete(self, prompt: str, *, max_tokens: int = 300) -> str:
        if not settings.openai_api_key:
            raise RuntimeError("OpenAI API key not configured")

        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(
                "https://api.openai.com/v1/chat/completions",
                headers={"Authorization": f"Bearer {settings.openai_api_key}"},
                json={
                    "model": "gpt-4o-mini",
                    "messages": [{"role": "user", "content": prompt}],
                    "max_tokens": max_tokens,
                },
            )
            response.raise_for_status()
            data = response.json()
            return data["choices"][0]["message"]["content"].strip()