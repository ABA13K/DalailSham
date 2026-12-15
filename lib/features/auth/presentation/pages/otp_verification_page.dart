import 'dart:async';

import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../../../core/settings/presentation/locale_cubit.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/services/otp_sms_reader.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/entities/otp_verification.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_widgets.dart';
import 'reset_password_page.dart';

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({super.key, required this.challenge});

  final OtpChallenge challenge;

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage>
    with CodeAutoFill {
  static const int _maxAttempts = 2;

  final _codeController = TextEditingController();
  late OtpChallenge _challenge;
  late final OtpSmsReader _smsReader;
  StreamSubscription<SmsOtpMessage>? _smsSubscription;
  Timer? _timer;
  int _secondsLeft = 0;
  int _failedAttempts = 0;
  bool _verifying = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _challenge = widget.challenge;
    _startTimer(_challenge.expiresIn);
    _listenForSms();
    _smsReader = OtpSmsReader();
    _smsSubscription = _smsReader.messages.listen(_onSmsMessage);
    unawaited(_smsReader.start());
  }

  void _listenForSms() {
    try {
      listenForCode();
    } catch (_) {
      // Manual entry still works.
    }
  }

  void _onSmsMessage(SmsOtpMessage message) {
    final code = extractOtpCode(
      message.body,
      length: _challenge.otpLength,
      expectedCode: _challenge.localOtpCode,
    );
    if (code == null) return;
    _applyCode(code);
  }

  @override
  void codeUpdated() {
    final raw = code?.replaceAll(RegExp(r'\D'), '');
    if (raw == null || raw.isEmpty) return;
    _applyCode(raw);
  }

  void _applyCode(String raw) {
    if (!mounted) return;
    final trimmed = raw.length > _challenge.otpLength
        ? raw.substring(0, _challenge.otpLength)
        : raw;
    _codeController.text = trimmed;
    if (trimmed.length == _challenge.otpLength && !_verifying) {
      _submit();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _smsSubscription?.cancel();
    _smsReader.dispose();
    _codeController.dispose();
    unregisterListener();
    cancel();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _timer?.cancel();
    setState(() => _secondsLeft = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
        return;
      }
      setState(() => _secondsLeft -= 1);
    });
  }

  String get _formattedTime {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get _tooManyAttempts => _failedAttempts >= _maxAttempts;

  Future<void> _submit() async {
    if (_verifying) return;
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();
    if (code.length != _challenge.otpLength) {
      _showSnack(l10n.otpInvalid, isError: true);
      return;
    }
    if (_tooManyAttempts) {
      _showSnack(l10n.otpTooManyAttempts, isError: true);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    final auth = context.read<AuthCubit>();
    final localeCubit = context.read<LocaleCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    // The app has the code from the decrypted SMS provider URL, so wrong
    // codes are rejected locally before any verification request is sent.
    if (!_challenge.acceptsLocalCode(code)) {
      _failedAttempts += 1;
      _showSnack(
        _tooManyAttempts ? l10n.otpTooManyAttempts : l10n.otpInvalid,
        isError: true,
      );
      return;
    }

    // The backend rejects verify-otp for reset_password; the reset-password
    // endpoint validates the code again when the new password is submitted.
    if (OtpPurpose.isForgotPassword(_challenge.purpose)) {
      router.push(
        '/reset-password',
        extra: ResetPasswordArgs(
          mobile: _challenge.mobile,
          otp: code,
          purpose: _challenge.purpose,
        ),
      );
      return;
    }

    setState(() => _verifying = true);

    final result = await auth.verifyOtp(
      OtpVerification(
        mobile: _challenge.mobile,
        otp: code,
        purpose: _challenge.purpose,
        userId: _challenge.userId,
      ),
    );

    if (!mounted) return;
    setState(() => _verifying = false);

    if (result.isFailure) {
      _failedAttempts += 1;
      final message = _tooManyAttempts
          ? l10n.otpTooManyAttempts
          : (result.message ?? l10n.servicesError);
      _showSnack(message, isError: true);
      return;
    }

    if (result.needsOtp) {
      // Server returned a fresh challenge (e.g. resend/rotation).
      setState(() {
        _challenge = result.challenge!;
        _failedAttempts = 0;
      });
      _startTimer(_challenge.expiresIn);
      _showSnack(result.challenge!.message ?? l10n.otpSent, isError: false);
      return;
    }

    if (result.session != null) {
      final locale = result.session?.user.locale;
      if (locale != null) await localeCubit.apply(locale);
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(_snack(Theme.of(context).colorScheme, l10n.otpVerified));
      router.go('/');
      return;
    }

    // Verified without a session (e.g. registration verified but not signed in).
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(_snack(Theme.of(context).colorScheme, l10n.otpVerified));
    router.go('/login');
  }

  Future<void> _resend() async {
    if (_resending || _secondsLeft > 0) return;
    setState(() => _resending = true);
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthCubit>();
    final result = await auth.resendOtp(
      mobile: _challenge.mobile,
      purpose: _challenge.purpose,
      userId: _challenge.userId,
    );
    if (!mounted) return;
    setState(() => _resending = false);

    if (result.isFailure) {
      _showSnack(
        result.otpSendFailed
            ? l10n.otpSendFailed
            : (result.message ?? l10n.servicesError),
        isError: true,
      );
      return;
    }
    if (result.challenge != null) {
      setState(() {
        _challenge = result.challenge!;
        _failedAttempts = 0;
      });
      _startTimer(_challenge.expiresIn);
      _codeController.clear();
      _listenForSms();
      unawaited(_smsReader.start());
    }
    _showSnack(l10n.otpSent, isError: false);
  }

  void _showSnack(String message, {required bool isError}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        _snack(Theme.of(context).colorScheme, message, isError: isError),
      );
  }

  SnackBar _snack(ColorScheme colors, String text, {bool isError = false}) {
    final bg = isError ? colors.errorContainer : colors.primaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onPrimaryContainer;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Text(text, style: TextStyle(color: fg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(),
        body: CenteredContent(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      AppIcons.phone_outlined,
                      size: 34,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.otpTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.otpSentTo(_challenge.mobile),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: _challenge.otpLength,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: theme.textTheme.headlineMedium?.copyWith(
                    letterSpacing: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: List.filled(_challenge.otpLength, '-').join(),
                    labelText: l10n.otpCodeLabel,
                  ),
                  onChanged: (value) {
                    if (value.length == _challenge.otpLength && !_verifying) {
                      _submit();
                    }
                  },
                ),
                const SizedBox(height: 20),
                AuthSubmitButton(
                  key: const ValueKey('otp-submit'),
                  label: l10n.otpVerify,
                  loading: _verifying,
                  onTap: _submit,
                ),
                const SizedBox(height: 16),
                if (_secondsLeft > 0)
                  Text(
                    l10n.otpResendIn(_formattedTime),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.otpCanResend,
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton(
                        key: const ValueKey('otp-resend'),
                        onPressed: _resending ? null : _resend,
                        child: _resending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.otpResend),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
