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
    this.localOtpCode,
  });

  final String mobile;
  final String purpose;
  final int expiresIn;
  final int otpLength;
  final bool requiresOtp;
  final int? userId;
  final String? encryptedOtpUrl;
  final String? message;

  /// Code read from the decrypted provider URL, kept in memory so the
  /// password-reset flow can check it without another verification call.
  final String? localOtpCode;

  OtpChallenge copyWith({String? localOtpCode}) => OtpChallenge(
    mobile: mobile,
    purpose: purpose,
    expiresIn: expiresIn,
    otpLength: otpLength,
    requiresOtp: requiresOtp,
    userId: userId,
    encryptedOtpUrl: encryptedOtpUrl,
    message: message,
    localOtpCode: localOtpCode ?? this.localOtpCode,
  );

  /// Whether [code] matches the locally decrypted code when one is available.
  bool acceptsLocalCode(String code) {
    final expected = localOtpCode;
    if (expected == null || expected.isEmpty) return true;
    return expected == code.trim();
  }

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
    localOtpCode,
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
