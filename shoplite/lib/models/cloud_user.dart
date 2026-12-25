import 'package:firebase_auth/firebase_auth.dart' as fb;

class CloudUser {
  final String uid;
  final String email;
  final String displayName;

  const CloudUser({required this.uid, this.email = '', this.displayName = ''});

  factory CloudUser.fromFirebase(fb.User user) => CloudUser(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
      );

  String get label {
    if (displayName.trim().isNotEmpty) return displayName.trim();
    final at = email.indexOf('@');
    return at > 0 ? email.substring(0, at) : email;
  }
}
