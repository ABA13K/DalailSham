import 'package:equatable/equatable.dart';

/// A server-issued OTP challenge. The client must verify the code before the
/// account/session is considered active for the requested purpose.
class OtpChallenge extends Equatable {
  const OtpChallenge({
    required this.mobile,
    required this.purpose,
    required this.expiresIn,
    required this.otpLength,
    required this.requiresOtp,
    this.userId,
    this.encryptedOtpUrl,
    this.message,
  });

  final String mobile;
  final String purpose;
  final int expiresIn;
  final int otpLength;
  final bool requiresOtp;
  final int? userId;
  final String? encryptedOtpUrl;
  final String? message;

  @override
  List<Object?> get props => [
    mobile,
    purpose,
    expiresIn,
    otpLength,
    requiresOtp,
    userId,
    encryptedOtpUrl,
    message,
  ];
}

class OtpPurpose {
  OtpPurpose._();

  static const String register = 'register';
  static const String login = 'login';
  static const String verifyMobile = 'verify_mobile';
  static const String forgotPassword = 'forgot_password';
  static const String resetPassword = 'reset_password';

  static bool isForgotPassword(String purpose) {
    final v = purpose.trim().toLowerCase().replaceAll('-', '_');
    return v == 'forgot_password' ||
        v == 'reset_password' ||
        v == 'password_reset' ||
        v == 'forget_password';
  }
}
