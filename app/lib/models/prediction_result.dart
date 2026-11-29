class PredictionResult {
  const PredictionResult({
    required this.fecha,
    required this.hora,
    required this.personasEstimadas,
    required this.variables,
    required this.mae,
    required this.maeReferencia,
    required this.registrosEntrenamiento,
    required this.registrosValidacion,
    required this.mejoroReferencia,
    required this.nota,
  });

  final String fecha;
  final int hora;
  final int personasEstimadas;
  final List<String> variables;
  final double mae;
  final double maeReferencia;
  final int registrosEntrenamiento;
  final int registrosValidacion;
  final bool mejoroReferencia;
  final String nota;

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final metrics = json['metricas'] as Map<String, dynamic>? ?? {};
    return PredictionResult(
      fecha: (json['fecha'] ?? '').toString(),
      hora: (json['hora'] as num?)?.toInt() ?? 0,
      personasEstimadas: (json['personasEstimadas'] as num?)?.toInt() ?? 0,
      variables: (json['variables'] as List<dynamic>? ?? []).map((item) => item.toString()).toList(),
      mae: (metrics['mae'] as num?)?.toDouble() ?? 0,
      maeReferencia: (metrics['baselineMae'] as num?)?.toDouble() ?? 0,
      registrosEntrenamiento: (metrics['trainingRecords'] as num?)?.toInt() ?? 0,
      registrosValidacion: (metrics['validationRecords'] as num?)?.toInt() ?? 0,
      mejoroReferencia: metrics['improvedOnBaseline'] == true,
      nota: (json['nota'] ?? '').toString(),
    );
  }
}
