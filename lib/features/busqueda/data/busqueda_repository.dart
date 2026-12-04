import '../../../core/network/api_client.dart';

/// Repositorio para Búsqueda Global y Filtros Avanzados (`GET /api/busqueda*` - HU DP-9).
class BusquedaRepository {
  BusquedaRepository(this._api);

  final ApiClient _api;

  /// Búsqueda avanzada con filtros por lote, estado, rango de fechas y tipo de entidad.
  Future<Map<String, dynamic>> buscar({
    String? q,
    int? idLote,
    String? estado,
    String? fechaDesde,
    String? fechaHasta,
    String tipo = 'todos',
  }) async {
    final queryParams = <String, String>{
      'tipo': tipo,
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (idLote != null) 'id_lote': idLote.toString(),
      if (estado != null && estado.isNotEmpty && estado != 'todos') 'estado': estado,
      if (fechaDesde != null && fechaDesde.isNotEmpty) 'fecha_desde': fechaDesde,
      if (fechaHasta != null && fechaHasta.isNotEmpty) 'fecha_hasta': fechaHasta,
    };

    final queryString = Uri(queryParameters: queryParams).query;
    return _api.get('/busqueda?$queryString');
  }

  /// Búsqueda rápida Omnibox en vivo.
  Future<Map<String, dynamic>> busquedaRapida(String q, {int? idLote, String? estado}) async {
    final queryParams = <String, String>{
      'q': q.trim(),
      if (idLote != null) 'id_lote': idLote.toString(),
      if (estado != null && estado.isNotEmpty) 'estado': estado,
    };

    final queryString = Uri(queryParameters: queryParams).query;
    return _api.get('/busqueda/rapida?$queryString');
  }
}

