import '../../../core/network/api_client.dart';
import 'actividad_model.dart';

class ActividadRepository {
  ActividadRepository(this._api);

  final ApiClient _api;

  /// Obtiene el listado de actividades con filtros de estado, cultivo, tipo y búsqueda.
  Future<ActividadResponse> getActividades({
    String? estado,
    String? buscar,
    int? idCultivo,
    int? idTipoActividad,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };
    if (estado != null && estado.isNotEmpty && estado != 'todos') {
      queryParams['estado'] = estado;
    }
    if (idCultivo != null) {
      queryParams['id_cultivo'] = idCultivo.toString();
    }
    if (idTipoActividad != null) {
      queryParams['id_tipo_actividad'] = idTipoActividad.toString();
    }
    if (buscar != null && buscar.trim().isNotEmpty) {
      queryParams['buscar'] = buscar.trim();
    }

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/actividades?$queryString');
    return ActividadResponse.fromJson(json);
  }

  /// Ver detalle de una actividad.
  Future<ActividadModel> getActividad(int id) async {
    final json = await _api.get('/actividades/$id');
    final data = json['data'] as Map<String, dynamic>;
    return ActividadModel.fromJson(data);
  }

  /// Programar una nueva labor agrícola.
  Future<ActividadModel> createActividad({
    required int idCultivo,
    required int idTipoActividad,
    required String fechaProgramada,
    required String descripcion,
    int? asignadoA,
    String? observaciones,
  }) async {
    final body = <String, dynamic>{
      'id_cultivo': idCultivo,
      'id_tipo_actividad': idTipoActividad,
      'fecha_programada': fechaProgramada,
      'descripcion': descripcion.trim(),
      if (asignadoA != null) 'asignado_a': asignadoA,
      if (observaciones != null) 'observaciones': observaciones.trim(),
    };

    final json = await _api.post('/actividades', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return ActividadModel.fromJson(data);
  }

  /// Registrar directamente una actividad ya ejecutada en campo (HU DP-13/14).
  Future<ActividadModel> registrarRealizada({
    required int idCultivo,
    required int idTipoActividad,
    required String descripcion,
    String? fechaRealizacion,
    String? observaciones,
  }) async {
    final body = <String, dynamic>{
      'id_cultivo': idCultivo,
      'id_tipo_actividad': idTipoActividad,
      'descripcion': descripcion.trim(),
      if (fechaRealizacion != null) 'fecha_realizacion': fechaRealizacion,
      if (observaciones != null) 'observaciones': observaciones.trim(),
    };

    final json = await _api.post('/actividades/realizada', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return ActividadModel.fromJson(data);
  }

  /// Actualizar una actividad existente.
  Future<ActividadModel> updateActividad({
    required int id,
    required String estado,
    String? descripcion,
    String? observaciones,
    String? fechaProgramada,
    int? asignadoA,
    int? idTipoActividad,
    String alcanceRecurrencia = 'solo_esta',
  }) async {
    final body = <String, dynamic>{
      'estado': estado,
      'alcance_recurrencia': alcanceRecurrencia,
      if (descripcion != null) 'descripcion': descripcion.trim(),
      if (observaciones != null) 'observaciones': observaciones.trim(),
      if (fechaProgramada != null) 'fecha_programada': fechaProgramada,
      if (asignadoA != null) 'asignado_a': asignadoA,
      if (idTipoActividad != null) 'id_tipo_actividad': idTipoActividad,
    };

    final json = await _api.put('/actividades/$id', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return ActividadModel.fromJson(data);
  }

  /// Marcar una actividad como completada de forma inmediata.
  Future<void> completarActividad(
    int id, {
    String? observaciones,
    String? fechaEjecucion,
  }) async {
    await _api.post('/actividades/$id/completar', body: {
      if (observaciones != null) 'observaciones': observaciones.trim(),
      if (fechaEjecucion != null) 'fecha_ejecucion': fechaEjecucion,
    });
  }

  /// Cancelar una actividad programada y sus recordatorios.
  Future<void> cancelarActividad(int id) async {
    await _api.post('/actividades/$id/cancelar');
  }

  /// Eliminar actividad (solo admin).
  Future<void> deleteActividad(int id) async {
    await _api.delete('/actividades/$id');
  }

  /// Obtiene los eventos de actividades y cosechas para el calendario.
  Future<List<CalendarioEvento>> getCalendarioEventos({String? start, String? end}) async {
    final queryParams = <String, String>{
      if (start != null) 'start': start,
      if (end != null) 'end': end,
    };
    final queryString = Uri(queryParameters: queryParams).query;
    final url = queryString.isNotEmpty ? '/calendario/eventos?$queryString' : '/calendario/eventos';
    final json = await _api.get(url);
    final list = json['data'] as List<dynamic>? ?? [];
    return list.map((item) => CalendarioEvento.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Catálogos de apoyo
  Future<List<Map<String, dynamic>>> getTiposActividad() async {
    final json = await _api.get('/catalogos/tipos-actividad');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getTrabajadores() async {
    final json = await _api.get('/catalogos/trabajadores');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getCultivosActivos() async {
    final json = await _api.get('/catalogos/cultivos-activos');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }
}
