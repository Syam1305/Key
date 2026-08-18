# Phase 3C — AI Language Engine Architecture Document
## AI Smart Keyboard Pro — Provider-Independent Indic Speech & Language Processing System

---

## 1. Executive Summary & Objective

The objective of **Phase 3C** is to establish a modular, provider-independent AI Language Engine architecture for **AI Smart Keyboard Pro**. This system empowers the keyboard with high-precision Indic language processing:

1. **Telugu Speech $\rightarrow$ Telugu Unicode Text**
2. **Telugu Unicode Text $\rightarrow$ Tenglish** (Telugu expressed phonetically in Latin/Roman script)
3. **Telugu Unicode Text $\rightarrow$ English** (Semantic translation)
4. **Telugu Unicode Text $\rightarrow$ Hindi / Hinglish** (Semantic translation + Romanized script)
5. **Code-Mixed Speech & Text** (Seamless handling of hybrid sentences like *"Nenu tomorrow college ki vellali"* or *"Naku today meeting undi"*)

### Strict Non-Negotiable Rules:
- **Baseline Stability**: Normal keystroke typing, layout switching, candidate generation, and `InputConnection` lifecycle must remain 100% synchronous, local, and unaffected (0ms added latency).
- **Decoupled Engine**: The keyboard UI and `VoiceController` interact **only through abstract interfaces**. The engine implementation can be swapped dynamically between **On-Device (ONNX/Sherpa)**, **Self-Hosted Inference (FastAPI/Triton)**, or **Cloud APIs (Sarvam AI / BHASHINI)** with zero UI changes.
- **No Direct Model Bloat**: Large AI models are not bundled into the APK unless explicitly optimized and quantized for on-device mobile inference.

---

## 2. System Architecture & Layered Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           IME UI & Smartbar                             │
│       [ ✨ AI ]     [ 🎤 Voice / Listening ]     [ 🌐 Translate ]       │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ User Tap / Audio Stream
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                            VoiceController                              │
│         (Finite State Machine: IDLE ↔ LISTENING ↔ PROCESSING)           │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ Audio / PCM Stream
                                     ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    LanguagePipelineOrchestrator                         │
│   (Coordinates ASR, Language Detection, Transliteration & Translation)  │
└───────┬───────────────────┬─────────────────────┬───────────────────┬───┘
        │                   │                     │                   │
        ▼                   ▼                     ▼                   ▼
┌──────────────┐    ┌──────────────┐      ┌──────────────┐    ┌──────────────┐
│    Speech    │    │   Language   │      │Transliterate │    │ Translation  │
│ Recognition  │    │  Detection   │      │    Engine    │    │    Engine    │
│    Engine    │    │    Engine    │      │ (IndicXlit)  │    │ (IndicTrans2)│
└───────┬──────┘    └───────┬──────┘      └───────┬──────┘    └───────┬──────┘
        │                   │                     │                   │
  ┌─────┴───────┐     ┌─────┴───────┐       ┌─────┴───────┐     ┌─────┴───────┐
  │• Android    │     │• FastText   │       │• IndicXlit  │     │• IndicTrans2│
  │• Conformer  │     │• CLD3       │       │  (ONNX/API) │     │  (ONNX/API) │
  │• Whisper    │     │• Regex/Heur │       │• Rule-based │     │• Sarvam     │
  │• Sarvam ASR │     │• LLM router │       │  Fallback   │     │• BHASHINI   │
  │• BHASHINI   │     └─────────────┘       └─────────────┘     └─────────────┘
  └─────────────┘
                                     │
                                     ▼ Final Cleaned Text String
┌─────────────────────────────────────────────────────────────────────────┐
│                FlorisBoard Native EditorInstance                        │
│            (editorInstance.commitText() → Target App Field)             │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Core Abstractions & Interfaces

To maintain strict provider independence, the core interfaces are defined as follows:

### A. `SpeechRecognitionEngine`
```kotlin
interface SpeechRecognitionEngine {
    val engineId: String
    val isOnlineRequired: Boolean

    suspend fun startRecognition(
        config: RecognitionConfig,
        listener: RecognitionListener,
    )
    fun stopRecognition()
    fun cancel()
    fun destroy()
}

data class RecognitionConfig(
    val languageLocale: String, // e.g. "te-IN", "en-IN"
    val enablePartialResults: Boolean = true,
    val sampleRateHertz: Int = 16000,
    val enablePunctuation: Boolean = true,
)
```

### B. `LanguageDetectionEngine`
```kotlin
interface LanguageDetectionEngine {
    data class LanguageScore(val languageCode: String, val confidence: Float)

    suspend fun detectLanguage(text: String): LanguageScore
    suspend fun detectTokenLanguages(text: String): List<TokenLanguageTag>
}

data class TokenLanguageTag(
    val token: String,
    val language: String, // "te", "en", "hi", "punct"
    val isCodeMixed: Boolean,
)
```

### C. `TransliterationEngine` (IndicXlit Abstraction)
```kotlin
interface TransliterationEngine {
    suspend fun transliterate(
        text: String,
        sourceLanguage: String, // "te" (Telugu)
        targetScript: String,    // "Latn" (Roman/English characters)
    ): TransliterationResult
}

data class TransliterationResult(
    val outputText: String,
    val alternatives: List<String> = emptyList(),
)
```

### D. `TranslationEngine` (IndicTrans2 Abstraction)
```kotlin
interface TranslationEngine {
    suspend fun translate(
        text: String,
        sourceLanguage: String, // "te"
        targetLanguage: String, // "en", "hi"
    ): TranslationResult
}

data class TranslationResult(
    val translatedText: String,
    val sourceLanguage: String,
    val targetLanguage: String,
)
```

---

## 4. Technology Stack Deep-Dive

### A. AI4Bharat Open-Source Stack (Preferred Baseline)

| Component | AI4Bharat Model | Description & Role |
| :--- | :--- | :--- |
| **ASR (Speech-to-Text)** | **IndicConformer / IndicWhisper** | Conformer-CTC and Whisper-based state-of-the-art ASR trained on 22 Indic languages + English. High Telugu acoustic accuracy across Indian accents. |
| **Transliteration** | **IndicXlit** | Sequence-to-Sequence phonetic transliteration for Roman $\leftrightarrow$ Indic scripts. Converts Telugu Unicode into fluent Tenglish. |
| **Translation** | **IndicTrans2** | 1B/200M parameter Transformer trained specifically for Indic $\leftrightarrow$ Indic and Indic $\leftrightarrow$ English with high BLEU/chrF scores. |

### B. Cloud & Fallback Providers

1. **Sarvam AI (India-Focused GenAI API)**:
   - *Saarika*: Indic speech recognition optimized for Indian English, Telugu, and Hindi code-mixed speech.
   - *Mayura*: Real-time Indic translation with low latency.
2. **BHASHINI (Government of India Open NLP Platform / ULCA APIs)**:
   - Provides standardized REST/gRPC endpoints for ASR, NMT (translation), and transliteration across all official Indian languages.
3. **Android Native SpeechRecognizer (Offline/Fallback)**:
   - Zero-configuration on-device fallback when no network or external inference server is reachable.

---

## 5. Telugu / Tenglish / Hinglish Processing Pipeline

```mermaid
flowchart TD
    A[Raw Speech / Audio Input] --> B[Speech Recognition Engine]
    B -->|Recognized Telugu Unicode| C{Output Mode Selection}
    
    C -->|Pure Telugu| D[Telugu Unicode Text: 'నాకు చాలా ఆకలిగా ఉంది']
    
    C -->|Tenglish| E[Transliteration Engine: IndicXlit]
    E --> F[Tenglish Text: 'Naaku chaala aakaliga undi']
    
    C -->|English Translation| G[Translation Engine: IndicTrans2]
    G --> H[English Text: 'I am very hungry']
    
    C -->|Hinglish| I[Translation Engine: IndicTrans2 te → hi]
    I -->|Hindi Unicode: 'मुझे बहुत भूख लगी है'| J[Transliteration Engine: IndicXlit hi → Latn]
    J --> K[Hinglish Text: 'Mujhe bahut bhookh lagi hai']
    
    D --> L[EditorInstance.commitText]
    F --> L
    H --> L
    K --> L
    L --> M[Target Application Field]
```

### Why Hinglish Requires Translation + Transliteration:
- **Tenglish** is *direct phonetic transliteration* of Telugu words into English script ($\text{Telugu Phonemes} \rightarrow \text{Latin Letters}$).
- **Hinglish** is *semantic translation* into Hindi grammar and vocabulary, followed by *transliteration into Roman script* ($\text{Telugu} \rightarrow \text{Hindi Meaning} \rightarrow \text{Roman Letters}$).

---

## 6. Code-Mixed Language Strategy ("Nenu tomorrow college ki vellali")

Indian speakers frequently mix Telugu and English in natural conversation (*Code-Switching*). The architecture handles this through a **Hybrid Token Routing Strategy**:

```
Input Audio: "Nenu tomorrow college ki vellali"
                     ↓
[IndicConformer / Whisper Multi-Task ASR]
                     ↓
Raw Output: "నేను tomorrow college కి వెళ్ళాలి" (Code-mixed text)
                     ↓
[Token Language Analyzer]
  ├── Telugu Tokens: ["నేను", "కి", "వెళ్ళాలి"]
  └── English Tokens: ["tomorrow", "college"]
                     ↓
+-------------------------------------------------------------+
|              Processing based on Target Mode                |
+-------------------------------------------------------------+
├── If Target = Tenglish:
│   - Transliterate Telugu tokens: "నేను" → "Nenu", "కి" → "ki", "వెళ్ళాలి" → "vellali"
│   - Preserve English tokens: "tomorrow", "college"
│   - Result: "Nenu tomorrow college ki vellali"
│
├── If Target = Pure Telugu:
│   - Keep Telugu Unicode: "నేను tomorrow college కి వెళ్ళాలి"
│
└── If Target = English:
    - IndicTrans2 parses mixed context: "I have to go to college tomorrow"
```

---

## 7. Deployment Modes Comparison Matrix

| Metric | 1. Fully On-Device (Edge) | 2. Self-Hosted Server (Local/Private) | 3. Cloud Provider (Sarvam / BHASHINI) |
| :--- | :--- | :--- | :--- |
| **Model Size** | 25 MB – 85 MB (INT8 / ONNX quantized) | 500 MB – 4 GB (FP16 / Full precision) | Hosted remotely (0 MB local) |
| **RAM Requirement** | 120 MB – 250 MB peak | < 15 MB on phone | < 15 MB on phone |
| **CPU/GPU Demand** | Moderate mobile NPU / CPU | Zero phone compute | Zero phone compute |
| **First-Token Latency** | **150 ms – 300 ms** (Instant, local) | 300 ms – 600 ms (LAN / Home Server) | 400 ms – 1200 ms (Depends on WAN) |
| **Network Requirement** | **100% Offline (No Internet)** | Local WiFi / Tailscale / WireGuard | Continuous Internet connection |
| **Privacy** | **Absolute (Data never leaves phone)** | High (Data stays on user's server) | Medium (Subject to provider policy) |
| **APK Size Impact** | +30 MB – 60 MB (Dynamic feature pack) | **+0 MB** (Standard REST/gRPC client) | **+0 MB** (Standard HTTP client) |
| **Battery Impact** | Moderate during continuous voice | Minimal | Minimal (Radio transmission only) |
| **Complexity** | High (ONNX Runtime Mobile C++ JNI) | Low (Clean HTTP/gRPC coroutines) | Low (Standard OpenAPI client) |

---

## 8. Zero-Lag Performance & Threading Isolation

```
┌─────────────────────────────────────────────────────────────┐
│                 CRITICAL ISOLATION CONTRACT                 │
├─────────────────────────────────────────────────────────────┤
│ 1. Keystroke Path (Main Thread):                            │
│    Touch Down → KeyboardManager → EditorInstance → App      │
│    (100% Native, Synchronous, Zero Locks, 0ms overhead)     │
├─────────────────────────────────────────────────────────────┤
│ 2. Voice & AI Path (Background Coroutines):                 │
│    Microphone → Dispatchers.IO (Audio/Net) →                │
│    Dispatchers.Default (JSON/Tokenizing) →                  │
│    Main Thread (Single commitText call)                     │
└─────────────────────────────────────────────────────────────┘
```

- No AI state synchronization or network call ever blocks the UI thread.
- If a network request times out or an inference model stalls, the main keyboard remains 100% responsive for typing.

---

## 9. Privacy Model & User Transparency

- **Tier 1 (On-Device)**: Audio waveform is streamed into local RAM buffer; discarded immediately after inference. Zero disk writes, zero network sockets opened.
- **Tier 2 (Self-Hosted)**: Audio/text is sent over TLS strictly to the user-configured host endpoint.
- **Tier 3 (Cloud)**: User must explicitly configure API keys or agree to cloud processing before audio leaves the device.

---

## 10. Hardware Benchmark & Test Suite Plan (Device: `3efcefc9`)

Before finalizing between on-device and server inference, the following test phrase benchmark suite will be measured on physical hardware:

### Benchmark Evaluation Suite (20 Representative Phrases)

#### Category A: Pure Telugu Expressions
1. `"నాకు చాలా ఆకలిగా ఉంది"` *(I am very hungry)*
2. `"మీరు ఎప్పుడు వస్తున్నారు?"` *(When are you coming?)*
3. `"ఈరోజు వాతావరణం చాలా బాగుంది"` *(Today's weather is very good)*
4. `"దయచేసి కాస్త సహాయం చేయగలరా?"` *(Can you please help me a little?)*

#### Category B: Telugu + English Code-Mixed
5. `"Nenu tomorrow college ki vellali"` *(I have to go to college tomorrow)*
6. `"Naku today important meeting undi"` *(I have an important meeting today)*
7. `"Project submit chesava leda?"` *(Did you submit the project or not?)*
8. `"Location share cheyi, nenu five minutes lo vastha"` *(Share location, I'll come in 5 minutes)*

#### Category C: Casual & WhatsApp Conversations
9. `"Enti bro, em chestunnav?"` *(What's up bro, what are you doing?)*
10. `"Tiffin chesava?"` *(Did you have breakfast?)*
11. `"Chusi cheptha bro"` *(I'll check and tell you bro)*
12. `"Ok done, repu kaluddam"` *(Ok done, let's meet tomorrow)*

#### Category D: Names, Technical & Academic
13. `"Hyderabad lo software jobs ela unnayi?"` *(How are software jobs in Hyderabad?)*
14. `"Machine Learning course start ayyindi"` *(The Machine Learning course has started)*
15. `"Syam phone number note chesukondi"` *(Please note down Syam's phone number)*
16. `"Train number 12727 timing entha?"` *(What is the timing of train number 12727?)*

#### Category E: Long Sentences & Complex Phonetics
17. `"మేము వచ్చే వారం తిరుపతి వెళ్లాలని అనుకుంటున్నాము"` *(We are planning to go to Tirupati next week)*
18. `"Repu morning early ga levali endukante exams start avutunnayi"` *(Have to wake up early tomorrow morning because exams are starting)*
19. `"Online payment fail ayyindi, amount account nunchi cut ayyindi"` *(Online payment failed, amount got deducted from account)*
20. `"Andariki namaskaram, AI Smart Keyboard Pro chala bagundi"` *(Greetings everyone, AI Smart Keyboard Pro is very good)*

---

## 11. Recommended Implementation Sequence (Roadmap)

```
Phase 3C (Complete)  ──► Architecture & Abstract Interfaces Defined
       ↓
Phase 3D-1           ──► Language Pipeline Orchestrator & Remote API Client (Sarvam / Self-Hosted)
       ↓
Phase 3D-2           ──► Telugu Speech → Telugu Unicode & Tenglish Engine
       ↓
Phase 3D-3           ──► Telugu → English & Hinglish Translation Layer
       ↓
Phase 3E             ──► On-Device ONNX / Sherpa Inference Optimization & Benchmark on Device 3efcefc9
```
