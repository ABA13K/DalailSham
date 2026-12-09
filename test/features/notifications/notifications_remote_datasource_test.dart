import 'dart:convert';

import 'package:dali_alsham/core/error/exceptions.dart';
import 'package:dali_alsham/core/network/api_client.dart';
import 'package:dali_alsham/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.payload, {this.status = 200});

  final Map<String, dynamic> payload;
  final int status;
  RequestOptions? captured;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    captured = options;
    return ResponseBody.fromString(
      jsonEncode(payload),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _listBody() => {
  'locale': 'ar',
  'count': 1,
  'unread': 1,
  'is_guest': true,
  'pagination': {
    'current_page': 1,
    'per_page': 20,
    'total': 1,
    'last_page': 1,
    'has_more': false,
    'next_page': null,
  },
  'data': [
    {
      'recipient_id': 2,
      'is_read': false,
      'read_at': null,
      'created_at': '2026-11-08T16:43:26+03:00',
      'notification': {
        'id': 3,
        'title': 'مرحبا',
        'body': 'مرحبا',
        'image': null,
        'type': 'general',
        'data': null,
      },
    },
  ],
};

void main() {
  test(
    'the device registers its push token under the notifications path',
    () async {
      final adapter = _CapturingAdapter({
        'message': 'تم تسجيل الجهاز بنجاح',
        'data': {'device_id': 15, 'is_guest': true},
      });
      final dataSource = DalilNotificationsRemoteDataSource(
        Dio()..httpClientAdapter = adapter,
      );

      final device = await dataSource.registerDevice(
        token: 'test-fcm-token',
        platform: 'android',
        deviceId: 'a1b2c3d4e5f6',
        deviceName: 'Samsung S21',
      );

      expect(
        adapter.captured?.path,
        '${ApiConstants.dalilBaseUrl}/notifications/register-device',
      );
      expect(adapter.captured?.method, 'POST');
      expect(adapter.captured?.data, {
        'token': 'test-fcm-token',
        'platform': 'android',
        'device_id': 'a1b2c3d4e5f6',
        'device_name': 'Samsung S21',
      });
      expect(device.deviceId, 15);
      expect(device.isGuest, isTrue);
    },
  );

  test('the list is read for the token, one page at a time', () async {
    final adapter = _CapturingAdapter(_listBody());
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchNotifications(
      deviceToken: 'test-fcm-token',
      locale: 'ar',
      page: 1,
      perPage: 20,
      authenticated: false,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/notifications',
    );
    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.queryParameters, {
      'device_token': 'test-fcm-token',
      'per_page': 20,
      'locale': 'ar',
      'page': 1,
    });
    expect(page.unread, 1);
    expect(page.isGuest, isTrue);
    expect(page.recipients.single.recipientId, 2);
    expect(page.recipients.single.notification.title, 'مرحبا');
    expect(page.hasMore, isFalse);
    expect(page.nextPage, isNull);
    expect(page.total, 1);
  });

  test('one delivery is marked read by its recipient id', () async {
    final adapter = _CapturingAdapter({
      'message': 'Notification marked as read',
      'data': null,
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await dataSource.markRead(
      deviceToken: 'test-fcm-token',
      recipientId: 4,
      authenticated: false,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/notifications/4/read',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, {
      'device_token': 'test-fcm-token',
    });
    expect(message, 'Notification marked as read');
  });

  test('reading everything answers how many deliveries changed', () async {
    final adapter = _CapturingAdapter({
      'message': '2 notifications marked as read',
      'data': {'marked': 2},
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final marked = await dataSource.markAllRead(
      deviceToken: 'test-fcm-token',
      authenticated: false,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/notifications/read-all',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, {
      'device_token': 'test-fcm-token',
    });
    expect(marked, 2);
  });

  test('a signed-in reader lists deliveries under the user path', () async {
    final body = _listBody()
      ..['is_guest'] = false
      ..['locale'] = 'en';
    final adapter = _CapturingAdapter(body);
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchNotifications(
      deviceToken: 'test-fcm-token',
      locale: 'en',
      page: 1,
      perPage: 20,
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/notifications',
    );
    expect(adapter.captured?.method, 'GET');
    expect(adapter.captured?.queryParameters, {
      'device_token': 'test-fcm-token',
      'per_page': 20,
      'locale': 'en',
      'page': 1,
    });
    expect(page.isGuest, isFalse);
    expect(page.recipients.single.recipientId, 2);
  });

  test('a signed-in read needs no device token in the query', () async {
    final adapter = _CapturingAdapter({
      'message': 'Notification marked as read',
      'data': null,
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await dataSource.markRead(
      deviceToken: 'test-fcm-token',
      recipientId: 4,
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/notifications/4/read',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, isEmpty);
    expect(message, 'Notification marked as read');
  });

  test('a signed-in read-all rides the bearer token alone', () async {
    final adapter = _CapturingAdapter({
      'message': '0 notifications marked as read',
      'data': {'marked': 0},
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final marked = await dataSource.markAllRead(
      deviceToken: 'test-fcm-token',
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/notifications/read-all',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, isEmpty);
    expect(marked, 0);
  });

  test('a page that is not the last names the one after it', () async {
    final body = _listBody();
    (body['pagination'] as Map<String, dynamic>)
      ..['has_more'] = true
      ..['next_page'] = 2
      ..['total'] = 25;
    final adapter = _CapturingAdapter(body);
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final page = await dataSource.fetchNotifications(
      deviceToken: 'test-fcm-token',
      locale: 'ar',
      page: 1,
      perPage: 20,
      authenticated: false,
    );

    expect(page.hasMore, isTrue);
    expect(page.nextPage, 2);
    expect(page.total, 25);
  });

  test('a refused read surfaces the sentence the backend used', () async {
    final adapter = _CapturingAdapter({
      'message': 'This device is not registered',
    }, status: 403);
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    expect(
      () => dataSource.markRead(
        deviceToken: 'test-fcm-token',
        recipientId: 4,
        authenticated: false,
      ),
      throwsA(
        isA<ServerException>().having(
          (error) => error.message,
          'message',
          'This device is not registered',
        ),
      ),
    );
  });

  test('a guest unregisters the device under the public path', () async {
    final adapter = _CapturingAdapter({
      'message': 'Device unregistered',
      'data': null,
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await dataSource.unregisterDevice(
      token: 'example-fcm-token',
      locale: 'ar',
      authenticated: false,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/notifications/unregister-device',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {'token': 'example-fcm-token'});
    expect(message, 'Device unregistered');
  });

  test('a signed-in reader unregisters under the user path', () async {
    final adapter = _CapturingAdapter({
      'message': 'تم إلغاء تسجيل الجهاز',
      'data': null,
    });
    final dataSource = DalilNotificationsRemoteDataSource(
      Dio()..httpClientAdapter = adapter,
    );

    final message = await dataSource.unregisterDevice(
      token: 'example-fcm-token',
      locale: 'ar',
      authenticated: true,
    );

    expect(
      adapter.captured?.path,
      '${ApiConstants.dalilBaseUrl}/user/notifications/unregister-device',
    );
    expect(adapter.captured?.method, 'POST');
    expect(adapter.captured?.queryParameters, {'locale': 'ar'});
    expect(adapter.captured?.data, {'token': 'example-fcm-token'});
    expect(message, 'تم إلغاء تسجيل الجهاز');
  });
}
