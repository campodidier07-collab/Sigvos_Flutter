import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/cultivo_model.dart';
import '../data/cultivo_repository.dart';

enum CultivoStatus { initial, loading, loaded, error }

class CultivoController extends ChangeNotifier {
  CultivoController(this._repository);

  final CultivoRepository _repository;

  CultivoStatus _status = CultivoStatus.initial;
  CultivoStatus get status => _status;

  List<CultivoItem> _cultivos = [];
  List<CultivoItem> get cultivos => _cultivos;

  String _estadoFiltro = 'todos';
  String get estadoFiltro => _estadoFiltro;

  String _busqueda = '';
  String get busqueda => _busqueda;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == CultivoStatus.loading;

  Future<void> fetchCultivos({bool refresh = false}) async {
    if (_status == CultivoStatus.loading) return;

    _status = CultivoStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _cultivos = await _repository.getCultivos(
        estado: _estadoFiltro,
        buscar: _busqueda,
      );
      _status = CultivoStatus.loaded;
    } on ApiException catch (e) {
      _status = CultivoStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = CultivoStatus.error;
      _errorMessage = 'Error al cargar los cultivos: $e';
    } finally {
      notifyListeners();
    }
  }

  void setFiltroEstado(String estado) {
    if (_estadoFiltro == estado) return;
    _estadoFiltro = estado;
    fetchCultivos(refresh: true);
  }

  void setBusqueda(String texto) {
    _busqueda = texto;
    fetchCultivos(refresh: true);
  }

  Future<bool> createCultivo({
    required int idLote,
    required int idVariedad,
    required String fechaSiembra,
    String? fechaCosechaEstimada,
    String? observaciones,
  }) async {
    try {
      await _repository.createCultivo(
        idLote: idLote,
        idVariedad: idVariedad,
        fechaSiembra: fechaSiembra,
        fechaCosechaEstimada: fechaCosechaEstimada,
        observaciones: observaciones,
      );
      await fetchCultivos(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> finalizarCultivo({
    required int idCultivo,
    required String fechaCosechaReal,
    required double cantidadKg,
    String? observaciones,
  }) async {
    try {
      await _repository.finalizarCultivo(
        idCultivo: idCultivo,
        fechaCosechaReal: fechaCosechaReal,
        cantidadKg: cantidadKg,
        observaciones: observaciones,
      );
      await fetchCultivos(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getLotesDisponibles() => _repository.getLotesDisponibles();
  Future<List<Map<String, dynamic>>> getTiposCultivo() => _repository.getTiposCultivo();

  Future<bool> updateCultivo(
    int id, {
    required int idVariedad,
    required String fechaSiembra,
    String? fechaCosechaEstimada,
    String? estado,
    String? observaciones,
  }) async {
    try {
      await _repository.updateCultivo(
        id: id,
        idVariedad: idVariedad,
        fechaSiembra: fechaSiembra,
        fechaCosechaEstimada: fechaCosechaEstimada,
        estado: estado,
        observaciones: observaciones,
      );
      await fetchCultivos(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCultivo(int id) async {
    try {
      await _repository.deleteCultivo(id);
      await fetchCultivos(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
