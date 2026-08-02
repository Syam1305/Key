import 'package:flutter_test/flutter_test.dart';
import 'package:ai_smart_keyboard_pro/core/utils/result.dart';

void main() {
  group('Result', () {
    test('Success.when calls the success branch with the value', () {
      const result = Success<int>(42);
      final output = result.when(
        success: (v) => 'got $v',
        failure: (f) => 'failed: ${f.message}',
      );
      expect(output, 'got 42');
      expect(result.isSuccess, isTrue);
    });

    test('Failure.when calls the failure branch with the message', () {
      const result = Failure<int>('something broke');
      final output = result.when(
        success: (v) => 'got $v',
        failure: (f) => 'failed: ${f.message}',
      );
      expect(output, 'failed: something broke');
      expect(result.isSuccess, isFalse);
    });

    test('Failure carries an optional cause', () {
      final cause = Exception('root cause');
      final result = Failure<String>('wrapped', cause: cause);
      expect(result.cause, cause);
    });
  });
}
