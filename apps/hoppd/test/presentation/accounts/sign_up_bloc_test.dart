import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoppd/presentation/accounts/sign_up_bloc.dart';
import 'package:test_support/test_support.dart';

void main() {
  blocTest<SignUpBloc, SignUpState>(
    'R-ACC-19: after signing up, the person is signed in',
    build: () {
      final accounts = FakeAccountRepository();
      return SignUpBloc(
        signUp: SignUp(accounts),
        accounts: accounts,
        platform: 'android',
        needsCaptcha: false,
      );
    },
    act: (bloc) async {
      bloc
        ..add(const SignUpEmailChanged('ana@example.com'))
        ..add(const SignUpPasswordChanged('password'))
        ..add(const SignUpUsernameChanged('ana_porto'))
        ..add(const SignUpAdultToggled(isAdult: true))
        ..add(const SignUpSubmitted());
    },
    wait: const Duration(milliseconds: 10),
    verify: (bloc) {
      expect(bloc.state.status, SignUpStatus.succeeded);
    },
  );

  blocTest<SignUpBloc, SignUpState>(
    'R-ACC-09: Try again after a failed CAPTCHA asks for a new check',
    build: () {
      final accounts = FakeAccountRepository();
      return SignUpBloc(
        signUp: SignUp(accounts),
        accounts: accounts,
        platform: 'web',
        needsCaptcha: true,
      );
    },
    act: (bloc) {
      bloc
        ..add(const SignUpCaptchaFailed())
        ..add(const SignUpCaptchaRetried());
    },
    expect: () => [
      isA<SignUpState>()
          .having((state) => state.status, 'status', SignUpStatus.failed)
          .having(
            (state) => state.failure,
            'failure',
            const BreaksRule(code: 'captcha_failed'),
          ),
      isA<SignUpState>()
          .having((state) => state.status, 'status', SignUpStatus.editing)
          .having((state) => state.failure, 'failure', isNull)
          .having((state) => state.turnstileToken, 'token', isNull)
          .having((state) => state.captchaAttempt, 'attempt', 1),
    ],
  );
}
