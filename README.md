# AI Smart Keyboard Pro — Phase 2 Runnable Scaffold

This is a minimal, dependency-free Flutter project that runs end-to-end and
demonstrates the Phase 2 deliverables:

- Design tokens (`lib/theme/`) — color, typography, spacing, matched to the
  approved reference mockup: near-black navy surfaces, a purple-to-blue
  gradient as the single brand mark, and a distinct colored badge per
  feature row
- The Material 3 app theme, dark mode
- The "keycap" signature component (`lib/widgets/keycap.dart`)
- A basic hardcoded QWERTY layout (`lib/keyboard/keyboard_layout_data.dart`)
- A **Keyboard Preview screen** that renders that layout and lets you tap
  keys to type into a text area — this stands in for the real Android IME,
  which is built in Phase 4 (IME service) + Phase 5 (Keyboard UI)

## Run it

This zip contains the Dart/Flutter source only (no `android/`, `ios/`, etc.
platform folders — those are large, environment-generated boilerplate best
created fresh on your machine). One-time setup:

```bash
cd ai_smart_keyboard_pro   # or wherever you unzipped this
flutter create . --platforms=android   # generates android/ (and add ios, etc. if you want)
flutter pub get
flutter run
```

`flutter create .` fills in the missing platform folders around this
existing `lib/`, `pubspec.yaml`, and `test/` without overwriting them.

No external packages beyond the Flutter SDK are used, so `pub get` needs no
network access beyond what Flutter itself requires.

## Test it

```bash
flutter test
```

## What this is *not* yet

This project does **not** register as a real Android system keyboard (no
`InputMethodService`, no `res/xml/method.xml`, no `AndroidManifest.xml`
`<service>` entry). That wiring — the part that lets this layout actually
appear as a selectable keyboard in WhatsApp/Gmail/etc. — is Phase 4 in the
master build plan. This scaffold's job is to prove the design system and
keyboard-layout rendering are real and working before we wire it into the
platform layer.

## Structure

```
lib/
  theme/      -> design tokens + ThemeData
  keyboard/   -> keyboard layout data model
  widgets/    -> Keycap, KeyboardRow
  screens/    -> HomeScreen, KeyboardPreviewScreen
  main.dart
test/
  widget_test.dart
```
