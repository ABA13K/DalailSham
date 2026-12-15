import 'package:dali_alsham/features/auth/domain/entities/otp_challenge.dart';
import 'package:flutter_test/flutter_test.dart';

const _challenge = OtpChallenge(
  mobile: '963995935986',
  purpose: OtpPurpose.resetPassword,
  expiresIn: 300,
  otpLength: 6,
  requiresOtp: true,
);

void main() {
  test('checks the entered code against the locally decrypted one', () {
    final challenge = _challenge.copyWith(localOtpCode: '123456');

    expect(challenge.acceptsLocalCode('123456'), isTrue);
    expect(challenge.acceptsLocalCode('654321'), isFalse);
  });

  test('keeps copyWith from dropping the stored local code', () {
    final challenge = _challenge.copyWith(localOtpCode: '123456');

    expect(challenge.copyWith().localOtpCode, '123456');
  });

  test('accepts any code when no local code was extracted', () {
    expect(_challenge.acceptsLocalCode('000000'), isTrue);
  });
}
