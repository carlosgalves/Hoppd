import 'package:flutter/material.dart';

/// CAPTCHA is only for the web app (R-ACC-09).
class TurnstileCheck extends StatelessWidget {
  const new({
    required this.siteKey,
    required this.onPassed,
    required this.onFailed,
    super.key,
  });

  final String siteKey;
  final ValueChanged<String> onPassed;
  final VoidCallback onFailed;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
