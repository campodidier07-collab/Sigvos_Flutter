import 'dart:typed_data';

import '../../../core/network/api_client.dart';
import 'foto_model.dart';

class FotoRepository {
  FotoRepository(this._api);

  final ApiClient _api;

  /// Obtiene la galería de fotografías.
  Future<List<FotoEvidencia>> getFotografias({int? idCultivo, int page = 1}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      if (idCultivo != null) 'id_cultivo': idCultivo.toString(),
    };

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/fotografias?$queryString');
    final dataWrapper = json['data'] as Map<String, dynamic>? ?? {};
    final list = dataWrapper['data'] as List<dynamic>? ?? [];
    return list.map((item) => FotoEvidencia.fromJson(item as Map<String, dynamic>)).toList();
  }

  /// Subir fotografía como evidencia de un cultivo.
  Future<FotoEvidencia> uploadFoto({
    required int idCultivo,
    required Uint8List fileBytes,
    required String filename,
    String? descripcion,
  }) async {
    final json = await _api.postMultipart(
      '/cultivos/$idCultivo/fotos',
      fields: {
        if (descripcion != null && descripcion.trim().isNotEmpty)
          'descripcion': descripcion.trim(),
      },
      fileField: 'foto',
      fileBytes: fileBytes,
      filename: filename,
    );
    final data = json['data'] as Map<String, dynamic>;
    return FotoEvidencia.fromJson(data);
  }

  /// Eliminar fotografía.
  Future<void> deleteFoto(int id) async {
    await _api.delete('/fotos/$id');
  }
}
