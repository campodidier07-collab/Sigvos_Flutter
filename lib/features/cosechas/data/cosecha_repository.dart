import '../../../core/network/api_client.dart';
import 'cosecha_model.dart';

class CosechaRepository {
  CosechaRepository(this._api);

  final ApiClient _api;

  /// Obtener el resumen y listado de cosechas registradas.
  Future<CosechasResponse> getCosechas({String? buscar, int page = 1}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      if (buscar != null && buscar.trim().isNotEmpty) 'buscar': buscar.trim(),
    };

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/cosechas?$queryString');
    return CosechasResponse.fromJson(json);
  }

  /// Registrar la cosecha de un cultivo.
  Future<void> registrarCosecha({
    required int idCultivo,
    required String fechaCosechaReal,
    required double cantidadKg,
    String estadoSiguienteLote = 'disponible',
    String? observaciones,
  }) async {
    await _api.post('/cosechas', body: {
      'id_cultivo': idCultivo,
      'fecha_cosecha_real': fechaCosechaReal,
      'cantidad_cosechada_kg': cantidadKg,
      'estado_siguiente_lote': estadoSiguienteLote,
      if (observaciones != null) 'observaciones': observaciones.trim(),
    });
  }
}
