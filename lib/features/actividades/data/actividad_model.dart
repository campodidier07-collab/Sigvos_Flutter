/// Modelos de datos para el módulo de Actividades y Calendario en Flutter.

class ActividadResponse {
  const ActividadResponse({
    required this.conteos,
    required this.actividades,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  final Map<String, int> conteos;
  final List<ActividadModel> actividades;
  final int currentPage;
  final int lastPage;
  final int total;

  factory ActividadResponse.fromJson(Map<String, dynamic> json) {
    final conteosRaw = json['conteos'] as Map<String, dynamic>? ?? {};
    final conteos = conteosRaw.map((k, v) => MapEntry(k, (v as num).toInt()));

    final dataWrapper = json['data'] as Map<String, dynamic>? ?? {};
    final list = (dataWrapper['data'] as List<dynamic>? ?? [])
        .map((item) => ActividadModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ActividadResponse(
      conteos: conteos,
      actividades: list,
      currentPage: (dataWrapper['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (dataWrapper['last_page'] as num?)?.toInt() ?? 1,
      total: (dataWrapper['total'] as num?)?.toInt() ?? list.length,
    );
  }
}

class ActividadModel {
  const ActividadModel({
    required this.id,
    required this.descripcion,
    this.observaciones,
    required this.estado,
    this.fechaProgramada,
    this.fechaEjecucion,
    this.fotografia,
    this.tipoActividadNombre,
    this.cultivoCodigo,
    this.loteNombre,
    this.asignadoANombre,
    this.ejecutadoPorNombre,
  });

  final int id;
  final String descripcion;
  final String? observaciones;
  final String estado;
  final String? fechaProgramada;
  final String? fechaEjecucion;
  final String? fotografia;
  final String? tipoActividadNombre;
  final String? cultivoCodigo;
  final String? loteNombre;
  final String? asignadoANombre;
  final String? ejecutadoPorNombre;

  bool get estaPendiente => estado == 'pendiente';
  bool get estaCompletada => estado == 'completada';

  factory ActividadModel.fromJson(Map<String, dynamic> json) {
    final tipo = json['tipo_actividad'] as Map<String, dynamic>?;
    final cultivo = json['cultivo'] as Map<String, dynamic>?;
    final asignado = json['asignado_a'] as Map<String, dynamic>?;
    final ejecutado = json['ejecutado_por'] as Map<String, dynamic>?;

    return ActividadModel(
      id: (json['id'] as num).toInt(),
      descripcion: json['descripcion'] as String? ?? 'Actividad',
      observaciones: json['observaciones'] as String?,
      estado: json['estado'] as String? ?? 'pendiente',
      fechaProgramada: json['fecha_programada'] as String?,
      fechaEjecucion: json['fecha_ejecucion'] as String?,
      fotografia: json['fotografia'] as String?,
      tipoActividadNombre: tipo?['nombre'] as String?,
      cultivoCodigo: cultivo?['codigo'] as String?,
      loteNombre: cultivo?['lote_nombre'] as String?,
      asignadoANombre: asignado?['nombre'] as String?,
      ejecutadoPorNombre: ejecutado?['nombre'] as String?,
    );
  }
}

class CalendarioEvento {
  const CalendarioEvento({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.fecha,
    required this.estado,
    required this.color,
    this.cultivo,
    this.lote,
  });

  final String id;
  final String tipo;
  final String titulo;
  final String fecha;
  final String estado;
  final String color;
  final String? cultivo;
  final String? lote;

  factory CalendarioEvento.fromJson(Map<String, dynamic> json) {
    return CalendarioEvento(
      id: json['id'] as String? ?? '',
      tipo: json['tipo'] as String? ?? 'actividad',
      titulo: json['titulo'] as String? ?? '',
      fecha: json['fecha'] as String? ?? '',
      estado: json['estado'] as String? ?? '',
      color: json['color'] as String? ?? '#3b82f6',
      cultivo: json['cultivo'] as String?,
      lote: json['lote'] as String?,
    );
  }
}
