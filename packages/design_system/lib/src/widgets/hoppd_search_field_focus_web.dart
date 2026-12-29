import 'package:web/web.dart' as web;

/// Puts browser focus back on the search field after the cross is pressed.
void focusSearchTextField() {
  final input = web.document.querySelector(
    'input[data-semantics-role="text-field"]',
  );
  if (input != null) {
    (input as web.HTMLElement).focus();
  }
}
