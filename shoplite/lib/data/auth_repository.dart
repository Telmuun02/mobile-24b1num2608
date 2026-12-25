import '../models/user.dart';
import 'api_client.dart';

typedef AuthSession = ({String token, User user});

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthSession> login(String username, String password) async {
    final json = await _api.post(
      '/auth/login',
      body: {'username': username, 'password': password, 'expiresInMins': 60},
    ) as Map<String, dynamic>;
    return (token: json['accessToken'] as String, user: User.fromJson(json));
  }

  Future<User> me(String token) async {
    final json = await _api.get('/auth/me', token: token);
    return User.fromJson(json as Map<String, dynamic>);
  }
}
