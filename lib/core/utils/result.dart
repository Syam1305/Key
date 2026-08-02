/// A minimal Result type so `data`/`domain` never throw across layer
/// boundaries — every repository method returns `Result<T>` and
/// `presentation` decides how to react to `Failure` (snackbar, retry, etc).
/// Kept hand-rolled (no `freezed`) here to avoid a code-gen build step for
/// something this small; freezed is introduced from Phase 9 onward for
/// richer unions (AI response states, streaming chunks).
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.value);
    if (self is Failure<T>) return failure(self);
    throw StateError('Unreachable');
  }

  bool get isSuccess => this is Success<T>;
}

class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);
}

class Failure<T> extends Result<T> {
  final String message;
  final Object? cause;
  const Failure(this.message, {this.cause});
}
