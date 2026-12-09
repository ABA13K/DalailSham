import 'dart:async';

import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/features/notifications/data/datasources/push_token_source.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/get_notifications.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/register_push_device.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/unregister_push_device.dart';
import 'package:dali_alsham/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRegisterDevice extends Mock implements RegisterPushDevice {}

class _MockUnregisterDevice extends Mock implements UnregisterPushDevice {}

class _MockGetNotifications extends Mock implements GetNotifications {}

class _MockMarkRead extends Mock implements MarkNotificationRead {}

class _MockMarkAllRead extends Mock implements MarkAllNotificationsRead {}

class _MockPushTokenSource extends Mock implements PushTokenSource {}

class _MockTokenRepository extends Mock implements TokenRepository {}

const _notification = AppNotification(id: 3, title: 'مرحبا', body: 'مرحبا');

const _first = NotificationRecipient(
  recipientId: 1,
  notification: _notification,
);
const _second = NotificationRecipient(
  recipientId: 2,
  notification: _notification,
);

const _firstPage = NotificationPage(
  recipients: [_first, _second],
  unread: 2,
  hasMore: true,
  nextPage: 2,
  total: 3,
);
const _nextPage = NotificationPage(
  recipients: [
    NotificationRecipient(recipientId: 3, notification: _notification),
  ],
  unread: 1,
  hasMore: false,
  total: 3,
);

void main() {
  late _MockRegisterDevice registerDevice;
  late _MockUnregisterDevice unregisterDevice;
  late _MockGetNotifications getNotifications;
  late _MockMarkRead markRead;
  late _MockMarkAllRead markAllRead;
  late _MockPushTokenSource source;
  late _MockTokenRepository tokens;
  late StreamController<String> refreshes;
  late NotificationsCubit cubit;

  setUpAll(() {
    registerFallbackValue(
      const RegisterDeviceParams(
        token: 'test-fcm-token',
        platform: 'android',
        deviceId: 'test-device',
        deviceName: 'Test Device',
      ),
    );
    registerFallbackValue(
      const UnregisterDeviceParams(token: 'test-fcm-token', locale: 'en'),
    );
    registerFallbackValue(
      const NotificationsParams(deviceToken: 'test-fcm-token', locale: 'en'),
    );
    registerFallbackValue(
      const MarkNotificationReadParams(
        deviceToken: 'test-fcm-token',
        recipientId: 1,
      ),
    );
    registerFallbackValue(
      const MarkAllNotificationsReadParams(deviceToken: 'test-fcm-token'),
    );
  });

  setUp(() {
    registerDevice = _MockRegisterDevice();
    unregisterDevice = _MockUnregisterDevice();
    getNotifications = _MockGetNotifications();
    markRead = _MockMarkRead();
    markAllRead = _MockMarkAllRead();
    source = _MockPushTokenSource();
    tokens = _MockTokenRepository();
    refreshes = StreamController<String>.broadcast();

    when(() => source.currentToken()).thenAnswer((_) async => 'test-fcm-token');
    when(() => source.onTokenRefresh).thenAnswer((_) => refreshes.stream);
    when(() => source.deviceId()).thenAnswer((_) async => 'test-device');
    when(() => source.deviceName()).thenAnswer((_) async => 'Test Device');
    when(() => source.platform).thenReturn('android');
    when(() => tokens.getToken()).thenAnswer((_) async => null);

    when(
      () => registerDevice.call(any()),
    ).thenAnswer((_) async => const Success(RegisteredDevice(deviceId: 15)));
    when(
      () => unregisterDevice.call(any()),
    ).thenAnswer((_) async => const Success('Device unregistered'));
    when(
      () => getNotifications.call(any()),
    ).thenAnswer((_) async => const Success(_firstPage));
    when(
      () => markRead.call(any()),
    ).thenAnswer((_) async => const Success('Notification marked as read'));
    when(
      () => markAllRead.call(any()),
    ).thenAnswer((_) async => const Success(0));

    cubit = NotificationsCubit(
      registerDevice,
      unregisterDevice,
      getNotifications,
      markRead,
      markAllRead,
      source,
      tokens,
    );
  });

  tearDown(() async {
    await cubit.close();
    await refreshes.close();
  });

  test('bootstrapping registers the device and reads the first page', () async {
    await cubit.bootstrap(locale: 'ar');

    final registered =
        verify(() => registerDevice.call(captureAny())).captured.single
            as RegisterDeviceParams;
    expect(registered.token, 'test-fcm-token');
    expect(registered.platform, 'android');
    expect(registered.deviceId, 'test-device');
    expect(registered.deviceName, 'Test Device');

    final params =
        verify(() => getNotifications.call(captureAny())).captured.single
            as NotificationsParams;
    expect(params.deviceToken, 'test-fcm-token');
    expect(params.locale, 'ar');
    expect(params.page, 1);

    expect(cubit.state.status, NotificationsStatus.ready);
    expect(cubit.state.recipients, [_first, _second]);
    expect(cubit.state.unread, 2);
    expect(cubit.state.hasMore, isTrue);
  });

  test('a device with no push token reports the failure', () async {
    when(() => source.currentToken()).thenAnswer((_) async => null);

    await cubit.bootstrap(locale: 'en');

    expect(cubit.state.status, NotificationsStatus.failure);
    verifyNever(() => getNotifications.call(any()));
  });

  test('the next page is appended, not swapped in', () async {
    await cubit.bootstrap(locale: 'en');
    when(
      () => getNotifications.call(any()),
    ).thenAnswer((_) async => const Success(_nextPage));

    await cubit.loadMore();

    final params =
        verify(() => getNotifications.call(captureAny())).captured.last
            as NotificationsParams;
    expect(params.page, 2);
    expect(cubit.state.recipients.map((row) => row.recipientId), [1, 2, 3]);
    expect(cubit.state.hasMore, isFalse);
    expect(cubit.state.isLoadingMore, isFalse);
  });

  test('nothing more is asked once the last page arrived', () async {
    when(() => getNotifications.call(any())).thenAnswer(
      (_) async => const Success(
        NotificationPage(recipients: [_first], unread: 0, hasMore: false),
      ),
    );
    await cubit.bootstrap(locale: 'en');

    await cubit.loadMore();

    verify(() => getNotifications.call(any())).called(1);
  });

  test(
    'a failed first page offers the failure and a retry reads again',
    () async {
      when(
        () => getNotifications.call(any()),
      ).thenAnswer((_) async => const FailureResult(ServerFailure()));

      await cubit.bootstrap(locale: 'en');
      expect(cubit.state.status, NotificationsStatus.failure);
      expect(cubit.state.failure, isA<ServerFailure>());

      when(
        () => getNotifications.call(any()),
      ).thenAnswer((_) async => const Success(_firstPage));
      await cubit.retry();

      expect(cubit.state.status, NotificationsStatus.ready);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.recipients, [_first, _second]);
    },
  );

  test(
    'marking one read lowers the count and rewrites only that row',
    () async {
      await cubit.bootstrap(locale: 'en');

      final message = await cubit.markRead(2);

      final params =
          verify(() => markRead.call(captureAny())).captured.single
              as MarkNotificationReadParams;
      expect(params.deviceToken, 'test-fcm-token');
      expect(params.recipientId, 2);
      expect(message, isNull);
      expect(cubit.state.unread, 1);
      expect(cubit.state.recipients.first.isRead, isFalse);
      expect(cubit.state.recipients.last.isRead, isTrue);
      expect(cubit.state.recipients.last.readAt, isNotNull);
    },
  );

  test(
    'a refused read keeps the row unread and hands back the message',
    () async {
      when(
        () => markRead.call(any()),
      ).thenAnswer((_) async => const FailureResult(ServerFailure('HTTP 403')));
      await cubit.bootstrap(locale: 'en');

      final message = await cubit.markRead(1);

      expect(message, 'HTTP 403');
      expect(cubit.state.unread, 2);
      expect(cubit.state.recipients.first.isRead, isFalse);
      expect(cubit.state.isBusy, isFalse);
    },
  );

  test(
    'reading everything marks the whole list and clears the count',
    () async {
      await cubit.bootstrap(locale: 'en');

      final message = await cubit.markAllRead();

      verify(() => markAllRead.call(any())).called(1);
      expect(message, isNull);
      expect(cubit.state.unread, 0);
      expect(cubit.state.recipients.every((row) => row.isRead), isTrue);
    },
  );

  test('nothing is asked to be read when the list is already read', () async {
    await cubit.bootstrap(locale: 'en');
    await cubit.markAllRead();

    await cubit.markAllRead();

    verify(() => markAllRead.call(any())).called(1);
  });

  test('a signed-in reader reads and writes through the user paths', () async {
    when(() => tokens.getToken()).thenAnswer((_) async => 'bearer-token');

    await cubit.bootstrap(locale: 'ar');
    await cubit.markRead(1);
    await cubit.markAllRead();

    final list =
        verify(() => getNotifications.call(captureAny())).captured.single
            as NotificationsParams;
    expect(list.authenticated, isTrue);
    final read =
        verify(() => markRead.call(captureAny())).captured.single
            as MarkNotificationReadParams;
    expect(read.authenticated, isTrue);
    final all =
        verify(() => markAllRead.call(captureAny())).captured.single
            as MarkAllNotificationsReadParams;
    expect(all.authenticated, isTrue);
  });

  test('a rotated token is registered and the list is read again', () async {
    await cubit.bootstrap(locale: 'en');
    when(() => source.currentToken()).thenAnswer((_) async => 'rotated-token');

    refreshes.add('rotated-token');
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    final registered =
        verify(() => registerDevice.call(captureAny())).captured.last
            as RegisterDeviceParams;
    expect(registered.token, 'rotated-token');
    final params =
        verify(() => getNotifications.call(captureAny())).captured.last
            as NotificationsParams;
    expect(params.deviceToken, 'rotated-token');
  });

  test(
    'signing in registers the device again under the bearer token',
    () async {
      await cubit.bootstrap(locale: 'ar');

      when(() => tokens.getToken()).thenAnswer((_) async => 'bearer-token');
      await cubit.sessionChanged(locale: 'ar');

      verify(() => registerDevice.call(any())).called(2);
      final params =
          verify(() => getNotifications.call(captureAny())).captured.last
              as NotificationsParams;
      expect(params.authenticated, isTrue);
    },
  );

  test('the session read at startup does not register twice', () async {
    when(() => tokens.getToken()).thenAnswer((_) async => 'bearer-token');
    await cubit.bootstrap(locale: 'en');

    await cubit.sessionChanged(locale: 'en');

    verify(() => registerDevice.call(any())).called(1);
  });

  test('a push landing while open re-reads the first page', () async {
    await cubit.bootstrap(locale: 'ar');
    await cubit.loadMore();

    await cubit.refresh();

    final params =
        verify(() => getNotifications.call(captureAny())).captured.last
            as NotificationsParams;
    expect(params.page, 1);
    expect(params.locale, 'ar');
    expect(cubit.state.recipients, [_first, _second]);
  });

  test('a push before the first token asks for nothing', () async {
    await cubit.refresh();

    verifyNever(() => getNotifications.call(any()));
    expect(cubit.state.status, NotificationsStatus.initial);
  });

  test('a guest unregisters through the public path', () async {
    await cubit.bootstrap(locale: 'ar');

    final message = await cubit.unregisterDevice();

    final params =
        verify(() => unregisterDevice.call(captureAny())).captured.single
            as UnregisterDeviceParams;
    expect(params.token, 'test-fcm-token');
    expect(params.locale, 'ar');
    expect(params.authenticated, isFalse);
    expect(message, 'Device unregistered');
    expect(cubit.state.recipients, isEmpty);
    expect(cubit.state.isBusy, isFalse);
  });

  test('a signed-in reader unregisters under the user path', () async {
    when(() => tokens.getToken()).thenAnswer((_) async => 'bearer-token');
    await cubit.bootstrap(locale: 'en');

    await cubit.unregisterDevice();

    final params =
        verify(() => unregisterDevice.call(captureAny())).captured.single
            as UnregisterDeviceParams;
    expect(params.authenticated, isTrue);
    expect(params.locale, 'en');
  });

  test('a refused unregistration keeps the device registered', () async {
    when(
      () => unregisterDevice.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure('HTTP 403')));
    await cubit.bootstrap(locale: 'en');

    final message = await cubit.unregisterDevice();

    expect(message, 'HTTP 403');
    expect(cubit.state.isBusy, isFalse);

    // The token is still known, so a retry reaches the backend again.
    await cubit.unregisterDevice();
    verify(() => unregisterDevice.call(any())).called(2);
  });

  test('nothing is unregistered before a device token arrived', () async {
    await cubit.unregisterDevice();

    verifyNever(() => unregisterDevice.call(any()));
  });

  test('a push lands on the page before the backend list has it', () async {
    await cubit.bootstrap(locale: 'en');

    cubit.receivePush(
      const IncomingPush(id: 'abc', title: 'New place', body: 'Nearby'),
    );

    expect(cubit.state.recipients.first.notification.title, 'New place');
    expect(cubit.state.recipients.length, 3);
    expect(cubit.state.unread, 3);
  });

  test('a local push is marked read without calling the backend', () async {
    await cubit.bootstrap(locale: 'en');
    cubit.receivePush(
      const IncomingPush(id: 'abc', title: 'New place', body: 'Nearby'),
    );
    final localId = cubit.state.recipients.first.recipientId;

    await cubit.markRead(localId);

    expect(cubit.state.recipients.first.isRead, isTrue);
    expect(cubit.state.unread, 2);
    verifyNever(() => markRead.call(any()));
  });
}
