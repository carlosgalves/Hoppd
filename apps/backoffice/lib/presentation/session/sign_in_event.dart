part of 'sign_in_bloc.dart';

sealed class SignInEvent extends Equatable {
  const new();
}

final class SignInEmailChanged extends SignInEvent {
  const new(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class SignInPasswordChanged extends SignInEvent {
  const new(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

final class SignInSubmitted extends SignInEvent {
  const new();

  @override
  List<Object?> get props => [];
}
