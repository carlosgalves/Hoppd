import 'package:equatable/equatable.dart';

/// The closed list of failures. A switch on one lists every kind.
sealed class Failure extends Equatable {
  const new();
}

/// No connection, or the request lasted longer than its timeout.
final class NoConnection extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// The User is signed out, and signs in again (R-ACC-19).
final class SignedOut extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// Not found or not allowed. The User is never told which.
final class NotFound extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// Someone else changed the same thing.
final class Changed extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// A rule refused the change. [code] is the server's, such as `username_taken`.
final class BreaksRule extends Failure {
  const new({required this.code, this.details = const {}});

  final String code;
  final Map<String, Object?> details;

  @override
  List<Object?> get props => [code, details];
}

/// A limit was reached, such as too many attempts.
final class LimitReached extends Failure {
  const new({required this.code, this.details = const {}});

  final String code;
  final Map<String, Object?> details;

  @override
  List<Object?> get props => [code, details];
}

/// An outside service failed. The rest of Hoppd keeps working.
final class OutsideServiceFailed extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// A switch on the server turned this part off (ADR 0018).
final class TemporarilyUnavailable extends Failure {
  const new();

  @override
  List<Object?> get props => [];
}

/// A general message and a reference, for what Hoppd did not expect.
final class Unexpected extends Failure {
  const new({required this.reference});

  final String reference;

  @override
  List<Object?> get props => [reference];
}
