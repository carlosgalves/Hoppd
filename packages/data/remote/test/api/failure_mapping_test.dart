import 'package:data_remote/data_remote.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Every server code becomes the right failure, and an unknown one becomes unexpected with its reference', () {
    expect(
      failureFromServer(status: 400, code: 'invalid_request'),
      isA<Unexpected>(),
    );
    expect(
      failureFromServer(status: 401, code: 'signed_out'),
      const SignedOut(),
    );
    expect(failureFromServer(status: 404, code: 'not_found'), const NotFound());
    expect(failureFromServer(status: 409, code: 'changed'), const Changed());
    expect(
      failureFromServer(
        status: 422,
        code: 'username_taken',
        details: {'field': 'username'},
      ),
      const BreaksRule(code: 'username_taken', details: {'field': 'username'}),
    );
    expect(
      failureFromServer(status: 429, code: 'too_many_attempts'),
      const LimitReached(code: 'too_many_attempts'),
    );
    expect(
      failureFromServer(
        status: 429,
        code: 'limit_reached',
        details: {'limit': 10},
      ),
      const LimitReached(code: 'limit_reached', details: {'limit': 10}),
    );
    expect(
      failureFromServer(status: 502, code: 'service_failed'),
      const OutsideServiceFailed(),
    );
    expect(
      failureFromServer(status: 503, code: 'turned_off'),
      const TemporarilyUnavailable(),
    );

    final unexpected = failureFromServer(
      status: 500,
      code: 'unexpected',
      reference: '7F3A-21',
    );
    expect(unexpected, const Unexpected(reference: '7F3A-21'));

    final unknown = failureFromServer(
      status: 418,
      code: 'not_a_real_code',
      reference: 'ABCD-99',
    );
    expect(unknown, const Unexpected(reference: 'ABCD-99'));
  });
}
