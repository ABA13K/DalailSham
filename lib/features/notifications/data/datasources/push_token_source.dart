import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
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
      await messaging.requestPermission();
      // The backend addresses pushes by the FCM registration token. The newer
      // register()/onRegistered pair reports the Firebase installation id
      // instead, which is not the token the backend sends to, so the token
      // call is what this app needs.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      return token == null || token.isEmpty ? null : token;
    } catch (_) {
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