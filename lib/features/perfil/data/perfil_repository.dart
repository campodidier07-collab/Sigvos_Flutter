import 'dart:typed_data';

import '../../../core/network/api_client.dart';
import 'perfil_model.dart';

class PerfilRepository {
  PerfilRepository(this._api);

  final ApiClient _api;

  /// Obtiene los datos del perfil actual y estadísticas
  Future<PerfilData> getPerfil() async {
    final json = await _api.get('/perfil');
    return PerfilData.fromJson(json);
  }

  /// Actualizar información básica del perfil
  Future<void> updatePerfil({
    required String nombre,
    required String email,
    String? telefono,
  }) async {
    await _api.put('/perfil', body: {
      'nombre': nombre.trim(),
      'email': email.trim().toLowerCase(),
      if (telefono != null) 'telefono': telefono.trim(),
    });
  }

  /// Cambiar contraseña
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _api.put('/perfil/password', body: {
      'current_password': currentPassword,
      'password': newPassword,
      'password_confirmation': confirmPassword,
    });
  }

  /// Actualizar foto de perfil (avatar)
  Future<String?> updateAvatar({
    required Uint8List fileBytes,
    required String filename,
  }) async {
    final json = await _api.postMultipart(
      '/perfil/avatar',
      fileField: 'foto_perfil',
      fileBytes: fileBytes,
      filename: filename,
    );
    return json['url'] as String?;
  }
}
