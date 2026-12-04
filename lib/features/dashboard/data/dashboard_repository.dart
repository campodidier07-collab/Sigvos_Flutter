import '../../../core/network/api_client.dart';
import 'dashboard_model.dart';

class DashboardRepository {
  DashboardRepository(this._api);

  final ApiClient _api;

  /// Obtiene los datos consolidados del dashboard para el usuario autenticado.
  Future<DashboardData> getDashboard() async {
    final json = await _api.get('/dashboard');
    return DashboardData.fromJson(json);
  }

  /// Sincroniza cambios locales offline con resolución de conflictos por timestamp (HU DP-19).
  Future<DashboardData> syncOfflineChanges(List<Map<String, dynamic>> cambiosLocales) async {
    final json = await _api.post('/dashboard/sync', body: {
      'cambios_locales': cambiosLocales,
    });
    return DashboardData.fromJson(json);
  }
}
