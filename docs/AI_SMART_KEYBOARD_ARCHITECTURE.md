# AI Smart Keyboard Pro — System Architecture & Extension Guide

## 1. Overview & Architectural Baseline

**AI Smart Keyboard Pro** is built on top of the native **FlorisBoard** Android IME foundation.
The native engine delivers high-performance key handling, layout rendering, touch dispatching, and InputConnection interop.

Normal typing operations remain strictly native, local, and synchronous with zero dependency on network calls, Flutter engine initialization, or blocking storage operations.

---

## 2. Core Modules Breakdown

The project is structured as a modular Gradle project:

```
ai_smart_keyboard_pro/
├── app/                  # Main Android application & IME implementation
├── lib/
│   ├── android/          # Android platform helper utilities and extensions
│   ├── color/            # Color models and conversion utilities
│   ├── compose/          # Jetpack Compose UI primitives and layout helpers
│   ├── kotlin/           # Kotlin language extensions and collection utilities
│   ├── native/           # C++ / Rust JNI bridge (fl_native) via CMake
│   └── snygg/             # Snygg declarative stylesheet stylesheet engine
```

### Module Responsibilities

| Module | Responsibility | Safe to Modify? |
| :--- | :--- | :--- |
| `:app` | Contains `FlorisImeService`, UI composables, state management, NLP, Smartbar, and Settings. | **Yes** (Controlled extensions) |
| `:lib:compose` | Custom Compose extensions, layout direction providers, theme wrappers. | **Read-Only / Stable** |
| `:lib:snygg` | Stylesheet parser, JSON schema, and dynamic CSS-like runtime styling for keyboard elements. | **Read-Only / Stable** |
| `:lib:native` | Rust crate `fl_native` compiled via CMake & NDK for high-performance low-level routines. | **DO NOT MODIFY** |
| `:lib:android` / `:lib:kotlin` / `:lib:color` | Core utilities and primitives. | **DO NOT MODIFY** |

---

## 3. Important Files & Subsystems

### A. IME Lifecycle & Android Bridge
- **`FlorisImeService.kt`** (`dev.patrickgold.florisboard.FlorisImeService`):
  - Subclasses `LifecycleInputMethodService` (`InputMethodService`).
  - Manages `onCreateInputView()`, `onStartInput()`, `onStartInputView()`, `onUpdateSelection()`, and `onComputeInsets()`.
  - Holds singleton/weak references to active window and feedback controllers.
- **`FlorisApplication.kt`**: Application singleton initializing JetPref datastores, extension managers, and theme managers.
- **`AndroidManifest.xml`**: Declares `BIND_INPUT_METHOD` service, launcher activity, and file providers.

### B. Input Connection & Text Editing
- **`EditorInstance.kt` & `AbstractEditorInstance.kt`** (`dev.patrickgold.florisboard.ime.editor.*`):
  - Direct bridge to Android's `InputConnection`.
  - Handles commit text, selection ranges, cursor offset, batch editing, and key events without UI latency.
- **`FlorisEditorInfo.kt`**: Wraps Android's `EditorInfo` (input type, action buttons, private IME options).

### C. Keyboard State & Managers
- **`KeyboardManager.kt`** (`dev.patrickgold.florisboard.ime.keyboard.KeyboardManager`):
  - Orchestrates key event dispatch, key evaluators, active layout loading, and hardware key events.
- **`KeyboardState.kt`**:
  - Reactive state holder for shift state, caps lock, mode (characters, numeric, symbols, phone), and `ImeUiMode` (`TEXT`, `MEDIA`, `CLIPBOARD`).
- **`LayoutManager.kt`**:
  - Parses and loads layout JSON assets and computes computed key layouts.

### D. Window Management & UI Composition
- **`ImeRootView.kt` & `ImeWindow.kt`** (`dev.patrickgold.florisboard.ime.window.*`):
  - Bridges the native window dialog to Jetpack Compose root (`ImeRootWindow`).
  - Manages floating, one-handed, and docked window configurations with insets calculation.
- **`TextInputLayout.kt`** (`dev.patrickgold.florisboard.ime.text.TextInputLayout`):
  - Combines the top `Smartbar()` and the main `TextKeyboardLayout()`.
- **`Smartbar.kt`** (`dev.patrickgold.florisboard.ime.smartbar.*`):
  - Houses the candidate suggestions bar, quick actions row, and expandable action bars.

---

## 4. Safe Extension Points

```
+-----------------------------------------------------------------+
|                       ImeRootWindow                             |
|                                                                 |
|  +-----------------------------------------------------------+  |
|  |                     TextInputLayout                       |  |
|  |                                                           |  |
|  |  +-----------------------------------------------------+  |  |
|  |  |  [EXTENSION POINT A] Smartbar / AI Action Row       |  |  |
|  |  |  (Suggestions / ✨ AI / 🎤 Voice / Translate / etc.) |  |  |
|  |  +-----------------------------------------------------+  |  |
|  |                                                           |  |
|  |  +-----------------------------------------------------+  |  |
|  |  |  [EXTENSION POINT B] AI Assistant Expanded Sheet     |  |  |
|  |  |  (Rewrite, Grammar, Telugu->Tenglish, OCR Panel)     |  |  |
|  |  +-----------------------------------------------------+  |  |
|  |                                                           |  |
|  |  +-----------------------------------------------------+  |  |
|  |  |  TextKeyboardLayout (Native Keys ABC/123/Symbols)    |  |  |
|  |  +-----------------------------------------------------+  |  |
|  +-----------------------------------------------------------+  |
+-----------------------------------------------------------------+
```

### 1. Smartbar Quick Actions & AI Toolbar (Extension Point A)
- **Location**: `app/src/main/kotlin/dev/patrickgold/florisboard/ime/smartbar/`
- **Target File**: `Smartbar.kt` / `quickaction/QuickActionsRow.kt`
- **Mechanism**:
  - The Smartbar already supports multiple arrangements (`SUGGESTIONS_ACTIONS_SHARED`, `SUGGESTIONS_ACTIONS_EXTENDED`).
  - A custom AI Action bar can be plugged into `SmartbarMainRow` or toggled as a dedicated `SmartbarLayout.AI_TOOLBAR` mode.
  - Conceptual toolbar:
    `[ ✨ AI | 🎤 Voice | 🌐 Translate | ✍️ Rewrite | 📋 Clipboard | ⋯ More ]`

### 2. AI Panel / Overlay Sheet (Extension Point B)
- **Location**: `app/src/main/kotlin/dev/patrickgold/florisboard/ime/sheet/` or a dedicated `ai/ui/` Compose layout.
- **Target File**: `ImeInnerWindow()` / `BottomSheetWindow.kt` or an added `ImeUiMode.AI_PANEL`.
- **Mechanism**:
  - When the user taps an AI feature (e.g. AI Rewrite, Telugu Voice to Tenglish, Translation), an asynchronous bottom sheet or overlay opens above the keyboard or replaces the keyboard layout temporarily without disrupting the underlying `InputConnection`.

### 3. Asynchronous AI Service Bridge
- **Location**: `app/src/main/kotlin/dev/patrickgold/florisboard/ime/ai/` (New package)
- **Design Pattern**:
  - Non-blocking Kotlin Coroutines (`Dispatchers.IO` / `Dispatchers.Default`).
  - Reads text via `FlorisImeService.currentInputConnection()?.getTextBeforeCursor(...)` or `EditorInstance`.
  - Emits updates back to the UI via `StateFlow` and commits text to `EditorInstance` on the main thread via standard `commitText()` / `setComposingText()`.

---

## 5. Files & Subsystems That MUST NOT Be Modified

To preserve baseline stability and performance, avoid modifying:
1. **`lib/native/**`**: Native C++/Rust CMake engine.
2. **`AbstractEditorInstance.kt` / low-level `InputConnection` handles**: Prevents input lag, dropped keystrokes, and editor desynchronization.
3. **`KeyboardManager.kt` core key dispatcher**: Core typing pipeline must stay intact.
4. **`gradle/libs.versions.toml` & build tool versions**: Gradle 8.13 / AGP 8.8.2 / Kotlin 2.1.20 / NDK configurations are locked.
5. **Upstream package structure**: Preserve `dev.patrickgold.florisboard` namespace to maintain internal references and addon compatibility.

---

## 6. Future AI Roadmap & Integration Strategy

| Feature | Execution Model | Integration Point |
| :--- | :--- | :--- |
| **Voice Typing** | Android SpeechRecognizer / On-device STT | Smartbar AI Mic Action → Audio streaming coroutine |
| **Telugu Speech → Tenglish** | On-device / Fast API STT + Transliteration engine | Voice action with Telugu locale → Transliteration pipeline |
| **Telugu Speech → Hinglish** | STT + Translation / Transliteration pipeline | Voice action → AI translation dispatcher |
| **Contextual Translation** | Async translation client | Smartbar Translate Action → Inline translation bar |
| **AI Rewrite & Tone Shift** | Async LLM / Small model endpoint | AI Panel Sheet → Preview card → `commitText` |
| **Grammar Correction** | Async grammar check | Smartbar candidate chip or panel |
| **AI Suggestions** | Non-blocking NLP pipeline (`NlpManager`) | `CandidatesRow` integration or dedicated AI chip |
| **OCR Text Extraction** | Camera capture intent / MLKit Vision | BottomSheet OCR viewfinder → insert text |
| **Clipboard AI** | Async clipboard item analyzer | Clipboard sheet action item → summary / quick actions |

---

## 7. Performance & Isolation Contract

1. **Typing Pipeline Isolation**:
   Keystroke $\rightarrow$ `KeyboardManager` $\rightarrow$ `EditorInstance` $\rightarrow$ `InputConnection` $\rightarrow$ App.
   *(Zero AI hooks in the synchronous typing loop).*
2. **Async AI Execution**:
   AI triggers $\rightarrow$ Background Coroutine $\rightarrow$ Flow update $\rightarrow$ Compose UI render $\rightarrow$ User confirmation $\rightarrow$ `EditorInstance.commitText()`.
