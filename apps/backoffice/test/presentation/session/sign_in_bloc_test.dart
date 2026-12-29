import 'package:backoffice/presentation/session/sign_in_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_support/test_support.dart';

void main() {
  late FakeAccountRepository accounts;
  late FakeAdminRepository admins;

  setUp(() {
    accounts = FakeAccountRepository(
      passwords: {
        'ana@example.com': 'password',
        'admin@example.com': 'password',
      },
      adminEmails: {'admin@example.com'},
    );
    admins = FakeAdminRepository();
  });

  SignInBloc build() =>
      SignInBloc(signIn: SignInToBackoffice(accounts, admins));

  blocTest<SignInBloc, SignInState>(
    'R-BO-02: "can\'t use the Backoffice" shows only after the right password',
    build: build,
    act: (bloc) {
      bloc
        ..add(const SignInEmailChanged('ana@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(
        bloc.state.failure,
        const BreaksRule(code: 'cannot_use_backoffice'),
      );
    },
  );

  test('US-BO-01, 01.2: a wrong password and an unknown address give the same message', () async {
    final bloc = build();
    final unknownFailed = bloc.stream.firstWhere(
      (state) => state.status == SignInStatus.failed,
    );
    bloc
      ..add(const SignInEmailChanged('nobody@example.com'))
      ..add(const SignInPasswordChanged('password'))
      ..add(const SignInSubmitted());
    await unknownFailed;
    final unknown = bloc.state.failure;

    final adminFailed = bloc.stream.firstWhere(
      (state) => state.failure != null && state.email == 'admin@example.com',
    );
    bloc
      ..add(const SignInEmailChanged('admin@example.com'))
      ..add(const SignInPasswordChanged('wrong-password'))
      ..add(const SignInSubmitted());
    await adminFailed;

    expect(unknown, const BreaksRule(code: 'wrong_credentials'));
    expect(bloc.state.failure, unknown);
    await bloc.close();
  });

  blocTest<SignInBloc, SignInState>(
    'too many attempts lead to their message',
    build: build,
    act: (bloc) {
      accounts.nextFailure = const LimitReached(code: 'too_many_attempts');
      bloc
        ..add(const SignInEmailChanged('admin@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.failure, isA<LimitReached>());
    },
  );

  blocTest<SignInBloc, SignInState>(
    'no connection leads to its message, and keeps what was entered',
    build: build,
    act: (bloc) {
      accounts.nextFailure = const NoConnection();
      bloc
        ..add(const SignInEmailChanged('admin@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.failure, const NoConnection());
      expect(bloc.state.email, 'admin@example.com');
      expect(bloc.state.password, 'password');
    },
  );
}
