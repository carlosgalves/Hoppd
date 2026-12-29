import 'package:domain/core.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Failures as text in the app's language.
String failureMessage(Failure failure, AppLocalizations l10n) {
  return switch (failure) {
    NoConnection() => l10n.failureNoConnection,
    SignedOut() => l10n.failureSignedOut,
    NotFound() => l10n.failureNotFound,
    Changed() => l10n.failureChanged,
    BreaksRule(:final code) => _ruleMessage(code, l10n),
    LimitReached(:final code) => _limitMessage(code, l10n),
    OutsideServiceFailed() => l10n.failureOutsideServiceFailed,
    TemporarilyUnavailable() => l10n.failureTemporarilyUnavailable,
    Unexpected() => l10n.failureUnexpected,
  };
}

String _ruleMessage(String code, AppLocalizations l10n) {
  return switch (code) {
    'username_taken' => l10n.failureUsernameTaken,
    'email_taken' => l10n.failureEmailTaken,
    'username_not_allowed' => l10n.failureUsernameNotAllowed,
    'password_not_allowed' => l10n.failurePasswordNotAllowed,
    'not_adult' => l10n.failureNotAdult,
    'captcha_failed' => l10n.failureCaptchaFailed,
    'wrong_credentials' => l10n.signInWrongCredentials,
    'admin_only_backoffice' => l10n.signInAdminOnly,
    'others_still_signed_in' => l10n.signOutOthersStay,
    'invalid_barcode' => l10n.failureInvalidBarcode,
    'score_not_allowed' => l10n.failureScoreNotAllowed,
    'tasted_on_in_future' => l10n.failureTastedOnInFuture,
    'vessel_not_found' => l10n.failureVesselNotFound,
    _ => l10n.failureBreaksRule,
  };
}

String _limitMessage(String code, AppLocalizations l10n) {
  return switch (code) {
    'too_many_attempts' => l10n.failureTooManyAttempts,
    'allowance_used' => l10n.failureAllowanceUsed,
    _ => l10n.failureLimitReached,
  };
}
