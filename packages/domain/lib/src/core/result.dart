import 'package:domain/src/core/failure.dart';

/// A value, or a [Failure]. Never throws.
sealed class Result<T> {
  const new();
}

/// The value of a successful [Result].
final class Ok<T> extends Result<T> {
  const new(this.value);

  final T value;
}

/// The [Failure] of an unsuccessful [Result].
final class Failed<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;
}
