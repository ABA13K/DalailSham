import 'dart:async';

import 'package:dali_alsham/core/error/failures.dart';
import 'package:dali_alsham/core/error/result.dart';
import 'package:dali_alsham/core/settings/domain/locale_repository.dart';
import 'package:dali_alsham/core/settings/domain/token_repository.dart';
import 'package:dali_alsham/core/settings/presentation/locale_cubit.dart';
import 'package:dali_alsham/features/notifications/data/datasources/push_token_source.dart';
import 'package:dali_alsham/features/notifications/domain/entities/app_notification.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/get_notifications.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/register_push_device.dart';
import 'package:dali_alsham/features/notifications/domain/usecases/unregister_push_device.dart';
import 'package:dali_alsham/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:dali_alsham/features/notifications/presentation/pages/notifications_page.dart';
import 'package:dali_alsham/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRegisterDevice extends Mock implements RegisterPushDevice {}

class _MockUnregisterDevice extends Mock implements UnregisterPushDevice {}

class _MockGetNotifications extends Mock implements GetNotifications {}

class _MockMarkRead extends Mock implements MarkNotificationRead {}

class _MockMarkAllRead extends Mock implements MarkAllNotificationsRead {}

class _MockPushTokenSource extends Mock implements PushTokenSource {}

class _MockTokenRepository extends Mock implements TokenRepository {}

class _MockLocaleRepository extends Mock implements LocaleRepository {}

const _notification = AppNotification(id: 3, title: 'مرحبا', body: 'مرحبا');

const _first = NotificationRecipient(
  recipientId: 1,
  notification: _notification,
);
const _second = NotificationRecipient(
  recipientId: 2,
  notification: _notification,
);

const _page = NotificationPage(
  recipients: [_first, _second],
  unread: 2,
  hasMore: false,
  total: 2,
);

void main() {
  late _MockRegisterDevice registerDevice;
  late _MockUnregisterDevice unregisterDevice;
  late _MockGetNotifications getNotifications;
  late _MockMarkRead markRead;
  late _MockMarkAllRead markAllRead;
  late _MockPushTokenSource source;
  late _MockTokenRepository tokens;
  late _MockLocaleRepository localeRepository;
  late StreamController<String> refreshes;
  late NotificationsCubit cubit;
  late LocaleCubit localeCubit;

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
    localeRepository = _MockLocaleRepository();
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
      () => getNotifications.call(any()),
    ).thenAnswer((_) async => const Success(_page));
    when(
      () => markRead.call(any()),
    ).thenAnswer((_) async => const Success('Notification marked as read'));
    when(
      () => markAllRead.call(any()),
    ).thenAnswer((_) async => const Success(2));

    cubit = NotificationsCubit(
      registerDevice,
      unregisterDevice,
      getNotifications,
      markRead,
      markAllRead,
      source,
      tokens,
    );
    localeCubit = LocaleCubit(localeRepository);
  });

  tearDown(() async {
    await cubit.close();
    await localeCubit.close();
    await refreshes.close();
  });

  Future<void> pumpPage(WidgetTester tester, {String locale = 'en'}) async {
    await cubit.bootstrap(locale: locale);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: localeCubit),
        ],
        child: MaterialApp(
          locale: Locale(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const NotificationsPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('lists the deliveries this device received', (tester) async {
    await pumpPage(tester);

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('مرحبا'), findsNWidgets(4));
    expect(find.byKey(const ValueKey('notification-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-2')), findsOneWidget);
  });

  testWidgets('tapping a row marks it read and lowers the count', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('notification-2')));
    await tester.pump();
    await tester.pumpAndSettle();

    final params =
        verify(() => markRead.call(captureAny())).captured.single
            as MarkNotificationReadParams;
    expect(params.recipientId, 2);
    expect(cubit.state.unread, 1);
    expect(cubit.state.recipients.last.isRead, isTrue);
    expect(find.text('Notification marked as read'), findsNothing);
  });

  testWidgets('marking everything read asks once and hides the button', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const ValueKey('notifications-mark-all')));
    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => markAllRead.call(any())).called(1);
    expect(cubit.state.unread, 0);
    expect(find.byKey(const ValueKey('notifications-mark-all')), findsNothing);
    expect(find.text('All notifications are marked as read'), findsOneWidget);
  });

  testWidgets('an empty list says nothing is new', (tester) async {
    when(() => getNotifications.call(any())).thenAnswer(
      (_) async =>
          const Success(NotificationPage(recipients: [], hasMore: false)),
    );

    await pumpPage(tester);

    expect(find.text('Nothing new right now'), findsOneWidget);
  });

  testWidgets('a failed list offers a retry that reads again', (tester) async {
    when(
      () => getNotifications.call(any()),
    ).thenAnswer((_) async => const FailureResult(ServerFailure()));

    await pumpPage(tester);

    expect(
      find.text('Something went wrong while loading notifications'),
      findsOneWidget,
    );

    when(
      () => getNotifications.call(any()),
    ).thenAnswer((_) async => const Success(_page));
    await tester.tap(find.byKey(const ValueKey('notifications-retry')));
    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => getNotifications.call(any())).called(2);
    expect(find.text('مرحبا'), findsNWidgets(4));
  });

  testWidgets('the next page is asked for when more deliveries exist', (
    tester,
  ) async {
    when(() => getNotifications.call(any())).thenAnswer(
      (_) async => const Success(
        NotificationPage(
          recipients: [_first],
          unread: 1,
          hasMore: true,
          nextPage: 2,
          total: 2,
        ),
      ),
    );

    await pumpPage(tester);
    await tester.tap(find.byKey(const ValueKey('notifications-load-more')));
    await tester.pump();
    await tester.pumpAndSettle();

    final params =
        verify(() => getNotifications.call(captureAny())).captured.last
            as NotificationsParams;
    expect(params.page, 2);
  });
}
