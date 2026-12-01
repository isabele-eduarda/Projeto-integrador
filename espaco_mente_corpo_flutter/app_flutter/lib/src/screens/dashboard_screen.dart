import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.user,
    required this.onGo,
  });

  final Map<String, dynamic> user;
  final ValueChanged<int> onGo;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    final result = await ApiClient.get('dashboard/');
    return Map<String, dynamic>.from(result as Map);
  }

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            'Olá, ${widget.user['name'] ?? 'profissional'}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 5),
          Text(
            DateFormat(
              "EEEE, d 'de' MMMM",
              'pt_BR',
            ).format(DateTime.now()),
            style: const TextStyle(
              color: ClinicTheme.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),

          FutureBuilder<Map<String, dynamic>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ErrorPanel(
                  message: snapshot.error.toString(),
                  onRetry: _reload,
                );
              }

              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final d = snapshot.data!;
              final appointments =
                  (d['appointments'] as List? ?? []).cast<Map>();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Indicadores responsivos
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;

                      final columns = width >= 1100
                          ? 4
                          : width >= 680
                              ? 3
                              : 2;

                      final ratio = width < 420
                          ? 1.08
                          : width < 680
                              ? 1.45
                              : 1.55;

                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: ratio,
                        children: [
                          MetricCard(
                            label: 'Pacientes cadastrados',
                            value: '${d['patients_total'] ?? 0}',
                            icon: Icons.people_alt_outlined,
                          ),
                          MetricCard(
                            label: 'Pacientes ativos',
                            value: '${d['patients_active'] ?? 0}',
                            icon: Icons.person_pin_outlined,
                            tint: const Color(0xFF63C58A),
                          ),
                          MetricCard(
                            label: 'Atendimentos hoje',
                            value: '${d['appointments_today'] ?? 0}',
                            icon: Icons.calendar_today_outlined,
                            tint: const Color(0xFF75B5E7),
                          ),
                          MetricCard(
                            label: 'Pendentes',
                            value: '${d['appointments_pending'] ?? 0}',
                            icon: Icons.hourglass_bottom_rounded,
                            tint: const Color(0xFFE7BD69),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  SectionTitle(
                    'Agenda de hoje',
                    subtitle: 'Próximos atendimentos cadastrados',
                  ),

                  const SizedBox(height: 12),

                  if (appointments.isEmpty)
                    const Card(
                      child: EmptyState(
                        title: 'Nenhum atendimento hoje',
                        subtitle:
                            'Os agendamentos do dia aparecerão aqui.',
                        icon: Icons.event_available_outlined,
                      ),
                    )
                  else
                    ...appointments.map(
                      (a) => _AppointmentPreview(
                        item: Map<String, dynamic>.from(a),
                      ),
                    ),

                  const SizedBox(height: 24),

                  const SectionTitle(
                    'Acesso rápido',
                    subtitle: 'Atalhos para as tarefas da clínica',
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.person_add_alt_1,
                          label: 'Novo paciente',
                          onTap: () => widget.onGo(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_alarm,
                          label: 'Agendar',
                          onTap: () => widget.onGo(1),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AppointmentPreview extends StatelessWidget {
  const _AppointmentPreview({
    required this.item,
  });

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final startTime =
        (item['start_time'] ?? '--:--').toString();

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: ClinicTheme.green.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: Text(
              startTime.length >= 5
                  ? startTime.substring(0, 5)
                  : startTime,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFFB9D8C4),
                fontSize: 11,
              ),
            ),
          ),
        ),
        title: Text(
          item['patient_name']?.toString() ?? 'Paciente',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          '${item['professional_name'] ?? ''} · '
          '${item['specialty_name'] ?? ''}',
          style: const TextStyle(
            color: ClinicTheme.muted,
            fontSize: 10,
          ),
        ),
        trailing: StatusChip(
          item['status']?.toString() ?? 'scheduled',
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: ClinicTheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: ClinicTheme.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFFB9D8C4),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}