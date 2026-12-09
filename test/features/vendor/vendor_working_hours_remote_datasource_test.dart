import 'dart:convert';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/vendor/data/datasources/vendor_working_hours_remote_datasource.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_working_hours.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter({required this.status, required this.payload});

  final int status;
  final Object? payload;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload ?? <String, dynamic>{}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

DalilVendorWorkingHoursRemoteDataSource _dataSource(
  HttpClientAdapter adapter,
) =>
    DalilVendorWorkingHoursRemoteDataSource(Dio()..httpClientAdapter = adapter);

const _saturday = <String, dynamic>{
  'id': 1,
  'day_en': 'Saturday',
  'day_ar': 'السبت',
  'day_label': 'السبت',
  'open_time': '09:00:00',
  'close_time': '22:00:00',
  'is_closed': false,
  'formatted': '09:00:00 - 22:00:00',
};

const _friday = <String, dynamic>{
  'id': 7,
  'day_en': 'Friday',
  'day_ar': 'الجمعة',
  'day_label': 'الجمعة',
  'open_time': null,
  'close_time': null,
  'is_closed': true,
  'formatted': 'مغلق',
};

Map<String, dynamic> _week({
  bool openNow = true,
  List<Map<String, dynamic>> days = const [_saturday, _friday],
}) => <String, dynamic>{
  'message': 'تم بنجاح',
  'data': <String, dynamic>{'is_open_now': openNow, 'working_hours': days},
};

void main() {
  test('the week carries its days and whether it stands open', () async {
    final adapter = _StubAdapter(status: 200, payload: _week());

    final hours = await _dataSource(adapter).load('ar');

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.vendorWorkingHoursPath);
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(hours.isOpenNow, isTrue);
    expect(hours.days.map((day) => day.id), const [1, 7]);
    expect(hours.days.first.openLabel, '09:00');
    expect(hours.days.first.closeLabel, '22:00');
    expect(hours.days.last.isClosed, isTrue);
    expect(hours.days.last.openLabel, isNull);
    expect(hours.days.last.dayLabel, 'الجمعة');
  });

  test('saving sends every listed day, closed days without times', () async {
    final adapter = _StubAdapter(status: 200, payload: _week());

    await _dataSource(adapter).saveDays(
      days: const [
        VendorWorkingDayEdit(
          dayEn: 'Saturday',
          openTime: '09:00',
          closeTime: '22:00',
        ),
        VendorWorkingDayEdit(dayEn: 'Friday', isClosed: true),
      ],
      locale: 'ar',
    );

    expect(adapter.captured?.method, 'PUT');
    expect(adapter.captured?.path, ApiConstants.vendorWorkingHoursPath);
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {
      'days': [
        {
          'day_en': 'Saturday',
          'open_time': '09:00',
          'close_time': '22:00',
          'is_closed': false,
        },
        {'day_en': 'Friday', 'is_closed': true},
      ],
    });
  });

  test('apply-all posts one pair of hours to its own path', () async {
    final adapter = _StubAdapter(status: 200, payload: _week());

    final hours = await _dataSource(adapter).applyAll(
      openTime: '09:00',
      closeTime: '22:00',
      isClosed: false,
      locale: 'en',
    );

    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.path, ApiConstants.vendorWorkingHoursApplyAllPath);
    expect(adapter.captured?.queryParameters, {'locale': 'en'});
    expect(adapter.captured?.data, {
      'open_time': '09:00',
      'close_time': '22:00',
      'is_closed': false,
    });
    expect(hours.days.length, 2);
  });

  test('one day is addressed by its id in the path', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم تحديث أوقات اليوم بنجاح',
        'data': {..._saturday, 'open_time': '10:00:00'},
      },
    );

    final day = await _dataSource(adapter).updateDay(
      id: 1,
      openTime: '10:00',
      closeTime: '22:00',
      isClosed: false,
      locale: 'ar',
    );

    expect(adapter.captured?.method, 'PUT');
    expect(adapter.captured?.path, ApiConstants.vendorWorkingDayPath(1));
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {
      'open_time': '10:00',
      'close_time': '22:00',
      'is_closed': false,
    });
    expect(day.openLabel, '10:00');
  });

  test('a reply with no week behind it is a parse failure', () async {
    final adapter = _StubAdapter(status: 200, payload: {'message': 'تم بنجاح'});

    await expectLater(
      _dataSource(adapter).load('ar'),
      throwsA(isA<ParseException>()),
    );
  });

  test('a day with no id fails rather than defaulting to zero', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: _week(
        days: [
          {'day_en': 'Saturday', 'is_closed': false},
        ],
      ),
    );

    await expectLater(
      _dataSource(adapter).load('en'),
      throwsA(isA<ParseException>()),
    );
  });
}
