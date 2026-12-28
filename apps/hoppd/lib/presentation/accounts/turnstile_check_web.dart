import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// Cloudflare Turnstile on the web sign-up form (R-ACC-09).
class TurnstileCheck extends StatefulWidget {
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
  State<TurnstileCheck> createState() => _TurnstileCheckState();
}

class _TurnstileCheckState extends State<TurnstileCheck> {
  static var _nextId = 0;
  late final String _viewType = 'turnstile-${_nextId++}';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final host = web.HTMLDivElement();
      unawaited(_renderWhenReady(host));
      return host;
    });
  }

  Future<void> _renderWhenReady(web.HTMLDivElement host) async {
    if (widget.siteKey.isEmpty) {
      widget.onFailed();
      return;
    }
    // The script is async, so the first paint may run before Turnstile exists.
    for (var attempt = 0; attempt < 50; attempt++) {
      if (!mounted) return;
      final turnstile = _turnstile;
      if (turnstile != null) {
        turnstile.render(
          host,
          _TurnstileOptions(
            sitekey: widget.siteKey,
            callback: (JSString token) {
              widget.onPassed(token.toDart);
            }.toJS,
            errorCallback: () {
              widget.onFailed();
            }.toJS,
          ),
        );
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (mounted) widget.onFailed();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 70, child: HtmlElementView(viewType: _viewType));
  }
}

@JS('turnstile')
external _Turnstile? get _turnstile;

extension type _Turnstile._(JSObject _) implements JSObject {
  external void render(web.HTMLDivElement host, _TurnstileOptions options);
}

extension type _TurnstileOptions._(JSObject _) implements JSObject {
  external factory _TurnstileOptions({
    String sitekey,
    JSFunction callback,
    JSFunction errorCallback,
  });
}
