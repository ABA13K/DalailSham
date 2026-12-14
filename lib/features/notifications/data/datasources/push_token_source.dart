import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where this install's push identity comes from: the FCM token the backend
/// addresses, plus a stable id and a readable name for the device row.
abstract interface class PushTokenSource {
  /// The FCM token, asking the reader once for permission to show pushes.
  /// Null when the platform cannot receive them.
  Future<String?> currentToken();

  /// A replacement token, issued when FCM rotates or restores one.
  Stream<String> get onTokenRefresh;

  /// An id that survives reinstalls of the app's data only, kept locally.
  Future<String> deviceId();

  Future<String> deviceName();

  String get platform;
}

class FirebasePushTokenSource implements PushTokenSource {
  FirebasePushTokenSource(this._prefs);

  static const _deviceIdKey = 'push_device_id';

  final SharedPreferences _prefs;
  String? _deviceName;

  @override
  Future<String?> currentToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (kDebugMode) {
        debugPrint('Push permission: ${settings.authorizationStatus}');
      }
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Push token unavailable: notification permission denied');
        return null;
      }

      // On iOS the FCM registration token is unavailable until APNS has
      // issued a device token.
      if (!kIsWeb && Platform.isIOS) {
        String? apns = await messaging.getAPNSToken();
        for (var i = 0; i < 5 && (apns == null || apns.isEmpty); i++) {
          await Future<void>.delayed(const Duration(seconds: 1));
          apns = await messaging.getAPNSToken();
        }
        if (apns == null || apns.isEmpty) {
          debugPrint('Push token unavailable: APNS token not ready');
          return null;
        }
      }

      // The backend addresses pushes by the FCM registration token. The newer
      // register()/onRegistered pair reports the Firebase installation id
      // instead, which is not the token the backend sends to, so the token
      // call is what this app needs.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('Push token unavailable: FCM returned empty token');
        return null;
      }
      return token;
    } catch (e, st) {
      debugPrint('Push token error: $e');
      debugPrint('$st');
      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh =>
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh;

  @override
  Future<String> deviceId() async {
    final stored = _prefs.getString(_deviceIdKey);
    if (stored != null && stored.isNotEmpty) return stored;
    final random = Random.secure();
    final id = List.generate(
      12,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
    await _prefs.setString(_deviceIdKey, id);
    return id;
  }

  @override
  Future<String> deviceName() async {
    final cached = _deviceName;
    if (cached != null) return cached;
    final info = DeviceInfoPlugin();
    String name;
    try {
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        name = '${android.brand} ${android.model}'.trim();
      } else if (Platform.isIOS) {
        name = (await info.iosInfo).utsname.machine;
      } else {
        name = Platform.operatingSystem;
      }
    } catch (_) {
      name = Platform.operatingSystem;
    }
    if (name.isEmpty) name = Platform.operatingSystem;
    _deviceName = name;
    return name;
  }

  @override
  String get platform => Platform.isAndroid
      ? 'android'
      : Platform.isIOS
      ? 'ios'
      : Platform.operatingSystem;
}