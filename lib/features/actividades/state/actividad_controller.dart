import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/actividad_model.dart';
import '../data/actividad_repository.dart';

enum ActividadStatus { initial, loading, loaded, error }

class ActividadController extends ChangeNotifier {
  ActividadController(this._repository);

  final ActividadRepository _repository;

  ActividadStatus _status = ActividadStatus.initial;
  ActividadStatus get status => _status;

  ActividadResponse? _response;
  List<ActividadModel> get actividades => _response?.actividades ?? [];
  Map<String, int> get conteos => _response?.conteos ?? {};

  List<CalendarioEvento> _eventosCalendario = [];
  List<CalendarioEvento> get eventosCalendario => _eventosCalendario;

  String _estadoFiltro = 'todos';
  String get estadoFiltro => _estadoFiltro;

  String _busqueda = '';
  String get busqueda => _busqueda;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == ActividadStatus.loading;

  Future<void> fetchActividades({bool refresh = false}) async {
    if (_status == ActividadStatus.loading) return;

    _status = ActividadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _response = await _repository.getActividades(
        estado: _estadoFiltro,
        buscar: _busqueda,
      );
      _status = ActividadStatus.loaded;
    } on ApiException catch (e) {
      _status = ActividadStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = ActividadStatus.error;
      _errorMessage = 'Error al cargar las actividades: $e';
    } finally {
      notifyListeners();
    }
  }

  void setFiltroEstado(String estado) {
    if (_estadoFiltro == estado) return;
    _estadoFiltro = estado;
    fetchActividades(refresh: true);
  }

  void setBusqueda(String texto) {
    _busqueda = texto;
    fetchActividades(refresh: true);
  }

  Future<bool> createActividad({
    required int idCultivo,
    required int idTipoActividad,
    required String fechaProgramada,
    required String descripcion,
    int? asignadoA,
    String? observaciones,
  }) async {
    try {
      await _repository.createActividad(
        idCultivo: idCultivo,
        idTipoActividad: idTipoActividad,
        fechaProgramada: fechaProgramada,
        descripcion: descripcion,
        asignadoA: asignadoA,
        observaciones: observaciones,
      );
      await fetchActividades(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> completarActividad(int id, {String? observaciones}) async {
    try {
      await _repository.completarActividad(id, observaciones: observaciones);
      await fetchActividades(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchCalendario() async {
    try {
      _eventosCalendario = await _repository.getCalendarioEventos();
      notifyListeners();
    } catch (e) {
      debugPrint('Error al cargar calendario: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getTiposActividad() => _repository.getTiposActividad();
  Future<List<Map<String, dynamic>>> getTrabajadores() => _repository.getTrabajadores();
  Future<List<Map<String, dynamic>>> getCultivosActivos() => _repository.getCultivosActivos();

  Future<bool> registrarRealizada({
    required int idCultivo,
    required int idTipoActividad,
    required String fechaRealizada,
    required String descripcion,
    String? observaciones,
  }) async {
    try {
      await _repository.registrarRealizada(
        idCultivo: idCultivo,
        idTipoActividad: idTipoActividad,
        fechaRealizacion: fechaRealizada,
        descripcion: descripcion,
        observaciones: observaciones,
      );
      await fetchActividades(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelarActividad(int id) async {
    try {
      await _repository.cancelarActividad(id);
      await fetchActividades(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteActividad(int id) async {
    try {
      await _repository.deleteActividad(id);
      await fetchActividades(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
