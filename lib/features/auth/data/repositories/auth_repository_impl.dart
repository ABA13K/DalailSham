import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/settings/domain/token_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../services/otp_sms_sender.dart';
import '../../domain/entities/auth_outcome.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/credentials.dart';
import '../../domain/entities/join_request.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/account_repository.dart';
import '../../domain/repositories/auth_repository.dart';

/// Keeps the bearer token and the account next to each other so a later launch
/// can restore the session from storage alone.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remote,
    this._tokenRepository,
    this._account,
    this._otpSmsSender,
  );

  final AuthRemoteDataSource _remote;
  final TokenRepository _tokenRepository;
  final AccountRepository _account;
  final OtpSmsSender _otpSmsSender;

  @override
  Future<Result<AuthOutcome>> login(Credentials credentials) =>
      _keepOutcome(() => _remote.login(credentials));

  @override
  Future<Result<AuthOutcome>> register(Registration registration) =>
      _keepOutcome(() => _remote.register(registration));

  @override
  Future<Result<AuthOutcome>> joinRequest(JoinRequest request) =>
      _keepOutcome(() => _remote.joinRequest(request));

  @override
  Future<Result<OtpChallenge>> forgotPassword(String mobile) async {
    try {
      final challenge = await _remote.forgotPassword(mobile);
      return Success(challenge);
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<AuthOutcome>> verifyOtp(OtpVerification verification) =>
      _keepOutcome(() => _remote.verifyOtp(verification));

  @override
  Future<Result<OtpChallenge>> resendOtp({
    required String mobile,
    required String purpose,
    int? userId,
  }) async {
    try {
      final challenge = await _remote.resendOtp(
        mobile: mobile,
        purpose: purpose,
        userId: userId,
      );
      return Success(challenge);
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<void>> resetPassword(PasswordResetRequest request) async {
    try {
      await _remote.resetPassword(request);
      return const Success(null);
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<Result<String?>> sendOtpSms(OtpChallenge challenge) async {
    final url = challenge.encryptedOtpUrl;
    if (url == null || url.isEmpty) return const Success<String?>(null);
    try {
      final code = await _otpSmsSender.sendFromEncryptedUrl(url);
      return Success(code);
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  @override
  Future<AuthUser?> account() => _account.getUser();

  @override
  Future<void> signOut() async {
    await _tokenRepository.clearToken();
    await _account.clearUser();
  }

  Future<Result<AuthOutcome>> _keepOutcome(
    Future<AuthOutcome> Function() request,
  ) async {
    try {
      final outcome = await request();
      if (outcome is AuthSessionOutcome) {
        await _saveSession(outcome.session);
      }
      return Success(outcome);
    } catch (error) {
      return FailureResult(failureFromException(error));
    }
  }

  Future<void> _saveSession(AuthSession session) async {
    await _tokenRepository.saveToken(session.token);
    await _account.saveUser(session.user);
  }
}
