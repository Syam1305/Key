import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/auth/guest_auth_service.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/ai_tone.dart';
import '../../domain/repositories/ai_repository.dart';

class AIRepositoryHttpImpl implements AIRepository {
  final String baseUrl;
  final http.Client _client;
  final Future<String> Function() getToken;
  final Future<String> Function() refreshToken;

  AIRepositoryHttpImpl({
    required this.baseUrl,
    http.Client? client,
    this.getToken = GuestAuthService.ensureToken,
    this.refreshToken = GuestAuthService.refreshToken,
  }) : _client = client ?? http.Client();

  Future<Result<T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) onSuccess,
  ) async {
    try {
      final token = await getToken();
      var response = await _send(path, body, token);

      if (response.statusCode == 401) {
        final freshToken = await refreshToken();
        response = await _send(path, body, freshToken);
      }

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

  Future<http.Response> _send(
      String path, Map<String, dynamic> body, String token) {
    return _client
        .post(
          Uri.parse('$baseUrl$path'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
  }

  @override
  Future<Result<String>> rewrite(String text, AITone tone) => _post(
      '/ai/rewrite',
      {'text': text, 'tone': tone.name},
      (json) => json['result'] as String);

  @override
  Future<Result<String>> fixGrammar(String text) =>
      _post('/ai/grammar', {'text': text}, (json) => json['result'] as String);

  @override
  Future<Result<String>> summarize(String text) => _post(
      '/ai/summarize', {'text': text}, (json) => json['result'] as String);

  @override
  Future<Result<String>> continueWriting(String text) =>
      _post('/ai/continue', {'text': text}, (json) => json['result'] as String);

  @override
  Future<Result<List<String>>> smartReplies(String text) => _post(
      '/ai/smart-replies',
      {'text': text},
      (json) => (json['replies'] as List).cast<String>());
}
