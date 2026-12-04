import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/notificacion_model.dart';
import '../data/notificacion_repository.dart';

enum NotificacionStatus { initial, loading, loaded, error }

class NotificacionController extends ChangeNotifier {
  NotificacionController(this._repository);

  final NotificacionRepository _repository;

  NotificacionStatus _status = NotificacionStatus.initial;
  NotificacionStatus get status => _status;

  List<NotificacionModel> _notificaciones = [];
  List<NotificacionModel> get notificaciones => _notificaciones;

  int _noLeidas = 0;
  int get noLeidas => _noLeidas;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == NotificacionStatus.loading;

  Future<void> fetchNotificaciones({bool refresh = false}) async {
    if (_status == NotificacionStatus.loading) return;

    _status = NotificacionStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final resp = await _repository.getNotificaciones();
      _notificaciones = resp.notificaciones;
      _noLeidas = resp.noLeidas;
      _status = NotificacionStatus.loaded;
    } on ApiException catch (e) {
      _status = NotificacionStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = NotificacionStatus.error;
      _errorMessage = 'Error al cargar notificaciones: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<void> marcarLeida(int id) async {
    try {
      await _repository.marcarLeida(id);
      final index = _notificaciones.indexWhere((n) => n.id == id);
      if (index != -1 && !_notificaciones[index].leida) {
        _notificaciones[index] = NotificacionModel(
          id: _notificaciones[index].id,
          idUsuario: _notificaciones[index].idUsuario,
          idCultivo: _notificaciones[index].idCultivo,
          idActividad: _notificaciones[index].idActividad,
          tipo: _notificaciones[index].tipo,
          prioridad: _notificaciones[index].prioridad,
          titulo: _notificaciones[index].titulo,
          mensaje: _notificaciones[index].mensaje,
          url: _notificaciones[index].url,
          leida: true,
          creadoEn: _notificaciones[index].creadoEn,
        );
        if (_noLeidas > 0) _noLeidas--;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error al marcar leída: $e');
    }
  }

  Future<void> marcarTodasLeidas() async {
    try {
      await _repository.marcarTodasLeidas();
      _notificaciones = _notificaciones.map((n) {
        return NotificacionModel(
          id: n.id,
          idUsuario: n.idUsuario,
          idCultivo: n.idCultivo,
          idActividad: n.idActividad,
          tipo: n.tipo,
          prioridad: n.prioridad,
          titulo: n.titulo,
          mensaje: n.mensaje,
          url: n.url,
          leida: true,
          creadoEn: n.creadoEn,
        );
      }).toList();
      _noLeidas = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error al marcar todas leídas: $e');
    }
  }
}
