import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/busqueda_repository.dart';

enum BusquedaStatus { initial, loading, loaded, error }

class BusquedaController extends ChangeNotifier {
  BusquedaController(this._repository);

  final BusquedaRepository _repository;

  BusquedaStatus _status = BusquedaStatus.initial;
  BusquedaStatus get status => _status;

  String _query = '';
  String get query => _query;

  String _tipo = 'todos';
  String get tipo => _tipo;

  String _estado = 'todos';
  String get estado => _estado;

  int? _idLote;
  int? get idLote => _idLote;

  String? _fechaDesde;
  String? get fechaDesde => _fechaDesde;

  String? _fechaHasta;
  String? get fechaHasta => _fechaHasta;

  List<Map<String, dynamic>> _cultivos = [];
  List<Map<String, dynamic>> get cultivos => _cultivos;

  List<Map<String, dynamic>> _actividades = [];
  List<Map<String, dynamic>> get actividades => _actividades;

  List<Map<String, dynamic>> _lotes = [];
  List<Map<String, dynamic>> get lotes => _lotes;

  int _totalResultados = 0;
  int get totalResultados => _totalResultados;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == BusquedaStatus.loading;

  Future<void> ejecutarBusqueda({
    String? q,
    String? tipo,
    String? estado,
    int? idLote,
    String? fechaDesde,
    String? fechaHasta,
  }) async {
    if (q != null) _query = q;
    if (tipo != null) _tipo = tipo;
    if (estado != null) _estado = estado;
    _idLote = idLote ?? _idLote;
    if (fechaDesde != null) _fechaDesde = fechaDesde.isEmpty ? null : fechaDesde;
    if (fechaHasta != null) _fechaHasta = fechaHasta.isEmpty ? null : fechaHasta;

    _status = BusquedaStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final json = await _repository.buscar(
        q: _query,
        tipo: _tipo,
        estado: _estado,
        idLote: _idLote,
        fechaDesde: _fechaDesde,
        fechaHasta: _fechaHasta,
      );

      _cultivos = (json['cultivos'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _actividades = (json['actividades'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _lotes = (json['lotes'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _totalResultados = (json['total_resultados'] as num?)?.toInt() ??
          (_cultivos.length + _actividades.length + _lotes.length);

      _status = BusquedaStatus.loaded;
    } on ApiException catch (e) {
      _status = BusquedaStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = BusquedaStatus.error;
      _errorMessage = 'Error en la búsqueda global: $e';
    } finally {
      notifyListeners();
    }
  }

  void limpiarFiltros() {
    _query = '';
    _tipo = 'todos';
    _estado = 'todos';
    _idLote = null;
    _fechaDesde = null;
    _fechaHasta = null;
    ejecutarBusqueda();
  }
}

