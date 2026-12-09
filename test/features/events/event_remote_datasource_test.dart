import 'dart:convert';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/events/data/datasources/event_remote_datasource.dart';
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

DalilEventRemoteDataSource _dataSource(HttpClientAdapter adapter) =>
    DalilEventRemoteDataSource(Dio()..httpClientAdapter = adapter);

Map<String, dynamic> _eventJson({int id = 3}) => {
  'id': id,
  'title': '1حفلة موسيقية',
  'description': '1حفلة بدمشق',
  'event_info': 'asdsad',
  'price': 50000,
  'max_bookings': 50,
  'remaining_booking_slots': 47,
  'starts_at': '2026-12-08T18:00:00+03:00',
  'ends_at': '2026-12-08T22:00:00+03:00',
  'image': null,
  'is_active': true,
  'accepts_bookings': true,
  'service': {
    'id': 1,
    'name': 'العمران',
    'slug': 'amran',
    'main_image': 'https://images.test/service.jpg',
    'address': 'دمشق',
    'rating': 3.83,
  },
  'features': [
    {'id': 3, 'name': 'موقف مجاني', 'sort_order': 0},
  ],
};

void main() {
  test('the public week carries events, their service and features', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم بنجاح',
        'pagination': {'total': 1, 'has_more': false, 'current_page': 1},
        'data': [_eventJson()],
      },
    );

    final page = await _dataSource(adapter).list(locale: 'ar');

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.weekEventsPath);
    expect(adapter.captured?.queryParameters, {
      'locale': 'ar',
      'week': 'current',
      'page': 1,
      'per_page': 20,
    });
    final event = page.events.single;
    expect(event.title, '1حفلة موسيقية');
    expect(event.remainingBookingSlots, 47);
    expect(event.service?.name, 'العمران');
    expect(event.service?.rating, 3.83);
    expect(event.features, ['موقف مجاني']);
  });

  test('booking sends the seats and notes', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم تأكيد حجزك بنجاح',
        'data': {
          'id': 4,
          'damascus_week_event_id': 3,
          'seats_count': 2,
          'status': 'confirmed',
          'created_at': '2026-12-06T19:35:15+03:00',
          'only_cancelled': true,
          'event': _eventJson(),
        },
      },
    );

    final booking = await _dataSource(
      adapter,
    ).book(eventId: 3, seats: 2, notes: 'وصول متأخر', locale: 'ar');

    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.path, ApiConstants.userWeekEventBookPath(3));
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {'seats_count': 2, 'notes': 'وصول متأخر'});
    expect(booking.id, 4);
    expect(booking.seats, 2);
    expect(booking.eventTitle, '1حفلة موسيقية');
  });

  test('an already booked event answers with its own sentence', () async {
    final adapter = _StubAdapter(
      status: 422,
      payload: {'message': 'لقد قمت بحجز هذه الفعالية مسبقاً.', 'errors': []},
    );

    await expectLater(
      _dataSource(adapter).book(eventId: 3, seats: 1, locale: 'ar'),
      throwsA(
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          'لقد قمت بحجز هذه الفعالية مسبقاً.',
        ),
      ),
    );
  });

  test('my bookings read the event inside each row', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم بنجاح',
        'pagination': {'total': 1, 'has_more': false},
        'data': [
          {
            'id': 4,
            'damascus_week_event_id': 3,
            'seats_count': 1,
            'status': 'confirmed',
            'created_at': '2026-12-06T19:35:15+03:00',
            'event': _eventJson(),
          },
        ],
      },
    );

    final page = await _dataSource(adapter).myBookings(locale: 'ar');

    expect(adapter.captured?.path, ApiConstants.userWeekEventBookingsPath);
    expect(page.total, 1);
    expect(page.bookings.single.eventTitle, '1حفلة موسيقية');
    expect(page.bookings.single.serviceName, 'العمران');
    expect(
      page.bookings.single.eventStartsAt,
      DateTime.parse('2026-12-08T18:00:00+03:00'),
    );
  });
}
