import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/firebase/push_messaging.dart';
import 'data/local/app_database.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Background мэдэгдэл: ${message.messageId} ${message.data}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final database = await openAppDatabase();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase эхлүүлж чадсангүй — үүлэн боломж идэвхгүй: $e');
  }

  runApp(ShopLiteApp(
    prefs: prefs,
    database: database,
    firebaseAuth: firebaseReady ? FirebaseAuth.instance : null,
    firestore: firebaseReady ? FirebaseFirestore.instance : null,
    messaging: firebaseReady && !kIsWeb ? FirebasePushMessaging() : null,
  ));
}
