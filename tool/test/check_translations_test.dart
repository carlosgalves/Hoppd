import 'dart:io';

import 'package:test/test.dart';

import '../check_translations.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_translations_');
    Directory('${root.path}/apps/hoppd/lib/l10n').createSync(recursive: true);
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  test('NFR-28: the same keys in English and pt-PT pass', () {
    _write(root, 'app_en.arb', '{"appTitle": "Hoppd", "@appTitle": {}}');
    _write(root, 'app_pt.arb', '{"appTitle": "Hoppd"}');

    expect(findMissingTranslationKeys(root), isEmpty);
  });

  test('NFR-28: a key missing from one language is found', () {
    _write(root, 'app_en.arb', '{"appTitle": "Hoppd", "commonBack": "Back"}');
    _write(root, 'app_pt.arb', '{"appTitle": "Hoppd"}');

    expect(findMissingTranslationKeys(root), ['commonBack']);
  });
}

void _write(Directory root, String name, String text) {
  File('${root.path}/apps/hoppd/lib/l10n/$name').writeAsStringSync(text);
}
