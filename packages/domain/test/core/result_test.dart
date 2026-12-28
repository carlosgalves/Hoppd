import 'package:domain/core.dart';
import 'package:test/test.dart';

void main() {
  test('Result gives either the value or the failure, and never throws', () {
    const Result<int> value = Ok<int>(3);
    const Result<int> failure = Failed<int>(Unexpected(reference: '7F3A-21'));

    expect(switch (value) {
      Ok(:final value) => value,
      Failed() => null,
    }, 3);
    expect(switch (failure) {
      Ok() => null,
      Failed(:final failure) => failure,
    }, const Unexpected(reference: '7F3A-21'));
  });
}
