# Privacy Policy — AI Smart Keyboard Pro

_Last updated: [DATE — fill in before publishing]_

This policy describes what AI Smart Keyboard Pro ("the App") does with
your data. It is written to match what the App actually does as of this
build — update it whenever a feature described here changes.

## What the App Can See

As a keyboard, the App has access to text you type into other apps. We
built it deliberately narrow in what it acts on:

- **Typed text**: processed on-device (predictions, autocorrect) or sent
  to our backend only when you explicitly trigger an AI feature (Rewrite,
  Grammar Fix, Summarize, Continue Writing, Smart Reply) or Translation.
  We do not capture or transmit everything you type — only the specific
  text present in the field when you invoke one of these features.
- **Password and sensitive fields are exempt**: the App automatically
  disables AI suggestions and clipboard history capture in fields marked
  as password/sensitive by the app you're typing into. This is enforced
  in the keyboard's platform code, not just the UI.

## What We Collect and Why

| Data | Purpose | Sent to our servers? |
|---|---|---|
| Text you submit to AI features (Rewrite, Grammar, Summarize, Continue, Smart Reply) | Generate the AI response you requested | Yes — forwarded to our backend, which forwards it to the active AI provider (OpenAI, Google Gemini, or Anthropic Claude) for that one request. Not stored by us beyond the request. |
| Text you submit to Translation | Return a translation | No — translation runs entirely on-device via Google ML Kit. Nothing leaves your device for this feature. |
| Photos/images you scan (OCR) | Extract text from the image | No — text recognition runs entirely on-device via Google ML Kit. The image itself is never uploaded. |
| Voice audio (Voice Typing) | Convert speech to text | Depends on your device's speech recognition service (Android's built-in `SpeechRecognizer`), which may process audio on-device or via Google's speech service depending on your device/OS settings — we do not separately transmit your voice audio ourselves. |
| Clipboard history | Let you reuse recently copied text from the keyboard | No — stored locally on your device only, encrypted at rest. Not synced to our servers in this version. |
| App settings (theme, enabled features) | Remember your preferences | No — stored locally on your device. |
| Anonymous usage events (e.g. "AI rewrite used", "keyboard opened") | Understand which features are used, fix bugs | Yes — event name and coarse metadata only (see "Analytics" below). Never the content of what you typed. |
| Account identifier (guest ID or, if you sign in, your email via Google/email sign-in) | Identify your account for quota/subscription purposes | Yes — stored on our backend, tied to your subscription status and daily usage counts. |

## Analytics

We log which features are used (e.g., "OCR scan started," "translation
completed") to understand product usage and catch bugs. These events
carry a feature name and basic metadata (timestamp, rough success/failure
status). **We do not log the text you typed, scanned, spoke, or
translated as part of analytics events** — see `core/logging.py` and
`analytics/service.py` in our backend source, which are structured to
make this the default behavior, not an opt-in protection.

## AI Providers

When you use an AI writing feature, your submitted text is sent to our
backend, which forwards it to one of: OpenAI, Google (Gemini), or
Anthropic (Claude), depending on availability. We do not control these
providers' own data retention policies for API traffic; consult their
respective privacy policies:
- OpenAI: https://openai.com/privacy
- Google: https://policies.google.com/privacy
- Anthropic: https://www.anthropic.com/legal/privacy

## Data Retention & Deletion

- AI request content is not retained by our backend beyond generating
  the response for that single request.
- Usage-count records (used for daily quota enforcement) are retained
  and tied to your account/guest ID.
- You can request deletion of your account and associated data by
  contacting [SUPPORT EMAIL — fill in].

## Children

The App is not directed at children under 13 (or the relevant age of
digital consent in your region), and we do not knowingly collect data
from them.

## Changes to This Policy

We'll update the "Last updated" date above and, for material changes,
notify you in-app before the change takes effect.

## Contact

[SUPPORT EMAIL / COMPANY ADDRESS — fill in before publishing]

---

**Before publishing, replace every bracketed placeholder above and have
this reviewed by counsel** — this document reflects the technical
behavior of the codebase as built through Phase 12, but is not legal
advice.