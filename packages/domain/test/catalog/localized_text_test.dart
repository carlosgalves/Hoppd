import 'package:domain/catalog.dart';
import 'package:test/test.dart';

void main() {
  test('R-CAT-05: a name shows in Portuguese if it exists, and otherwise in English', () {
    expect(
      catalogName(
        english: 'Pale Lager',
        portuguese: 'Lager clara',
        language: 'pt-PT',
      ),
      'Lager clara',
    );
    expect(
      catalogName(
        english: 'Pale Lager',
        portuguese: 'Lager clara',
        language: 'pt',
      ),
      'Lager clara',
    );
    expect(catalogName(english: 'Pale Lager', language: 'pt-PT'), 'Pale Lager');
    expect(
      catalogName(english: 'Pale Lager', portuguese: '', language: 'pt-PT'),
      'Pale Lager',
    );
    expect(
      catalogName(
        english: 'Pale Lager',
        portuguese: 'Lager clara',
        language: 'en',
      ),
      'Pale Lager',
    );
  });

  test('R-CAT-08: a description falls back to English, and then to the language that exists. Without any, there is none.', () {
    expect(
      catalogDescription(
        english: 'A golden lager.',
        portuguese: 'Uma lager dourada.',
        language: 'pt-PT',
      ),
      'Uma lager dourada.',
    );
    expect(
      catalogDescription(
        english: 'A golden lager.',
        portuguese: 'Uma lager dourada.',
        language: 'en',
      ),
      'A golden lager.',
    );
    expect(
      catalogDescription(english: 'A golden lager.', language: 'pt-PT'),
      'A golden lager.',
    );
    expect(
      catalogDescription(portuguese: 'Uma lager dourada.', language: 'en'),
      'Uma lager dourada.',
    );
    expect(
      catalogDescription(
        english: '',
        portuguese: 'Uma lager dourada.',
        language: 'en',
      ),
      'Uma lager dourada.',
    );
    expect(catalogDescription(language: 'en'), isNull);
    expect(
      catalogDescription(english: '', portuguese: '', language: 'pt-PT'),
      isNull,
    );
  });
}
