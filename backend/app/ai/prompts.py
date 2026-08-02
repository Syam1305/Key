_TONE_INSTRUCTIONS = {
    "professional": "Rewrite this in a professional, polished tone.",
    "friendly": "Rewrite this in a warm, friendly tone.",
    "shorten": "Rewrite this to be significantly shorter while keeping the meaning.",
    "improve": "Improve the clarity and flow of this text without changing its meaning.",
}


def rewrite_prompt(text: str, tone: str) -> str:
    instruction = _TONE_INSTRUCTIONS.get(tone, "Rewrite this to sound better.")
    return f'{instruction}\n\nText: "{text}"\n\nRespond with ONLY the rewritten text, no preamble.'


def grammar_prompt(text: str) -> str:
    return (
        "Fix all grammar and spelling errors in this text. "
        f'Respond with ONLY the corrected text.\n\nText: "{text}"'
    )


def summarize_prompt(text: str) -> str:
    return f'Summarize this text in one or two short sentences. Respond with ONLY the summary.\n\nText: "{text}"'


def continue_writing_prompt(text: str) -> str:
    return (
        "Continue writing from where this text leaves off, in the same voice and style. "
        "Write 1-2 sentences. Respond with ONLY the continuation (do not repeat the original text).\n\n"
        f'Text: "{text}"'
    )


def smart_replies_prompt(text: str) -> str:
    return (
        "Suggest exactly 3 short, distinct reply options (each under 8 words) someone could send "
        "in response to this message. Respond with ONLY the 3 replies, one per line, no numbering.\n\n"
        f'Message: "{text}"'
    )