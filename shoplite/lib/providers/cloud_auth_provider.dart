// Лаборатори 6 — Даалгавар B4.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/firebase/cloud_auth_repository.dart';
import '../models/cloud_user.dart';

/// Firebase бүртгэлийн төлөв (Лаб 6).
///
/// [repository] null бол Firebase тохируулаагүй (firebase_options.dart
/// байхгүй, тест гэх мэт) — [isAvailable] false, UI үүлэн хэсгийг нуух ба
/// апп өмнөх шигээ офлайн ажиллана.
///
/// Firebase өөрөө нэвтрэлтийг төхөөрөмжид хадгалдаг тул auto-login-д
/// токен хадгалах шаардлагагүй — [CloudAuthRepository.userChanges]-д
/// subscribe хийхэд л хангалттай.
class CloudAuthProvider extends ChangeNotifier {
  CloudAuthProvider(this._repository) {
    _user = _repository?.currentUser;
    _subscription = _repository?.userChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final CloudAuthRepository? _repository;
  Future<void> Function()? onBeforeSignOut;
  StreamSubscription<CloudUser?>? _subscription;

  CloudUser? _user;
  bool _isLoading = false;
  String? _error;

  bool get isAvailable => _repository != null;
  CloudUser? get user => _user;
  String? get uid => _user?.uid;
  bool get isSignedIn => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> signIn(String email, String password) =>
      _run(() async => _user = await _repository!.signIn(email, password));

  Future<bool> register(String name, String email, String password) =>
      _run(() async => _user = await _repository!.register(name, email, password));

  Future<bool> sendPasswordReset(String email) => _run(() => _repository!.sendPasswordReset(email));

  Future<void> signOut() async {
    try {
      await onBeforeSignOut?.call().timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('FCM токен хасаж чадсангүй: $e');
    }
    await _repository?.signOut();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  /// isLoading / error-ийг нэг газар удирдана. Амжилттай бол true.
  Future<bool> _run(Future<void> Function() action) async {
    if (_repository == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on CloudAuthException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
