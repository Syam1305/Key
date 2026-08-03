import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/result.dart';
import '../../domain/entities/ai_tone.dart';
import '../../domain/repositories/ai_repository.dart';

/// Talks to the backend's unified `/ai/*` endpoints (Phase 1 AI
/// architecture doc / Phase 10 backend) — never to OpenAI/Gemini/Claude
/// directly, so provider API keys stay server-side.
class AIRepositoryHttpImpl implements AIRepository {
  final String baseUrl;
  final http.Client _client;

  AIRepositoryHttpImpl({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  Future<Result<T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) onSuccess,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl$path'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 429) {
        return const Failure(
            'Daily AI limit reached — try again tomorrow or upgrade');
      }
      if (response.statusCode >= 400) {
        return Failure('AI request failed (${response.statusCode})');
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Success(onSuccess(json));
    } catch (e) {
      return Failure('Could not reach AI service', cause: e);
    }
  }

  @override
  Future<Result<String>> rewrite(String text, AITone tone) => _post(
        '/ai/rewrite',
        {'text': text, 'tone': tone.name},
        (json) => json['result'] as String,
      );

  @override
  Future<Result<String>> fixGrammar(String text) => _post(
        '/ai/grammar',
        {'text': text},
        (json) => json['result'] as String,
      );

  @override
  Future<Result<String>> summarize(String text) => _post(
        '/ai/summarize',
        {'text': text},
        (json) => json['result'] as String,
      );

  @override
  Future<Result<String>> continueWriting(String text) => _post(
        '/ai/continue',
        {'text': text},
        (json) => json['result'] as String,
      );

  @override
  Future<Result<List<String>>> smartReplies(String text) => _post(
        '/ai/smart-replies',
        {'text': text},
        (json) => (json['replies'] as List).cast<String>(),
      );
}
