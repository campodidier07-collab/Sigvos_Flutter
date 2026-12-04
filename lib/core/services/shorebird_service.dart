import 'package:flutter/foundation.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class ShorebirdService extends ChangeNotifier {
  ShorebirdService({ShorebirdUpdater? updater}) : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  bool _isChecking = false;
  bool _isDownloading = false;
  String? _statusMessage;
  Patch? _currentPatch;
  UpdateStatus? _lastUpdateStatus;

  bool get isChecking => _isChecking;
  bool get isDownloading => _isDownloading;
  String? get statusMessage => _statusMessage;
  Patch? get currentPatch => _currentPatch;
  UpdateStatus? get lastUpdateStatus => _lastUpdateStatus;

  bool get isShorebirdAvailable {
    try {
      return _updater.isAvailable;
    } catch (_) {
      return false;
    }
  }

  int? get currentPatchNumber => _currentPatch?.number;

  Future<void> init() async {
    if (!isShorebirdAvailable) {
      _statusMessage = 'Shorebird no está disponible en este entorno de desarrollo';
      notifyListeners();
      return;
    }

    try {
      _currentPatch = await _updater.readCurrentPatch();
      notifyListeners();
    } catch (e) {
      debugPrint('[ShorebirdService] Error reading patch: $e');
    }
  }

  /// Verifica si existe una nueva versión/patch en Shorebird y la descarga en segundo plano si está disponible.
  Future<bool> checkForUpdates({bool downloadIfAvailable = true}) async {
    if (!isShorebirdAvailable) {
      _statusMessage = 'Actualizaciones OTA activas únicamente en releases de producción';
      notifyListeners();
      return false;
    }

    _isChecking = true;
    _statusMessage = 'Buscando actualizaciones...';
    notifyListeners();

    try {
      final status = await _updater.checkForUpdate();
      _lastUpdateStatus = status;

      if (status == UpdateStatus.outdated) {
        _statusMessage = 'Nueva actualización encontrada';
        if (downloadIfAvailable) {
          _isDownloading = true;
          _statusMessage = 'Descargando actualización en segundo plano...';
          notifyListeners();

          await _updater.update();
          _statusMessage = 'Actualización lista. Se aplicará al reiniciar la app.';
          _isDownloading = false;
        }
        _isChecking = false;
        notifyListeners();
        return true;
      } else if (status == UpdateStatus.upToDate) {
        _statusMessage = 'La aplicación está actualizada con la última versión.';
        _isChecking = false;
        notifyListeners();
        return false;
      } else {
        _statusMessage = 'No fue posible consultar el servidor de actualizaciones.';
        _isChecking = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _statusMessage = 'Error al comprobar actualizaciones: $e';
      _isChecking = false;
      _isDownloading = false;
      notifyListeners();
      return false;
    }
  }
}
