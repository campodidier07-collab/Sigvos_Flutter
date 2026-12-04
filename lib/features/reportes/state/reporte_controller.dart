import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/reporte_model.dart';
import '../data/reporte_repository.dart';

enum ReporteStatus { initial, loading, loaded, error }

class ReporteController extends ChangeNotifier {
  ReporteController(this._repository);

  final ReporteRepository _repository;

  ReporteStatus _status = ReporteStatus.initial;
  ReporteStatus get status => _status;

  ReportesData? _data;
  ReportesData? get data => _data;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == ReporteStatus.loading;

  Future<void> fetchReportes({bool refresh = false}) async {
    if (_status == ReporteStatus.loading) return;

    _status = ReporteStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _repository.getReportes();
      _status = ReporteStatus.loaded;
    } on ApiException catch (e) {
      _status = ReporteStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = ReporteStatus.error;
      _errorMessage = 'Error al cargar analíticas: $e';
    } finally {
      notifyListeners();
    }
  }
}
