/// Authenticated SIGVOS user as returned by the Laravel API.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.emailVerified = false,
  });

  final int id;
  final String name;
  final String email;

  /// e.g. `administrador`, `trabajador`, `productor` (null if not assigned).
  final String? role;
  final bool emailVerified;

  bool get isAdmin => role == 'administrador' || role == 'admin';

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final rawRole = json['role'] ?? json['rol'];
    final role = switch (rawRole) {
      String r => r,
      {'name': final String r} => r,
      _ => (json['roles'] is List && (json['roles'] as List).isNotEmpty)
          ? _roleName((json['roles'] as List).first)
          : null,
    };
    return AppUser(
      id: (json['id'] as num).toInt(),
      name: '${json['name'] ?? ''}',
      email: '${json['email'] ?? ''}',
      role: role?.toLowerCase(),
      emailVerified: json['email_verified_at'] != null,
    );
  }

  static String? _roleName(Object? r) => switch (r) {
        String s => s,
        {'name': final String s} => s,
        _ => null,
      };
}
