import '../../core/utils/result.dart';
import 'package:ai_smart_keyboard_pro/domain/entities/ai_tone.dart';

/// The provider-agnostic contract from Phase 1's AI architecture doc:
/// presentation code depends on this interface only and never knows
/// whether OpenAI, Gemini, or Claude answered — that choice is made
/// server-side (Phase 10's `ProviderRouter`).
abstract class AIRepository {
  Future<Result<String>> rewrite(String text, AITone tone);
  Future<Result<String>> fixGrammar(String text);
  Future<Result<String>> summarize(String text);
  Future<Result<String>> continueWriting(String text);
  Future<Result<List<String>>> smartReplies(String text);
}
