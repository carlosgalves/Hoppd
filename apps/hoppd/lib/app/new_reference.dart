/// A short reference that people can quote when something unexpected fails.
String newReference() {
  final now = DateTime.now().toUtc().millisecondsSinceEpoch;
  final hex = now.toRadixString(16).toUpperCase().padLeft(6, '0');
  return '${hex.substring(hex.length - 4)}-${hex.substring(hex.length - 6, hex.length - 4)}';
}
