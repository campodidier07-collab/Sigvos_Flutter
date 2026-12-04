import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/dashboard_model.dart';
import '../data/dashboard_repository.dart';

enum DashboardStatus { initial, loading, loaded, error }

class DashboardController extends ChangeNotifier {
  DashboardController(this._repository);

  final DashboardRepository _repository;

  DashboardStatus _status = DashboardStatus.initial;
  DashboardStatus get status => _status;

  DashboardData? _data;
  DashboardData? get data => _data;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == DashboardStatus.loading;

  Future<void> loadDashboard({bool refresh = false}) async {
    if (_status == DashboardStatus.loading) return;

    if (!refresh && _data != null) return;

    _status = DashboardStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _repository.getDashboard();
      _status = DashboardStatus.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = _data != null ? DashboardStatus.loaded : DashboardStatus.error;
    } catch (e) {
      _errorMessage = 'No se pudo conectar al servidor: $e';
      _status = _data != null ? DashboardStatus.loaded : DashboardStatus.error;
    } finally {
      notifyListeners();
    }
  }
}
