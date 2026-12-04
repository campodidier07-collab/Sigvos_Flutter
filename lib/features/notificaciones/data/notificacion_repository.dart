import '../../../core/network/api_client.dart';
import 'notificacion_model.dart';

class NotificacionRepository {
  NotificacionRepository(this._api);

  final ApiClient _api;

  /// Obtiene la lista de notificaciones y conteo de no leídas
  Future<NotificacionesResponse> getNotificaciones({bool soloNoLeidas = false, int page = 1}) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      if (soloNoLeidas) 'solo_no_leidas': '1',
    };

    final queryString = Uri(queryParameters: queryParams).query;
    final json = await _api.get('/notificaciones?$queryString');
    return NotificacionesResponse.fromJson(json);
  }

  /// Marca una notificación individual como leída
  Future<void> marcarLeida(int id) async {
    await _api.post('/notificaciones/$id/leida');
  }

  /// Marca todas las notificaciones como leídas
  Future<void> marcarTodasLeidas() async {
    await _api.post('/notificaciones/marcar-todas');
  }
}
