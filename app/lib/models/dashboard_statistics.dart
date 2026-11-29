import 'visitor_record.dart';

class HourStatistic {
  const HourStatistic({required this.hora, required this.personas, required this.registros});

  final int hora;
  final int personas;
  final int registros;

  factory HourStatistic.fromJson(Map<String, dynamic> json) => HourStatistic(
        hora: (json['hora'] as num?)?.toInt() ?? 0,
        personas: (json['personas'] as num?)?.toInt() ?? 0,
        registros: (json['registros'] as num?)?.toInt() ?? 0,
      );
}

class DashboardStatistics {
  const DashboardStatistics({
    required this.totalRegistros,
    required this.totalPersonas,
    required this.registrosCapturados,
    required this.registrosDemostracion,
    required this.porHora,
    required this.recientes,
  });

  final int totalRegistros;
  final int totalPersonas;
  final int registrosCapturados;
  final int registrosDemostracion;
  final List<HourStatistic> porHora;
  final List<VisitorRecord> recientes;

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    final summary = json['resumen'] as Map<String, dynamic>? ?? {};
    return DashboardStatistics(
      totalRegistros: (summary['registros'] as num?)?.toInt() ?? 0,
      totalPersonas: (summary['personas'] as num?)?.toInt() ?? 0,
      registrosCapturados: (summary['registrosCapturados'] as num?)?.toInt() ?? 0,
      registrosDemostracion: (summary['registrosDemostracion'] as num?)?.toInt() ?? 0,
      porHora: (json['porHora'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HourStatistic.fromJson)
          .toList(),
      recientes: (json['registrosRecientes'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VisitorRecord.fromJson)
          .toList(),
    );
  }
}
