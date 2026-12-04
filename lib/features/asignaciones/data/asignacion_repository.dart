import '../../../core/network/api_client.dart';

/// Repositorio para gestionar Asignaciones de Lotes a Trabajadores (`GET/POST /api/asignaciones/*`).
class AsignacionRepository {
  AsignacionRepository(this._api);

  final ApiClient _api;

  /// Obtiene el listado de trabajadores con sus lotes y actividades, lotes activos e historial.
  Future<Map<String, dynamic>> getAsignaciones() async {
    return _api.get('/asignaciones');
  }

  /// Asignar un lote a un trabajador activo (Criterios 1, 2, 3).
  Future<Map<String, dynamic>> asignarLote({
    required int idUsuario,
    required int idLote,
  }) async {
    return _api.post('/asignaciones/lotes', body: {
      'id_usuario': idUsuario,
      'id_lote': idLote,
    });
  }

  /// Desactivar una asignación activa conservando el historial (Criterio 5).
  Future<Map<String, dynamic>> desactivarLote({
    required int idUsuario,
    required int idLote,
  }) async {
    return _api.post('/asignaciones/lotes/desactivar', body: {
      'id_usuario': idUsuario,
      'id_lote': idLote,
    });
  }

  /// Reasignar un lote de un trabajador anterior a uno nuevo (Criterio 6).
  Future<Map<String, dynamic>> reasignarLote({
    required int idLote,
    required int idUsuarioAnterior,
    required int idUsuarioNuevo,
  }) async {
    return _api.post('/asignaciones/lotes/reasignar', body: {
      'id_lote': idLote,
      'id_usuario_anterior': idUsuarioAnterior,
      'id_usuario_nuevo': idUsuarioNuevo,
    });
  }
}

