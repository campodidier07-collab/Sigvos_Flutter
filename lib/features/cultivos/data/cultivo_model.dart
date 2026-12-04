/// Modelos de datos para el módulo de Cultivos en Flutter.

class CultivoItem {
  const CultivoItem({
    required this.id,
    required this.codigo,
    required this.estado,
    this.fechaSiembra,
    this.fechaCosechaEstimada,
    this.fechaCosechaReal,
    this.cantidadCosechadaKg,
    this.observaciones,
    this.fotografia,
    this.loteNombre,
    this.loteIdentificador,
    this.variedadNombre,
    this.tipoCultivoNombre,
    this.registradoPorNombre,
    this.actividadesCount = 0,
    this.fotosCount = 0,
  });

  final int id;
  final String codigo;
  final String estado;
  final String? fechaSiembra;
  final String? fechaCosechaEstimada;
  final String? fechaCosechaReal;
  final double? cantidadCosechadaKg;
  final String? observaciones;
  final String? fotografia;
  final String? loteNombre;
  final String? loteIdentificador;
  final String? variedadNombre;
  final String? tipoCultivoNombre;
  final String? registradoPorNombre;
  final int actividadesCount;
  final int fotosCount;

  bool get estaSembrado => estado == 'sembrado';
  bool get estaCosechado => estado == 'cosechado';

  factory CultivoItem.fromJson(Map<String, dynamic> json) {
    final loteMap = json['lote'] as Map<String, dynamic>?;
    final variedadMap = json['variedad'] as Map<String, dynamic>?;
    final userMap = json['registrado_por'] as Map<String, dynamic>?;

    return CultivoItem(
      id: (json['id'] as num).toInt(),
      codigo: json['codigo'] as String? ?? '',
      estado: json['estado'] as String? ?? 'sembrado',
      fechaSiembra: json['fecha_siembra'] as String?,
      fechaCosechaEstimada: json['fecha_cosecha_estimada'] as String?,
      fechaCosechaReal: json['fecha_cosecha_real'] as String?,
      cantidadCosechadaKg: (json['cantidad_cosechada_kg'] as num?)?.toDouble(),
      observaciones: json['observaciones'] as String?,
      fotografia: json['fotografia'] as String?,
      loteNombre: loteMap?['nombre'] as String?,
      loteIdentificador: loteMap?['identificador'] as String?,
      variedadNombre: variedadMap?['nombre'] as String?,
      tipoCultivoNombre: variedadMap?['tipo_cultivo'] as String?,
      registradoPorNombre: userMap?['nombre'] as String?,
      actividadesCount: (json['actividades_count'] as num?)?.toInt() ?? 0,
      fotosCount: (json['fotos_count'] as num?)?.toInt() ?? 0,
    );
  }
}
