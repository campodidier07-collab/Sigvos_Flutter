/// Modelos de datos para el Dashboard de SIGVOS consumido desde la API.
library;

class DashboardData {
  const DashboardData({
    required this.estadisticas,
    required this.actividadesProximas,
    required this.cosechasProximas,
    required this.notificacionesRecientes,
    this.timestamp,
  });

  final DashboardStats estadisticas;
  final List<DashboardActividad> actividadesProximas;
  final List<DashboardCosecha> cosechasProximas;
  final List<DashboardNotificacion> notificacionesRecientes;
  final String? timestamp;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      estadisticas: DashboardStats.fromJson(json['estadisticas'] as Map<String, dynamic>? ?? {}),
      actividadesProximas: (json['actividades_proximas'] as List<dynamic>? ?? [])
          .map((item) => DashboardActividad.fromJson(item as Map<String, dynamic>))
          .toList(),
      cosechasProximas: (json['cosechas_proximas'] as List<dynamic>? ?? [])
          .map((item) => DashboardCosecha.fromJson(item as Map<String, dynamic>))
          .toList(),
      notificacionesRecientes: (json['notificaciones_recientes'] as List<dynamic>? ?? [])
          .map((item) => DashboardNotificacion.fromJson(item as Map<String, dynamic>))
          .toList(),
      timestamp: json['timestamp'] as String?,
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalLotes,
    required this.cultivosActivos,
    required this.actividadesPendientes,
    required this.actividadesCompletadas,
    this.totalUsuarios,
    this.totalTrabajadores,
  });

  final int totalLotes;
  final int cultivosActivos;
  final int actividadesPendientes;
  final int actividadesCompletadas;
  final int? totalUsuarios;
  final int? totalTrabajadores;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalLotes: (json['total_lotes'] as num?)?.toInt() ?? 0,
      cultivosActivos: (json['cultivos_activos'] as num?)?.toInt() ?? 0,
      actividadesPendientes: (json['actividades_pendientes'] as num?)?.toInt() ?? 0,
      actividadesCompletadas: (json['actividades_completadas'] as num?)?.toInt() ?? 0,
      totalUsuarios: (json['total_usuarios'] as num?)?.toInt(),
      totalTrabajadores: (json['total_trabajadores'] as num?)?.toInt(),
    );
  }
}

class DashboardActividad {
  const DashboardActividad({
    required this.id,
    required this.nombre,
    required this.tipo,
    this.fechaProgramada,
    this.esHoy = false,
    this.esVencida = false,
    required this.estado,
    required this.prioridad,
    required this.cultivo,
    required this.lote,
    required this.asignadoA,
  });

  final int id;
  final String nombre;
  final String tipo;
  final String? fechaProgramada;
  final bool esHoy;
  final bool esVencida;
  final String estado;
  final String prioridad;
  final String cultivo;
  final String lote;
  final String asignadoA;

  factory DashboardActividad.fromJson(Map<String, dynamic> json) {
    return DashboardActividad(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: json['nombre'] as String? ?? 'Actividad',
      tipo: json['tipo'] as String? ?? 'General',
      fechaProgramada: json['fecha_programada'] as String?,
      esHoy: json['es_hoy'] as bool? ?? false,
      esVencida: json['es_vencida'] as bool? ?? false,
      estado: json['estado'] as String? ?? 'pendiente',
      prioridad: json['prioridad'] as String? ?? 'media',
      cultivo: json['cultivo'] as String? ?? 'Sin cultivo',
      lote: json['lote'] as String? ?? 'Sin lote',
      asignadoA: json['asignado_a'] as String? ?? 'Sin asignar',
    );
  }
}

class DashboardCosecha {
  const DashboardCosecha({
    required this.id,
    this.codigo,
    required this.cultivo,
    required this.lote,
    required this.variedad,
    required this.tipoCultivo,
    this.estado = 'sembrado',
    this.fechaCosechaEstimada,
    this.diasRestantes,
  });

  final int id;
  final String? codigo;
  final String cultivo;
  final String lote;
  final String variedad;
  final String tipoCultivo;
  final String estado;
  final String? fechaCosechaEstimada;
  final int? diasRestantes;

  factory DashboardCosecha.fromJson(Map<String, dynamic> json) {
    return DashboardCosecha(
      id: (json['id'] as num?)?.toInt() ?? 0,
      codigo: json['codigo'] as String?,
      cultivo: json['cultivo'] as String? ?? 'Cultivo',
      lote: json['lote'] as String? ?? 'Lote',
      variedad: json['variedad'] as String? ?? '',
      tipoCultivo: json['tipo_cultivo'] as String? ?? '',
      estado: json['estado'] as String? ?? 'sembrado',
      fechaCosechaEstimada: json['fecha_cosecha_estimada'] as String?,
      diasRestantes: (json['dias_restantes'] as num?)?.toInt(),
    );
  }
}

class DashboardNotificacion {
  const DashboardNotificacion({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    this.creadoEn,
  });

  final int id;
  final String titulo;
  final String mensaje;
  final String tipo;
  final String? creadoEn;

  factory DashboardNotificacion.fromJson(Map<String, dynamic> json) {
    return DashboardNotificacion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      titulo: json['titulo'] as String? ?? '',
      mensaje: json['mensaje'] as String? ?? '',
      tipo: json['tipo'] as String? ?? 'info',
      creadoEn: json['creado_en'] as String?,
    );
  }
}
