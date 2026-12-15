import 'package:equatable/equatable.dart';

class OtpVerification extends Equatable {
  const OtpVerification({
    required this.mobile,
    required this.otp,
    required this.purpose,
    this.userId,
  });

  final String mobile;
  final String otp;
  final String purpose;
  final int? userId;

  @override
  List<Object?> get props => [mobile, otp, purpose, userId];
}

class PasswordResetRequest extends Equatable {
  const PasswordResetRequest({
    required this.mobile,
    required this.otp,
    required this.password,
    this.purpose,
  });

  final String mobile;
  final String otp;
  final String password;
  final String? purpose;

  @override
  List<Object?> get props => [mobile, otp, password, purpose];
}
