import 'package:bloc/bloc.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'sign_up_event.dart';
part 'sign_up_state.dart';

/// Sign-up form (UC-ACC-01).
class SignUpBloc extends Bloc<SignUpEvent, SignUpState> {
  SignUpBloc({
    required SignUp signUp,
    required AccountRepository accounts,
    required this.platform,
    required this.needsCaptcha,
  }) : _signUp = signUp,
       _accounts = accounts,
       super(const SignUpState()) {
    on<SignUpEmailChanged>(_onEmail);
    on<SignUpPasswordChanged>(_onPassword);
    on<SignUpUsernameChanged>(_onUsername);
    on<SignUpAdultToggled>(_onAdult);
    on<SignUpCaptchaPassed>(_onCaptcha);
    on<SignUpCaptchaFailed>(_onCaptchaFailed);
    on<SignUpCaptchaRetried>(_onCaptchaRetried);
    on<SignUpSubmitted>(_onSubmitted);
  }

  final SignUp _signUp;
  final AccountRepository _accounts;
  final String platform;
  final bool needsCaptcha;

  void _onEmail(SignUpEmailChanged event, Emitter<SignUpState> emit) {
    emit(
      state.copyWith(
        email: event.email,
        status: SignUpStatus.editing,
        clearFailure: true,
      ),
    );
  }

  void _onPassword(SignUpPasswordChanged event, Emitter<SignUpState> emit) {
    emit(
      state.copyWith(
        password: event.password,
        status: SignUpStatus.editing,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onUsername(
    SignUpUsernameChanged event,
    Emitter<SignUpState> emit,
  ) async {
    final checked = Username.check(event.username);
    emit(
      state.copyWith(
        username: event.username,
        usernameAllowed: checked is Username,
        clearUsernameFree: true,
        clearFailure: true,
      ),
    );
    if (checked is! Username) return;
    final result = await _accounts.usernameIsFree(event.username);
    if (state.username != event.username) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(usernameFree: value));
      case Failed():
        emit(state.copyWith(clearUsernameFree: true));
    }
  }

  void _onAdult(SignUpAdultToggled event, Emitter<SignUpState> emit) {
    emit(state.copyWith(isAdult: event.isAdult, clearFailure: true));
  }

  void _onCaptcha(SignUpCaptchaPassed event, Emitter<SignUpState> emit) {
    emit(state.copyWith(turnstileToken: event.token, clearFailure: true));
  }

  void _onCaptchaFailed(SignUpCaptchaFailed event, Emitter<SignUpState> emit) {
    emit(
      state.copyWith(
        clearTurnstileToken: true,
        status: SignUpStatus.failed,
        failure: const BreaksRule(code: 'captcha_failed'),
      ),
    );
  }

  void _onCaptchaRetried(
    SignUpCaptchaRetried event,
    Emitter<SignUpState> emit,
  ) {
    emit(
      state.copyWith(
        clearTurnstileToken: true,
        status: SignUpStatus.editing,
        clearFailure: true,
        captchaAttempt: state.captchaAttempt + 1,
      ),
    );
  }

  Future<void> _onSubmitted(
    SignUpSubmitted event,
    Emitter<SignUpState> emit,
  ) async {
    if (!state.passwordAllowed(needsCaptcha: needsCaptcha)) {
      emit(state.copyWith(showErrors: true, status: SignUpStatus.editing));
      return;
    }
    emit(state.copyWith(status: SignUpStatus.working, clearFailure: true));
    final result = await _signUp(
      email: state.email,
      password: state.password,
      username: state.username,
      isAdult: state.isAdult,
      platform: platform,
      turnstileToken: state.turnstileToken,
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: SignUpStatus.succeeded, password: ''));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: SignUpStatus.failed,
            failure: failure,
            password: failure is NoConnection ? '' : state.password,
            clearTurnstileToken:
                failure is OutsideServiceFailed ||
                (failure is BreaksRule && failure.code == 'captcha_failed'),
          ),
        );
    }
  }
}
