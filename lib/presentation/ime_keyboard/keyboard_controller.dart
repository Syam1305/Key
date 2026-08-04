import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/keyboard_layout/keyboard_layout_data.dart';
import '../../core/keyboard_layout/word_dictionary.dart';
import '../../core/platform/ime_channel.dart';
import '../../core/platform/voice_channel.dart';
import 'voice_commands.dart';
import '../../core/keyboard_layout/supported_languages.dart';
import '../../core/platform/translation_channel.dart';
import '../../core/platform/ocr_channel.dart';
import '../../core/ai/ai_repository_factory.dart';
import '../../domain/entities/ai_feature.dart';
import '../../domain/entities/ai_tone.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/entities/key_type.dart';
import '../../domain/entities/shift_state.dart';
import '../../core/text/text_input_helper.dart';
import '../../core/voice/voice_language.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import '../../core/platform/system_channel.dart';
import '../../core/platform/ocr_channel.dart';
import '../../core/keyboard_layout/keyboard_language.dart';
import "../../core/keyboard_layout/keyboard_layout_data.dart";
import '../../core/keyboard_layout/word_dictionary.dart';

enum KeyboardLayer { letters, symbols }

enum ActivePanel {
  none,
  emoji,
  clipboard,
  voice,
  translate,
  ocr,
  ai,
}

OcrScript ocrScript = OcrScript.latin;

class KeyboardController extends ChangeNotifier {
  KeyboardController() {
    _voiceSub = VoiceChannel.events.listen(_handleVoiceEvent);
    _ocrSub = OcrChannel.events.listen(_handleOcrEvent);
    _stateSub = ImeChannel.stateEvents.listen(_handleStateEvent);
  }

  KeyboardLayer layer = KeyboardLayer.letters;
  ShiftState shiftState = ShiftState.off;
  ActivePanel activePanel = ActivePanel.none;

  KeyboardLanguage activeKeyboardLanguage = KeyboardLanguages.enUS;
  bool isLightTheme = false;

  void toggleTheme() {
    isLightTheme = !isLightTheme;
    notifyListeners();
  }

  String _composingWord = '';
  List<String> predictions = const [];

  // --- Host / editor context (Real IME) -----------------------------
  // Previously only `ImeKeyboardView` tracked this from the state
  // stream; it lives here now too because privacy gating (password
  // fields) and sentence-boundary tracking are controller concerns, not
  // widget concerns.
  String? hostPackage;
  int currentInputType = 0;
  StreamSubscription<Map<String, dynamic>>? _stateSub;

  // --- Typing-assist state (auto-capitalize / double-space-to-period) -
  String? _lastCommittedChar;
  bool _lastCommittedWasSpace = false;

  static const _typeMaskClass = 0x0000000f;
  static const _typeMaskVariation = 0x00000ff0;
  static const _typeClassText = 0x00000001;
  static const _typeClassNumber = 0x00000002;
  static const _typeTextVariationPassword = 0x00000080;
  static const _typeTextVariationVisiblePassword = 0x00000090;
  static const _typeTextVariationWebPassword = 0x000000e0;
  static const _typeNumberVariationPassword = 0x00000010;

  /// Mirrors Android's `InputType` bitmask so predictions/auto-cap are
  /// disabled in password fields — the "Privacy Boundary" called out in
  /// `KeyboardStateChannel`'s doc comment, implemented here.
  bool get isPasswordField {
    final cls = currentInputType & _typeMaskClass;
    final variation = currentInputType & _typeMaskVariation;
    if (cls == _typeClassText) {
      return variation == _typeTextVariationPassword ||
          variation == _typeTextVariationVisiblePassword ||
          variation == _typeTextVariationWebPassword;
    }
    if (cls == _typeClassNumber) {
      return variation == _typeNumberVariationPassword;
    }
    return false;
  }

  void _handleStateEvent(Map<String, dynamic> event) {
    switch (event['event']) {
      case 'keyboard_shown':
        hostPackage = event['hostPackage'] as String?;
        currentInputType = (event['inputType'] as num?)?.toInt() ?? 0;
        _lastCommittedChar = null;
        _lastCommittedWasSpace = false;
        notifyListeners();
        break;

      case 'keyboard_hidden':
        hostPackage = null;
        currentInputType = 0;
        notifyListeners();
        break;
    }
  }

  // Voice state (Phase 6).
  bool isListening = false;
  String liveTranscript = '';
  double micLevel = 0;
  String? voiceError;
  int _lastVoiceCommitLength = 0;
  StreamSubscription<Map<String, dynamic>>? _voiceSub;

  bool isProcessingOcr = false;
  String ocrText = '';
  String? ocrError;

  final AIRepository _aiRepository = AIRepositoryFactory.create();

  AIFeature aiFeature = AIFeature.rewrite;
  AITone aiTone = AITone.professional;

  String aiInputText = '';
  String aiOutputText = '';

  List<String> aiSmartReplies = const [];

  bool isProcessingAi = false;

  String? aiError;
  StreamSubscription<Map<String, dynamic>>? _ocrSub;

// ===================== Phase 7 - Translation =====================

  SupportedLanguage sourceLanguage = SupportedLanguages.byCode('en');

  SupportedLanguage targetLanguage = SupportedLanguages.byCode('hi');

  String translateInput = '';

  String translateOutput = '';

  bool isTranslating = false;

  String? translateError;

  final List<String> clipboardItems = [
    'The quick brown fox jumps over the lazy dog.',
    'Let\'s make it a productive day!',
    '10 AM tomorrow works for me.',
  ];

  List<List<KeyboardKey>> get currentRows => layer == KeyboardLayer.letters
      ? KeyboardLayoutData.basicQwerty
      : KeyboardLayoutData.symbols;

  bool get isShiftActive => shiftState != ShiftState.off;

  void handleKey(KeyboardKey key) {
    switch (key.type) {
      case KeyType.character:
        _typeCharacter(key.label);
        break;
      case KeyType.space:
        _handleSpace();
        break;
      case KeyType.backspace:
        _handleBackspace();
        break;
      case KeyType.enter:
        _commitComposingAnd(null);
        ImeChannel.sendEnter();
        // A new line is a fresh sentence boundary regardless of what
        // was typed before it.
        _lastCommittedChar = null;
        _lastCommittedWasSpace = false;
        break;
      case KeyType.shift:
        _cycleShift();
        break;
      case KeyType.symbols:
        layer = KeyboardLayer.symbols;
        notifyListeners();
        break;
      case KeyType.letters:
        layer = KeyboardLayer.letters;
        notifyListeners();
        break;
      case KeyType.globe:
        _cycleKeyboardLanguage();
        break;
    }
  }

  void _cycleKeyboardLanguage() {
    final list = KeyboardLanguages.available;
    final currentIndex =
        list.indexWhere((l) => l.code == activeKeyboardLanguage.code);
    activeKeyboardLanguage = list[(currentIndex + 1) % list.length];
    layer = KeyboardLayer.letters;
    notifyListeners();
  }

  List<String> longPressOptions(KeyboardKey key) {
    if (key.type != KeyType.character) return const [];
    return activeKeyboardLanguage.longPressVariants[key.label.toLowerCase()] ??
        const [];
  }

  void typeLongPressVariant(String variant) => _typeCharacter(variant);

  void applyPunctuation(String symbol) {
    _commitComposingAnd(symbol);
  }

  /// Punctuation that ends whatever word is being composed rather than
  /// being glued onto the end of it — without this, typing "hello." would
  /// leave "hello." sitting in the composing buffer forever, which both
  /// breaks prefix predictions for the next word and defeats sentence-end
  /// detection for auto-capitalization.
  static const _autoCommitChars = {'.', ',', '!', '?'};

  void _typeCharacter(String rawChar) {
    if (_autoCommitChars.contains(rawChar) && !isShiftActive) {
      _commitComposingAnd(rawChar);
      return;
    }

    final startingNewWord = _composingWord.isEmpty;
    if (startingNewWord &&
        shiftState == ShiftState.off &&
        !isPasswordField &&
        TextInputHelper.isSentenceEnd(_lastCommittedChar)) {
      // Auto-capitalize: reuse the existing single-shift mechanism so
      // this one letter capitalizes and shift then falls back off,
      // exactly like a manual shift-tap would.
      shiftState = ShiftState.on;
    }

    final char = isShiftActive ? rawChar.toUpperCase() : rawChar;
    _composingWord += char;
    _lastCommittedChar = null;
    _lastCommittedWasSpace = false;
    ImeChannel.setComposingText(_composingWord);
    _updatePredictions();

    if (shiftState == ShiftState.on) {
      shiftState = ShiftState.off;
    }
    notifyListeners();
  }

  void _handleBackspace() {
    if (_composingWord.isNotEmpty) {
      _composingWord = _composingWord.substring(0, _composingWord.length - 1);
      if (_composingWord.isEmpty) {
        ImeChannel.finishComposingText();
        ImeChannel.deleteSurroundingText(before: 1, after: 0);
      } else {
        ImeChannel.setComposingText(_composingWord);
      }
    } else {
      ImeChannel.deleteSurroundingText(before: 1, after: 0);
    }
    _updatePredictions();
    notifyListeners();
  }

  /// Space bar: commits the composing word as normal, *unless* the user
  /// just typed a space with nothing composed since — in which case this
  /// is a double-space-to-period tap, so the pending space is replaced
  /// with ". ".
  void _handleSpace() {
    if (_composingWord.isEmpty &&
        TextInputHelper.isDoubleSpace(
          lastCommittedWasSpace: _lastCommittedWasSpace,
        )) {
      ImeChannel.deleteSurroundingText(before: 1, after: 0);
      ImeChannel.commitText('. ');
      _lastCommittedChar = '.';
      _lastCommittedWasSpace = false;
      predictions = isPasswordField
          ? const []
          : WordDictionary.nextWordSuggestions(afterSentenceEnd: true);
      notifyListeners();
      return;
    }
    _commitComposingAnd(' ');
  }

  void _commitComposingAnd(String? trailing) {
    if (_composingWord.isNotEmpty) {
      ImeChannel.finishComposingText();
      _composingWord = '';
    }
    if (trailing != null) {
      ImeChannel.commitText(trailing);
      _lastCommittedChar = trailing.isNotEmpty
          ? trailing[trailing.length - 1]
          : _lastCommittedChar;
      _lastCommittedWasSpace = trailing == ' ';
    }

    predictions = isPasswordField
        ? const []
        : WordDictionary.nextWordSuggestions(
            afterSentenceEnd: TextInputHelper.isSentenceEnd(_lastCommittedChar),
          );
    notifyListeners();
  }

  void acceptPrediction(String word) {
    final atSentenceStart = _composingWord.isEmpty &&
        TextInputHelper.isSentenceEnd(_lastCommittedChar);
    final display =
        (isShiftActive || atSentenceStart) ? _capitalize(word) : word;

    ImeChannel.setComposingText(display);
    ImeChannel.finishComposingText();
    ImeChannel.commitText(' ');

    _composingWord = '';
    shiftState = ShiftState.off;
    _lastCommittedChar = ' ';
    _lastCommittedWasSpace = true;

    predictions =
        isPasswordField ? const [] : WordDictionary.nextWordSuggestions();
    notifyListeners();
  }

  static String _capitalize(String word) =>
      word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);

  void _updatePredictions() {
    predictions = isPasswordField
        ? const []
        : WordDictionary.suggestionsFor(_composingWord);
  }

  void _cycleShift() {
    shiftState = switch (shiftState) {
      ShiftState.off => ShiftState.on,
      ShiftState.on => ShiftState.capsLock,
      ShiftState.capsLock => ShiftState.off,
    };
    notifyListeners();
  }

  void toggleEmojiPanel() {
    activePanel =
        activePanel == ActivePanel.emoji ? ActivePanel.none : ActivePanel.emoji;
    notifyListeners();
  }

  void toggleClipboardPanel() {
    activePanel = activePanel == ActivePanel.clipboard
        ? ActivePanel.none
        : ActivePanel.clipboard;
    notifyListeners();
  }

  void toggleTranslatePanel() {
    activePanel = activePanel == ActivePanel.translate
        ? ActivePanel.none
        : ActivePanel.translate;

    notifyListeners();
  }

  void toggleOcrPanel() {
    if (activePanel == ActivePanel.ocr) {
      activePanel = ActivePanel.none;
    } else {
      resetOcrToChooser();
      activePanel = ActivePanel.ocr;
    }
    notifyListeners();
  }

  Future<void> toggleAiPanel() async {
    if (activePanel == ActivePanel.ai) {
      activePanel = ActivePanel.none;
      notifyListeners();
      return;
    }

    aiOutputText = '';
    aiSmartReplies = const [];
    aiError = null;

    activePanel = ActivePanel.ai;
    notifyListeners();

    final existing = await ImeChannel.getTextBeforeCursor(maxLength: 300);

    aiInputText = existing;

    notifyListeners();
  }

  void resetOcrToChooser() {
    ocrText = '';
    ocrError = null;
    isProcessingOcr = false;
  }

  void retryOcr() {
    resetOcrToChooser();
    notifyListeners();
  }

  void closePanel() {
    if (activePanel == ActivePanel.voice && isListening) {
      VoiceChannel.stopListening();
    }
    activePanel = ActivePanel.none;
    notifyListeners();
  }

  void commitEmoji(String emoji) {
    ImeChannel.commitText(emoji);
  }

  void commitClipboardText(String text) {
    ImeChannel.commitText(text);
    activePanel = ActivePanel.none;
    notifyListeners();
  }

  void sendClipboardItemToTranslate(String text) {
    translateInput = text;
    translateOutput = '';
    translateError = null;
    activePanel = ActivePanel.translate;
    notifyListeners();
  }

  Future<void> startOcrCamera() async {
    ocrText = '';
    ocrError = null;
    isProcessingOcr = true;
    activePanel = ActivePanel.ocr;
    notifyListeners();

    await OcrChannel.captureFromCamera(
      script: ocrScript,
    );
  }

  Future<void> startOcrGallery() async {
    ocrText = '';
    ocrError = null;
    isProcessingOcr = true;
    activePanel = ActivePanel.ocr;
    notifyListeners();

    await OcrChannel.pickFromGallery(
      script: ocrScript,
    );
  }

  void cycleOcrScript() {
    final list = OcrScripts.available;
    final currentIndex = list.indexOf(ocrScript);
    ocrScript = list[(currentIndex + 1) % list.length];
    notifyListeners();
  }

  Future<void> copyOcrText() async {
    if (ocrText.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: ocrText));
  }

  Future<void> speakOcrText() async {
    if (ocrText.isEmpty) return;
    await SystemChannel.speak(ocrText);
  }

  Future<void> shareOcrText() async {
    if (ocrText.isEmpty) return;
    await SystemChannel.shareText(ocrText);
  }

  void _handleOcrEvent(Map<String, dynamic> event) {
    switch (event['event']) {
      case 'result':
        isProcessingOcr = false;
        ocrText = (event['text'] as String?) ?? '';
        ocrError = null;
        notifyListeners();
        break;

      case 'error':
        isProcessingOcr = false;
        ocrError =
            (event['message'] as String?) ?? 'Could not read text from image';
        notifyListeners();
        break;

      case 'cancelled':
        isProcessingOcr = false;
        activePanel = ActivePanel.none;
        notifyListeners();
        break;
    }
  }

  void insertOcrText() {
    if (ocrText.isEmpty) return;

    ImeChannel.commitText('$ocrText ');

    activePanel = ActivePanel.none;
    ocrText = '';

    notifyListeners();
  }

  void sendOcrTextToTranslate() {
    if (ocrText.isEmpty) return;

    translateInput = ocrText;
    translateOutput = '';
    translateError = null;

    activePanel = ActivePanel.translate;

    notifyListeners();
  }

  void setAiFeature(AIFeature feature) {
    aiFeature = feature;
    aiOutputText = '';
    aiSmartReplies = const [];
    aiError = null;
    notifyListeners();
  }

  void setAiTone(AITone tone) {
    aiTone = tone;
    notifyListeners();
  }

  void setAiInputText(String text) {
    aiInputText = text;
    notifyListeners();
  }

  Future<void> runAi() async {
    if (aiInputText.trim().isEmpty) return;

    isProcessingAi = true;
    aiError = null;
    notifyListeners();

    if (aiFeature == AIFeature.smartReply) {
      final result = await _aiRepository.smartReplies(aiInputText);

      result.when(
        success: (replies) => aiSmartReplies = replies,
        failure: (f) => aiError = f.message,
      );

      isProcessingAi = false;
      notifyListeners();
      return;
    }

    final result = switch (aiFeature) {
      AIFeature.rewrite => await _aiRepository.rewrite(aiInputText, aiTone),
      AIFeature.grammarFix => await _aiRepository.fixGrammar(aiInputText),
      AIFeature.summarize => await _aiRepository.summarize(aiInputText),
      AIFeature.continueWriting =>
        await _aiRepository.continueWriting(aiInputText),
      AIFeature.smartReply => throw StateError('handled above'),
    };

    result.when(
      success: (text) => aiOutputText = text,
      failure: (f) => aiError = f.message,
    );

    isProcessingAi = false;
    notifyListeners();
  }

  void insertAiOutput(String text) {
    if (text.isEmpty) return;

    ImeChannel.commitText('$text ');

    activePanel = ActivePanel.none;

    aiInputText = '';
    aiOutputText = '';
    aiSmartReplies = const [];

    notifyListeners();
  }

  // --- Voice (Phase 6) ---------------------------------------------------

  Future<void> toggleVoice() async {
    if (isListening) {
      await VoiceChannel.stopListening();
      return;
    }
    _commitComposingAnd(null);
    liveTranscript = '';
    voiceError = null;
    activePanel = ActivePanel.voice;
    notifyListeners();
    await VoiceChannel.startListening(languageTag: activeVoiceLanguage.tag);
  }

  Future<void> cycleVoiceLanguage() async {
    if (isListening) {
      await VoiceChannel.stopListening();
    }
    final list = VoiceLanguages.all;
    final currentIndex =
        list.indexWhere((l) => l.code == activeVoiceLanguage.code);
    activeVoiceLanguage = list[(currentIndex + 1) % list.length];
    notifyListeners();
  }

  void toggleVoiceTranslation() {
    translateVoiceInput = !translateVoiceInput;
    notifyListeners();
  }

  void _handleVoiceEvent(Map<String, dynamic> event) {
    switch (event['event']) {
      case 'listening_started':
        isListening = true;
        voiceError = null;
        notifyListeners();
        break;

      case 'partial_result':
        liveTranscript = (event['text'] as String?) ?? '';
        notifyListeners();
        break;

      case 'rms_changed':
        final level = (event['level'] as num?)?.toDouble() ?? 0;
        micLevel = ((level + 2) / 12).clamp(0.0, 1.0);
        notifyListeners();
        break;

      case 'final_result':
        _handleFinalTranscript((event['text'] as String?) ?? '');
        break;

      case 'listening_stopped':
        isListening = false;
        notifyListeners();
        break;

      case 'permission_required':
        isListening = false;
        voiceError =
            'Enable microphone access in the AI Smart Keyboard Pro app';
        notifyListeners();
        break;

      case 'error':
        isListening = false;
        voiceError = (event['message'] as String?) ?? 'Voice recognition error';
        notifyListeners();
        break;
    }
  }

  Future<void> _handleFinalTranscript(String raw) async {
    final action = VoiceCommands.resolve(raw);

    switch (action.kind) {
      case VoiceActionKind.deleteLast:
        if (_lastVoiceCommitLength > 0) {
          ImeChannel.deleteSurroundingText(
            before: _lastVoiceCommitLength,
            after: 0,
          );
          _lastVoiceCommitLength = 0;
        }
        break;

      case VoiceActionKind.clearAll:
        await ImeChannel.deleteAll();
        _lastVoiceCommitLength = 0;
        _lastCommittedChar = null;
        _lastCommittedWasSpace = false;
        break;

      case VoiceActionKind.commitText:
        var textToCommit = action.text!;

        if (translateVoiceInput &&
            activeVoiceLanguage.code != targetLanguage.code) {
          isTranslatingVoice = true;
          notifyListeners();
          try {
            final translated = await TranslationChannel.translate(
              text: textToCommit,
              sourceCode: activeVoiceLanguage.code,
              targetCode: targetLanguage.code,
            );
            if (translated.trim().isNotEmpty) {
              textToCommit = '$translated ';
            }
          } catch (_) {
            // Keep the original transcript rather than losing the
            // dictation if translation fails.
          } finally {
            isTranslatingVoice = false;
          }
        }

        ImeChannel.commitText(textToCommit);
        _lastVoiceCommitLength = textToCommit.length;
        _lastCommittedChar = textToCommit.isNotEmpty
            ? textToCommit[textToCommit.length - 1]
            : _lastCommittedChar;
        _lastCommittedWasSpace = textToCommit.endsWith(' ');
        break;

      case VoiceActionKind.noop:
        break;
    }

    isListening = false;
    liveTranscript = '';
    activePanel = ActivePanel.none;
    notifyListeners();
  }

  VoiceLanguage activeVoiceLanguage = VoiceLanguages.enUS;
  bool translateVoiceInput = false;
  bool isTranslatingVoice = false;

  // ===================== Phase 7 - Translation =====================

  void setSourceLanguage(SupportedLanguage lang) {
    sourceLanguage = lang;
    notifyListeners();
  }

  void setTargetLanguage(SupportedLanguage lang) {
    targetLanguage = lang;
    notifyListeners();
  }

  void swapLanguages() {
    final tmp = sourceLanguage;
    sourceLanguage = targetLanguage;
    targetLanguage = tmp;

    final tmpText = translateInput;
    translateInput = translateOutput;
    translateOutput = tmpText;

    notifyListeners();
  }

  void setTranslateInput(String text) {
    translateInput = text;
    notifyListeners();
  }

  Future<void> runTranslation() async {
    if (translateInput.trim().isEmpty) return;

    isTranslating = true;
    translateError = null;
    notifyListeners();

    try {
      final detected = await TranslationChannel.detectLanguage(translateInput);

      if (detected != null &&
          detected != sourceLanguage.code &&
          SupportedLanguages.all.any((l) => l.code == detected)) {
        sourceLanguage = SupportedLanguages.byCode(detected);
      }

      final result = await TranslationChannel.translate(
        text: translateInput,
        sourceCode: sourceLanguage.code,
        targetCode: targetLanguage.code,
      );

      translateOutput = result;
    } catch (e) {
      translateError = 'Could not translate — model may still be downloading';
    } finally {
      isTranslating = false;
      notifyListeners();
    }
  }

  void insertTranslation() {
    if (translateOutput.isEmpty) return;

    ImeChannel.commitText('$translateOutput ');

    activePanel = ActivePanel.none;
    translateInput = '';
    translateOutput = '';

    notifyListeners();
  }

  @override
  void dispose() {
    _voiceSub?.cancel();
    _ocrSub?.cancel();
    _stateSub?.cancel();
    super.dispose();
  }
}
