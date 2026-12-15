import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/otp_verification.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_widgets.dart';

class ResetPasswordArgs {
  const ResetPasswordArgs({
    required this.mobile,
    required this.otp,
    this.purpose,
  });

  final String mobile;
  final String otp;
  final String? purpose;
}

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.args});

  final ResetPasswordArgs args;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  var _autoValidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _autoValidate = AutovalidateMode.onUserInteraction);
      return;
    }
    setState(() => _loading = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final error = await context.read<AuthCubit>().resetPassword(
          PasswordResetRequest(
            mobile: widget.args.mobile,
            otp: widget.args.otp,
            password: _password.text,
            purpose: widget.args.purpose,
          ),
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.passwordResetDone)));
    router.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    String? checkPassword(String? value) {
      if (value == null || value.isEmpty) return l10n.fieldRequired;
      if (value.length < 6) return l10n.passwordTooShort;
      return null;
    }

    String? checkConfirmation(String? value) =>
        value == _password.text ? null : l10n.passwordMismatch;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: CenteredContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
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
                    l10n.resetPasswordTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AuthTextField(
                    key: const ValueKey('reset-password'),
                    controller: _password,
                    label: l10n.newPasswordLabel,
                    prefixIcon: AppIcons.lock_outline_rounded,
                    obscure: _obscure,
                    validator: checkPassword,
                    enabled: !_loading,
                    autovalidateMode: _autoValidate,
                    suffixIcon: IconButton(
                      tooltip:
                          _obscure ? l10n.showPassword : l10n.hidePassword,
                      icon: Icon(
                        _obscure
                            ? AppIcons.visibility_off_rounded
                            : AppIcons.visibility_rounded,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    key: const ValueKey('reset-password-confirm'),
                    controller: _confirm,
                    label: l10n.confirmPasswordLabel,
                    prefixIcon: AppIcons.lock_outline_rounded,
                    obscure: _obscure,
                    validator: checkConfirmation,
                    enabled: !_loading,
                    autovalidateMode: _autoValidate,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  AuthSubmitButton(
                    key: const ValueKey('reset-password-submit'),
                    label: l10n.resetPassword,
                    loading: _loading,
                    onTap: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
