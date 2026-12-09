import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_model.dart';

abstract interface class NotificationsRemoteDataSource {
  /// Tells the backend which push token belongs to this install.
  Future<RegisteredDevice> registerDevice({
    required String token,
    required String platform,
    required String deviceId,
    required String deviceName,
  });

  /// Stops deliveries to [token] and answers with the backend's message. The
  /// signed-in variant also drops the token from the reader's account.
  Future<String> unregisterDevice({
    required String token,
    required String locale,
    required bool authenticated,
  });

  /// One page of the deliveries addressed to this device's token, read from
  /// the signed-in path when [authenticated] is set.
  Future<NotificationPage> fetchNotifications({
    required String deviceToken,
    required String locale,
    required int page,
    required int perPage,
    required bool authenticated,
  });

  /// Marks one delivery read and answers with the backend's message.
  Future<String> markRead({
    required String deviceToken,
    required int recipientId,
    required bool authenticated,
  });

  /// Marks every delivery read and answers with how many changed.
  Future<int> markAllRead({
    required String deviceToken,
    required bool authenticated,
  });
}

/// Remote data source backed by the Dalil Dimashq notification endpoints.
class DalilNotificationsRemoteDataSource
    implements NotificationsRemoteDataSource {
  DalilNotificationsRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<RegisteredDevice> registerDevice({
    required String token,
    required String platform,
    required String deviceId,
    required String deviceName,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiConstants.notificationRegisterDevicePath,
        data: <String, dynamic>{
          'token': token,
          'platform': platform,
          'device_id': deviceId,
          'device_name': deviceName,
        },
      );
      final body = response.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      if (data is! Map<String, dynamic>) {
        throw const ParseException('Missing device in response');
      }
      return RegisteredDeviceModel.fromJson(data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<String> unregisterDevice({
    required String token,
    required String locale,
    required bool authenticated,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        authenticated
            ? ApiConstants.userNotificationUnregisterDevicePath
            : ApiConstants.notificationUnregisterDevicePath,
        queryParameters: <String, dynamic>{'locale': locale},
        data: <String, dynamic>{'token': token},
      );
      return _message(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<NotificationPage> fetchNotifications({
    required String deviceToken,
    required String locale,
    required int page,
    required int perPage,
    required bool authenticated,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        authenticated
            ? ApiConstants.userNotificationsPath
            : ApiConstants.notificationsPath,
        queryParameters: <String, dynamic>{
          'device_token': deviceToken,
          'per_page': perPage,
          'locale': locale,
          'page': page,
        },
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw const ParseException('Unexpected notifications response');
      }
      final pagination = body['pagination'];
      return NotificationPage(
        recipients: [
          for (final row in _list(body['data']))
            if (row is Map<String, dynamic>)
              NotificationRecipientModel.fromJson(row),
        ],
        unread: (body['unread'] as num?)?.toInt() ?? 0,
        isGuest: body['is_guest'] == true,
        hasMore: pagination is Map<String, dynamic>
            ? pagination['has_more'] == true
            : false,
        nextPage: pagination is Map<String, dynamic>
            ? (pagination['next_page'] as num?)?.toInt()
            : null,
        total: pagination is Map<String, dynamic>
            ? (pagination['total'] as num?)?.toInt() ?? 0
            : 0,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<String> markRead({
    required String deviceToken,
    required int recipientId,
    required bool authenticated,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        authenticated
            ? ApiConstants.userNotificationReadPath(recipientId)
            : ApiConstants.notificationReadPath(recipientId),
        queryParameters: authenticated
            ? null
            : <String, dynamic>{'device_token': deviceToken},
      );
      return _message(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<int> markAllRead({
    required String deviceToken,
    required bool authenticated,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        authenticated
            ? ApiConstants.userNotificationReadAllPath
            : ApiConstants.notificationReadAllPath,
        queryParameters: authenticated
            ? null
            : <String, dynamic>{'device_token': deviceToken},
      );
      final body = response.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      return data is Map<String, dynamic>
          ? (data['marked'] as num?)?.toInt() ?? 0
          : 0;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  static String _message(Object? body) => body is Map<String, dynamic>
      ? (body['message'] as String?)?.trim() ?? ''
      : '';

  static List<dynamic> _list(Object? value) => value is List ? value : const [];

  AppException _mapDioException(DioException error) {
    if (error.type == DioExceptionType.badResponse) {
      final message = _message(error.response?.data);
      return ServerException(
        message.isEmpty ? 'HTTP ${error.response?.statusCode}' : message,
      );
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      _ => ServerException(error.message ?? 'Request failed'),
    };
  }
}
