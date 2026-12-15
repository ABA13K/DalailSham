import '../../domain/entities/otp_challenge.dart';

class OtpChallengeModel extends OtpChallenge {
  const OtpChallengeModel({
    required super.mobile,
    required super.purpose,
    required super.expiresIn,
    required super.otpLength,
    required super.requiresOtp,
    super.userId,
    super.encryptedOtpUrl,
    super.message,
    super.localOtpCode,
  });

  factory OtpChallengeModel.fromResponse(
    Map<String, dynamic> body, {
    String? fallbackMobile,
  }) {
    final data = body['data'];
    final map = data is Map<String, dynamic> ? data : body;
    final mobile = (map['mobile'] ?? fallbackMobile ?? '').toString().trim();
    final purpose = (map['purpose'] ?? '').toString().trim();
    final expiresIn = (map['expires_in'] as num?)?.toInt() ?? 300;
    final otpLength = (map['otp_length'] as num?)?.toInt() ?? 6;
    final requiresOtp =
        map['requires_otp'] == true ||
        (map['encrypted_otp_url'] ?? '').toString().isNotEmpty;
    final userId = (map['user_id'] as num?)?.toInt();
    final encryptedOtpUrl = (map['encrypted_otp_url'] as String?)?.trim();
    final message = (body['message'] as String?)?.trim();

    return OtpChallengeModel(
      mobile: mobile,
      purpose: purpose,
      expiresIn: expiresIn,
      otpLength: otpLength,
      requiresOtp: requiresOtp,
      userId: userId,
      encryptedOtpUrl: (encryptedOtpUrl == null || encryptedOtpUrl.isEmpty)
          ? null
          : encryptedOtpUrl,
      message: (message == null || message.isEmpty) ? null : message,
    );
  }
}
