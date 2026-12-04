import '../../../core/network/api_client.dart';
import 'cultivo_model.dart';

class CultivoRepository {
  CultivoRepository(this._api);

  final ApiClient _api;

  /// Listar cultivos con filtros de estado, lote y búsqueda.
  Future<List<CultivoItem>> getCultivos({
    String? estado,
    String? buscar,
    int? idLote,
    int page = 1,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };
    if (estado != null && estado.isNotEmpty && estado != 'todos') {
      queryParams['estado'] = estado;
    }
    if (idLote != null) {
      queryParams['id_lote'] = idLote.toString();
    }
    if (buscar != null && buscar.trim().isNotEmpty) {
      queryParams['buscar'] = buscar.trim();
    }

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/cultivos?$queryString');
    final dataWrapper = json['data'] as Map<String, dynamic>? ?? {};
    final list = dataWrapper['data'] as List<dynamic>? ?? [];
    return list.map((item) => CultivoItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Ver detalle completo de un cultivo.
  Future<CultivoItem> getCultivo(int id) async {
    final json = await _api.get('/cultivos/$id');
    final data = json['data'] as Map<String, dynamic>;
    return CultivoItem.fromJson(data);
  }

  /// Registrar siembra de un nuevo cultivo.
  Future<CultivoItem> createCultivo({
    required int idLote,
    required int idVariedad,
    required String fechaSiembra,
    String? fechaCosechaEstimada,
    String? observaciones,
  }) async {
    final body = <String, dynamic>{
      'id_lote': idLote,
      'id_variedad': idVariedad,
      'fecha_siembra': fechaSiembra,
      if (fechaCosechaEstimada != null) 'fecha_cosecha_estimada': fechaCosechaEstimada,
      if (observaciones != null) 'observaciones': observaciones,
    };

    final json = await _api.post('/cultivos', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return CultivoItem.fromJson(data);
  }

  /// Actualizar datos o estado de un cultivo.
  Future<CultivoItem> updateCultivo({
    required int id,
    int? idVariedad,
    String? estado,
    String? fechaSiembra,
    String? fechaCosechaEstimada,
    String? observaciones,
  }) async {
    final body = <String, dynamic>{
      if (idVariedad != null) 'id_variedad': idVariedad,
      if (estado != null) 'estado': estado,
      if (fechaSiembra != null) 'fecha_siembra': fechaSiembra,
      if (fechaCosechaEstimada != null) 'fecha_cosecha_estimada': fechaCosechaEstimada,
      if (observaciones != null) 'observaciones': observaciones,
    };

    final json = await _api.put('/cultivos/$id', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return CultivoItem.fromJson(data);
  }

  /// Eliminar un cultivo sin actividades registradas (admin).
  Future<void> deleteCultivo(int id) async {
    await _api.delete('/cultivos/$id');
  }

  /// Finalizar / registrar cosecha de un cultivo.
  Future<void> finalizarCultivo({
    required int idCultivo,
    required String fechaCosechaReal,
    required double cantidadKg,
    String estadoSiguienteLote = 'disponible',
    String? observaciones,
  }) async {
    await _api.post('/cultivos/$idCultivo/finalizar', body: {
      'fecha_cosecha_real': fechaCosechaReal,
      'cantidad_cosechada_kg': cantidadKg,
      'estado_siguiente_lote': estadoSiguienteLote,
      if (observaciones != null) 'observaciones': observaciones,
    });
  }

  /// Catálogo de tipos de cultivo y variedades.
  Future<List<Map<String, dynamic>>> getTiposCultivo() async {
    final json = await _api.get('/catalogos/tipos-cultivo');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }

  /// Catálogo de lotes disponibles para sembrar.
  Future<List<Map<String, dynamic>>> getLotesDisponibles() async {
    final json = await _api.get('/catalogos/lotes-disponibles');
    final list = json['data'] as List<dynamic>? ?? [];
    return list.cast<Map<String, dynamic>>();
  }
}
