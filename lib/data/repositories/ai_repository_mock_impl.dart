import 'dart:async';

import '../../core/utils/result.dart';
import '../../domain/entities/ai_tone.dart';
import '../../domain/repositories/ai_repository.dart';

/// Offline mock implementation of the AI repository.
///
/// This implementation is deterministic so the UI can be fully tested
/// without a backend. When the backend is ready, simply switch
/// AIRepositoryFactory to AIRepositoryHttpImpl.
class AIRepositoryMockImpl implements AIRepository {
  Future<void> _simulateLatency() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  String _capitalize(String text) {
    final value = text.trim();

    if (value.isEmpty) {
      return value;
    }

    return value[0].toUpperCase() + value.substring(1);
  }

  @override
  Future<Result<String>> rewrite(
    String text,
    AITone tone,
  ) async {
    await _simulateLatency();

    final input = text.trim();

    if (input.isEmpty) {
      return const Failure<String>('Nothing to rewrite');
    }

    final base = _capitalize(input);

    switch (tone) {
      case AITone.professional:
        return Success<String>(
          'I would like to note that $base',
        );

      case AITone.friendly:
        return Success<String>(
          '$base 😊',
        );

      case AITone.shorten:
        final words = base.split(RegExp(r'\s+'));

        if (words.length <= 8) {
          return Success<String>(base);
        }

        return Success<String>(
          '${words.take(8).join(' ')}…',
        );

      case AITone.improve:
        return Success<String>(
          base.endsWith('.') ? base : '$base.',
        );
    }
  }

  @override
  Future<Result<String>> fixGrammar(String text) async {
    await _simulateLatency();

    final input = text.trim();

    if (input.isEmpty) {
      return const Failure<String>('Nothing to fix');
    }

    var fixed = _capitalize(input);

    if (!(fixed.endsWith('.') || fixed.endsWith('?') || fixed.endsWith('!'))) {
      fixed = '$fixed.';
    }

    return Success<String>(fixed);
  }

  @override
  Future<Result<String>> summarize(String text) async {
    await _simulateLatency();

    final input = text.trim();

    if (input.isEmpty) {
      return const Failure<String>('Nothing to summarize');
    }

    final words = input.split(RegExp(r'\s+'));

    if (words.length <= 12) {
      return Success<String>(input);
    }

    return Success<String>(
      '${words.take(12).join(' ')}…',
    );
  }

  @override
  Future<Result<String>> continueWriting(String text) async {
    await _simulateLatency();

    final input = text.trim();

    if (input.isEmpty) {
      return const Failure<String>('Nothing to continue from');
    }

    return Success<String>(
      '$input — and I think this is worth following up on soon.',
    );
  }

  @override
  Future<Result<List<String>>> smartReplies(String text) async {
    await _simulateLatency();

    if (text.trim().isEmpty) {
      return const Failure<List<String>>('Nothing to reply to');
    }

    return const Success<List<String>>([
      'Sounds good!',
      'Let me check and get back to you.',
      'Thanks for letting me know.',
    ]);
  }
}
