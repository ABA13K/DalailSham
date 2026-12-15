import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/auth_outcome.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/credentials.dart';
import '../../domain/entities/join_request.dart';
import '../../domain/entities/otp_challenge.dart';
import '../../domain/entities/otp_verification.dart';
import '../../domain/entities/registration.dart';
import '../models/auth_user_model.dart';
import '../models/otp_challenge_model.dart';

abstract interface class AuthRemoteDataSource {
  /// `POST /auth/login`
  Future<AuthOutcome> login(Credentials credentials);

  /// `POST /auth/register`
  Future<AuthOutcome> register(Registration registration);

  /// `POST /vendor/join-request`
  Future<AuthOutcome> joinRequest(JoinRequest request);

  /// `POST /auth/forgot-password`
  Future<OtpChallenge> forgotPassword(String mobile);

  /// `POST /auth/verify-otp`
  Future<AuthOutcome> verifyOtp(OtpVerification verification);

  /// `POST /auth/resend-otp`
  Future<OtpChallenge> resendOtp({
    required String mobile,
    required String purpose,
    int? userId,
  });

  /// `POST /auth/reset-password`
  Future<void> resetPassword(PasswordResetRequest request);
}

/// Remote data source backed by the Dalil Dimashq auth endpoints.
class DalilAuthRemoteDataSource implements AuthRemoteDataSource {
  DalilAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AuthOutcome> login(Credentials credentials) => _authOutcome(
        _dio.post<dynamic>(
          ApiConstants.authLoginPath,
          data: <String, dynamic>{
            'login': credentials.login,
            'password': credentials.password,
          },
        ),
        fallbackMobile: credentials.login,
        fallbackPurpose: OtpPurpose.verifyMobile,
      );

  @override
  Future<AuthOutcome> register(Registration registration) => _authOutcome(
        _dio.post<dynamic>(
          ApiConstants.authRegisterPath,
          data: <String, dynamic>{
            'full_name': registration.fullName,
            'email': registration.email,
            'mobile': registration.mobile,
            'password': registration.password,
            'password_confirmation': registration.password,
            'gender': registration.gender.wire,
            'address': registration.address,
            'avatar': null,
            'locale': registration.locale,
          },
        ),
        fallbackMobile: registration.mobile,
        fallbackPurpose: OtpPurpose.register,
      );

  @override
  Future<AuthOutcome> joinRequest(JoinRequest request) => _authOutcome(
        _dio.post<dynamic>(
          ApiConstants.vendorJoinRequestPath,
          data: _form(request),
        ),
        // The application reply wraps the account next to the request it created.
        accountKey: 'user',
        fallbackMobile: request.mobile,
        fallbackPurpose: OtpPurpose.register,
      );

  @override
  Future<OtpChallenge> forgotPassword(String mobile) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.authForgotPasswordPath,
        data: <String, dynamic>{'mobile': mobile},
      );
      final body = _body(response);
      return OtpChallengeModel.fromResponse(
        body ?? const <String, dynamic>{},
        fallbackMobile: mobile,
      ).copyWithFallback(purpose: OtpPurpose.forgotPassword);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<AuthOutcome> verifyOtp(OtpVerification verification) async {
    return _authOutcome(
      _dio.post<dynamic>(
        ApiConstants.authVerifyOtpPath,
        data: <String, dynamic>{
          'mobile': verification.mobile,
          'otp': verification.otp,
          'code': verification.otp,
          'purpose': verification.purpose,
          if (verification.userId != null) 'user_id': verification.userId,
        },
      ),
      fallbackMobile: verification.mobile,
      fallbackPurpose: verification.purpose,
      allowVerifiedWithoutSession: true,
    );
  }

  @override
  Future<OtpChallenge> resendOtp({
    required String mobile,
    required String purpose,
    int? userId,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.authResendOtpPath,
        data: <String, dynamic>{
          'mobile': mobile,
          'purpose': purpose,
          if (userId != null) 'user_id': userId,
        },
      );
      final body = _body(response);
      return OtpChallengeModel.fromResponse(
        body ?? const <String, dynamic>{},
        fallbackMobile: mobile,
      ).copyWithFallback(purpose: purpose);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> resetPassword(PasswordResetRequest request) async {
    try {
      await _dio.post<dynamic>(
        ApiConstants.authResetPasswordPath,
        data: <String, dynamic>{
          'mobile': request.mobile,
          'otp': request.otp,
          'code': request.otp,
          'password': request.password,
          'password_confirmation': request.password,
          if (request.purpose != null && request.purpose!.isNotEmpty)
            'purpose': request.purpose,
        },
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  /// Multipart because the cover photo rides along with the text fields; the
  /// optional ones are left out entirely rather than sent empty, so a nullable
  /// rule is not handed a value it would have to reject.
  static FormData _form(JoinRequest request) {
    final image = request.mainImage;
    return FormData.fromMap(<String, dynamic>{
      ..._textFields(request),
      if (image != null)
        'main_image': MultipartFile.fromBytes(
          image.bytes,
          filename: image.fileName,
        ),
    });
  }

  static Map<String, dynamic> _textFields(
    JoinRequest request,
  ) => <String, dynamic>{
        'full_name': request.fullName,
        'mobile': request.mobile,
        'password': request.password,
        'password_confirmation': request.password,
        'gender': request.gender.wire,
        'region_id': request.regionId,
        'category_id': request.categoryId,
        'name_ar': request.nameAr,
        'name_en': request.nameEn,
        'subscription_type': JoinRequest.subscriptionType,
        if (request.email != null) 'email': request.email,
        if (request.phone != null) 'phone': request.phone,
        if (request.companyEmail != null) 'company_email': request.companyEmail,
        if (request.addressAr != null) 'address_ar': request.addressAr,
        if (request.addressEn != null) 'address_en': request.addressEn,
        if (request.descriptionAr != null)
          'description_ar': request.descriptionAr,
        if (request.descriptionEn != null)
          'description_en': request.descriptionEn,
      };

  Future<AuthOutcome> _authOutcome(
    Future<Response<dynamic>> response, {
    String? accountKey,
    String? fallbackMobile,
    required String fallbackPurpose,
    bool allowVerifiedWithoutSession = false,
  }) async {
    final Map<String, dynamic>? body;
    try {
      body = _body(await response);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }

    final data = body?['data'];
    if (_looksLikeOtpChallenge(body, data)) {
      return OtpChallengeOutcome(
        OtpChallengeModel.fromResponse(
          body ?? const <String, dynamic>{},
          fallbackMobile: fallbackMobile,
        ).copyWithFallback(purpose: fallbackPurpose),
      );
    }

    final token = (body?['token'] as String?)?.trim();
    final account = accountKey == null || data is! Map<String, dynamic>
        ? data
        : data[accountKey];
    if (token != null &&
        token.isNotEmpty &&
        account is Map<String, dynamic>) {
      try {
        return AuthSessionOutcome(
          AuthSession(user: AuthUserModel.fromJson(account), token: token),
        );
      } on FormatException {
        throw const ParseException('Account payload carried no account');
      }
    }

    if (allowVerifiedWithoutSession) {
      final message = (body?['message'] as String?)?.trim();
      return OtpVerifiedOutcome(
        message: (message == null || message.isEmpty) ? null : message,
      );
    }

    throw const ParseException('Account payload carried no token');
  }

  static bool _looksLikeOtpChallenge(
    Map<String, dynamic>? body,
    Object? data,
  ) {
    if (data is Map<String, dynamic>) {
      if (data['requires_otp'] == true) return true;
      final encrypted = data['encrypted_otp_url'];
      if (encrypted is String && encrypted.trim().isNotEmpty) return true;
      // Some backends return OTP payload without explicit requires_otp.
      final hasOtpShape = data.containsKey('otp_length') &&
          (data.containsKey('mobile') || data.containsKey('purpose'));
      final hasToken = (body?['token'] as String?)?.trim().isNotEmpty ?? false;
      if (hasOtpShape && !hasToken) return true;
    }
    return false;
  }

  static Map<String, dynamic>? _body(Response<dynamic>? response) =>
      response?.data is Map<String, dynamic>
          ? response!.data as Map<String, dynamic>
          : null;

  /// A validation reply names the offending field, which says more than the
  /// generic `message` the endpoint returns alongside it.
  static String _message(Map<String, dynamic>? body) {
    final errors = body?['errors'];
    if (errors is Map) {
      for (final messages in errors.values) {
        final first = messages is List && messages.isNotEmpty
            ? messages.first
            : null;
        if (first is String && first.trim().isNotEmpty) return first.trim();
      }
    }
    return (body?['message'] as String?)?.trim() ?? '';
  }

  AppException _mapDioException(DioException error) {
    if (error.type == DioExceptionType.badResponse) {
      final message = _message(_body(error.response));
      return ServerException(
        message.isEmpty ? 'HTTP ${error.response?.statusCode}' : message,
      );
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      _ => ServerException(error.message ?? 'Request failed'),
    };
  }
}

extension on OtpChallengeModel {
  OtpChallengeModel copyWithFallback({required String purpose}) {
    if (this.purpose.isNotEmpty) return this;
    return OtpChallengeModel(
      mobile: mobile,
      purpose: purpose,
      expiresIn: expiresIn,
      otpLength: otpLength,
      requiresOtp: requiresOtp,
      userId: userId,
      encryptedOtpUrl: encryptedOtpUrl,
      message: message,
    );
  }
}
