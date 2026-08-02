# Release Checklist — AI Smart Keyboard Pro

## Before you start

- [ ] All CI checks green on `main` (`.github/workflows/flutter_ci.yml`,
      `backend_ci.yml`)
- [ ] Backend deployed somewhere real (not `10.0.2.2`) and `AppConfig.prod.apiBaseUrl`
      points at it
- [ ] `AIRepositoryFactory.useRealBackend = true`
- [ ] At least one AI provider key configured on the deployed backend
      (`OPENAI_API_KEY` / `GEMINI_API_KEY` / `ANTHROPIC_API_KEY`)
- [ ] `REQUIRE_AUTH=true` on the production backend (dev default is `false`
      — see `app/config.py`)

## Signing & Build

- [ ] Release keystore generated and backed up somewhere safe outside git
      (see `android/SIGNING_SETUP.md`) — losing this means you can never
      update the app again under the same listing
- [ ] `flutter build appbundle --release` produces a signed `.aab`, not a
      debug-signed one — verify with:
      ```bash
      jarsigner -verify -verbose build/app/outputs/bundle/release/app-release.aab
      ```
- [ ] `minifyEnabled true` / `shrinkResources true` set (see signing
      setup doc) — reduces APK size and obfuscates code
- [ ] App version (`pubspec.yaml`'s `version:` field, `X.Y.Z+buildNumber`)
      bumped from the last release

## Privacy & Compliance

- [ ] `docs/legal/PRIVACY_POLICY.md` — every `[bracketed placeholder]`
      filled in, reviewed, published at a real public URL (Play Console
      requires a live link, not a PDF upload)
- [ ] `docs/legal/TERMS_OF_SERVICE.md` — same
- [ ] `docs/release/PLAY_STORE_DATA_SAFETY.md` — every row cross-checked
      against the actual current code before answering Play Console's
      Data Safety questionnaire; re-verify this table any time a data flow
      changes
- [ ] Play Console's **Sensitive permissions** declarations completed for:
      `RECORD_AUDIO` (voice typing), `CAMERA` (OCR) — both already declared
      in `AndroidManifest.xml` (Phases 6, 8)
- [ ] Accessibility: confirm the app does NOT request
      `BIND_ACCESSIBILITY_SERVICE` anywhere — Play Store scrutinizes
      keyboards that do; this build correctly uses only the standard
      `InputMethodService`/`InputConnection` APIs (Phase 1 Security doc)

## Store Listing Assets

- [ ] App icon (512×512 PNG, no transparency, matches the in-app icon)
- [ ] Feature graphic (1024×500 PNG/JPG)
- [ ] Phone screenshots — minimum 2, recommend 4-8, showing: home screen,
      keyboard in use in a real app (e.g. Messages), AI panel, translation
      panel, theme options
- [ ] Short description (≤80 chars)
- [ ] Full description (≤4000 chars)
- [ ] Content rating questionnaire completed in Play Console

## Functional Verification (real device, not emulator)

- [ ] Keyboard installs, enables in system settings, and can be selected
      as the active input method (Phase 4)
- [ ] Typing, shift/caps-lock, symbols layer all work (Phase 5)
- [ ] Voice typing: mic permission prompt appears from the companion app
      (not the keyboard — a Service can't show permission dialogs, see
      Phase 6), and transcription works after granting it
- [ ] OCR: camera capture and gallery picker both work, text extracts
      correctly (Phase 8)
- [ ] Translation: at least 2 language pairs translate correctly,
      including the model-download-on-first-use path (Phase 7)
- [ ] AI panel: Rewrite/Grammar/Summarize/Continue/Smart Reply all return
      real results from the deployed backend, not the Phase 9 mock
      (confirm `useRealBackend = true` actually took effect)
- [ ] Quota enforcement: exhaust the daily AI limit on a test account and
      confirm a clear in-app message, not a raw error
- [ ] Password fields: confirm AI suggestions and clipboard capture are
      genuinely disabled when typing into a password field in a real app

## Monitoring

- [ ] `SENTRY_DSN` configured on both the backend (`.env`) and the
      Flutter build (`--dart-define=SENTRY_DSN=...`) — verify a test
      exception actually appears in Sentry before relying on it
- [ ] Backend `/health` endpoint monitored by an uptime checker
- [ ] Structured logs reviewed once in production to confirm no typed
      user content is leaking into them (spot-check, per Phase 1's Secure
      Logging requirement)

## Post-Submission

- [ ] Play Console's review can take days — do not delete the CI build
      artifacts or keystore in the meantime
- [ ] Staged rollout (e.g. 10% → 50% → 100%) rather than 100% on day one,
      so a bad build doesn't hit every user at once
- [ ] Watch crash-free rate in Sentry/Play Console Vitals for the first
      48 hours after each rollout stage