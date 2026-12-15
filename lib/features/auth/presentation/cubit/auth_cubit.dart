import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../../core/settings/presentation/token_cubit.dart';
import '../../domain/entities/auth_outcome.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/credentials.dart';
import '../../domain/entities/join_request.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthState extends Equatable {
  const AuthState({this.user, this.isSubmitting = false});

  /// The signed-in account, or null while the app runs without one.
  final AuthUser? user;
  final bool isSubmitting;

  @override
  List<Object?> get props => [user, isSubmitting];
}

class AuthActionResult extends Equatable {
  const AuthActionResult._({
    this.message,
    this.challenge,
    this.session,
    this.otpVerified = false,
    this.otpSendFailed = false,
  });

  const AuthActionResult.success([AuthSession? session])
    : this._(session: session);

  const AuthActionResult.otp(OtpChallenge challenge)
    : this._(challenge: challenge);

  const AuthActionResult.verified({String? message})
    : this._(otpVerified: true, message: message);

  const AuthActionResult.failure(String message) : this._(message: message);

  const AuthActionResult.otpSendFailed() : this._(otpSendFailed: true);

  final String? message;
  final OtpChallenge? challenge;
  final AuthSession? session;
  final bool otpVerified;
  final bool otpSendFailed;

  bool get isFailure =>
      (message != null && challenge == null && !otpVerified) || otpSendFailed;
  bool get needsOtp => challenge != null;
  bool get isSuccess => !isFailure && !needsOtp;

  @override
  List<Object?> get props => [
    message,
    challenge,
    session,
    otpVerified,
    otpSendFailed,
  ];
}

/// Drives auth forms and keeps the stored session in view.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository, this._tokenCubit) : super(const AuthState());

  final AuthRepository _repository;
  final TokenCubit _tokenCubit;

  /// Restores the account of a session that survived the last launch.
  Future<void> load() async =>
      emit(AuthState(user: await _repository.account()));

  Future<AuthActionResult> login(Credentials credentials) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.login(credentials);
    return _handleOutcomeResult(result);
  }

  Future<AuthActionResult> register(Registration registration) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.register(registration);
    return _handleOutcomeResult(result);
  }

  /// The vendor application. A success stores the session the reply handed
  /// back, so the applicant is signed in while the service waits for review.
  Future<AuthActionResult> joinRequest(JoinRequest request) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.joinRequest(request);
    return _handleOutcomeResult(result);
  }

  Future<AuthActionResult> forgotPassword(String mobile) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.forgotPassword(mobile);
    return result.fold(
      (failure) async {
        if (!isClosed) emit(AuthState(user: state.user));
        return AuthActionResult.failure(failure.message);
      },
      (challenge) async {
        if (!isClosed) emit(AuthState(user: state.user));
        return _sendOtp(challenge);
      },
    );
  }

  Future<AuthActionResult> verifyOtp(OtpVerification verification) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.verifyOtp(verification);
    return _handleOutcomeResult(result);
  }

  Future<AuthActionResult> resendOtp({
    required String mobile,
    required String purpose,
    int? userId,
  }) async {
    final result = OtpPurpose.isForgotPassword(purpose)
        ? await _repository.forgotPassword(mobile)
        : await _repository.resendOtp(
            mobile: mobile,
            purpose: purpose,
            userId: userId,
          );
    return result.fold(
      (failure) => AuthActionResult.failure(failure.message),
      (challenge) => _sendOtp(challenge),
    );
  }

  Future<String?> resetPassword(PasswordResetRequest request) async {
    emit(AuthState(user: state.user, isSubmitting: true));
    final result = await _repository.resetPassword(request);
    return result.fold(
      (failure) async {
        if (!isClosed) emit(AuthState(user: state.user));
        return failure.message;
      },
      (_) async {
        if (!isClosed) emit(AuthState(user: state.user));
        return null;
      },
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
    if (isClosed) return;
    await _tokenCubit.load();
    if (isClosed) return;
    emit(const AuthState());
  }

  Future<AuthActionResult> _handleOutcomeResult(
    Result<AuthOutcome> result,
  ) async {
    return result.fold(
      (failure) async {
        if (!isClosed) emit(AuthState(user: state.user));
        return AuthActionResult.failure(failure.message);
      },
      (outcome) async {
        switch (outcome) {
          case AuthSessionOutcome(:final session):
            await _tokenCubit.load();
            if (!isClosed) emit(AuthState(user: session.user));
            return AuthActionResult.success(session);
          case OtpChallengeOutcome(:final challenge):
            if (!isClosed) emit(AuthState(user: state.user));
            return _sendOtp(challenge);
          case OtpVerifiedOutcome(:final message):
            if (!isClosed) emit(AuthState(user: state.user));
            return AuthActionResult.verified(message: message);
        }
      },
    );
  }

  Future<AuthActionResult> _sendOtp(OtpChallenge challenge) async {
    final result = await _repository.sendOtpSms(challenge);
    return result.fold(
      (_) => const AuthActionResult.otpSendFailed(),
      (code) => AuthActionResult.otp(challenge.copyWith(localOtpCode: code)),
    );
  }
}
