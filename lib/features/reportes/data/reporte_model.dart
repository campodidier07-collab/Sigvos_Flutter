/// Modelos de datos para el módulo de Reportes y Analíticas en Flutter.

class ReportesData {
  const ReportesData({
    required this.resumen,
    required this.cultivosPorEstado,
    required this.rendimientoPorVariedad,
    required this.labores30Dias,
    required this.sueloLotes,
  });

  final ReporteResumen resumen;
  final Map<String, int> cultivosPorEstado;
  final List<RendimientoVariedad> rendimientoPorVariedad;
  final LaboresResumen labores30Dias;
  final SueloLotesResumen sueloLotes;

  factory ReportesData.fromJson(Map<String, dynamic> json) {
    final cultivosMap = json['cultivos_por_estado'] as Map<String, dynamic>? ?? {};
    final variedadList = json['rendimiento_por_variedad'] as List<dynamic>? ?? [];

    return ReportesData(
      resumen: ReporteResumen.fromJson(json['resumen'] as Map<String, dynamic>? ?? {}),
      cultivosPorEstado: cultivosMap.map((key, value) => MapEntry(key, (value as num).toInt())),
      rendimientoPorVariedad: variedadList.map((e) => RendimientoVariedad.fromJson(e as Map<String, dynamic>)).toList(),
      labores30Dias: LaboresResumen.fromJson(json['labores_30_dias'] as Map<String, dynamic>? ?? {}),
      sueloLotes: SueloLotesResumen.fromJson(json['suelo_lotes'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class ReporteResumen {
  const ReporteResumen({
    required this.totalCultivosHistoricos,
    required this.totalKgCosechados,
    required this.tasaCumplimientoLabores,
    required this.porcentajeUsoSuelo,
  });

  final int totalCultivosHistoricos;
  final double totalKgCosechados;
  final double tasaCumplimientoLabores;
  final double porcentajeUsoSuelo;

  factory ReporteResumen.fromJson(Map<String, dynamic> json) {
    return ReporteResumen(
      totalCultivosHistoricos: (json['total_cultivos_historicos'] as num?)?.toInt() ?? 0,
      totalKgCosechados: (json['total_kg_cosechados'] as num?)?.toDouble() ?? 0.0,
      tasaCumplimientoLabores: (json['tasa_cumplimiento_labores'] as num?)?.toDouble() ?? 0.0,
      porcentajeUsoSuelo: (json['porcentaje_uso_suelo'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RendimientoVariedad {
  const RendimientoVariedad({
    required this.variedad,
    required this.totalKg,
  });

  final String variedad;
  final double totalKg;

  factory RendimientoVariedad.fromJson(Map<String, dynamic> json) {
    return RendimientoVariedad(
      variedad: json['variedad'] as String? ?? 'Variedad',
      totalKg: (json['total_kg'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LaboresResumen {
  const LaboresResumen({
    required this.total,
    required this.completadas,
    required this.pendientes,
    required this.canceladas,
    required this.tasaCumplimiento,
  });

  final int total;
  final int completadas;
  final int pendientes;
  final int canceladas;
  final double tasaCumplimiento;

  factory LaboresResumen.fromJson(Map<String, dynamic> json) {
    return LaboresResumen(
      total: (json['total'] as num?)?.toInt() ?? 0,
      completadas: (json['completadas'] as num?)?.toInt() ?? 0,
      pendientes: (json['pendientes'] as num?)?.toInt() ?? 0,
      canceladas: (json['canceladas'] as num?)?.toInt() ?? 0,
      tasaCumplimiento: (json['tasa_cumplimiento'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class SueloLotesResumen {
  const SueloLotesResumen({
    required this.totalLotes,
    required this.lotesOcupados,
    required this.hectareasTotales,
    required this.hectareasEnUso,
    required this.porcentajeUso,
  });

  final int totalLotes;
  final int lotesOcupados;
  final double hectareasTotales;
  final double hectareasEnUso;
  final double porcentajeUso;

  factory SueloLotesResumen.fromJson(Map<String, dynamic> json) {
    return SueloLotesResumen(
      totalLotes: (json['total_lotes'] as num?)?.toInt() ?? 0,
      lotesOcupados: (json['lotes_ocupados'] as num?)?.toInt() ?? 0,
      hectareasTotales: (json['hectareas_totales'] as num?)?.toDouble() ?? 0.0,
      hectareasEnUso: (json['hectareas_en_uso'] as num?)?.toDouble() ?? 0.0,
      porcentajeUso: (json['porcentaje_uso'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
