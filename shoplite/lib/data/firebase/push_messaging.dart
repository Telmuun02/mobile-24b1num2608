import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class PushMessage {
  const PushMessage({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  factory PushMessage.fromRemote(RemoteMessage m) => PushMessage(
        title: m.notification?.title,
        body: m.notification?.body,
        data: m.data,
      );

  String? get route => routeFromData(data);
}

String? routeFromData(Map<String, dynamic> data) {
  const allowed = {'/', '/catalog', '/cart', '/profile', '/orders', '/favorites', '/account'};
  final route = data['route'];
  if (route is String && (allowed.contains(route) || RegExp(r'^/product/\d+$').hasMatch(route))) {
    return route;
  }
  final productId = int.tryParse('${data['productId'] ?? ''}');
  if (productId != null && productId > 0) return '/product/$productId';
  return null;
}

abstract interface class PushMessaging {
  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> get onTokenRefresh;

  Stream<PushMessage> get onMessage;

  Stream<PushMessage> get onMessageOpenedApp;

  Future<PushMessage?> getInitialMessage();
}

class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging([FirebaseMessaging? messaging]) : _fcm = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _fcm;

  @override
  Future<bool> requestPermission() async {
    final settings = await _fcm.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> getToken() => _fcm.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<PushMessage> get onMessage => FirebaseMessaging.onMessage.map(PushMessage.fromRemote);

  @override
  Stream<PushMessage> get onMessageOpenedApp => FirebaseMessaging.onMessageOpenedApp.map(PushMessage.fromRemote);

  @override
  Future<PushMessage?> getInitialMessage() async {
    final m = await _fcm.getInitialMessage();
    return m == null ? null : PushMessage.fromRemote(m);
  }
}

class PushTokenRepository {
  PushTokenRepository(this._db);

  final FirebaseFirestore _db;

  Future<void> save(String uid, String token) => _db.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'tokensUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> remove(String uid, String token) => _db.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayRemove([token]),
        'tokensUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}
