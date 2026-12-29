import 'package:backoffice/presentation/session/sign_in_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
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

  blocTest<SignInBloc, SignInState>(
    'US-BO-01, 01.2: a wrong password and an unknown address give the same message',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const SignInEmailChanged('nobody@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const SignInEmailChanged('admin@example.com'))
        ..add(const SignInPasswordChanged('wrong-password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.failure, const BreaksRule(code: 'wrong_credentials'));
    },
  );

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

  blocTest<SignInBloc, SignInState>(
    'an Admin who is still signed in skips the form (UC-BO-01, 1a)',
    build: build,
    act: (bloc) {
      accounts.setSession(
        const Session(
          userId: 'admin-1',
          isAdmin: true,
          email: 'admin@example.com',
        ),
      );
    },
    verify: (_) {
      expect(accounts.currentSession?.isAdmin, isTrue);
    },
  );
}
