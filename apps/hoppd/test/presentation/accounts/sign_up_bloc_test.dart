import 'package:bloc_test/bloc_test.dart';
import 'package:domain/accounts.dart';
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
}
