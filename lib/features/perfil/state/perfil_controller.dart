import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/perfil_model.dart';
import '../data/perfil_repository.dart';

enum PerfilStatus { initial, loading, loaded, error }

class PerfilController extends ChangeNotifier {
  PerfilController(this._repository);

  final PerfilRepository _repository;

  PerfilStatus _status = PerfilStatus.initial;
  PerfilStatus get status => _status;

  PerfilData? _data;
  PerfilData? get data => _data;
  PerfilUsuario? get usuario => _data?.usuario;
  PerfilEstadisticas? get estadisticas => _data?.estadisticas;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == PerfilStatus.loading;

  Future<void> fetchPerfil({bool refresh = false}) async {
    if (_status == PerfilStatus.loading) return;

    _status = PerfilStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _repository.getPerfil();
      _status = PerfilStatus.loaded;
    } on ApiException catch (e) {
      _status = PerfilStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = PerfilStatus.error;
      _errorMessage = 'Error al cargar perfil: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updatePerfil({
    required String nombre,
    required String email,
    String? telefono,
  }) async {
    try {
      await _repository.updatePerfil(
        nombre: nombre,
        email: email,
        telefono: telefono,
      );
      await fetchPerfil(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAvatar({
    required Uint8List fileBytes,
    required String filename,
  }) async {
    try {
      await _repository.updateAvatar(fileBytes: fileBytes, filename: filename);
      await fetchPerfil(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
