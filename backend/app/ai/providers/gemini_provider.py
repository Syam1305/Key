import httpx

from ...config import settings


class GeminiProvider:
    name = "gemini"

    async def complete(self, prompt: str, *, max_tokens: int = 300) -> str:
        if not settings.gemini_api_key:
            raise RuntimeError("Gemini API key not configured")

        url = (
            "https://generativelanguage.googleapis.com/v1beta/models/"
            f"gemini-1.5-flash:generateContent?key={settings.gemini_api_key}"
        )
        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.post(
                url,
                json={
                    "contents": [{"parts": [{"text": prompt}]}],
                    "generationConfig": {"maxOutputTokens": max_tokens},
                },
            )
            response.raise_for_status()
            data = response.json()
            return data["candidates"][0]["content"]["parts"][0]["text"].strip()