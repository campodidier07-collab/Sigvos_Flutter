import '../../../core/network/api_client.dart';
import 'lote_model.dart';

class LoteRepository {
  LoteRepository(this._api);

  final ApiClient _api;

  /// Obtiene el listado de lotes con filtros opcionales de estado y búsqueda.
  Future<LoteResponse> getLotes({String? estado, String? buscar, int page = 1}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
    };
    if (estado != null && estado.isNotEmpty && estado != 'todos') {
      queryParams['estado'] = estado;
    }
    if (buscar != null && buscar.trim().isNotEmpty) {
      queryParams['buscar'] = buscar.trim();
    }

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/lotes?$queryString');
    return LoteResponse.fromJson(json);
  }

  /// Crea un nuevo lote (admin).
  Future<LoteModel> createLote({
    required String identificador,
    required String nombre,
    required String ubicacion,
    required double areaHa,
    int? idTipoPreferido,
    bool esAlternativo = false,
  }) async {
    final body = <String, dynamic>{
      'identificador': identificador.trim().toUpperCase(),
      'nombre': nombre.trim(),
      'ubicacion': ubicacion.trim(),
      'area_ha': areaHa,
      'es_alternativo': esAlternativo,
      if (idTipoPreferido != null) 'id_tipo_preferido': idTipoPreferido,
    };

    final json = await _api.post('/lotes', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return LoteModel.fromJson(data);
  }

  /// Ver detalle del lote.
  Future<LoteModel> getLote(int id) async {
    final json = await _api.get('/lotes/$id');
    final data = json['data'] as Map<String, dynamic>;
    return LoteModel.fromJson(data);
  }

  /// Ver detalle completo del lote incluyendo historial de auditoría.
  Future<Map<String, dynamic>> getLoteDetalle(int id) async {
    return await _api.get('/lotes/$id');
  }

  /// Actualizar lote existente (admin).
  Future<LoteModel> updateLote({
    required int id,
    required String nombre,
    required String ubicacion,
    required double areaHa,
    int? idTipoPreferido,
    String? estado,
    bool? esAlternativo,
    bool? activo,
  }) async {
    final body = <String, dynamic>{
      'nombre': nombre.trim(),
      'ubicacion': ubicacion.trim(),
      'area_ha': areaHa,
      if (idTipoPreferido != null) 'id_tipo_preferido': idTipoPreferido,
      if (estado != null) 'estado': estado,
      if (esAlternativo != null) 'es_alternativo': esAlternativo,
      if (activo != null) 'activo': activo,
    };

    final json = await _api.put('/lotes/$id', body: body);
    final data = json['data'] as Map<String, dynamic>;
    return LoteModel.fromJson(data);
  }

  /// Desactivar o eliminar lote (admin).
  Future<void> deleteLote(int id) async {
    await _api.delete('/lotes/$id');
  }
}
