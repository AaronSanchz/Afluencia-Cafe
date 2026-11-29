import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../app/afluencia_cafe_app.dart';
import '../../features/session/session_view_model.dart';
import '../../models/dashboard_statistics.dart';
import '../../models/user_account.dart';
import '../../shared/prediction_card.dart';
import '../../shared/summary_card.dart';
import 'admin_view_model.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key, required this.viewModel});
  final SessionViewModel viewModel;

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  late final AdminViewModel _adminViewModel;

  @override
  void initState() {
    super.initState();
    _adminViewModel = AdminViewModel(widget.viewModel.visitors)..loadDashboard();
  }

  @override
  void dispose() {
    _adminViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.viewModel.user!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de administracion'),
        actions: [
          IconButton(
            tooltip: 'Actualizar informacion',
            onPressed: _adminViewModel.loadDashboard,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: widget.viewModel.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _adminViewModel,
        builder: (context, _) => RefreshIndicator(
          onRefresh: _adminViewModel.loadDashboard,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
            children: [
              Text('Hola, ${user.nombre}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const Text('Resumen experimental de los registros de la cafeteria.'),
              if (_adminViewModel.errorMessage != null) ...[
                const SizedBox(height: 12),
                _AdminNotice(message: _adminViewModel.errorMessage!, isError: true),
              ],
              if (_adminViewModel.successMessage != null) ...[
                const SizedBox(height: 12),
                _AdminNotice(message: _adminViewModel.successMessage!, isError: false),
              ],
              const SizedBox(height: 16),
              if (_adminViewModel.isLoading && _adminViewModel.statistics == null)
                const Padding(padding: EdgeInsets.all(36), child: Center(child: CircularProgressIndicator()))
              else if (_adminViewModel.statistics == null)
                const _AdminNotice(message: 'No se pudieron cargar los datos. Toca actualizar para intentar de nuevo.', isError: true)
              else ...[
                _SummaryGrid(statistics: _adminViewModel.statistics!),
                const SizedBox(height: 12),
                _HourlyChart(statistics: _adminViewModel.statistics!),
                const SizedBox(height: 16),
                PredictionCard(
                  onPredict: (fecha, hora) => _adminViewModel.predict(fecha: fecha, hora: hora),
                  result: _adminViewModel.prediction,
                  isBusy: _adminViewModel.isLoading,
                ),
                const SizedBox(height: 18),
                _UsersCard(users: _adminViewModel.users, onPromote: _adminViewModel.promote),
                const SizedBox(height: 18),
                _RecentRecordsCard(statistics: _adminViewModel.statistics!),
                const SizedBox(height: 12),
                const _AdminNotice(
                  message: 'Los registros sinteticos estan marcados como demostracion. El MAE es una medicion del conjunto de ejemplo, no una garantia para una cafeteria real.',
                  isError: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.statistics});
  final DashboardStatistics statistics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 10) / 2;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(width: width, child: SummaryCard(title: 'Registros', value: '${statistics.totalRegistros}', icon: Icons.receipt_long_outlined)),
              SizedBox(width: width, child: SummaryCard(title: 'Personas', value: '${statistics.totalPersonas}', icon: Icons.groups_outlined)),
              SizedBox(width: width, child: SummaryCard(title: 'Capturados', value: '${statistics.registrosCapturados}', icon: Icons.edit_note_outlined)),
              SizedBox(width: width, child: SummaryCard(title: 'Demostracion', value: '${statistics.registrosDemostracion}', icon: Icons.science_outlined)),
            ],
          );
        },
      );
}

class _HourlyChart extends StatelessWidget {
  const _HourlyChart({required this.statistics});
  final DashboardStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final rows = statistics.porHora;
    final maximum = rows.fold<int>(0, (value, row) => math.max(value, row.personas));
    final chartMax = (maximum + 5).toDouble().clamp(10, double.infinity).toDouble();
    final interval = math.max(1, (chartMax / 4).ceil()).toDouble();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Personas registradas por hora', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Suma de capturas y datos de demostracion.'),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              const SizedBox(height: 140, child: Center(child: Text('Todavia no hay conteos.')))
            else
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    maxY: chartMax,
                    minY: 0,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: FlGridData(show: true, horizontalInterval: interval),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(enabled: true),
                    barGroups: [
                      for (var index = 0; index < rows.length; index++)
                        BarChartGroupData(
                          x: rows[index].hora,
                          barRods: [
                            BarChartRodData(
                              toY: rows[index].personas.toDouble(),
                              width: 13,
                              borderRadius: BorderRadius.circular(5),
                              color: AfluenciaCafeApp.caramelo,
                            ),
                          ],
                        ),
                    ],
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 34,
                          interval: interval,
                          getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: Theme.of(context).textTheme.labelSmall),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) => Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('${value.toInt()}h', style: Theme.of(context).textTheme.labelSmall),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UsersCard extends StatelessWidget {
  const _UsersCard({required this.users, required this.onPromote});
  final List<UserAccount> users;
  final Future<void> Function(UserAccount account) onPromote;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cuentas y roles', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('El cambio de cliente a administrador se guarda en el servidor.'),
              const SizedBox(height: 10),
              if (users.isEmpty)
                const Text('No hay cuentas para mostrar.')
              else
                ...users.map((account) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Icon(account.rol == 'administrador' ? Icons.admin_panel_settings_outlined : Icons.person_outline),
                      ),
                      title: Text(account.nombre),
                      subtitle: Text('${account.correo}\nRol: ${account.rol}'),
                      isThreeLine: true,
                      trailing: account.rol == 'cliente'
                          ? IconButton(
                              tooltip: 'Promover a administrador',
                              onPressed: () => onPromote(account),
                              icon: const Icon(Icons.upgrade),
                            )
                          : const Icon(Icons.verified_user_outlined),
                    )),
            ],
          ),
        ),
      );
}

class _RecentRecordsCard extends StatelessWidget {
  const _RecentRecordsCard({required this.statistics});
  final DashboardStatistics statistics;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Registros recientes', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (statistics.recientes.isEmpty)
                const Text('No hay registros para mostrar.')
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Fecha')),
                      DataColumn(label: Text('Hora')),
                      DataColumn(label: Text('Personas'), numeric: true),
                      DataColumn(label: Text('Cuenta')),
                      DataColumn(label: Text('Tipo')),
                    ],
                    rows: statistics.recientes.map((record) => DataRow(cells: [
                      DataCell(Text(record.fecha)),
                      DataCell(Text(record.rangoHora)),
                      DataCell(Text('${record.personas}')),
                      DataCell(Text(record.nombreUsuario ?? 'Cuenta')),
                      DataCell(Text(record.origen == 'demostracion' ? 'Demo' : 'Captura')),
                    ])).toList(),
                  ),
                ),
            ],
          ),
        ),
      );
}

class _AdminNotice extends StatelessWidget {
  const _AdminNotice({required this.message, required this.isError});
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
