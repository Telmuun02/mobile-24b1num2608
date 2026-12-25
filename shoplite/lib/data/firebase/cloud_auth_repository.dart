import 'package:firebase_auth/firebase_auth.dart';

import '../../models/cloud_user.dart';

class CloudAuthException implements Exception {
  const CloudAuthException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CloudAuthException($code): $message';
}

String authErrorMessage(String code) => switch (code) {
      'invalid-email' => 'И-мэйл буруу байна',
      'user-not-found' || 'wrong-password' || 'invalid-credential' => 'И-мэйл эсвэл нууц үг буруу',
      'email-already-in-use' => 'Энэ и-мэйлээр бүртгэл үүссэн байна',
      'weak-password' => 'Нууц үг хэт сул (≥ 6 тэмдэгт)',
      'too-many-requests' => 'Хэт олон оролдлого. Түр хүлээгээд дахин оролдоно уу',
      'network-request-failed' => 'Интернэт холболтоо шалгана уу',
      _ => 'Алдаа гарлаа ($code)',
    };

class CloudAuthRepository {
  CloudAuthRepository(this._auth);

  final FirebaseAuth _auth;

  CloudUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : CloudUser.fromFirebase(user);
  }

  Stream<CloudUser?> userChanges() =>
      _auth.userChanges().map((u) => u == null ? null : CloudUser.fromFirebase(u));

  Future<CloudUser> signIn(String email, String password) => _guard(() async {
        final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return CloudUser.fromFirebase(cred.user!);
      });

  Future<CloudUser> register(String name, String email, String password) => _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = cred.user!;
        await user.updateDisplayName(name.trim());
        await user.reload();
        return CloudUser.fromFirebase(_auth.currentUser ?? user);
      });

  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  Future<void> signOut() => _auth.signOut();

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw CloudAuthException(e.code, authErrorMessage(e.code));
    }
  }
}
