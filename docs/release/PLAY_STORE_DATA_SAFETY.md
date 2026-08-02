# Play Console — Data Safety Form Answers

Fill out Play Console's Data Safety section using this mapping. Each row
cites the source file that implements the behavior, so this stays
accurate as the app changes — if you change the behavior, update the
code AND this table together.

## Does your app collect or share any of the required user data types?

**Yes.**

## Data types collected

| Data type | Collected? | Shared with third party? | Purpose | Source |
|---|---|---|---|---|
| Email address | Only if user signs in with email/Google (not Guest Mode) | No — sent to Supabase Auth, not a separate third party ad/analytics network | Account functionality | `core/security.py` (verifies Supabase-issued tokens) |
| User IDs | Yes (guest ID or account ID) | No | Account functionality, quota enforcement | `auth/service.py`, `db/models.py::AIUsageEvent` |
| App interactions (feature usage events) | Yes | No | Analytics (understand feature usage) | `analytics/router.py`, `analytics/service.py` |
| User-generated content (text submitted to AI features) | Yes, transiently | **Yes** — forwarded to OpenAI/Gemini/Claude to generate the response | App functionality (the feature itself) | `ai/service.py`, `ai/providers/*` |
| Photos (OCR) | **No** — processed on-device, never uploaded | No | — | `OcrCaptureActivity.kt` (ML Kit runs locally) |
| Voice or sound recordings | Processed by the device's speech recognizer; not separately collected/transmitted by this app | Depends on device's configured speech service (outside this app's control) | App functionality (voice typing) | `VoiceRecognitionChannel.kt` |
| Purchase history | Yes, once Play Billing is integrated | No — handled via Play Billing directly | Subscription management | `subscription/webhooks.py` (receiver stub; full integration pending) |

## Data NOT collected

- Precise or approximate location
- Contacts
- Photos/videos (beyond the on-device-only OCR flow above, which never leaves the device)
- Files and docs
- Calendar
- Health/fitness data

## Security practices to declare

- [x] Data is encrypted in transit (HTTPS/TLS to the backend)
- [ ] Data is encrypted at rest — **true for local device storage**
      (clipboard history — see Phase 1 doc), **not yet true for the
      backend's Postgres database** — flag this honestly until at-rest
      DB encryption is configured on your hosting provider, or check
      "No" for that specific sub-question.
- [x] You can request data deletion (see Privacy Policy's "Data
      Retention & Deletion" section — requires the deletion request
      process to actually exist before checking this box)
- [ ] Committed to the Play Families Policy — N/A, this app is not
      directed at children

## Before submitting

1. Every "Yes" above needs a matching sentence in `PRIVACY_POLICY.md` —
   cross-check row by row.
2. If you have NOT yet implemented account deletion, do not check the
   "data deletion" box — Play Console treats this as a binding claim.
3. Re-run this mapping any time a new feature changes what data moves
   where (e.g., once clipboard sync to the backend is added, "User-
   generated content" needs an additional row).