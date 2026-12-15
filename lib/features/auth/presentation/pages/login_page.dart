import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/icons/app_icons.dart';
import '../../../../core/settings/presentation/locale_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/credentials.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_widgets.dart';

/// `POST /auth/login` — the identifier is either the email or the mobile.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _loading = false;
  bool _obscure = true;
  var _autoValidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return; // double-tap guard
    FocusManager.instance.primaryFocus?.unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autoValidate = AutovalidateMode.onUserInteraction);
      return;
    }
    setState(() => _loading = true);

    final auth = context.read<AuthCubit>();
    final localeCubit = context.read<LocaleCubit>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    final result = await auth.login(
      Credentials(login: _login.text.trim(), password: _password.text),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.needsOtp) {
      TextInput.finishAutofillContext();
      router.push('/verify-otp', extra: result.challenge);
      return;
    }

    if (result.isFailure) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          _feedback(
            colors,
            result.otpSendFailed
                ? l10n.otpSendFailed
                : (result.message ?? l10n.servicesError),
            isError: true,
          ),
        );
      return;
    }

    // Lets password managers offer to save the credentials.
    TextInput.finishAutofillContext();

    final locale = auth.state.user?.locale;
    if (locale != null) await localeCubit.apply(locale);
    if (!mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(_feedback(colors, l10n.loggedIn));
    if (navigator.canPop()) navigator.pop();
  }

  SnackBar _feedback(ColorScheme colors, String text, {bool isError = false}) {
    final bg = isError ? colors.errorContainer : colors.primaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onPrimaryContainer;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Row(
        children: [
          Icon(
            isError
                ? AppIcons.error_outline_rounded
                : AppIcons.check_circle_outline_rounded,
            color: fg,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: fg)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    String? checkRequired(String? value) =>
        value == null || value.trim().isEmpty ? l10n.fieldRequired : null;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(), // back button only; title lives in the header below
        body: CenteredContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                autovalidateMode: _autoValidate,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          AppIcons.lock_outline_rounded,
                          size: 34,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.loginTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 32),
                    AuthTextField(
                      key: const ValueKey('login-field'),
                      controller: _login,
                      label: l10n.loginFieldLabel,
                      prefixIcon: AppIcons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [
                        AutofillHints.username,
                        AutofillHints.email,
                      ],
                      validator: checkRequired,
                      enabled: !_loading,
                      autovalidateMode: _autoValidate,
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      key: const ValueKey('password-field'),
                      controller: _password,
                      label: l10n.passwordLabel,
                      prefixIcon: AppIcons.lock_outline_rounded,
                      focusNode: _passwordFocus,
                      obscure: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      validator: checkRequired,
                      enabled: !_loading,
                      autovalidateMode: _autoValidate,
                      onSubmitted: (_) => _submit(),
                      suffixIcon: IconButton(
                        tooltip: _obscure
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        icon: Icon(
                          _obscure
                              ? AppIcons.visibility_off_rounded
                              : AppIcons.visibility_rounded,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        key: const ValueKey('forgot-password'),
                        onPressed: _loading
                            ? null
                            : () => context.push('/forgot-password'),
                        child: Text(l10n.forgotPassword),
                      ),
                    ),
                    const SizedBox(height: 8),
                    AuthSubmitButton(
                      key: const ValueKey('login-submit'),
                      label: l10n.signIn,
                      loading: _loading,
                      onTap: _submit,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.noAccount,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('open-register'),
                          onPressed: _loading
                              ? null
                              : () => context.push('/register'),
                          child: Text(l10n.registerTitle),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
