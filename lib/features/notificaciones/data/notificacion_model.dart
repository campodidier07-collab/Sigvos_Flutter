/// Modelo de datos para Notificaciones en Flutter
class NotificacionModel {
  const NotificacionModel({
    required this.id,
    required this.idUsuario,
    this.idCultivo,
    this.idActividad,
    required this.tipo,
    required this.prioridad,
    required this.titulo,
    required this.mensaje,
    this.url,
    required this.leida,
    this.creadoEn,
  });

  final int id;
  final int idUsuario;
  final int? idCultivo;
  final int? idActividad;
  final String tipo;
  final String prioridad;
  final String titulo;
  final String mensaje;
  final String? url;
  final bool leida;
  final String? creadoEn;

  factory NotificacionModel.fromJson(Map<String, dynamic> json) {
    return NotificacionModel(
      id: (json['id'] as num).toInt(),
      idUsuario: (json['id_usuario'] as num).toInt(),
      idCultivo: (json['id_cultivo'] as num?)?.toInt(),
      idActividad: (json['id_actividad'] as num?)?.toInt(),
      tipo: json['tipo'] as String? ?? 'info',
      prioridad: json['prioridad'] as String? ?? 'media',
      titulo: json['titulo'] as String? ?? 'Notificación',
      mensaje: json['mensaje'] as String? ?? '',
      url: json['url'] as String?,
      leida: json['leida'] == true || json['leida'] == 1,
      creadoEn: json['creado_en'] as String?,
    );
  }
}

class NotificacionesResponse {
  const NotificacionesResponse({
    required this.noLeidas,
    required this.notificaciones,
    required this.total,
  });

  final int noLeidas;
  final List<NotificacionModel> notificaciones;
  final int total;

  factory NotificacionesResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] as List<dynamic>? ?? [];
    return NotificacionesResponse(
      noLeidas: (json['no_leidas'] as num?)?.toInt() ?? 0,
      notificaciones: list.map((item) => NotificacionModel.fromJson(item as Map<String, dynamic>)).toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }
}
