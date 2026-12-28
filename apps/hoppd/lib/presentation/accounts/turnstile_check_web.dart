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
      _render(host);
      return host;
    });
  }

  void _render(web.HTMLDivElement host) {
    if (widget.siteKey.isEmpty) {
      widget.onFailed();
      return;
    }
    final turnstile = _turnstile;
    if (turnstile == null) {
      widget.onFailed();
      return;
    }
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
