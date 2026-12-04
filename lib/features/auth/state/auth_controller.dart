// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/app_user.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Single source of truth for the session. Widgets listen via Provider.
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository repository,
    required TokenStorage storage,
  })  : _repository = repository,
        _storage = storage;

  final AuthRepository _repository;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  String? _token;

  AuthStatus get status => _status;
  AppUser? get user => _user;

  /// Read synchronously by [ApiClient] on every request.
  String? get token => _token;

  /// Restores a persisted session, validating the token against `/auth/me`.
  Future<void> bootstrap() async {
    try {
      _token = await _storage.read();
    } catch (_) {
      // Corrupted keystore entry (e.g. after OS restore): start clean.
      _token = null;
    }
    if (_token == null) return _setUnauthenticated();

    try {
      _user = await _repository.me();
      _status = AuthStatus.authenticated;
      notifyListeners();
    } on ApiException catch (e) {
      // Only a rejected token is discarded; offline/5xx keep it for retry.
      if (e.isUnauthorized) await _storage.clear();
      _setUnauthenticated();
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final session = await _repository.login(email: email, password: password);
    await _start(session, persist: remember);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final session = await _repository.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _start(session, persist: true);
  }

  Future<String> forgotPassword(String email) =>
      _repository.forgotPassword(email);

  Future<void> logout() async {
    try {
      if (_token != null) await _repository.logout();
    } on ApiException {
      // Token may already be revoked; local logout must still succeed.
    }
    await _storage.clear();
    _user = null;
    _setUnauthenticated();
  }

  /// Called by the API client when the server rejects the token.
  void handleUnauthorized() {
    if (_status != AuthStatus.authenticated) return;
    _storage.clear();
    _user = null;
    _setUnauthenticated();
  }

  Future<void> _start(AuthSession session, {required bool persist}) async {
    _token = session.token;
    _user = session.user;
    if (persist) {
      await _storage.write(session.token);
    } else {
      await _storage.clear();
    }
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  void _setUnauthenticated() {
    _token = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
