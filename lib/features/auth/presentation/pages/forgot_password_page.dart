import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/centered_content.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../utils/syrian_phone.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  bool _loading = false;
  var _autoValidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    _mobile.dispose();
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

    final mobile = normalizeSyrianPhone(_mobile.text);
    final result = await context.read<AuthCubit>().forgotPassword(mobile);

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.isFailure) {
      final l10n = AppLocalizations.of(context);
      final message = result.otpSendFailed
          ? l10n.otpSendFailed
          : (result.message ?? l10n.servicesError);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    if (result.needsOtp) {
      context.push('/verify-otp', extra: result.challenge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    String? checkMobile(String? value) {
      final v = (value ?? '').trim();
      if (v.isEmpty) return l10n.fieldRequired;
      if (!isValidSyrianPhone(v)) return l10n.mobileInvalid;
      return null;
    }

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
                    l10n.forgotPasswordTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.forgotPasswordBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AuthTextField(
                    key: const ValueKey('forgot-mobile'),
                    controller: _mobile,
                    label: l10n.mobileLabel,
                    prefixIcon: AppIcons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: checkMobile,
                    enabled: !_loading,
                    autovalidateMode: _autoValidate,
                    inputFormatters: const [SyrianPhoneFormatter()],
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 20),
                  AuthSubmitButton(
                    key: const ValueKey('forgot-submit'),
                    label: l10n.sendCode,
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
