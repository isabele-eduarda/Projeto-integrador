import 'package:material_ui/material_ui.dart';
import 'services/api_client.dart';
import 'screens/login_screen.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

class ClinicApp extends StatefulWidget {
  const ClinicApp({super.key});
  @override
  State<ClinicApp> createState() => _ClinicAppState();
}

class _ClinicAppState extends State<ClinicApp> {
  bool _ready = false;
  bool _authenticated = false;
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Inicializa a base demonstrativa local; nenhuma chamada à internet é feita.
    await ApiClient.initialize();
    if (mounted) setState(() => _ready = true);
  }

  void _onLogin(Map<String, dynamic> user) => setState(() {
        _user = user;
        _authenticated = true;
      });

  Future<void> _onLogout() async {
    await ApiClient.logout();
    if (mounted) setState(() {
      _authenticated = false;
      _user = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Espaço Mente e Corpo',
      debugShowCheckedModeBanner: false,
      theme: ClinicTheme.dark(),
      home: !_ready
          ? const _SplashScreen()
          : _authenticated && _user != null
              ? HomeShell(user: _user!, onLogout: _onLogout)
              : LoginScreen(onLogin: _onLogin),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}
