import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/week_event.dart';
import '../models/week_event_model.dart';

/// The public event listing and the signed-in reader's bookings.
abstract interface class EventRemoteDataSource {
  /// `GET /damascus-week-events?week=current`
  Future<WeekEventPage> list({
    int page = 1,
    int perPage = 20,
    required String locale,
  });

  /// `POST /user/damascus-week-events/{id}/book`
  Future<UserEventBooking> book({
    required int eventId,
    required int seats,
    String? notes,
    required String locale,
  });

  /// `GET /user/damascus-week-event-bookings`
  Future<UserEventBookingPage> myBookings({
    int page = 1,
    int perPage = 20,
    required String locale,
  });
}

class DalilEventRemoteDataSource implements EventRemoteDataSource {
  DalilEventRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<WeekEventPage> list({
    int page = 1,
    int perPage = 20,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.weekEventsPath,
        queryParameters: {
          'locale': locale,
          'week': 'current',
          'page': page,
          'per_page': perPage,
        },
      ),
    );

    final rows = body?['data'];
    if (rows is! List) {
      throw const ParseException('Week events reply carried no events');
    }
    final pagination = body?['pagination'];
    final paginationMap = pagination is Map ? pagination : const {};

    return WeekEventPage(
      events: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          WeekEventModel.fromJson(row),
      ],
      hasMore: paginationMap['has_more'] == true,
      total: (paginationMap['total'] as num?)?.toInt() ?? rows.length,
      currentPage: (paginationMap['current_page'] as num?)?.toInt() ?? page,
    );
  }

  @override
  Future<UserEventBooking> book({
    required int eventId,
    required int seats,
    String? notes,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.post<dynamic>(
        ApiConstants.userWeekEventBookPath(eventId),
        data: {'seats_count': seats, 'notes': notes ?? ''},
        queryParameters: {'locale': locale},
      ),
    );
    final data = body?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Booking reply carried no booking');
    }
    try {
      return UserEventBookingModel.fromJson(data);
    } on FormatException {
      throw const ParseException('Booking reply carried no booking');
    }
  }

  @override
  Future<UserEventBookingPage> myBookings({
    int page = 1,
    int perPage = 20,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.userWeekEventBookingsPath,
        queryParameters: {'page': page, 'per_page': perPage, 'locale': locale},
      ),
    );

    final rows = body?['data'];
    if (rows is! List) {
      throw const ParseException('Bookings reply carried no bookings');
    }
    final pagination = body?['pagination'];
    final paginationMap = pagination is Map ? pagination : const {};

    return UserEventBookingPage(
      bookings: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          UserEventBookingModel.fromJson(row),
      ],
      hasMore: paginationMap['has_more'] == true,
      total: (paginationMap['total'] as num?)?.toInt() ?? rows.length,
    );
  }

  Future<Map<String, dynamic>?> _reply(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      return data is Map<String, dynamic> ? data : null;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  static Map<String, dynamic>? _body(Response<dynamic>? response) =>
      response?.data is Map<String, dynamic>
      ? response!.data as Map<String, dynamic>
      : null;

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
      DioExceptionType.receiveTimeout => const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      _ => ServerException(error.message ?? 'Request failed'),
    };
  }
}
