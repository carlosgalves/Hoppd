import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Given to the beer's page when the person chose to rate it before signing in.
/// It isn't part of the address, so opening the beer again shows only the beer.
final class RateAfterSignIn {
  const new();
}

const _next = 'next';
const _rate = 'rate';
const _back = 'back';

/// Sign in, and then rate the beer whose address is [from] (R-ACC-19).
String signInToRate({required String from}) {
  return Uri(
    path: '/sign-in',
    queryParameters: {'from': from, _next: _rate},
  ).toString();
}

/// Sign in over what is open, which stays as it is underneath. To be pushed.
String signInOver() {
  return Uri(path: '/sign-in', queryParameters: {_next: _back}).toString();
}

/// Returns to what they were doing before signing in or up (R-ACC-19).
void returnAfterSignIn(BuildContext context) {
  final asked = GoRouterState.of(context).uri.queryParameters;
  if (asked[_next] == _back && context.canPop()) {
    context.pop();
    return;
  }
  final from = asked['from'];
  context.go(
    from == null || from.isEmpty ? '/' : from,
    extra: asked[_next] == _rate ? const RateAfterSignIn() : null,
  );
}

/// Changes between signing in and up, without forgetting what comes after.
void openInsteadOfSignIn(BuildContext context, String path) {
  final asked = GoRouterState.of(context).uri.queryParameters;
  final address = Uri(
    path: path,
    queryParameters: asked.isEmpty ? null : asked,
  ).toString();
  if (asked[_next] == _back) {
    context.pushReplacement(address);
  } else {
    context.go(address);
  }
}
