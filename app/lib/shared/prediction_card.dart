import 'package:flutter/material.dart';

import '../models/prediction_result.dart';
import 'formatters.dart';

/// Formulario reutilizable para solicitar una prediccion desde cualquiera de los roles.
class PredictionCard extends StatefulWidget {
  const PredictionCard({
    super.key,
    required this.onPredict,
    required this.result,
    required this.isBusy,
    this.errorMessage,
  });

  final Future<void> Function(String fecha, int hora) onPredict;
  final PredictionResult? result;
  final bool isBusy;
  final String? errorMessage;

  @override
  State<PredictionCard> createState() => _PredictionCardState();
}

class _PredictionCardState extends State<PredictionCard> {
  late DateTime _selectedDate;
  late int _selectedHour;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final nextHour = now.hour + 1;
    _selectedDate = nextHour > 23 ? now.add(const Duration(days: 1)) : now;
    _selectedHour = nextHour % 24;
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Elige el dia que quieres consultar',
    );
    if (selected != null) setState(() => _selectedDate = selected);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prediccion experimental', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text('Estima cuantas personas llegarian en una hora usando registros previos.'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(formatDate(_selectedDate)),
                ),
                DropdownButton<int>(
                  value: _selectedHour,
                  items: List.generate(24, (hour) => DropdownMenuItem(
                    value: hour,
                    child: Text('${hour.toString().padLeft(2, '0')}:00'),
                  )),
                  onChanged: (hour) => setState(() => _selectedHour = hour ?? _selectedHour),
                ),
                FilledButton.icon(
                  onPressed: widget.isBusy
                      ? null
                      : () => widget.onPredict(isoDate(_selectedDate), _selectedHour),
                  icon: widget.isBusy
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.auto_graph),
                  label: const Text('Calcular'),
                ),
              ],
            ),
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 12),
              _MessageBox(message: widget.errorMessage!, isError: true),
            ],
            if (widget.result case final result?) ...[
              const SizedBox(height: 16),
              _PredictionResultView(result: result),
            ],
          ],
        ),
      ),
    );
  }
}

class _PredictionResultView extends StatelessWidget {
  const _PredictionResultView({required this.result});
  final PredictionResult result;

  @override
  Widget build(BuildContext context) {
    final hourRange = '${result.hora.toString().padLeft(2, '0')}:00 - ${(result.hora + 1).toString().padLeft(2, '0')}:00';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${result.personasEstimadas} personas estimadas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Text('${formatDate(DateTime.parse(result.fecha))} · $hourRange'),
          const Divider(height: 24),
          Text('Variables usadas: ${result.variables.join(', ')}.'),
          const SizedBox(height: 6),
          Text('Error promedio del modelo: ${result.mae.toStringAsFixed(2)} personas.'),
          Text('Referencia simple: ${result.maeReferencia.toStringAsFixed(2)} personas de error.'),
          Text('Validacion: ${result.registrosValidacion} periodos; entrenamiento: ${result.registrosEntrenamiento}.'),
          const SizedBox(height: 6),
          Text(result.mejoroReferencia
              ? 'En esta muestra el modelo tuvo menor o igual error que la referencia.'
              : 'En esta muestra el modelo no supero la referencia. Esa limitacion tambien se reporta.'),
          Text(result.nota, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.message, required this.isError});
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isError ? Theme.of(context).colorScheme.errorContainer : Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message),
      );
}
