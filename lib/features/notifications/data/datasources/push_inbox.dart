import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/entities/app_notification.dart';

/// What the app does when a push lands while it is open, and when the reader
/// taps one to come back to the app.
abstract interface class PushInbox {
  Future<void> start({
    required void Function(IncomingPush push) onMessage,
    required void Function() onOpened,
  });
}

/// FCM wakes a separate isolate for background deliveries; the plugin needs
/// Firebase ready there even though no UI runs.
///
/// A message with a `notification` block is drawn by Android itself while the
/// app is in the background. A **data‑only** message is not, so it is drawn
/// here — otherwise it would simply disappear.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  if (message.notification != null) return;

  final data = message.data;
  final title = (data['title'] as String?)?.trim() ?? '';
  final body = (data['body'] as String?)?.trim() ?? '';
  if (title.isEmpty && body.isEmpty) return;

  final local = FlutterLocalNotificationsPlugin();
  await local.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ),
  );
  // The channel must exist before posting on Android 8+ (background isolate may
  // run before the app has created it).
  await local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(
        const AndroidNotificationChannel(
          FcmPushInbox._channelId,
          FcmPushInbox._channelName,
          description: 'News and updates from Dalil Dimashq',
          importance: Importance.high,
        ),
      );
  await local.show(
    id:
        message.messageId?.hashCode ??
        DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        FcmPushInbox._channelId,
        FcmPushInbox._channelName,
        channelDescription: 'News and updates from Dalil Dimashq',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    ),
  );
}

/// Shows foreground pushes as system notifications (Android never draws them
/// itself while the app is in front) and routes every tap to the inbox page.
class FcmPushInbox implements PushInbox {
  FcmPushInbox(this._local);

  static const _channelId = 'dali_notifications';
  static const _channelName = 'Notifications';

  final FlutterLocalNotificationsPlugin _local;
  bool _started = false;

  @override
  Future<void> start({
    required void Function(IncomingPush push) onMessage,
    required void Function() onOpened,
  }) async {
    if (_started) return;
    _started = true;

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => onOpened(),
    );
    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'News and updates from Dalil Dimashq',
        importance: Importance.high,
      ),
    );
    // Android 13+ requires runtime permission to show local notifications.
    await android?.requestNotificationsPermission();

    FirebaseMessaging.onMessage.listen((message) {
      unawaited(_show(message));
      onMessage(_toPush(message));
    });
    FirebaseMessaging.onMessageOpenedApp.listen((_) => onOpened());
    // A tap that cold-started the app arrives only through this one call.
    if (await FirebaseMessaging.instance.getInitialMessage() != null) {
      onOpened();
    }
  }

  /// Turns a delivery into the small shape the page can show even before the
  /// backend list has caught up. Data-only pushes carry the same fields in
  /// `data`.
  static IncomingPush _toPush(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;
    final title = notification?.title ?? data['title'] as String?;
    final body = notification?.body ?? data['body'] as String?;
    final image =
        notification?.android?.imageUrl ??
        notification?.apple?.imageUrl ??
        data['image'] as String?;
    return IncomingPush(
      id:
          message.messageId ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title?.trim() ?? '',
      body: body?.trim() ?? '',
      imageUrl: image?.trim(),
    );
  }

  Future<void> _show(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;
    // A data-only push carries its words in `data`; draw those too, since
    // Android never draws a foreground delivery itself.
    final title = notification?.title ?? data['title'] as String?;
    final body = notification?.body ?? data['body'] as String?;
    if ((title?.trim().isEmpty ?? true) && (body?.trim().isEmpty ?? true)) {
      return;
    }
    await _local.show(
      id:
          message.messageId?.hashCode ??
          notification?.hashCode ??
          DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
      title: title?.trim() ?? '',
      body: body?.trim() ?? '',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'News and updates from Dalil Dimashq',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}