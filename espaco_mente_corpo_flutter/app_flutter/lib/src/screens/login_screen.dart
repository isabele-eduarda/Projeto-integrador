import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLogin});
  final ValueChanged<Map<String, dynamic>> onLogin;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController(text: 'Amanda');
  final _password = TextEditingController(text: 'Clinica000');
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() { _username.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      await ApiClient.login(_username.text.trim(), _password.text);
      final user = await ApiClient.get('me/');
      widget.onLogin(Map<String, dynamic>.from(user as Map));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: ClinicTheme.surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: ClinicTheme.border)),
                      child: Column(children: [
                        Container(width: 94, height: 94, padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)), child: Image.asset('assets/images/logo.png', fit: BoxFit.contain)),
                        const SizedBox(height: 18),
                        const Text('Espaço Mente e Corpo', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 5),
                        const Text('Clínica Integrada · Área profissional', style: TextStyle(color: ClinicTheme.muted, fontSize: 12)),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF315F4B).withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ClinicTheme.border),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.offline_bolt_outlined, size: 16, color: Color(0xFFB9D8C4)),
                              SizedBox(width: 7),
                              Text('MODO DEMONSTRAÇÃO LOCAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5, color: Color(0xFFB9D8C4))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(controller: _username, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Usuário', prefixIcon: Icon(Icons.person_outline)), validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu usuário.' : null),
                        const SizedBox(height: 14),
                        TextFormField(controller: _password, obscureText: _obscure, onFieldSubmitted: (_) => _submit(), decoration: InputDecoration(labelText: 'Senha', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined))), validator: (v) => v == null || v.isEmpty ? 'Informe sua senha.' : null),
                        if (_error != null) ...[const SizedBox(height: 14), Text(_error!, style: const TextStyle(color: Color(0xFFE17E79), fontSize: 12))],
                        const SizedBox(height: 20),
                        SizedBox(width: double.infinity, child: FilledButton(onPressed: _loading ? null : _submit, child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Entrar no sistema'))),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    const Text('Acesso acadêmico com dados totalmente fictícios.', textAlign: TextAlign.center, style: TextStyle(color: ClinicTheme.muted, fontSize: 11)),
                    const SizedBox(height: 10),
                    const Text('Administrador: Amanda / Clinica000', textAlign: TextAlign.center, style: TextStyle(color: ClinicTheme.muted, fontSize: 10)),
                    const Text('Profissional: Paula / Demo123', textAlign: TextAlign.center, style: TextStyle(color: ClinicTheme.muted, fontSize: 10)),
                    const SizedBox(height: 20),
                    const Text('Os cadastros ficam salvos somente neste dispositivo.', textAlign: TextAlign.center, style: TextStyle(color: ClinicTheme.muted, fontSize: 10)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}
