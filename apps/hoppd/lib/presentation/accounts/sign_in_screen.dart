import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/sign_in_bloc.dart';

/// Sign in with email (UC-ACC-03).
class SignInScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return BlocProvider(
      create: (context) =>
          SignInBloc(signIn: SignIn(context.read<AccountRepository>())),
      child: BlocConsumer<SignInBloc, SignInState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.failure != current.failure,
        listener: (context, state) {
          if (state.status == SignInStatus.failed) {
            _password.clear();
          }
          if (state.status == SignInStatus.succeeded) {
            final from = GoRouterState.of(context).uri.queryParameters['from'];
            context.go(from == null || from.isEmpty ? '/' : from);
          }
        },
        builder: (context, state) {
          final bloc = context.read<SignInBloc>();
          return Scaffold(
            body: SafeArea(
              child: ListView(
                padding: EdgeInsets.all(HoppdWindow.formSideMargin(width)),
                children: [
                  Text(
                    l10n.appTitle,
                    style: HoppdTypography.of(context).displayTitle,
                  ),
                  SizedBox(height: HoppdSpacing.of(context).space24),
                  Text(
                    l10n.signInTitle,
                    style: HoppdTypography.of(context).screenTitle,
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                  if (state.failure != null) ...[
                    HoppdMessage(text: _signInFailure(state.failure!, l10n)),
                    SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  ],
                  HoppdTextField(
                    label: l10n.signInEmailLabel,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    onChanged: (value) => bloc.add(SignInEmailChanged(value)),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  HoppdPasswordField(
                    label: l10n.signInPasswordLabel,
                    controller: _password,
                    showPasswordLabel: l10n.commonShowPassword,
                    hidePasswordLabel: l10n.commonHidePassword,
                    onChanged: (value) =>
                        bloc.add(SignInPasswordChanged(value)),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                  HoppdMainButton(
                    label: l10n.signInSubmitButton,
                    isWorking: state.status == SignInStatus.working,
                    onPressed:
                        state.email.isNotEmpty && state.password.isNotEmpty
                        ? () => bloc.add(const SignInSubmitted())
                        : null,
                  ),
                  SizedBox(height: HoppdSpacing.of(context).space16),
                  TextButton(
                    onPressed: () => context.go('/sign-up'),
                    child: Text(l10n.signInNeedAccount),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String _signInFailure(Failure failure, AppLocalizations l10n) {
  return switch (failure) {
    BreaksRule(code: 'wrong_credentials') => l10n.signInWrongCredentials,
    BreaksRule(code: 'admin_only_backoffice') => l10n.signInAdminOnly,
    LimitReached() => l10n.failureTooManyAttempts,
    NoConnection() => l10n.failureNoConnection,
    _ => failureMessage(failure, l10n),
  };
}
