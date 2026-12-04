import '../../../core/network/api_client.dart';
import 'usuario_model.dart';

class UsuarioRepository {
  UsuarioRepository(this._api);

  final ApiClient _api;

  /// Listado de usuarios con soporte para búsqueda y filtro de rol
  Future<List<UsuarioEquipoModel>> getUsuarios({String? buscar, int? idRol, int page = 1}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      if (buscar != null && buscar.trim().isNotEmpty) 'buscar': buscar.trim(),
      if (idRol != null) 'rol': idRol.toString(),
    };

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/usuarios?$queryString');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.map((item) => UsuarioEquipoModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Listado de roles disponibles
  Future<List<RolModel>> getRoles() async {
    final json = await _api.get('/roles');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.map((item) => RolModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Crear nuevo usuario
  Future<UsuarioEquipoModel> createUsuario({
    required String nombre,
    required String email,
    required int idRol,
    required String password,
    String? telefono,
  }) async {
    final json = await _api.post('/usuarios', body: {
      'nombre': nombre.trim(),
      'email': email.trim().toLowerCase(),
      'id_rol': idRol,
      'password': password,
      if (telefono != null && telefono.trim().isNotEmpty) 'telefono': telefono.trim(),
    });
    return UsuarioEquipoModel.fromJson(json['usuario'] as Map<String, dynamic>);
  }

  /// Actualizar datos de usuario
  Future<void> updateUsuario({
    required int id,
    required String nombre,
    required String email,
    required int idRol,
    String? telefono,
    bool? activo,
    String? password,
  }) async {
    await _api.put('/usuarios/$id', body: {
      'nombre': nombre.trim(),
      'email': email.trim().toLowerCase(),
      'id_rol': idRol,
      if (telefono != null) 'telefono': telefono.trim(),
      if (activo != null) 'activo': activo,
      if (password != null && password.trim().isNotEmpty) 'password': password.trim(),
    });
  }

  /// Eliminar o desactivar usuario
  Future<void> deleteUsuario(int id) async {
    await _api.delete('/usuarios/$id');
  }
}
