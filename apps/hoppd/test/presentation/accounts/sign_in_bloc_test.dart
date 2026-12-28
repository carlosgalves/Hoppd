import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/accounts/sign_in_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  late FakeAccountRepository accounts;

  setUp(() {
    accounts = FakeAccountRepository(
      passwords: {
        'ana@example.com': 'password',
        'admin@example.com': 'password',
      },
      adminEmails: {'admin@example.com'},
    );
  });

  blocTest<SignInBloc, SignInState>(
    'R-ACC-18: a failed sign-in gives the same message for an unknown address and a wrong password',
    build: () => SignInBloc(signIn: SignIn(accounts)),
    act: (bloc) async {
      bloc
        ..add(const SignInEmailChanged('nobody@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
      await Future<void>.delayed(Duration.zero);
      bloc
        ..add(const SignInEmailChanged('ana@example.com'))
        ..add(const SignInPasswordChanged('wrong-password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.failure, const BreaksRule(code: 'wrong_credentials'));
    },
  );

  blocTest<SignInBloc, SignInState>(
    'R-ACC-21: an Admin is refused, and told why only after the right password',
    build: () => SignInBloc(signIn: SignIn(accounts)),
    act: (bloc) {
      bloc
        ..add(const SignInEmailChanged('admin@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
    },
    expect: () => [
      isA<SignInState>().having((s) => s.email, 'email', 'admin@example.com'),
      isA<SignInState>().having((s) => s.password, 'password', 'password'),
      isA<SignInState>().having(
        (s) => s.status,
        'status',
        SignInStatus.working,
      ),
      isA<SignInState>().having(
        (s) => s.failure,
        'failure',
        const BreaksRule(code: 'admin_only_backoffice'),
      ),
    ],
  );

  blocTest<SignInBloc, SignInState>(
    'R-ACC-19: after signing in, the person is signed in',
    build: () => SignInBloc(signIn: SignIn(accounts)),
    act: (bloc) {
      bloc
        ..add(const SignInEmailChanged('ana@example.com'))
        ..add(const SignInPasswordChanged('password'))
        ..add(const SignInSubmitted());
    },
    verify: (bloc) {
      expect(bloc.state.status, SignInStatus.succeeded);
      expect(accounts.currentSession, isNotNull);
    },
  );
}
