class VisitorRecord {
  const VisitorRecord({
    required this.id,
    required this.fecha,
    required this.hora,
    required this.personas,
    required this.origen,
    this.nombreUsuario,
  });

  final String id;
  final String fecha;
  final int hora;
  final int personas;
  final String origen;
  final String? nombreUsuario;

  factory VisitorRecord.fromJson(Map<String, dynamic> json) {
    final rawUser = json['usuarioId'];
    final user = rawUser is Map<String, dynamic> ? rawUser : null;
    return VisitorRecord(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fecha: (json['fecha'] ?? '').toString(),
      hora: (json['hora'] as num?)?.toInt() ?? 0,
      personas: (json['personas'] as num?)?.toInt() ?? 0,
      origen: (json['origen'] ?? 'captura').toString(),
      nombreUsuario: user?['nombre']?.toString(),
    );
  }

  String get rangoHora => '${hora.toString().padLeft(2, '0')}:00 - ${(hora + 1).toString().padLeft(2, '0')}:00';
}
