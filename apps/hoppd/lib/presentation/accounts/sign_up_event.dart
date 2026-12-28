part of 'sign_up_bloc.dart';

sealed class SignUpEvent extends Equatable {
  const new();
}

final class SignUpEmailChanged extends SignUpEvent {
  const new(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

final class SignUpPasswordChanged extends SignUpEvent {
  const new(this.password);
  final String password;
  @override
  List<Object?> get props => [password];
}

final class SignUpUsernameChanged extends SignUpEvent {
  const new(this.username);
  final String username;
  @override
  List<Object?> get props => [username];
}

final class SignUpAdultToggled extends SignUpEvent {
  const new({required this.isAdult});
  final bool isAdult;
  @override
  List<Object?> get props => [isAdult];
}

final class SignUpCaptchaFailed extends SignUpEvent {
  const new();
  @override
  List<Object?> get props => [];
}

final class SignUpCaptchaRetried extends SignUpEvent {
  const new();
  @override
  List<Object?> get props => [];
}

final class SignUpCaptchaPassed extends SignUpEvent {
  const new(this.token);
  final String token;
  @override
  List<Object?> get props => [token];
}

final class SignUpSubmitted extends SignUpEvent {
  const new();
  @override
  List<Object?> get props => [];
}
