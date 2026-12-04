/// Modelos de datos para el módulo de Cosechas en Flutter.

class CosechasResponse {
  const CosechasResponse({
    required this.resumen,
    required this.cultivosListos,
    required this.cosechas,
  });

  final CosechasResumen resumen;
  final List<CultivoListo> cultivosListos;
  final List<CosechaModel> cosechas;

  factory CosechasResponse.fromJson(Map<String, dynamic> json) {
    final resumenMap = json['resumen'] as Map<String, dynamic>? ?? {};
    final listosList = json['cultivos_listos'] as List<dynamic>? ?? [];
    final cosechasWrapper = json['cosechas'] as Map<String, dynamic>? ?? {};
    final cosechasList = cosechasWrapper['data'] as List<dynamic>? ?? [];

    return CosechasResponse(
      resumen: CosechasResumen.fromJson(resumenMap),
      cultivosListos: listosList.map((item) => CultivoListo.fromJson(item as Map<String, dynamic>)).toList(),
      cosechas: cosechasList.map((item) => CosechaModel.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}

class CosechasResumen {
  const CosechasResumen({
    required this.totalKgCosechados,
    required this.totalCosechas,
    required this.cultivosPendientes,
  });

  final double totalKgCosechados;
  final int totalCosechas;
  final int cultivosPendientes;

  factory CosechasResumen.fromJson(Map<String, dynamic> json) {
    return CosechasResumen(
      totalKgCosechados: (json['total_kg_cosechados'] as num?)?.toDouble() ?? 0.0,
      totalCosechas: (json['total_cosechas'] as num?)?.toInt() ?? 0,
      cultivosPendientes: (json['cultivos_pendientes'] as num?)?.toInt() ?? 0,
    );
  }
}

class CultivoListo {
  const CultivoListo({
    required this.id,
    required this.codigo,
    required this.variedad,
    required this.loteNombre,
    this.fechaCosechaEstimada,
  });

  final int id;
  final String codigo;
  final String variedad;
  final String loteNombre;
  final String? fechaCosechaEstimada;

  factory CultivoListo.fromJson(Map<String, dynamic> json) {
    return CultivoListo(
      id: (json['id'] as num).toInt(),
      codigo: json['codigo'] as String? ?? '',
      variedad: json['variedad'] as String? ?? '',
      loteNombre: json['lote_nombre'] as String? ?? '',
      fechaCosechaEstimada: json['fecha_cosecha_estimada'] as String?,
    );
  }
}

class CosechaModel {
  const CosechaModel({
    required this.id,
    required this.codigo,
    required this.variedad,
    required this.tipoCultivo,
    required this.loteNombre,
    required this.loteAreaHa,
    this.fechaSiembra,
    this.fechaCosechaReal,
    required this.cantidadCosechadaKg,
    this.observaciones,
    this.fotografia,
  });

  final int id;
  final String codigo;
  final String variedad;
  final String tipoCultivo;
  final String loteNombre;
  final double loteAreaHa;
  final String? fechaSiembra;
  final String? fechaCosechaReal;
  final double cantidadCosechadaKg;
  final String? observaciones;
  final String? fotografia;

  double get rendimientoKgHa => loteAreaHa > 0 ? (cantidadCosechadaKg / loteAreaHa) : 0.0;

  factory CosechaModel.fromJson(Map<String, dynamic> json) {
    return CosechaModel(
      id: (json['id'] as num).toInt(),
      codigo: json['codigo'] as String? ?? '',
      variedad: json['variedad'] as String? ?? '',
      tipoCultivo: json['tipo_cultivo'] as String? ?? '',
      loteNombre: json['lote_nombre'] as String? ?? '',
      loteAreaHa: (json['lote_area_ha'] as num?)?.toDouble() ?? 0.0,
      fechaSiembra: json['fecha_siembra'] as String?,
      fechaCosechaReal: json['fecha_cosecha_real'] as String?,
      cantidadCosechadaKg: (json['cantidad_cosechada_kg'] as num?)?.toDouble() ?? 0.0,
      observaciones: json['observaciones'] as String?,
      fotografia: json['fotografia'] as String?,
    );
  }
}
