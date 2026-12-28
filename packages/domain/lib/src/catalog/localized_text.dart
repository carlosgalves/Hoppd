/// The name in [language], or English when there is no `pt-PT` name (R-CAT-05).
String catalogName({
  required String english,
  required String language,
  String? portuguese,
}) {
  if (_isPortuguese(language) && _hasText(portuguese)) {
    return portuguese!;
  }
  return english;
}

/// The description in [language], then English, then whichever exists (R-CAT-08).
String? catalogDescription({
  required String language,
  String? english,
  String? portuguese,
}) {
  final preferred = _isPortuguese(language) ? portuguese : english;
  if (_hasText(preferred)) {
    return preferred;
  }
  if (_hasText(english)) {
    return english;
  }
  if (_hasText(portuguese)) {
    return portuguese;
  }
  return null;
}

bool _isPortuguese(String language) {
  final normalized = language.toLowerCase().replaceAll('_', '-');
  return normalized == 'pt' || normalized.startsWith('pt-');
}

bool _hasText(String? value) => value != null && value.isNotEmpty;
