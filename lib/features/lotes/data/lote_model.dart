/// Modelos de datos para el módulo de Lotes en Flutter.

class LoteResponse {
  const LoteResponse({
    required this.conteoEstados,
    required this.lotes,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final Map<String, int> conteoEstados;
  final List<LoteModel> lotes;
  final int currentPage;
  final int lastPage;
  final int total;

  factory LoteResponse.fromJson(Map<String, dynamic> json) {
    final conteoRaw = json['conteo_estados'] as Map<String, dynamic>? ?? {};
    final conteo = conteoRaw.map((k, v) => MapEntry(k, (v as num).toInt()));

    final dataWrapper = json['data'] as Map<String, dynamic>? ?? {};
    final list = (dataWrapper['data'] as List<dynamic>? ?? [])
        .map((item) => LoteModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return LoteResponse(
      conteoEstados: conteo,
      lotes: list,
      currentPage: (dataWrapper['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (dataWrapper['last_page'] as num?)?.toInt() ?? 1,
      total: (dataWrapper['total'] as num?)?.toInt() ?? list.length,
    );
  }
}

class LoteModel {
  const LoteModel({
    required this.id,
    required this.identificador,
    required this.nombre,
    required this.ubicacion,
    required this.areaHa,
    this.fotografia,
    required this.esAlternativo,
    required this.estado,
    required this.activo,
    this.tipoPreferido,
    this.cultivoActivo,
  });

  final int id;
  final String identificador;
  final String nombre;
  final String ubicacion;
  final double areaHa;
  final String? fotografia;
  final bool esAlternativo;
  final String estado;
  final bool activo;
  final String? tipoPreferido;
  final CultivoResumen? cultivoActivo;

  bool get estaDisponible => estado == 'disponible';
  bool get estaOcupado => estado == 'ocupado';
  bool get enDescanso => estado == 'en_descanso';

  factory LoteModel.fromJson(Map<String, dynamic> json) {
    final tipoRaw = json['tipo_preferido'];
    String? tipoNombre;
    if (tipoRaw is Map<String, dynamic>) {
      tipoNombre = tipoRaw['nombre'] as String?;
    }

    final cultivoRaw = json['cultivo_activo'];
    CultivoResumen? cultivo;
    if (cultivoRaw is Map<String, dynamic>) {
      cultivo = CultivoResumen.fromJson(cultivoRaw);
    }

    return LoteModel(
      id: (json['id'] as num).toInt(),
      identificador: json['identificador'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      ubicacion: json['ubicacion'] as String? ?? '',
      areaHa: (json['area_ha'] as num?)?.toDouble() ?? 0.0,
      fotografia: json['fotografia'] as String?,
      esAlternativo: json['es_alternativo'] as bool? ?? false,
      estado: json['estado'] as String? ?? 'disponible',
      activo: json['activo'] as bool? ?? true,
      tipoPreferido: tipoNombre,
      cultivoActivo: cultivo,
    );
  }
}

class CultivoResumen {
  const CultivoResumen({
    required this.id,
    required this.codigo,
    required this.variedad,
    required this.tipoCultivo,
    this.fechaSiembra,
    this.fechaCosechaEstimada,
    required this.estado,
  });

  final int id;
  final String codigo;
  final String variedad;
  final String tipoCultivo;
  final String? fechaSiembra;
  final String? fechaCosechaEstimada;
  final String estado;

  factory CultivoResumen.fromJson(Map<String, dynamic> json) {
    return CultivoResumen(
      id: (json['id'] as num).toInt(),
      codigo: json['codigo'] as String? ?? '',
      variedad: json['variedad'] as String? ?? '',
      tipoCultivo: json['tipo_cultivo'] as String? ?? '',
      fechaSiembra: json['fecha_siembra'] as String?,
      fechaCosechaEstimada: json['fecha_cosecha_estimada'] as String?,
      estado: json['estado'] as String? ?? 'sembrado',
    );
  }
}
