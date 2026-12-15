import 'auth_session.dart';
import 'otp_challenge.dart';

/// Result of an auth action that may either complete immediately (session),
/// require OTP verification, or confirm verification without creating a session.
sealed class AuthOutcome {
  const AuthOutcome();
}

class AuthSessionOutcome extends AuthOutcome {
  const AuthSessionOutcome(this.session);
  final AuthSession session;
}

class OtpChallengeOutcome extends AuthOutcome {
  const OtpChallengeOutcome(this.challenge);
  final OtpChallenge challenge;
}

class OtpVerifiedOutcome extends AuthOutcome {
  const OtpVerifiedOutcome({this.message});
  final String? message;
}
