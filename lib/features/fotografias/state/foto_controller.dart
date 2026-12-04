import 'package:flutter/foundation.dart';
import '../../../core/network/api_exception.dart';
import '../data/foto_model.dart';
import '../data/foto_repository.dart';

enum FotoStatus { initial, loading, loaded, error }

class FotoController extends ChangeNotifier {
  FotoController(this._repository);

  final FotoRepository _repository;

  FotoStatus _status = FotoStatus.initial;
  FotoStatus get status => _status;

  List<FotoEvidencia> _fotos = [];
  List<FotoEvidencia> get fotos => _fotos;

  int? _idCultivoFiltro;
  int? get idCultivoFiltro => _idCultivoFiltro;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == FotoStatus.loading;

  Future<void> fetchFotos({int? idCultivo, bool refresh = false}) async {
    if (_status == FotoStatus.loading) return;

    if (idCultivo != null) {
      _idCultivoFiltro = idCultivo;
    }

    _status = FotoStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _fotos = await _repository.getFotografias(
        idCultivo: _idCultivoFiltro,
      );
      _status = FotoStatus.loaded;
    } on ApiException catch (e) {
      _status = FotoStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = FotoStatus.error;
      _errorMessage = 'Error al cargar evidencias: $e';
    } finally {
      notifyListeners();
    }
  }

  void setFiltroCultivo(int? idCultivo) {
    _idCultivoFiltro = idCultivo;
    fetchFotos(refresh: true);
  }

  Future<bool> deleteFoto(int id) async {
    try {
      await _repository.deleteFoto(id);
      _fotos.removeWhere((f) => f.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> uploadFoto({
    required int idCultivo,
    required Uint8List fileBytes,
    required String filename,
    String? descripcion,
  }) async {
    try {
      await _repository.uploadFoto(
        idCultivo: idCultivo,
        fileBytes: fileBytes,
        filename: filename,
        descripcion: descripcion,
      );
      await fetchFotos(idCultivo: _idCultivoFiltro, refresh: true);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
