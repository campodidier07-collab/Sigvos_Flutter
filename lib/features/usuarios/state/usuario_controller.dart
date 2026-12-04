import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/usuario_model.dart';
import '../data/usuario_repository.dart';

enum UsuarioStatus { initial, loading, loaded, error }

class UsuarioController extends ChangeNotifier {
  UsuarioController(this._repository);

  final UsuarioRepository _repository;

  UsuarioStatus _status = UsuarioStatus.initial;
  UsuarioStatus get status => _status;

  List<UsuarioEquipoModel> _usuarios = [];
  List<UsuarioEquipoModel> get usuarios => _usuarios;

  List<RolModel> _roles = [];
  List<RolModel> get roles => _roles;

  String _busqueda = '';
  String get busqueda => _busqueda;

  int? _idRolFiltro;
  int? get idRolFiltro => _idRolFiltro;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == UsuarioStatus.loading;

  Future<void> fetchUsuarios({bool refresh = false}) async {
    if (_status == UsuarioStatus.loading) return;

    _status = UsuarioStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_roles.isEmpty) {
        _roles = await _repository.getRoles();
      }

      _usuarios = await _repository.getUsuarios(
        buscar: _busqueda,
        idRol: _idRolFiltro,
      );
      _status = UsuarioStatus.loaded;
    } on ApiException catch (e) {
      _status = UsuarioStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = UsuarioStatus.error;
      _errorMessage = 'Error al cargar usuarios: $e';
    } finally {
      notifyListeners();
    }
  }

  void setBusqueda(String texto) {
    _busqueda = texto;
    fetchUsuarios(refresh: true);
  }

  void setFiltroRol(int? idRol) {
    _idRolFiltro = idRol;
    fetchUsuarios(refresh: true);
  }

  Future<bool> createUsuario({
    required String nombre,
    required String email,
    required int idRol,
    required String password,
    String? telefono,
  }) async {
    try {
      await _repository.createUsuario(
        nombre: nombre,
        email: email,
        idRol: idRol,
        password: password,
        telefono: telefono,
      );
      await fetchUsuarios(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUsuario({
    required int id,
    required String nombre,
    required String email,
    required int idRol,
    String? telefono,
    bool? activo,
    String? password,
  }) async {
    try {
      await _repository.updateUsuario(
        id: id,
        nombre: nombre,
        email: email,
        idRol: idRol,
        telefono: telefono,
        activo: activo,
        password: password,
      );
      await fetchUsuarios(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteUsuario(int id) async {
    try {
      await _repository.deleteUsuario(id);
      await fetchUsuarios(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
