part of 'sign_in_bloc.dart';

enum SignInStatus { editing, working, succeeded, failed }

final class SignInState extends Equatable {
  const new({
    this.email = '',
    this.password = '',
    this.status = SignInStatus.editing,
    this.failure,
  });

  final String email;
  final String password;
  final SignInStatus status;
  final Failure? failure;

  SignInState copyWith({
    String? email,
    String? password,
    SignInStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SignInState(
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [email, password, status, failure];
}
