import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/cosecha_model.dart';
import '../data/cosecha_repository.dart';

enum CosechaStatus { initial, loading, loaded, error }

class CosechaController extends ChangeNotifier {
  CosechaController(this._repository);

  final CosechaRepository _repository;

  CosechaStatus _status = CosechaStatus.initial;
  CosechaStatus get status => _status;

  CosechasResponse? _response;
  CosechasResumen? get resumen => _response?.resumen;
  List<CultivoListo> get cultivosListos => _response?.cultivosListos ?? [];
  List<CosechaModel> get cosechas => _response?.cosechas ?? [];

  String _busqueda = '';
  String get busqueda => _busqueda;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == CosechaStatus.loading;

  Future<void> fetchCosechas({bool refresh = false}) async {
    if (_status == CosechaStatus.loading) return;

    _status = CosechaStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _response = await _repository.getCosechas(
        buscar: _busqueda,
      );
      _status = CosechaStatus.loaded;
    } on ApiException catch (e) {
      _status = CosechaStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = CosechaStatus.error;
      _errorMessage = 'Error al cargar las cosechas: $e';
    } finally {
      notifyListeners();
    }
  }

  void setBusqueda(String texto) {
    _busqueda = texto;
    fetchCosechas(refresh: true);
  }

  Future<bool> registrarCosecha({
    required int idCultivo,
    required String fechaCosechaReal,
    required double cantidadKg,
    String estadoSiguienteLote = 'disponible',
    String? observaciones,
  }) async {
    try {
      await _repository.registrarCosecha(
        idCultivo: idCultivo,
        fechaCosechaReal: fechaCosechaReal,
        cantidadKg: cantidadKg,
        estadoSiguienteLote: estadoSiguienteLote,
        observaciones: observaciones,
      );
      await fetchCosechas(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
