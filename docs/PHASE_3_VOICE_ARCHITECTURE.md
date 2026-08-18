# Phase 3 Voice Architecture & Design Document
## AI Smart Keyboard Pro — Voice Typing, Telugu/Tenglish/Hinglish Processing & Native IME Integration

---

## 1. Overview & Current Architecture Baseline

In **Phase 1** and **Phase 2**, the native FlorisBoard foundation was successfully rebranded and extended with a responsive, 4-button **AI Smart Toolbar** (`[ ✨ AI | 🎤 Voice | 🌐 Translate | ⋮ More ]`) integrated into the native Smartbar.

```
┌─────────────────────────────────────────────────────────────┐
│   ✨ AI    │   🎤 Voice   │   🌐 Translate   │    ⋮ More    │  <-- AiToolbarRow (Smartbar)
├─────────────────────────────────────────────────────────────┤
│                                                             │
│              Native FlorisBoard Keyboard                    │
│                 (ABC / 123 / Symbols)                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

The keyboard operates synchronously with zero latency on physical devices. **Phase 3** introduces voice input capabilities while strictly upholding the performance and isolation contracts of the native typing engine.

---

## 2. Proposed Voice Architecture

Voice typing and Telugu speech processing operate in a **completely decoupled, asynchronous layer** that interfaces with the editor only upon receiving finalized or streaming recognition results.

```
User taps 🎤 (AiToolbarRow)
             ↓
     [VoiceController] <----------------- Check / Request RECORD_AUDIO
             ↓ (State: REQUESTING_PERMISSION -> LISTENING)
  [SpeechRecognitionEngine] <----------- Android SpeechRecognizer / On-Device ASR
             ↓ (Raw Speech Result / Locale: te-IN, en-IN, etc.)
     [VoiceTextProcessor]
             ↓
    +--------+--------+
    | Language Check  |
    +--------+--------+
             ├── English / Other ──> Formatted Text
             └── Telugu (te-IN)   ──> [TeluguTransliterationPipeline]
                                              ↓
                                      Telugu Unicode / Tenglish / Hinglish
                                              ↓
                                      Final Text
                                              ↓
                                    [EditorInstance.commitText()]
                                              ↓
                                      Target App Field
```

### Component Breakdown & Necessity Evaluation

| Proposed Component | Necessity | Responsibility & Justification |
| :--- | :--- | :--- |
| **`VoiceController`** | **Essential** | Orchestrates the voice state machine (`IDLE`, `LISTENING`, `PROCESSING`, `ERROR`), manages recognizer lifecycle, and dispatches UI state to the Smartbar / voice overlay. |
| **`VoiceState`** | **Essential** | Lightweight sealed class / StateFlow representing the current voice UI state (idle, listening volume level, partial text, processing, error message). |
| **`SpeechRecognitionEngine`** | **Essential** | Abstraction over Android's `SpeechRecognizer` (`android.speech.SpeechRecognizer`). Binds to the system speech recognition service without requiring custom audio recording pipelines or foreground services. |
| **`VoiceTextProcessor`** | **Essential** | Cleans transcripts (capitalization, auto-spacing, punctuation formatting) before committing to `EditorInstance`. |
| **`TeluguTransliterator`** | **Essential (Deferred)** | Converts Telugu phonetics/Unicode into Tenglish or Hinglish transliteration according to user preference. |
| *`VoiceInputUseCase`* | *Unnecessary Abstraction* | Avoid extra enterprise boilerplate. `VoiceController` directly manages the coroutine pipeline cleanly. |

---

## 3. Permission Strategy & Android IME Constraints

### A. The InputMethodService Constraint
- In Android, an `InputMethodService` is a `Service`, **not an `Activity`**.
- Calling `ActivityCompat.requestPermissions()` or `ActivityResultLauncher` requires an `Activity` window token. A background/foreground service cannot directly invoke the system runtime permission dialog.

### B. Safe Permission Bridge Pattern
1. **Check Status**: When the user taps `🎤 Voice`, `VoiceController` checks:
   ```kotlin
   ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
   ```
2. **If Granted**: Recognition begins immediately in the active IME window.
3. **If Not Granted**: The IME launches a minimal, transparent trampoline Activity (`VoicePermissionBridgeActivity`, configured with `Theme.Translucent.NoTitleBar` and `launchMode="singleTask"`).
4. **Callback**: Once the user taps *Allow* in the system dialog, the bridge activity finishes instantly and triggers `VoiceController.onPermissionGranted()`.

### C. Foreground Service Analysis
- **Is a Foreground Service Required?** **NO.**
  - `SpeechRecognizer.createSpeechRecognizer(context)` communicates via IPC with the system `RecognitionService` (e.g. Google Speech Services or On-Device Assistant).
  - The IME is already a foreground window while displayed on screen.
  - Adding `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_MICROPHONE` would introduce severe **Android 14+ background execution restrictions** (`SecurityException: Starting FGS without visible task`) and create an unwanted persistent status bar notification.
  - Therefore, using direct `SpeechRecognizer` binding with standard `RECORD_AUDIO` is the cleanest, most performant, and standards-compliant approach.

---

## 4. Android Version Considerations (API 30 - 35)

| Android Version | Key Architectural Considerations |
| :--- | :--- |
| **Android 11+ (API 30+)** | Must declare `<queries><intent><action android:name="android.speech.RecognitionService"/></intent></queries>` in `AndroidManifest.xml` so the package manager can bind to the recognition engine. |
| **Android 13+ (API 33+)** | Supports `SpeechRecognizer.createOnDeviceSpeechRecognizer(context)` for 100% offline, zero-network speech recognition where available. |
| **Android 14+ (API 34+)** | Strict enforcement of microphone indicators. Direct `SpeechRecognizer` API adheres cleanly without extra foreground service declarations. |
| **Android 15 (API 35)** | Fully compatible with `RecognitionListener` streaming partial results. |

---

## 5. Voice State Machine

The voice subsystem operates on a strict, finite, non-blocking state machine:

```mermaid
stateDiagram-v2
    [*] --> IDLE
    
    IDLE --> REQUESTING_PERMISSION : User taps 🎤 (No Permission)
    REQUESTING_PERMISSION --> LISTENING : Permission Granted
    REQUESTING_PERMISSION --> IDLE : Permission Denied
    
    IDLE --> LISTENING : User taps 🎤 (Permission OK)
    
    LISTENING --> PROCESSING : End of Speech / Silence Detected
    LISTENING --> CANCELLED : User taps Cancel / Switches App
    LISTENING --> ERROR : Timeout / Audio Error / No Match
    
    PROCESSING --> RESULT : Text Recognized & Transliterated
    PROCESSING --> ERROR : Translation / Processing Failure
    
    RESULT --> IDLE : Text Committed via EditorInstance
    CANCELLED --> IDLE : Cleanup State
    ERROR --> IDLE : Display Transient Error Chip
```

---

## 6. Speech Recognition & Recognition Engine Flow

1. **Trigger**: User taps `🎤 Voice` in `AiToolbarRow`.
2. **Recognizer Setup**:
   - Intent configured with `RecognizerIntent.ACTION_RECOGNIZE_SPEECH`.
   - `EXTRA_LANGUAGE_MODEL`: `LANGUAGE_MODEL_FREE_FORM`.
   - `EXTRA_PARTIAL_RESULTS`: `true` (enables live streaming preview in the Smartbar).
   - `EXTRA_LANGUAGE`: Active keyboard subtype locale or user-selected voice locale (e.g. `te-IN` for Telugu, `en-IN` for English).
3. **Live Feedback**: `onRmsChanged(rmsdB)` updates a mini animated audio visualizer/wave chip in the Smartbar without full keyboard recomposition.
4. **Completion**: Final results arrive in `onResults(Bundle)`.

---

## 7. Telugu / Tenglish / Hinglish Data Flow

When the recognition output is received from a Telugu audio stream:

```
[ Telugu Speech Input ]
         ↓
[ ASR Output: Telugu Unicode ] (e.g., "ఎలా ఉన్నారు")
         ↓
+-------------------------------------------------------------+
|               Transliteration Mode Check                    |
+-------------------------------------------------------------+
         │
         ├── Mode A: Pure Telugu Unicode (Default Telugu)
         │           → "ఎలా ఉన్నారు"
         │
         ├── Mode B: Tenglish (Telugu in English Script)
         │           → "Ela unnaru"
         │
         └── Mode C: Hinglish / Mixed Transliteration
                     → Phonetic script normalization
         ↓
[ Final Cleaned Text ]
         ↓
[ EditorInstance.commitText() ]
```

- **Transliteration Layer Placement**:
  - Encapsulated in `dev.patrickgold.florisboard.ime.ai.voice.transliterator.*`.
  - Runs on `Dispatchers.Default` (off the main thread).
  - Can operate via lightweight on-device mapping tables or async LLM transliteration.

---

## 8. InputConnection & EditorInstance Integration

To insert finalized voice text with 100% safety and zero cursor drift:

1. **API Used**: `FlorisImeService.editorInstance.commitText(finalText)`.
2. **Why `commitText()`**:
   - Inherits full phantom space detection (`EditorInstance.kt`).
   - Automatically handles auto-spacing before punctuation.
   - Correctly handles replace-on-selection if the user highlighted text before tapping voice.
   - Dispatches via native `InputConnection.commitText(text, 1)` without bypassing editor state.
3. **Composing Region Isolation**:
   - Streaming partial results (`onPartialResults`) can optionally display in a dedicated Smartbar preview chip rather than hammering `InputConnection.setComposingText()`, preventing app-side editor flicker in apps like WhatsApp and Instagram.

---

## 9. Lifecycle & Window Management

1. **Window Hidden (`onWindowHidden`)**:
   - If the user closes the keyboard while listening, `SpeechRecognizer.cancel()` and `SpeechRecognizer.destroy()` are invoked immediately.
2. **App Switch / Focus Loss (`onFinishInputView`)**:
   - Voice session is cleanly torn down to release the microphone hardware.
3. **Memory Safety**:
   - `SpeechRecognizer` instance held as a nullable reference; created on demand and destroyed upon session completion to prevent memory leaks.

---

## 10. Privacy & Data Minimization Contract

- **No Always-Listening**: The microphone hardware is activated **only and strictly** after an explicit user tap on `🎤 Voice`.
- **Immediate Teardown**: Hardware audio capture terminates instantly when speech pauses or user cancels.
- **No Background Recording**: No background audio services or background thread recording.
- **Local Priority**: Prefers on-device speech recognition (`createOnDeviceSpeechRecognizer`) whenever supported by the Android device.

---

## 11. Performance & Zero-Lag Isolation Contract

```
┌─────────────────────────────────────────────────────────────┐
│                 CRITICAL ISOLATION RULE                     │
├─────────────────────────────────────────────────────────────┤
│ Normal Keystrokes:                                          │
│   Touch Down → KeyboardManager → EditorInstance → App       │
│   (100% Native, Synchronous, 0ms latency)                   │
├─────────────────────────────────────────────────────────────┤
│ Voice Subsystem:                                            │
│   SpeechRecognizer → Background Flow → Dispatchers.Main     │
│   (Asynchronous, isolated coroutine scope)                  │
└─────────────────────────────────────────────────────────────┘
```

---

## 12. Error Handling & Edge Cases

| Scenario | Handled State | User Experience |
| :--- | :--- | :--- |
| **Microphone Permission Denied** | `ERROR_PERMISSION_DENIED` | Shows non-blocking toast / chip: *"Microphone permission required for voice typing"* |
| **No Speech Recognized / Silence** | `ERROR_NO_MATCH` / `ERROR_SPEECH_TIMEOUT` | Resets to `IDLE` with subtle *"Didn't catch that"* Smartbar hint |
| **Network Unavailable (for Cloud ASR)** | `ERROR_NETWORK` | Fallback to on-device ASR or prompt *"Voice typing offline"* |
| **Incoming Phone Call / Audio Focus Loss** | `ERROR_AUDIO` | Gracefully cancels voice session without crashing |

---

## 13. Recommended Implementation Sequence (For Phase 3B)

1. **Step 1: Manifest & Queries Declaration**
   - Add `android.permission.RECORD_AUDIO`.
   - Add `RecognitionService` query intent in `AndroidManifest.xml`.
2. **Step 2: Permission Bridge Activity**
   - Create `VoicePermissionBridgeActivity.kt` (transparent trampoline).
3. **Step 3: Voice State & Engine**
   - Create `VoiceState.kt` and `SpeechRecognitionEngine.kt` wrapping Android's `SpeechRecognizer`.
4. **Step 4: Smartbar Voice UI**
   - Connect `AiToolbarRow.kt` `🎤 Voice` button to toggle the listening state and show visual wave/status in the Smartbar.
5. **Step 5: Editor Integration**
   - Wire recognition result to `editorInstance.commitText()`.
6. **Step 6: Telugu Transliteration Engine**
   - Integrate Telugu $\rightarrow$ Tenglish/Hinglish processor.

---

## 14. Target Files to Modify in Future Implementation (Phase 3B)

- `app/src/main/AndroidManifest.xml` (Add `RECORD_AUDIO` permission and speech queries)
- `app/src/main/kotlin/dev/patrickgold/florisboard/ime/smartbar/ai/AiToolbarRow.kt` (Connect Voice button to `VoiceController`)
- `app/src/main/kotlin/dev/patrickgold/florisboard/ime/ai/voice/` (New package containing `VoiceController`, `VoiceState`, `SpeechRecognitionEngine`)
- `app/src/main/res/values/strings.xml` (Voice status strings and errors)

---

## 15. Files That Must Remain Untouched

- Core typing pipeline: `KeyboardManager.kt`, `TextKeyboardLayout.kt`, `TextKey.kt`
- Low-level native bindings: `lib/native/**`, `fl_native`
- Native input connection handles: `AbstractEditorInstance.kt`
- Layout computing engine: `LayoutManager.kt`, `ComputingEvaluator.kt`
- Gradle, NDK, CMake build configurations
