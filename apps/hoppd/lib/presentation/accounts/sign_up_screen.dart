import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/accounts/sign_up_bloc.dart';
import 'package:hoppd/presentation/accounts/turnstile_check.dart';

/// Create an account with email (UC-ACC-01).
class SignUpScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    const needsCaptcha = kIsWeb;
    var siteKey = '';
    try {
      siteKey = context.read<Config>().turnstileSiteKey;
    } on ProviderNotFoundException {
      siteKey = '';
    }

    return BlocProvider(
      create: (context) => SignUpBloc(
        signUp: SignUp(context.read<AccountRepository>()),
        accounts: context.read<AccountRepository>(),
        platform: needsCaptcha ? 'web' : 'android',
        needsCaptcha: needsCaptcha,
      ),
      child: BlocConsumer<SignUpBloc, SignUpState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.failure != current.failure,
        listener: (context, state) {
          if (state.failure is NoConnection) {
            _password.clear();
          }
          if (state.status == SignUpStatus.succeeded) {
            final from = GoRouterState.of(context).uri.queryParameters['from'];
            context.go(from == null || from.isEmpty ? '/' : from);
          }
        },
        builder: (context, state) {
          final bloc = context.read<SignUpBloc>();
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
                    l10n.signUpTitle,
                    style: HoppdTypography.of(context).screenTitle,
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                  if (state.failure != null) ...[
                    HoppdMessage(text: _signUpFailure(state.failure!, l10n)),
                    SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  ],
                  HoppdTextField(
                    label: l10n.signUpEmailLabel,
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    errorText:
                        state.failure is BreaksRule &&
                            (state.failure! as BreaksRule).code == 'email_taken'
                        ? l10n.signUpEmailTaken
                        : null,
                    onChanged: (value) => bloc.add(SignUpEmailChanged(value)),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  HoppdPasswordField(
                    label: l10n.signUpPasswordLabel,
                    controller: _password,
                    showPasswordLabel: l10n.commonShowPassword,
                    hidePasswordLabel: l10n.commonHidePassword,
                    note: HoppdNote.hint(l10n.signUpPasswordRule),
                    errorText: _passwordError(state, l10n),
                    onChanged: (value) =>
                        bloc.add(SignUpPasswordChanged(value)),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  HoppdTextField(
                    label: l10n.signUpUsernameLabel,
                    controller: _username,
                    note: _usernameNote(state, l10n),
                    errorText:
                        state.username.isNotEmpty && !state.usernameAllowed
                        ? l10n.signUpUsernameRule
                        : state.usernameFree == false
                        ? l10n.failureUsernameTaken
                        : null,
                    onChanged: (value) =>
                        bloc.add(SignUpUsernameChanged(value)),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                  HoppdCheckbox(
                    label: l10n.signUpAdultLabel,
                    value: state.isAdult,
                    note: state.showErrors && !state.isAdult
                        ? HoppdNote.error(l10n.signUpAdultNeeded)
                        : null,
                    onChanged: (value) =>
                        bloc.add(SignUpAdultToggled(isAdult: value)),
                  ),
                  if (needsCaptcha) ...[
                    SizedBox(height: HoppdSpacing.of(context).formGroupGap),
                    TurnstileCheck(
                      key: ValueKey(state.captchaAttempt),
                      siteKey: siteKey,
                      onPassed: (token) => bloc.add(SignUpCaptchaPassed(token)),
                      onFailed: () => bloc.add(const SignUpCaptchaFailed()),
                    ),
                    if (_captchaNeedsRetry(state.failure))
                      HoppdSecondButton(
                        label: l10n.commonTryAgain,
                        onPressed: () => bloc.add(const SignUpCaptchaRetried()),
                      ),
                  ],
                  SizedBox(height: HoppdSpacing.of(context).formSectionGap),
                  HoppdMainButton(
                    label: l10n.signUpSubmitButton,
                    isWorking: state.status == SignUpStatus.working,
                    onPressed: state.status == SignUpStatus.working
                        ? null
                        : () => bloc.add(const SignUpSubmitted()),
                  ),
                  SizedBox(height: HoppdSpacing.of(context).space16),
                  TextButton(
                    onPressed: () => context.go('/privacy'),
                    child: Text(l10n.signUpPrivacyLink),
                  ),
                  TextButton(
                    onPressed: () => context.go('/sign-in'),
                    child: Text(
                      state.failure is BreaksRule &&
                              (state.failure! as BreaksRule).code ==
                                  'email_taken'
                          ? l10n.signInTitle
                          : l10n.signUpHaveAccount,
                    ),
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

HoppdNote? _usernameNote(SignUpState state, AppLocalizations l10n) {
  if (state.usernameFree == true) {
    return HoppdNote.success(l10n.signUpUsernameFree);
  }
  return HoppdNote.hint(l10n.signUpUsernameRule);
}

String? _passwordError(SignUpState state, AppLocalizations l10n) {
  final checked = Password.check(state.password);
  if (checked is! PasswordNotAllowed) return null;
  if (state.password.isEmpty && !state.showErrors) return null;
  if (state.password.length < 8) return l10n.signUpPasswordTooShort;
  return l10n.failurePasswordNotAllowed;
}

bool _captchaNeedsRetry(Failure? failure) {
  if (failure is OutsideServiceFailed) return true;
  return failure is BreaksRule && failure.code == 'captcha_failed';
}

String _signUpFailure(Failure failure, AppLocalizations l10n) {
  if (failure is BreaksRule && failure.code == 'email_taken') {
    return l10n.signUpEmailTaken;
  }
  return failureMessage(failure, l10n);
}
