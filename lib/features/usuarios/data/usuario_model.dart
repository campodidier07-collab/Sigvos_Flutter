/// Modelos para la gestión de usuarios y roles en Flutter.

class RolModel {
  const RolModel({
    required this.id,
    required this.nombre,
    this.descripcion,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  factory RolModel.fromJson(Map<String, dynamic> json) {
    return RolModel(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? 'Rol',
      descripcion: json['descripcion'] as String?,
    );
  }
}

class UsuarioEquipoModel {
  const UsuarioEquipoModel({
    required this.id,
    required this.nombre,
    required this.email,
    this.telefono,
    required this.idRol,
    this.rolNombre,
    required this.activo,
    this.creadoEn,
  });

  final int id;
  final String nombre;
  final String email;
  final String? telefono;
  final int idRol;
  final String? rolNombre;
  final bool activo;
  final String? creadoEn;

  bool get esAdmin => idRol == 1;

  factory UsuarioEquipoModel.fromJson(Map<String, dynamic> json) {
    final rolMap = json['rol'] as Map<String, dynamic>?;

    return UsuarioEquipoModel(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? json['name'] as String? ?? 'Usuario',
      email: json['email'] as String? ?? '',
      telefono: json['telefono'] as String?,
      idRol: (json['id_rol'] as num?)?.toInt() ?? 2,
      rolNombre: rolMap?['nombre'] as String? ?? (json['role'] as String?),
      activo: json['activo'] == true || json['activo'] == 1,
      creadoEn: json['created_at'] as String?,
    );
  }
}
