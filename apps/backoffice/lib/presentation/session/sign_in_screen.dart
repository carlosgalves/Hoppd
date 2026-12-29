import 'package:backoffice/app/config.dart';
import 'package:backoffice/presentation/session/sign_in_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Email and password for an Admin (UC-BO-01).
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
    final width = MediaQuery.sizeOf(context).width;
    final config = context.read<Config>();

    return BlocProvider(
      create: (context) => SignInBloc(
        signIn: SignInToBackoffice(
          context.read<AccountRepository>(),
          context.read<AdminRepository>(),
        ),
      ),
      child: BlocBuilder<SignInBloc, SignInState>(
        builder: (context, state) {
          final bloc = context.read<SignInBloc>();
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: ListView(
                    padding: EdgeInsets.all(HoppdWindow.formSideMargin(width)),
                    children: [
                      Text(
                        'Hoppd',
                        style: HoppdTypography.of(context).displayTitle,
                      ),
                      Text(
                        'Backoffice',
                        style: HoppdTypography.of(context).note
                            .copyWith(color: HoppdColors.of(context).textMuted),
                      ),
                      SizedBox(height: HoppdSpacing.of(context).space16),
                      EnvironmentBanner(config: config),
                      SizedBox(height: HoppdSpacing.of(context).space24),
                      Text(
                        'Sign in',
                        style: HoppdTypography.of(context).screenTitle,
                      ),
                      SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                      if (state.failure != null) ...[
                        HoppdMessage(text: signInFailure(state.failure!)),
                        SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                      ],
                      HoppdTextField(
                        label: 'Email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (value) =>
                            bloc.add(SignInEmailChanged(value)),
                      ),
                      SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                      HoppdPasswordField(
                        label: 'Password',
                        controller: _password,
                        showPasswordLabel: 'Show password',
                        hidePasswordLabel: 'Hide password',
                        textInputAction: TextInputAction.done,
                        onChanged: (value) =>
                            bloc.add(SignInPasswordChanged(value)),
                        onSubmitted: (_) => bloc.add(const SignInSubmitted()),
                      ),
                      SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                      HoppdMainButton(
                        label: 'Sign in',
                        isWorking: state.status == SignInStatus.working,
                        onPressed: () => bloc.add(const SignInSubmitted()),
                      ),
                      if (state.failure is NoConnection) ...[
                        SizedBox(height: HoppdSpacing.of(context).space16),
                        HoppdSecondButton(
                          label: 'Try again',
                          onPressed: () => bloc.add(const SignInSubmitted()),
                        ),
                      ],
                      SizedBox(height: HoppdSpacing.of(context).space16),
                      Text(
                        'Only for Admin accounts. They are managed in Supabase.',
                        style: HoppdTypography.of(context).note
                            .copyWith(color: HoppdColors.of(context).textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The message for a failed sign-in. A wrong password and an unknown address
/// share one sentence (US-BO-01, 01.2).
String signInFailure(Failure failure) {
  return switch (failure) {
    BreaksRule(code: 'wrong_credentials') =>
      "That email and password don't match. Check both and try again.",
    BreaksRule(code: 'cannot_use_backoffice') =>
      "This account can't use the Backoffice. Sign in with an Admin account.",
    BreaksRule() => "The Backoffice can't sign you in.",
    LimitReached() => 'Too many attempts. Wait a while, then try again.',
    NoConnection() => 'No connection. Check it and try again.',
    SignedOut() ||
    NotFound() ||
    Changed() ||
    OutsideServiceFailed() ||
    TemporarilyUnavailable() ||
    Unexpected() => "The Backoffice can't sign you in.",
  };
}

/// Whether this Backoffice uses local or production (R-BO-01).
class EnvironmentBanner extends StatelessWidget {
  const new({required this.config, super.key});

  final Config config;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final isProduction = config.isProduction;
    final label = isProduction ? 'Production' : 'Local';

    return Semantics(
      label: 'Environment $label',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isProduction ? colors.error : colors.surface,
          borderRadius: BorderRadius.circular(spacing.cornerSmall),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.space12,
            vertical: spacing.space8,
          ),
          child: Text(
            label,
            style: HoppdTypography.of(context).label.copyWith(
              color: isProduction ? colors.errorSurface : colors.text,
            ),
          ),
        ),
      ),
    );
  }
}
