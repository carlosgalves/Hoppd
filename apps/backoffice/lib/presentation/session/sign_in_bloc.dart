import 'package:bloc/bloc.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

/// Sign-in form for the Backoffice (UC-BO-01).
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc({required SignInToBackoffice signIn})
    : _signIn = signIn,
      super(const SignInState()) {
    on<SignInEmailChanged>(_onEmail);
    on<SignInPasswordChanged>(_onPassword);
    on<SignInSubmitted>(_onSubmitted);
  }

  final SignInToBackoffice _signIn;

  void _onEmail(SignInEmailChanged event, Emitter<SignInState> emit) {
    emit(state.copyWith(email: event.email, clearFailure: true));
  }

  void _onPassword(SignInPasswordChanged event, Emitter<SignInState> emit) {
    emit(state.copyWith(password: event.password, clearFailure: true));
  }

  Future<void> _onSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(state.copyWith(status: SignInStatus.working, clearFailure: true));
    final result = await _signIn(email: state.email, password: state.password);
    switch (result) {
      case Ok():
        emit(state.copyWith(status: SignInStatus.succeeded));
      case Failed(:final failure):
        // What was typed stays, so a lost connection can be tried again.
        emit(state.copyWith(status: SignInStatus.failed, failure: failure));
    }
  }
}
