class UserAccount {
  const UserAccount({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.activo,
  });

  final String id;
  final String nombre;
  final String correo;
  final String rol;
  final bool activo;

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        nombre: (json['nombre'] ?? 'Usuario').toString(),
        correo: (json['correo'] ?? '').toString(),
        rol: (json['rol'] ?? 'cliente').toString(),
        activo: json['activo'] != false,
      );
}
