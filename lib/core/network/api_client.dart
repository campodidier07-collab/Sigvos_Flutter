import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

typedef TokenReader = String? Function();

/// Thin JSON & Multipart client for the Laravel API (Sanctum bearer tokens).
///
/// Every failure is converted into an [ApiException] so the UI never has to
/// deal with transport-specific errors.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
    TokenReader? tokenReader,
    this.onUnauthorized,
  })  : _http = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _tokenReader = tokenReader ?? _noToken;

  final http.Client _http;
  final String _baseUrl;
  TokenReader _tokenReader;

  /// Invoked when an authenticated request returns 401 (expired/revoked token).
  void Function()? onUnauthorized;

  static String? _noToken() => null;

  set tokenReader(TokenReader reader) => _tokenReader = reader;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? body}) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path, {Map<String, dynamic>? body}) =>
      _send('DELETE', path, body: body);

  /// Sends a `multipart/form-data` request (e.g. photo evidence or avatar upload).
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String>? fields,
    required String fileField,
    required Uint8List fileBytes,
    required String filename,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final token = _tokenReader();
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest',
        if (token != null) 'Authorization': 'Bearer $token',
      });

    if (fields != null) {
      request.fields.addAll(fields);
    }

    request.files.add(
      http.MultipartFile.fromBytes(
        fileField,
        fileBytes,
        filename: filename,
      ),
    );

    final http.Response response;
    try {
      final streamed = await _http.send(request).timeout(ApiConfig.requestTimeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException(
        'El servidor tardó demasiado en responder. Intenta de nuevo.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No pudimos conectar con SIGVOS. Revisa tu conexión a internet.',
      );
    }

    final json = _decode(response);
    final status = response.statusCode;
    if (status >= 200 && status < 300) return json;

    if (status == 401 && token != null) onUnauthorized?.call();
    throw _toException(status, json);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final token = _tokenReader();
    final isGet = method.toUpperCase() == 'GET';
    final maxAttempts = isGet ? 3 : 2;
    const retryDelays = [
      Duration(milliseconds: 1500),
      Duration(milliseconds: 3000),
    ];

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final request = http.Request(method, uri)
        ..headers.addAll({
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=utf-8',
          'X-Requested-With': 'XMLHttpRequest',
          if (token != null) 'Authorization': 'Bearer $token',
        });
      if (body != null) request.body = jsonEncode(body);

      final http.Response response;
      try {
        final streamed = await _http.send(request).timeout(ApiConfig.requestTimeout);
        response = await http.Response.fromStream(streamed);
      } on TimeoutException {
        if (isGet && attempt < maxAttempts - 1) {
          await Future<void>.delayed(retryDelays[attempt]);
          continue;
        }
        throw const ApiException(
          'El servidor tardó demasiado en responder. Intenta de nuevo.',
        );
      } on http.ClientException {
        if (isGet && attempt < maxAttempts - 1) {
          await Future<void>.delayed(retryDelays[attempt]);
          continue;
        }
        throw const ApiException(
          'No pudimos conectar con SIGVOS. Revisa tu conexión a internet.',
        );
      }

      final status = response.statusCode;
      if ((status == 408 || status == 502 || status == 503 || status == 504) &&
          attempt < maxAttempts - 1) {
        await Future<void>.delayed(retryDelays[attempt]);
        continue;
      }

      final json = _decode(response);
      if (status >= 200 && status < 300) return json;

      if (status == 401 && token != null) onUnauthorized?.call();
      throw _toException(status, json);
    }

    throw const ApiException(
      'No pudimos conectar con SIGVOS. Revisa tu conexión a internet.',
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return const {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
    } on FormatException {
      // HTML error pages (e.g. misconfigured route or debug screen).
      return const {};
    }
  }

  ApiException _toException(int status, Map<String, dynamic> json) {
    final errors = <String, List<String>>{};
    final rawErrors = json['errors'];
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) {
          errors['$key'] = value.map((e) => '$e').toList();
        } else if (value != null) {
          errors['$key'] = ['$value'];
        }
      });
    }

    final serverMessage = json['message'];
    final message = switch (status) {
      422 when errors.isNotEmpty => errors.values.first.first,
      401 => serverMessage is String && serverMessage != 'Unauthenticated.'
          ? serverMessage
          : 'Tu sesión expiró. Inicia sesión nuevamente.',
      403 => serverMessage is String && serverMessage.isNotEmpty
          ? serverMessage
          : 'No tienes permisos para realizar esta acción.',
      404 => 'El recurso solicitado no existe.',
      419 => 'La sesión del formulario expiró. Intenta de nuevo.',
      429 => 'Demasiados intentos. Espera un momento e intenta de nuevo.',
      >= 500 => 'Ocurrió un error en el servidor. Intenta más tarde.',
      _ => serverMessage is String ? serverMessage : 'Ocurrió un error inesperado.',
    };

    return ApiException(message, statusCode: status, fieldErrors: errors);
  }

  void close() => _http.close();
}
