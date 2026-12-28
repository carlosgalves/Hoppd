import 'package:domain/core.dart';

/// Turns a server status and code into a [Failure] (ADR 0015).
Failure failureFromServer({
  required int status,
  String? code,
  String? reference,
  Map<String, Object?> details = const {},
}) {
  switch (code) {
    case 'invalid_request':
      return Unexpected(reference: reference ?? '');
    case 'signed_out':
      return const SignedOut();
    case 'not_found':
      return const NotFound();
    case 'changed':
      return const Changed();
    case 'too_many_attempts':
    case 'limit_reached':
      return LimitReached(code: code!, details: details);
    case 'service_failed':
      return const OutsideServiceFailed();
    case 'turned_off':
      return const TemporarilyUnavailable();
    case 'unexpected':
      return Unexpected(reference: reference ?? '');
  }

  if (status == 422 && code != null && code.isNotEmpty) {
    return BreaksRule(code: code, details: details);
  }

  return Unexpected(reference: reference ?? '');
}
