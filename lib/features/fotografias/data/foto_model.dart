/// Modelos de datos para el módulo de Fotografías y Evidencias en Flutter.

class FotoEvidencia {
  const FotoEvidencia({
    required this.id,
    required this.idCultivo,
    required this.cultivoCodigo,
    required this.loteNombre,
    required this.url,
    this.descripcion,
    this.fechaCaptura,
    required this.subidoPor,
  });

  final int id;
  final int idCultivo;
  final String cultivoCodigo;
  final String loteNombre;
  final String url;
  final String? descripcion;
  final String? fechaCaptura;
  final String subidoPor;

  factory FotoEvidencia.fromJson(Map<String, dynamic> json) {
    return FotoEvidencia(
      id: (json['id'] as num).toInt(),
      idCultivo: (json['id_cultivo'] as num).toInt(),
      cultivoCodigo: json['cultivo_codigo'] as String? ?? 'Cultivo',
      loteNombre: json['lote_nombre'] as String? ?? 'Lote',
      url: json['url'] as String? ?? '',
      descripcion: json['descripcion'] as String?,
      fechaCaptura: json['fecha_captura'] as String?,
      subidoPor: json['subido_por'] as String? ?? 'Usuario',
    );
  }
}
