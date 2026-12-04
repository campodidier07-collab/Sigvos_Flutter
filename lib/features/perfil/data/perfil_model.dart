/// Modelos de datos para el Perfil de Usuario en Flutter.

class PerfilData {
  const PerfilData({
    required this.usuario,
    required this.estadisticas,
  });

  final PerfilUsuario usuario;
  final PerfilEstadisticas estadisticas;

  factory PerfilData.fromJson(Map<String, dynamic> json) {
    return PerfilData(
      usuario: PerfilUsuario.fromJson(json['usuario'] as Map<String, dynamic>? ?? {}),
      estadisticas: PerfilEstadisticas.fromJson(json['estadisticas'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class PerfilUsuario {
  const PerfilUsuario({
    required this.id,
    required this.nombre,
    required this.email,
    this.telefono,
    this.fotoPerfil,
    required this.rol,
    required this.idRol,
    required this.activo,
    this.creadoEn,
  });

  final int id;
  final String nombre;
  final String email;
  final String? telefono;
  final String? fotoPerfil;
  final String rol;
  final int idRol;
  final bool activo;
  final String? creadoEn;

  bool get esAdmin => idRol == 1;

  factory PerfilUsuario.fromJson(Map<String, dynamic> json) {
    return PerfilUsuario(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? 'Usuario',
      email: json['email'] as String? ?? '',
      telefono: json['telefono'] as String?,
      fotoPerfil: json['foto_perfil'] as String?,
      rol: json['rol'] as String? ?? 'Usuario',
      idRol: (json['id_rol'] as num?)?.toInt() ?? 2,
      activo: json['activo'] == true || json['activo'] == 1,
      creadoEn: json['creado_en'] as String?,
    );
  }
}

class PerfilEstadisticas {
  const PerfilEstadisticas({
    required this.asignadas,
    required this.completadas,
    required this.pendientes,
  });

  final int asignadas;
  final int completadas;
  final int pendientes;

  factory PerfilEstadisticas.fromJson(Map<String, dynamic> json) {
    return PerfilEstadisticas(
      asignadas: (json['asignadas'] as num?)?.toInt() ?? 0,
      completadas: (json['completadas'] as num?)?.toInt() ?? 0,
      pendientes: (json['pendientes'] as num?)?.toInt() ?? 0,
    );
  }
}
