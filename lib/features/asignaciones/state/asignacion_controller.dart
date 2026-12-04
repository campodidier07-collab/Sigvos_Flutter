import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/asignacion_repository.dart';

enum AsignacionStatus { initial, loading, loaded, error }

class AsignacionController extends ChangeNotifier {
  AsignacionController(this._repository);

  final AsignacionRepository _repository;

  AsignacionStatus _status = AsignacionStatus.initial;
  AsignacionStatus get status => _status;

  List<Map<String, dynamic>> _trabajadores = [];
  List<Map<String, dynamic>> get trabajadores => _trabajadores;

  List<Map<String, dynamic>> _lotes = [];
  List<Map<String, dynamic>> get lotes => _lotes;

  List<Map<String, dynamic>> _historial = [];
  List<Map<String, dynamic>> get historial => _historial;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == AsignacionStatus.loading;

  Future<void> fetchAsignaciones({bool refresh = false}) async {
    if (_status == AsignacionStatus.loading) return;

    _status = AsignacionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final json = await _repository.getAsignaciones();
      _trabajadores = (json['trabajadores'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _lotes = (json['lotes'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _historial = (json['historial'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      _status = AsignacionStatus.loaded;
    } on ApiException catch (e) {
      _status = AsignacionStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = AsignacionStatus.error;
      _errorMessage = 'Error al cargar las asignaciones: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> asignarLote({
    required int idUsuario,
    required int idLote,
  }) async {
    try {
      _errorMessage = null;
      await _repository.asignarLote(idUsuario: idUsuario, idLote: idLote);
      await fetchAsignaciones(refresh: true);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> desactivarLote({
    required int idUsuario,
    required int idLote,
  }) async {
    try {
      _errorMessage = null;
      await _repository.desactivarLote(idUsuario: idUsuario, idLote: idLote);
      await fetchAsignaciones(refresh: true);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> reasignarLote({
    required int idLote,
    required int idUsuarioAnterior,
    required int idUsuarioNuevo,
  }) async {
    try {
      _errorMessage = null;
      await _repository.reasignarLote(
        idLote: idLote,
        idUsuarioAnterior: idUsuarioAnterior,
        idUsuarioNuevo: idUsuarioNuevo,
      );
      await fetchAsignaciones(refresh: true);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}

