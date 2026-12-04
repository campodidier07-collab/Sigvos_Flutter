import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'app_user.dart';

/// Result of a successful login/registration.
typedef AuthSession = ({String token, AppUser user});

/// Talks to the Laravel `/api/auth/*` endpoints (Breeze + Sanctum tokens).
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final json = await _api.post('/auth/login', body: {
      'email': email.trim().toLowerCase(),
      'password': password,
      'device_name': ApiConfig.deviceName,
    });
    return _session(json);
  }

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final json = await _api.post('/auth/register', body: {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': ApiConfig.deviceName,
    });
    return _session(json);
  }

  Future<AppUser> me() async {
    final json = await _api.get('/auth/me');
    return AppUser.fromJson(_unwrapUser(json));
  }

  /// Sends Breeze's password reset link. Returns the server message.
  Future<String> forgotPassword(String email) async {
    final json = await _api.post('/auth/forgot-password', body: {
      'email': email.trim().toLowerCase(),
    });
    final message = json['message'] ?? json['status'];
    return message is String
        ? message
        : 'Te enviamos un enlace para restablecer tu contraseña.';
  }

  Future<void> logout() => _api.post('/auth/logout');

  AuthSession _session(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final token = payload['token'] ?? payload['access_token'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('Respuesta inválida del servidor (sin token).');
    }
    return (token: token, user: AppUser.fromJson(_unwrapUser(payload)));
  }

  Map<String, dynamic> _unwrapUser(Map<String, dynamic> json) {
    for (final key in const ['user', 'data']) {
      final value = json[key];
      if (value is Map<String, dynamic> && value.containsKey('id')) return value;
    }
    if (json.containsKey('id')) return json;
    throw const ApiException('Respuesta inválida del servidor (sin usuario).');
  }
}
