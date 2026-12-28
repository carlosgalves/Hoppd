part of 'sign_up_bloc.dart';

enum SignUpStatus { editing, working, succeeded, failed }

final class SignUpState extends Equatable {
  const new({
    this.email = '',
    this.password = '',
    this.username = '',
    this.isAdult = false,
    this.usernameAllowed = false,
    this.usernameFree,
    this.turnstileToken,
    this.status = SignUpStatus.editing,
    this.failure,
    this.showErrors = false,
    this.captchaAttempt = 0,
  });

  final String email;
  final String password;
  final String username;
  final bool isAdult;
  final bool usernameAllowed;
  final bool? usernameFree;
  final String? turnstileToken;
  final SignUpStatus status;
  final Failure? failure;
  final bool showErrors;
  final int captchaAttempt;

  bool passwordAllowed({required bool needsCaptcha}) {
    return Password.check(password) is Password &&
        usernameAllowed &&
        usernameFree != false &&
        isAdult &&
        email.contains('@') &&
        (!needsCaptcha || turnstileToken != null);
  }

  SignUpState copyWith({
    String? email,
    String? password,
    String? username,
    bool? isAdult,
    bool? usernameAllowed,
    bool? usernameFree,
    String? turnstileToken,
    SignUpStatus? status,
    Failure? failure,
    bool? showErrors,
    int? captchaAttempt,
    bool clearFailure = false,
    bool clearUsernameFree = false,
    bool clearTurnstileToken = false,
  }) {
    return SignUpState(
      email: email ?? this.email,
      password: password ?? this.password,
      username: username ?? this.username,
      isAdult: isAdult ?? this.isAdult,
      usernameAllowed: usernameAllowed ?? this.usernameAllowed,
      usernameFree: clearUsernameFree
          ? null
          : usernameFree ?? this.usernameFree,
      turnstileToken: clearTurnstileToken
          ? null
          : turnstileToken ?? this.turnstileToken,
      status: status ?? this.status,
      failure: clearFailure ? null : failure ?? this.failure,
      showErrors: showErrors ?? this.showErrors,
      captchaAttempt: captchaAttempt ?? this.captchaAttempt,
    );
  }

  @override
  List<Object?> get props => [
    email,
    password,
    username,
    isAdult,
    usernameAllowed,
    usernameFree,
    turnstileToken,
    status,
    failure,
    showErrors,
    captchaAttempt,
  ];
}
