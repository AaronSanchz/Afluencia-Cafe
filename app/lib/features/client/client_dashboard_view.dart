import 'package:flutter/material.dart';

import '../../models/visitor_record.dart';
import '../../shared/formatters.dart';
import '../../shared/prediction_card.dart';
import '../session/session_view_model.dart';
import 'client_view_model.dart';

class ClientDashboardView extends StatefulWidget {
  const ClientDashboardView({super.key, required this.viewModel});
  final SessionViewModel viewModel;

  @override
  State<ClientDashboardView> createState() => _ClientDashboardViewState();
}

class _ClientDashboardViewState extends State<ClientDashboardView> {
  late final ClientViewModel _clientViewModel;
  final _countController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  late int _selectedHour;

  @override
  void initState() {
    super.initState();
    final currentHour = DateTime.now().hour;
    _selectedHour = currentHour.clamp(7, 21).toInt();
    _clientViewModel = ClientViewModel(widget.viewModel.visitors)..loadRecords();
  }

  @override
  void dispose() {
    _countController.dispose();
    _clientViewModel.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      helpText: 'Elige el dia del conteo',
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _saveRecord() async {
    final count = int.tryParse(_countController.text.trim());
    if (count == null || count < 0 || count > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un numero de personas entre 0 y 500.')),
      );
      return;
    }
    final saved = await _clientViewModel.addRecord(
      fecha: isoDate(_selectedDate),
      hora: _selectedHour,
      personas: count,
    );
    if (saved && mounted) {
      _countController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro guardado en la base de datos.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.viewModel.user!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Afluencia Café'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: widget.viewModel.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _clientViewModel,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _clientViewModel.loadRecords,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              _WelcomeHeading(name: user.nombre),
              if (_clientViewModel.errorMessage != null) ...[
                const SizedBox(height: 12),
                _Notice(message: _clientViewModel.errorMessage!, isError: true),
              ],
              const SizedBox(height: 18),
              _SectionTitle(title: 'Registrar visitantes', subtitle: 'Cuenta las personas que llegaron durante una hora.'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _chooseDate,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text('Fecha: ${formatDate(_selectedDate)}'),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        initialValue: _selectedHour,
                        decoration: const InputDecoration(labelText: 'Hora en que inicio el conteo'),
                        items: List.generate(15, (index) {
                          final hour = index + 7;
                          final label = '${hour.toString().padLeft(2, '0')}:00 - ${(hour + 1).toString().padLeft(2, '0')}:00';
                          return DropdownMenuItem(value: hour, child: Text(label));
                        }),
                        onChanged: (hour) => setState(() => _selectedHour = hour ?? _selectedHour),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _countController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Personas que llegaron en esa hora',
                          prefixIcon: Icon(Icons.groups_outlined),
                          helperText: 'Valor de demostracion permitido: 0 a 500.',
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _clientViewModel.isSaving ? null : _saveRecord,
                        icon: _clientViewModel.isSaving
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.save_outlined),
                        label: const Text('Guardar conteo'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PredictionCard(
                onPredict: (fecha, hora) => _clientViewModel.predict(fecha: fecha, hora: hora),
                result: _clientViewModel.prediction,
                isBusy: _clientViewModel.isLoading,
              ),
              const SizedBox(height: 20),
              _SectionTitle(title: 'Mis registros', subtitle: 'Solo tu cuenta puede consultar esta lista.'),
              const SizedBox(height: 8),
              if (_clientViewModel.isLoading && _clientViewModel.records.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
              else if (_clientViewModel.records.isEmpty)
                const _EmptyState(message: 'Todavia no hay capturas para esta cuenta.')
              else
                ..._clientViewModel.records.map((record) => _RecordTile(record: record)),
              const SizedBox(height: 8),
              const _Notice(
                message: 'La cuenta de prueba puede tener registros sinteticos, marcados como datos de demostracion.',
                isError: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeading extends StatelessWidget {
  const _WelcomeHeading({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hola, $name', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const Text('Tu espacio para registrar y explorar el flujo de la cafeteria.'),
        ],
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});
  final VisitorRecord record;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.people_alt_outlined)),
          title: Text('${record.personas} personas · ${record.rangoHora}'),
          subtitle: Text('${record.fecha} · ${record.origen == 'demostracion' ? 'Dato de demostracion' : 'Capturado por ti'}'),
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Center(child: Text(message, textAlign: TextAlign.center)),
        ),
      );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.isError});
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isError ? Theme.of(context).colorScheme.errorContainer : Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(message),
      );
}
