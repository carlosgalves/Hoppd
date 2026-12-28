import 'package:bloc/bloc.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:equatable/equatable.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

/// Sign-in form (UC-ACC-03).
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc({required SignIn signIn})
    : _signIn = signIn,
      super(const SignInState()) {
    on<SignInEmailChanged>(_onEmail);
    on<SignInPasswordChanged>(_onPassword);
    on<SignInSubmitted>(_onSubmitted);
  }

  final SignIn _signIn;

  void _onEmail(SignInEmailChanged event, Emitter<SignInState> emit) {
    emit(
      state.copyWith(
        email: event.email,
        status: SignInStatus.editing,
        clearFailure: true,
      ),
    );
  }

  void _onPassword(SignInPasswordChanged event, Emitter<SignInState> emit) {
    emit(
      state.copyWith(
        password: event.password,
        status: SignInStatus.editing,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(state.copyWith(status: SignInStatus.working, clearFailure: true));
    final result = await _signIn(email: state.email, password: state.password);
    switch (result) {
      case Ok():
        emit(state.copyWith(status: SignInStatus.succeeded, password: ''));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: SignInStatus.failed,
            failure: failure,
            password: '',
          ),
        );
    }
  }
}
