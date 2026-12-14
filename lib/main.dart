import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/network/image_http_overrides_stub.dart'
    if (dart.library.io) 'core/network/image_http_overrides_io.dart';
import 'di/injection.dart';
import 'features/notifications/data/datasources/push_inbox.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureImageHttpOverrides();
  // The native configuration files hold the project, so no options are passed:
  // android/app/google-services.json and ios/Runner/GoogleService-Info.plist.
  await Firebase.initializeApp();
  // Registered before the first frame so a delivery that wakes a cold process
  // still finds its handler.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await configureDependencies();
  runApp(const DaliAlshamApp());
}
