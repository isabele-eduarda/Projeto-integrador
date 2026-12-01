import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import 'dashboard_screen.dart';
import 'appointments_screen.dart';
import 'patients_screen.dart';
import 'consultations_screen.dart';
import 'more_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user, required this.onLogout});
  final Map<String, dynamic> user;
  final Future<void> Function() onLogout;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(user: widget.user, onGo: (i) => setState(() => _index = i)),
      const AppointmentsScreen(),
      const PatientsScreen(),
      const ConsultationsScreen(),
      MoreScreen(user: widget.user, onLogout: widget.onLogout),
    ];
    final titles = ['Visão geral', 'Agenda', 'Pacientes', 'Consultas', 'Mais opções'];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 34, height: 34, padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)), child: Image.asset('assets/images/logo.png')),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Espaço Mente e Corpo', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)), Text(titles[_index], style: const TextStyle(fontSize: 10, color: ClinicTheme.muted))])),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(color: ClinicTheme.green.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(20), border: Border.all(color: ClinicTheme.border)),
                child: const Text('DEMO LOCAL', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFFB9D8C4))),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Agenda'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Pacientes'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Consultas'),
          NavigationDestination(icon: Icon(Icons.menu_rounded), selectedIcon: Icon(Icons.menu_open), label: 'Mais'),
        ],
      ),
    );
  }
}
