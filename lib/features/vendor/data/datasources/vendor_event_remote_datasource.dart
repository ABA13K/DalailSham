import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/vendor_event.dart';
import '../models/vendor_event_model.dart';

/// The five vendor event endpoints.
abstract interface class VendorEventRemoteDataSource {
  /// `GET /vendor/damascus-week-events`
  Future<VendorEventPage> list({
    String? status,
    int page = 1,
    int perPage = 20,
    required String locale,
  });

  /// `GET /vendor/damascus-week-events/{id}`
  Future<VendorEvent> show({required int id, required String locale});

  /// `POST /vendor/damascus-week-events`
  Future<VendorEvent?> create({
    required VendorEventEdit edit,
    required String locale,
  });

  /// `PUT /vendor/damascus-week-events/{id}`
  Future<VendorEvent?> update({
    required int id,
    required VendorEventEdit edit,
    required String locale,
  });

  /// `DELETE /vendor/damascus-week-events/{id}`
  Future<void> delete({required int id, required String locale});

  /// `GET /vendor/damascus-week-events/{id}/bookings`
  Future<VendorEventBookings> bookings({
    required int id,
    int page = 1,
    int perPage = 20,
    required String locale,
  });
}

class DalilVendorEventRemoteDataSource implements VendorEventRemoteDataSource {
  DalilVendorEventRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<VendorEventPage> list({
    String? status,
    int page = 1,
    int perPage = 20,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.vendorWeekEventsPath,
        queryParameters: {
          'status': ?status,
          'page': page,
          'per_page': perPage,
          'locale': locale,
        },
      ),
    );

    final rows = body?['data'];
    if (rows is! List) {
      throw const ParseException('Event list reply carried no events');
    }
    final pagination = body?['pagination'];
    final paginationMap = pagination is Map ? pagination : const {};

    return VendorEventPage(
      events: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          VendorEventModel.fromJson(row),
      ],
      hasMore: paginationMap['has_more'] == true,
      total: (paginationMap['total'] as num?)?.toInt() ?? rows.length,
      currentPage: (paginationMap['current_page'] as num?)?.toInt() ?? page,
    );
  }

  @override
  Future<VendorEvent> show({required int id, required String locale}) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.vendorWeekEventPath(id),
        queryParameters: {'locale': locale},
      ),
    );
    final data = body?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Event reply carried no event');
    }
    try {
      return VendorEventModel.fromJson(data);
    } on FormatException {
      throw const ParseException('Event reply carried no event');
    }
  }

  @override
  Future<VendorEvent?> create({
    required VendorEventEdit edit,
    required String locale,
  }) => _write(
    () => _dio.post<dynamic>(
      ApiConstants.vendorWeekEventsPath,
      data: _fields(edit),
      queryParameters: {'locale': locale},
    ),
  );

  @override
  Future<VendorEvent?> update({
    required int id,
    required VendorEventEdit edit,
    required String locale,
  }) => _write(
    () => _dio.put<dynamic>(
      ApiConstants.vendorWeekEventPath(id),
      data: _fields(edit),
      queryParameters: {'locale': locale},
    ),
  );

  @override
  Future<void> delete({required int id, required String locale}) async {
    await _reply(
      () => _dio.delete<dynamic>(
        ApiConstants.vendorWeekEventPath(id),
        queryParameters: {'locale': locale},
      ),
    );
  }

  @override
  Future<VendorEventBookings> bookings({
    required int id,
    int page = 1,
    int perPage = 20,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.vendorWeekEventBookingsPath(id),
        queryParameters: {'page': page, 'per_page': perPage, 'locale': locale},
      ),
    );

    final rows = body?['data'];
    if (rows is! List) {
      throw const ParseException('Bookings reply carried no bookings');
    }
    final event = body?['event'];
    final eventMap = event is Map ? event : const {};
    final pagination = body?['pagination'];
    final paginationMap = pagination is Map ? pagination : const {};
    final title = (eventMap['title_ar'] as String?)?.trim().isNotEmpty == true
        ? (eventMap['title_ar'] as String).trim()
        : (eventMap['title_en'] as String?)?.trim() ?? '';

    return VendorEventBookings(
      eventId: (eventMap['id'] as num?)?.toInt() ?? id,
      eventTitle: title,
      bookings: [
        for (final row in rows.whereType<Map<String, dynamic>>())
          VendorEventBookingModel.fromJson(row),
      ],
      hasMore: paginationMap['has_more'] == true,
      total: (paginationMap['total'] as num?)?.toInt() ?? rows.length,
    );
  }

  /// A write answers with the stored event when it carries one; the page only
  /// needs to know that it succeeded.
  Future<VendorEvent?> _write(
    Future<Response<dynamic>> Function() request,
  ) async {
    final body = await _reply(request);
    final data = body?['data'];
    if (data is! Map<String, dynamic>) return null;
    try {
      return VendorEventModel.fromJson(data);
    } on FormatException {
      return null;
    }
  }

  /// The endpoint's own format: `yyyy-MM-dd HH:mm:ss`.
  static String _date(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}:00';
  }

  static Map<String, dynamic> _fields(VendorEventEdit edit) => {
    'title_ar': edit.titleAr,
    'title_en': edit.titleEn ?? '',
    'description_ar': edit.descriptionAr ?? '',
    'description_en': edit.descriptionEn ?? '',
    'starts_at': _date(edit.startsAt),
    'ends_at': _date(edit.endsAt),
    'event_info_ar': edit.eventInfoAr ?? '',
    'event_info_en': edit.eventInfoEn ?? '',
    'price': edit.price ?? 0,
    'image': edit.image ?? '',
    if (edit.maxBookings != null) 'max_bookings': edit.maxBookings,
    'is_active': edit.isActive,
    'features': [
      for (final feature in edit.features)
        {'name_ar': feature.nameAr, 'name_en': feature.nameEn ?? ''},
    ],
  };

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
