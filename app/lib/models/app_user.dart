class AppUser {
  const AppUser({required this.id, required this.nombre, required this.correo, required this.rol});

  final String id;
  final String nombre;
  final String correo;
  final String rol;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        nombre: (json['nombre'] ?? 'Usuario').toString(),
        correo: (json['correo'] ?? '').toString(),
        rol: (json['rol'] ?? 'cliente').toString(),
      );
}
