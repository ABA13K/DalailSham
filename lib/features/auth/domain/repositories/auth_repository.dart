import '../../../../core/error/result.dart';
import '../entities/auth_outcome.dart';
import '../entities/auth_user.dart';
import '../entities/credentials.dart';
import '../entities/join_request.dart';
import '../entities/otp_challenge.dart';
import '../entities/otp_verification.dart';
import '../entities/registration.dart';

abstract interface class AuthRepository {
  /// `POST /auth/login`; may return a session or an OTP challenge.
  Future<Result<AuthOutcome>> login(Credentials credentials);

  /// `POST /auth/register`; may return a session or an OTP challenge.
  Future<Result<AuthOutcome>> register(Registration registration);

  /// `POST /vendor/join-request`; may return a session or an OTP challenge.
  Future<Result<AuthOutcome>> joinRequest(JoinRequest request);

  /// `POST /auth/forgot-password`; starts a password-reset OTP challenge.
  Future<Result<OtpChallenge>> forgotPassword(String mobile);

  /// `POST /auth/verify-otp`; may return a session (login/register) or just
  /// confirm the code (forgot password).
  Future<Result<AuthOutcome>> verifyOtp(OtpVerification verification);

  /// `POST /auth/resend-otp`; returns a fresh OTP challenge.
  Future<Result<OtpChallenge>> resendOtp({
    required String mobile,
    required String purpose,
    int? userId,
  });

  /// `POST /auth/reset-password`.
  Future<Result<void>> resetPassword(PasswordResetRequest request);

  /// Decrypts the challenge URL, calls the SMS provider, and returns the OTP
  /// code embedded in the URL (null when the challenge has no URL).
  Future<Result<String?>> sendOtpSms(OtpChallenge challenge);

  /// The stored account, or null while signed out.
  Future<AuthUser?> account();

  /// Forgets both the bearer token and the stored account.
  Future<void> signOut();
}
