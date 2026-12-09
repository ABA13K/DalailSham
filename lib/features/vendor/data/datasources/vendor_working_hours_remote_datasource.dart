import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/vendor_working_hours.dart';
import '../models/vendor_working_hours_model.dart';

/// What the four vendor working-hours endpoints answer.
abstract interface class VendorWorkingHoursRemoteDataSource {
  /// `GET /vendor/working-hours`
  Future<VendorWorkingHours> load(String locale);

  /// `PUT /vendor/working-hours` — the days listed are the ones rewritten.
  Future<VendorWorkingHours> saveDays({
    required List<VendorWorkingDayEdit> days,
    required String locale,
  });

  /// `POST /vendor/working-hours/apply-all`
  Future<VendorWorkingHours> applyAll({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  });

  /// `PUT /vendor/working-hours/{id}` — one day, addressed by its id.
  Future<VendorWorkingDay> updateDay({
    required int id,
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  });
}

/// Remote data source backed by the Dalil Dimashq working-hours endpoints.
///
/// All four are authenticated and scoped to the signed-in vendor's own
/// service; the shared Dio carries the bearer token through `AuthInterceptor`.
class DalilVendorWorkingHoursRemoteDataSource
    implements VendorWorkingHoursRemoteDataSource {
  DalilVendorWorkingHoursRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<VendorWorkingHours> load(String locale) async {
    final body = await _reply(
      () => _dio.get<dynamic>(
        ApiConstants.vendorWorkingHoursPath,
        queryParameters: _localeQuery(locale),
      ),
    );
    return _hours(body);
  }

  @override
  Future<VendorWorkingHours> saveDays({
    required List<VendorWorkingDayEdit> days,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.put<dynamic>(
        ApiConstants.vendorWorkingHoursPath,
        data: {
          'days': [for (final day in days) _dayFields(day)],
        },
        queryParameters: _localeQuery(locale),
      ),
    );
    return _hours(body);
  }

  @override
  Future<VendorWorkingHours> applyAll({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.post<dynamic>(
        ApiConstants.vendorWorkingHoursApplyAllPath,
        data: _timeFields(
          openTime: openTime,
          closeTime: closeTime,
          isClosed: isClosed,
        ),
        queryParameters: _localeQuery(locale),
      ),
    );
    return _hours(body);
  }

  @override
  Future<VendorWorkingDay> updateDay({
    required int id,
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
    required String locale,
  }) async {
    final body = await _reply(
      () => _dio.put<dynamic>(
        ApiConstants.vendorWorkingDayPath(id),
        data: _timeFields(
          openTime: openTime,
          closeTime: closeTime,
          isClosed: isClosed,
        ),
        queryParameters: _localeQuery(locale),
      ),
    );
    final data = body?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Working day reply carried no day');
    }
    try {
      return VendorWorkingDayModel.fromJson(data);
    } on FormatException {
      throw const ParseException('Working day reply carried no day');
    }
  }

  /// A closed day carries no times, matching the payload the endpoints expect.
  static Map<String, dynamic> _dayFields(VendorWorkingDayEdit day) => {
    'day_en': day.dayEn,
    if (!day.isClosed) ...{
      'open_time': day.openTime,
      'close_time': day.closeTime,
    },
    'is_closed': day.isClosed,
  };

  static Map<String, dynamic> _timeFields({
    required String? openTime,
    required String? closeTime,
    required bool isClosed,
  }) => {
    if (!isClosed) ...{'open_time': openTime, 'close_time': closeTime},
    'is_closed': isClosed,
  };

  static VendorWorkingHours _hours(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ParseException('Working hours reply carried no week');
    }
    try {
      return VendorWorkingHoursModel.fromJson(data);
    } on FormatException {
      throw const ParseException('Working hours reply carried no week');
    }
  }

  Future<Map<String, dynamic>?> _reply(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return _body(await request());
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  static Map<String, String> _localeQuery(String locale) => <String, String>{
    'locale': locale,
  };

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
      DioExceptionType.receiveTimeout => const TimeoutException(),
      DioExceptionType.connectionError => const NetworkException(),
      _ => ServerException(error.message ?? 'Request failed'),
    };
  }
}
