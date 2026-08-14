import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../core/keyboard_layout/keyboard_layout_data.dart';
import '../../core/keyboard_layout/keyboard_language.dart';
import '../../core/keyboard_layout/word_dictionary.dart';
import '../../core/keyboard_layout/supported_languages.dart';
import '../../core/platform/ime_channel.dart';
import '../../core/platform/voice_channel.dart';
import '../../core/platform/translation_channel.dart';
import '../../core/platform/ocr_channel.dart';
import '../../core/platform/system_channel.dart';
import '../../core/ai/ai_repository_factory.dart';
import '../../core/text/text_input_helper.dart';
import '../../core/voice/voice_language.dart';
import '../../domain/entities/ai_feature.dart';
import '../../domain/entities/ai_tone.dart';
import '../../domain/entities/shift_state.dart';
import '../../domain/repositories/ai_repository.dart';
import 'voice_commands.dart';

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

class KeyboardController extends ChangeNotifier {
  KeyboardController() {
    _voiceSub = VoiceChannel.events.listen(_handleVoiceEvent);
    _ocrSub = OcrChannel.events.listen(_handleOcrEvent);
    _stateSub = ImeChannel.stateEvents.listen(_handleStateEvent);
  }

  final ChangeNotifier themeListenable = ChangeNotifier();
  final ChangeNotifier toolbarListenable = ChangeNotifier();
  final ChangeNotifier panelListenable = ChangeNotifier();
  final ChangeNotifier keyboardListenable = ChangeNotifier();
  final ChangeNotifier predictionsListenable = ChangeNotifier();
  final ChangeNotifier hostListenable = ChangeNotifier();

  KeyboardLayer layer = KeyboardLayer.letters;
  ShiftState shiftState = ShiftState.off;
  ActivePanel activePanel = ActivePanel.none;

  KeyboardLanguage activeKeyboardLanguage = KeyboardLanguages.enUS;
  bool isLightTheme = false;

  void toggleTheme() {
    isLightTheme = !isLightTheme;
    themeListenable.notifyListeners();
    toolbarListenable.notifyListeners();
  }

  String _composingWord = '';
  List<String> predictions = const [];

  // --- Host / editor context (Real IME) -----------------------------
  String? hostPackage;
  int currentInputType = 0;
  StreamSubscription<Map<String, dynamic>>? _stateSub;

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
        _setPredictions(const []);
        hostListenable.notifyListeners();
        break;

      case 'keyboard_hidden':
        hostPackage = null;
        currentInputType = 0;
        _setPredictions(const []);
        hostListenable.notifyListeners();
        break;
    }
  }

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
      ? activeKeyboardLanguage.letters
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
        _lastCommittedChar = null;
        _lastCommittedWasSpace = false;
        break;
      case KeyType.shift:
        _cycleShift();
        break;
      case KeyType.symbols:
        _setKeyboardLayer(KeyboardLayer.symbols);
        break;
      case KeyType.letters:
        _setKeyboardLayer(KeyboardLayer.letters);
        break;
      case KeyType.globe:
        _cycleKeyboardLanguage();
        break;
    }
  }

  void _cycleKeyboardLanguage() {
    const list = KeyboardLanguages.available;
    final currentIndex =
        list.indexWhere((l) => l.code == activeKeyboardLanguage.code);
    activeKeyboardLanguage = list[(currentIndex + 1) % list.length];
    _setKeyboardLayer(KeyboardLayer.letters);
    hostListenable.notifyListeners();
  }

  void _setKeyboardLayer(KeyboardLayer nextLayer) {
    if (layer == nextLayer) return;
    layer = nextLayer;
    keyboardListenable.notifyListeners();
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
      shiftState = ShiftState.on;
    }

    final char = isShiftActive ? rawChar.toUpperCase() : rawChar;
    _composingWord += char;
    _lastCommittedChar = null;
    _lastCommittedWasSpace = false;
    ImeChannel.setComposingText(_composingWord);
    _updatePredictions();

    var keyboardChanged = false;
    if (shiftState == ShiftState.on) {
      shiftState = ShiftState.off;
      keyboardChanged = true;
    }
    if (keyboardChanged) {
      keyboardListenable.notifyListeners();
    }
  }

  void _handleBackspace() {
    if (_composingWord.isNotEmpty) {
      _composingWord = _composingWord.substring(0, _composingWord.length - 1);

      if (_composingWord.isEmpty) {
        // Clear the composing text first.
        ImeChannel.setComposingText('');
        ImeChannel.finishComposingText();
      } else {
        // Update the existing composing text.
        ImeChannel.setComposingText(_composingWord);
      }
    } else {
      // Nothing is currently being composed.
      // Delete the previous committed character.
      ImeChannel.deleteSurroundingText(
        before: 1,
        after: 0,
      );
    }

    _lastCommittedChar = null;
    _lastCommittedWasSpace = false;

    _updatePredictions();
  }

  void _handleSpace() {
    if (_composingWord.isEmpty &&
        TextInputHelper.isDoubleSpace(
          lastCommittedWasSpace: _lastCommittedWasSpace,
        )) {
      ImeChannel.deleteSurroundingText(before: 1, after: 0);
      ImeChannel.commitText('. ');
      _lastCommittedChar = '.';
      _lastCommittedWasSpace = false;
      _setPredictions(
        isPasswordField
            ? const []
            : WordDictionary.nextWordSuggestions(afterSentenceEnd: true),
      );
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

    _setPredictions(
      isPasswordField
          ? const []
          : WordDictionary.nextWordSuggestions(
              afterSentenceEnd:
                  TextInputHelper.isSentenceEnd(_lastCommittedChar),
            ),
    );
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

    _setPredictions(
      isPasswordField ? const [] : WordDictionary.nextWordSuggestions(),
    );
    keyboardListenable.notifyListeners();
  }

  static String _capitalize(String word) =>
      word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);

  void _updatePredictions() {
    _setPredictions(
      isPasswordField
          ? const []
          : WordDictionary.suggestionsFor(_composingWord),
    );
  }

  void _setPredictions(List<String> next) {
    if (listEquals(predictions, next)) return;
    predictions = next;
    predictionsListenable.notifyListeners();
  }

  void _cycleShift() {
    shiftState = switch (shiftState) {
      ShiftState.off => ShiftState.on,
      ShiftState.on => ShiftState.capsLock,
      ShiftState.capsLock => ShiftState.off,
    };
    keyboardListenable.notifyListeners();
  }

  void toggleEmojiPanel() {
    activePanel =
        activePanel == ActivePanel.emoji ? ActivePanel.none : ActivePanel.emoji;
    _notifyPanelChanged();
  }

  void toggleClipboardPanel() {
    activePanel = activePanel == ActivePanel.clipboard
        ? ActivePanel.none
        : ActivePanel.clipboard;
    _notifyPanelChanged();
  }

  void toggleTranslatePanel() {
    activePanel = activePanel == ActivePanel.translate
        ? ActivePanel.none
        : ActivePanel.translate;
    _notifyPanelChanged();
  }

  void toggleOcrPanel() {
    if (activePanel == ActivePanel.ocr) {
      activePanel = ActivePanel.none;
    } else {
      resetOcrToChooser();
      activePanel = ActivePanel.ocr;
    }
    _notifyPanelChanged();
  }

  Future<void> toggleAiPanel() async {
    if (activePanel == ActivePanel.ai) {
      activePanel = ActivePanel.none;
      _notifyPanelChanged();
      return;
    }

    aiOutputText = '';
    aiSmartReplies = const [];
    aiError = null;

    activePanel = ActivePanel.ai;
    _notifyPanelChanged();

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
    _notifyPanelChanged();
  }

  void commitEmoji(String emoji) {
    ImeChannel.commitText(emoji);
  }

  void commitClipboardText(String text) {
    ImeChannel.commitText(text);
    activePanel = ActivePanel.none;
    _notifyPanelChanged();
  }

  void sendClipboardItemToTranslate(String text) {
    translateInput = text;
    translateOutput = '';
    translateError = null;
    activePanel = ActivePanel.translate;
    _notifyPanelChanged();
  }

  Future<void> startOcrCamera() async {
    ocrText = '';
    ocrError = null;
    isProcessingOcr = true;
    activePanel = ActivePanel.ocr;
    _notifyPanelChanged();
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
    _notifyPanelChanged();
    notifyListeners();

    await OcrChannel.pickFromGallery(
      script: ocrScript,
    );
  }

  OcrScript ocrScript = OcrScript.latin;

  void cycleOcrScript() {
    const list = OcrScripts.available;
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
        _notifyPanelChanged();
        notifyListeners();
        break;
    }
  }

  void insertOcrText() {
    if (ocrText.isEmpty) return;
    ImeChannel.commitText('$ocrText ');
    activePanel = ActivePanel.none;
    ocrText = '';
    _notifyPanelChanged();
    notifyListeners();
  }

  void sendOcrTextToTranslate() {
    if (ocrText.isEmpty) return;
    translateInput = ocrText;
    translateOutput = '';
    translateError = null;
    activePanel = ActivePanel.translate;
    _notifyPanelChanged();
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
    _notifyPanelChanged();
    notifyListeners();
  }

  Future<void> toggleVoice() async {
    if (isListening) {
      await VoiceChannel.stopListening();
      return;
    }
    _commitComposingAnd(null);
    liveTranscript = '';
    voiceError = null;
    activePanel = ActivePanel.voice;
    _notifyPanelChanged();
    notifyListeners();
    await VoiceChannel.startListening(languageTag: activeVoiceLanguage.tag);
  }

  Future<void> cycleVoiceLanguage() async {
    if (isListening) {
      await VoiceChannel.stopListening();
    }
    const list = VoiceLanguages.all;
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
    _notifyPanelChanged();
    notifyListeners();
  }

  VoiceLanguage activeVoiceLanguage = VoiceLanguages.enUS;
  bool translateVoiceInput = false;
  bool isTranslatingVoice = false;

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
    _notifyPanelChanged();
    notifyListeners();
  }

  void _notifyPanelChanged() {
    toolbarListenable.notifyListeners();
    panelListenable.notifyListeners();
  }

  @override
  void dispose() {
    _voiceSub?.cancel();
    _ocrSub?.cancel();
    _stateSub?.cancel();
    themeListenable.dispose();
    toolbarListenable.dispose();
    panelListenable.dispose();
    keyboardListenable.dispose();
    predictionsListenable.dispose();
    hostListenable.dispose();
    super.dispose();
  }
}
