import '../../../core/network/api_client.dart';
import 'reporte_model.dart';

class ReporteRepository {
  ReporteRepository(this._api);

  final ApiClient _api;

  /// Obtiene los datos analíticos y reportes consolidados con filtros opcionales.
  Future<ReportesData> getReportes({
    int? idTipoCultivo,
    String? fechaInicio,
    String? fechaFin,
  }) async {
    final queryParams = <String, String>{
      if (idTipoCultivo != null) 'id_tipo_cultivo': idTipoCultivo.toString(),
      if (fechaInicio != null && fechaInicio.isNotEmpty) 'fecha_inicio': fechaInicio,
      if (fechaFin != null && fechaFin.isNotEmpty) 'fecha_fin': fechaFin,
    };

    final queryString = Uri(queryParameters: queryParams).query;
    final path = queryString.isNotEmpty ? '/reportes?$queryString' : '/reportes';
    final json = await _api.get(path);
    return ReportesData.fromJson(json);
  }
}
