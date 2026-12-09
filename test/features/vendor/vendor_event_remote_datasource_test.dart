import 'dart:convert';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/vendor/data/datasources/vendor_event_remote_datasource.dart';
import 'package:dali_alsham/features/vendor/domain/entities/vendor_event.dart';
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

DalilVendorEventRemoteDataSource _dataSource(HttpClientAdapter adapter) =>
    DalilVendorEventRemoteDataSource(Dio()..httpClientAdapter = adapter);

final _edit = VendorEventEdit(
  titleAr: 'حفلة موسيقية',
  titleEn: 'Music Concert',
  descriptionAr: 'حفلة بدمشق',
  descriptionEn: 'A concert in Damascus',
  startsAt: DateTime(2026, 12, 8, 18),
  endsAt: DateTime(2026, 12, 8, 22),
  eventInfoAr: 'تفاصيل',
  eventInfoEn: 'Details',
  price: 50000,
  image: 'https://images.test/event.jpg',
  maxBookings: 50,
  features: [VendorEventFeature(nameAr: 'موقف مجاني', nameEn: 'Free parking')],
);

void main() {
  test('the list carries localized titles and its pagination', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'locale': 'en',
        'message': 'Done',
        'pagination': {
          'current_page': 1,
          'per_page': 20,
          'total': 1,
          'last_page': 1,
          'has_more': false,
        },
        'data': [
          {
            'id': 3,
            'title': 'Music Concert',
            'description': 'A concert in Damascus',
            'event_info': 'Details',
            'price': 50000,
            'max_bookings': 50,
            'remaining_booking_slots': 50,
            'starts_at': '2026-12-08T18:00:00+03:00',
            'ends_at': '2026-12-08T22:00:00+03:00',
            'is_active': true,
            'status': 'approved',
            'accepts_bookings': true,
            'features': [
              {'id': 3, 'name': 'Free parking', 'sort_order': 0},
            ],
          },
        ],
      },
    );

    final page = await _dataSource(
      adapter,
    ).list(status: 'approved', locale: 'en');

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.vendorWeekEventsPath);
    expect(adapter.captured?.queryParameters, {
      'status': 'approved',
      'page': 1,
      'per_page': 20,
      'locale': 'en',
    });
    expect(page.total, 1);
    expect(page.events.single.title, 'Music Concert');
    expect(page.events.single.status, 'approved');
    expect(page.events.single.acceptsBookings, isTrue);
    expect(page.events.single.features.single.label, 'Free parking');
  });

  test('one event is read from its own path', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم بنجاح',
        'data': {
          'id': 3,
          'title': '1حفلة موسيقية',
          'starts_at': '2026-12-08T18:00:00+03:00',
          'ends_at': '2026-12-08T22:00:00+03:00',
          'status': 'approved',
        },
      },
    );

    final event = await _dataSource(adapter).show(id: 3, locale: 'ar');

    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.path, ApiConstants.vendorWeekEventPath(3));
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(event.title, '1حفلة موسيقية');
  });

  test('editing and deleting name the event in the path', () async {
    final editAdapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم بنجاح',
        'data': {
          'id': 8,
          'title': 'Edited',
          'starts_at': '2026-12-08T18:00:00+03:00',
          'ends_at': '2026-12-08T22:00:00+03:00',
        },
      },
    );
    final deleteAdapter = _StubAdapter(
      status: 200,
      payload: {'message': 'Event deleted successfully', 'data': null},
    );

    await _dataSource(editAdapter).update(id: 8, edit: _edit, locale: 'ar');
    await _dataSource(deleteAdapter).delete(id: 8, locale: 'ar');

    expect(editAdapter.captured?.method, 'PUT');
    expect(editAdapter.captured?.path, ApiConstants.vendorWeekEventPath(8));
    expect(deleteAdapter.captured?.method, 'DELETE');
    expect(deleteAdapter.captured?.path, ApiConstants.vendorWeekEventPath(8));
  });

  test('bookings read the guest and fall back to the user row', () async {
    final adapter = _StubAdapter(
      status: 200,
      payload: {
        'message': 'تم بنجاح',
        'event': {'id': 3, 'title_ar': 'حفلة', 'title_en': 'Concert'},
        'pagination': {'total': 1, 'has_more': false},
        'data': [
          {
            'id': 2,
            'damascus_week_event_id': 3,
            'guest_full_name': 'ali',
            'seats_count': 2,
            'status': 'confirmed',
            'created_at': '2026-12-06T19:23:19+03:00',
            'user': {
              'id': 17,
              'full_name': 'ali',
              'email': 'a@example.com',
              'mobile': '0999',
            },
          },
        ],
      },
    );

    final page = await _dataSource(adapter).bookings(id: 3, locale: 'ar');

    expect(adapter.captured?.path, ApiConstants.vendorWeekEventBookingsPath(3));
    expect(adapter.captured?.queryParameters, {
      'page': 1,
      'per_page': 20,
      'locale': 'ar',
    });
    expect(page.eventTitle, 'حفلة');
    expect(page.total, 1);
    expect(page.bookings.single.guestName, 'ali');
    expect(page.bookings.single.seats, 2);
    expect(page.bookings.single.guestEmail, 'a@example.com');
  });

  test('an event travels in the shape the endpoint takes', () async {
    final adapter = _StubAdapter(status: 201, payload: {'message': 'تم بنجاح'});

    await _dataSource(adapter).create(edit: _edit, locale: 'ar');

    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.path, ApiConstants.vendorWeekEventsPath);
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {
      'title_ar': 'حفلة موسيقية',
      'title_en': 'Music Concert',
      'description_ar': 'حفلة بدمشق',
      'description_en': 'A concert in Damascus',
      'starts_at': '2026-12-08 18:00:00',
      'ends_at': '2026-12-08 22:00:00',
      'event_info_ar': 'تفاصيل',
      'event_info_en': 'Details',
      'price': 50000,
      'image': 'https://images.test/event.jpg',
      'max_bookings': 50,
      'is_active': true,
      'features': [
        {'name_ar': 'موقف مجاني', 'name_en': 'Free parking'},
      ],
    });
  });

  test('the stored event is read back when the reply carries it', () async {
    final adapter = _StubAdapter(
      status: 201,
      payload: {
        'message': 'تم بنجاح',
        'data': {
          'id': 7,
          'title_ar': 'حفلة موسيقية',
          'title_en': 'Music Concert',
          'starts_at': '2026-12-08 18:00:00',
          'ends_at': '2026-12-08 22:00:00',
          'price': 50000,
          'is_active': true,
        },
      },
    );

    final event = await _dataSource(adapter).create(edit: _edit, locale: 'ar');

    expect(event?.id, 7);
    expect(event?.titleAr, 'حفلة موسيقية');
    expect(event?.startsAt, DateTime(2026, 12, 8, 18));
  });

  test('a reply without the event is still a stored event', () async {
    final adapter = _StubAdapter(status: 201, payload: {'message': 'تم بنجاح'});

    expect(
      await _dataSource(adapter).create(edit: _edit, locale: 'en'),
      isNull,
    );
  });

  test('a refusal is thrown with the sentence the backend wrote', () async {
    final adapter = _StubAdapter(
      status: 422,
      payload: {
        'message': 'The given data was invalid.',
        'errors': {
          'starts_at': ['حقل البداية مطلوب'],
        },
      },
    );

    await expectLater(
      _dataSource(adapter).create(edit: _edit, locale: 'ar'),
      throwsA(
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          'حقل البداية مطلوب',
        ),
      ),
    );
  });
}
