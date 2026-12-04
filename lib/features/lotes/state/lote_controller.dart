import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/lote_model.dart';
import '../data/lote_repository.dart';

enum LoteStatus { initial, loading, loaded, error }

class LoteController extends ChangeNotifier {
  LoteController(this._repository);

  final LoteRepository _repository;

  LoteStatus _status = LoteStatus.initial;
  LoteStatus get status => _status;

  LoteResponse? _response;
  List<LoteModel> get lotes => _response?.lotes ?? [];
  Map<String, int> get conteoEstados => _response?.conteoEstados ?? {};

  String _estadoFiltro = 'todos';
  String get estadoFiltro => _estadoFiltro;

  String _busqueda = '';
  String get busqueda => _busqueda;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == LoteStatus.loading;

  Future<void> fetchLotes({bool refresh = false}) async {
    if (_status == LoteStatus.loading) return;

    _status = LoteStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _response = await _repository.getLotes(
        estado: _estadoFiltro,
        buscar: _busqueda,
      );
      _status = LoteStatus.loaded;
    } on ApiException catch (e) {
      _status = LoteStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = LoteStatus.error;
      _errorMessage = 'Error al cargar los lotes: $e';
    } finally {
      notifyListeners();
    }
  }

  void setFiltroEstado(String estado) {
    if (_estadoFiltro == estado) return;
    _estadoFiltro = estado;
    fetchLotes(refresh: true);
  }

  void setBusqueda(String texto) {
    _busqueda = texto;
    fetchLotes(refresh: true);
  }

  Future<bool> createLote({
    required String identificador,
    required String nombre,
    required String ubicacion,
    required double areaHa,
    int? idTipoPreferido,
  }) async {
    try {
      await _repository.createLote(
        identificador: identificador,
        nombre: nombre,
        ubicacion: ubicacion,
        areaHa: areaHa,
        idTipoPreferido: idTipoPreferido,
      );
      await fetchLotes(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLote(
    int id, {
    required String identificador,
    required String nombre,
    required String ubicacion,
    required double areaHa,
    required String estado,
    int? idTipoPreferido,
  }) async {
    try {
      await _repository.updateLote(
        id: id,
        nombre: nombre,
        ubicacion: ubicacion,
        areaHa: areaHa,
        estado: estado,
        idTipoPreferido: idTipoPreferido,
      );
      await fetchLotes(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteLote(int id) async {
    try {
      await _repository.deleteLote(id);
      await fetchLotes(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>?> getLoteDetalle(int id) async {
    try {
      return await _repository.getLoteDetalle(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
}
