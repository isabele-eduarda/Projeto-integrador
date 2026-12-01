import 'package:material_ui/material_ui.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/common.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});
  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _search = TextEditingController();
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final path = 'patients/${_search.text.trim().isEmpty ? '' : '?search=${Uri.encodeQueryComponent(_search.text.trim())}'}';
      final data = await ApiClient.get(path);
      _items = (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) { _error = e.toString(); }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _edit([Map<String, dynamic>? patient]) async {
    final saved = await showDialog<bool>(context: context, builder: (_) => PatientFormDialog(patient: patient));
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        SectionTitle('Pacientes', subtitle: 'Cadastro e consulta de pacientes', trailing: IconButton.filled(onPressed: () => _edit(), icon: const Icon(Icons.add))),
        const SizedBox(height: 16),
        TextField(controller: _search, textInputAction: TextInputAction.search, onSubmitted: (_) => _load(), decoration: InputDecoration(hintText: 'Buscar por nome, responsável ou telefone', prefixIcon: const Icon(Icons.search), suffixIcon: IconButton(onPressed: _load, icon: const Icon(Icons.arrow_forward_rounded)))),
        const SizedBox(height: 14),
        if (_loading) const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
        else if (_error != null) ErrorPanel(message: _error!, onRetry: _load)
        else if (_items.isEmpty) const EmptyState(title: 'Nenhum paciente encontrado', subtitle: 'Cadastre um novo paciente ou altere a busca.', icon: Icons.person_search_outlined)
        else ..._items.map((p) => _PatientCard(patient: p, onTap: () => _edit(p))),
      ]);
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient, required this.onTap});
  final Map<String, dynamic> patient; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(
    onTap: onTap,
    leading: CircleAvatar(backgroundColor: ClinicTheme.green.withValues(alpha: 0.3), child: Text((patient['full_name']?.toString().isNotEmpty ?? false) ? patient['full_name'].toString().substring(0, 1).toUpperCase() : '?', style: const TextStyle(color: Color(0xFFB9D8C4), fontWeight: FontWeight.w800))),
    title: Text(patient['full_name']?.toString() ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
    subtitle: Text('${patient['phone'] ?? 'Sem telefone'} · ${patient['age'] == null ? 'Idade não informada' : '${patient['age']} anos'}', style: const TextStyle(color: ClinicTheme.muted, fontSize: 11)),
    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [StatusChip(patient['status']?.toString() ?? 'active'), const SizedBox(height: 5), const Icon(Icons.chevron_right, size: 17, color: ClinicTheme.muted)]),
  ));
}

class PatientFormDialog extends StatefulWidget {
  const PatientFormDialog({super.key, this.patient});
  final Map<String, dynamic>? patient;
  @override
  State<PatientFormDialog> createState() => _PatientFormDialogState();
}

class _PatientFormDialogState extends State<PatientFormDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name, _birth, _phone, _cpf, _email, _guardian, _guardianAge, _guardianBirth, _guardianRelationship, _guardianProfession, _street, _neighborhood;
  String _sex = 'N'; String _status = 'active'; bool _noCpf = false; bool _selfGuardian = true; bool _saving = false;
  @override
  void initState() {
    super.initState(); final p = widget.patient ?? {};
    _name = TextEditingController(text: p['full_name']?.toString() ?? '');
    _birth = TextEditingController(text: p['birth_date']?.toString() ?? '');
    _phone = TextEditingController(text: p['phone']?.toString() ?? '');
    _cpf = TextEditingController(text: p['cpf']?.toString() ?? '');
    _email = TextEditingController(text: p['email']?.toString() ?? '');
    _guardian = TextEditingController(text: p['guardian_name']?.toString() ?? '');
    _guardianAge = TextEditingController(text: p['guardian_age']?.toString() ?? '');
    _guardianBirth = TextEditingController(text: p['guardian_birth_date']?.toString() ?? '');
    _guardianRelationship = TextEditingController(text: p['guardian_relationship']?.toString() ?? '');
    _guardianProfession = TextEditingController(text: p['guardian_profession']?.toString() ?? '');
    _street = TextEditingController(text: p['street']?.toString() ?? '');
    _neighborhood = TextEditingController(text: p['neighborhood']?.toString() ?? '');
    _sex = p['sex']?.toString() ?? 'N'; _status = p['status']?.toString() ?? 'active'; _noCpf = p['no_cpf'] == true; _selfGuardian = p['self_guardian'] != false;
  }
  @override
  void dispose() { for (final c in [_name,_birth,_phone,_cpf,_email,_guardian,_guardianAge,_guardianBirth,_guardianRelationship,_guardianProfession,_street,_neighborhood]) { c.dispose(); } super.dispose(); }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _saving = true);
    final body = <String, dynamic>{
      'full_name': _name.text.trim(), 'birth_date': _birth.text.trim().isEmpty ? null : _birth.text.trim(),
      'sex': _sex, 'cpf': _noCpf ? '' : _cpf.text.trim(), 'no_cpf': _noCpf,
      'phone': _phone.text.trim(), 'email': _email.text.trim(), 'self_guardian': _selfGuardian,
      'guardian_name': _selfGuardian ? '' : _guardian.text.trim(),
      'guardian_age': _selfGuardian || _guardianAge.text.trim().isEmpty ? null : int.tryParse(_guardianAge.text.trim()),
      'guardian_birth_date': _selfGuardian || _guardianBirth.text.trim().isEmpty ? null : _guardianBirth.text.trim(),
      'guardian_relationship': _selfGuardian ? '' : _guardianRelationship.text.trim(),
      'guardian_profession': _selfGuardian ? '' : _guardianProfession.text.trim(),
      'street': _street.text.trim(),
      'neighborhood': _neighborhood.text.trim(), 'status': _status,
    };
    try {
      if (widget.patient == null) { await ApiClient.post('patients/', body); } else { await ApiClient.patch('patients/${widget.patient!['id']}/', body); }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: ClinicTheme.surface,
    title: Text(widget.patient == null ? 'Novo paciente' : 'Editar paciente'),
    content: SizedBox(width: 460, child: SingleChildScrollView(child: Form(key: _key, child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nome completo *'), validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null),
      const SizedBox(height: 10),
      TextFormField(controller: _birth, decoration: const InputDecoration(labelText: 'Nascimento (AAAA-MM-DD)', hintText: '2000-05-20'), keyboardType: TextInputType.datetime),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: _sex, decoration: const InputDecoration(labelText: 'Sexo'), items: const [DropdownMenuItem(value:'N',child:Text('Não informado')),DropdownMenuItem(value:'F',child:Text('Feminino')),DropdownMenuItem(value:'M',child:Text('Masculino')),DropdownMenuItem(value:'O',child:Text('Outro'))], onChanged: (v) => setState(() => _sex = v ?? 'N')),
      const SizedBox(height: 10),
      TextFormField(controller: _phone, decoration: const InputDecoration(labelText: 'Telefone'), keyboardType: TextInputType.phone),
      const SizedBox(height: 10),
      CheckboxListTile(contentPadding: EdgeInsets.zero, value: _noCpf, onChanged: (v) => setState(() => _noCpf = v ?? false), title: const Text('Paciente não possui CPF', style: TextStyle(fontSize: 12))),
      if (!_noCpf) TextFormField(controller: _cpf, decoration: const InputDecoration(labelText: 'CPF')),
      const SizedBox(height: 10),
      TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'E-mail'), keyboardType: TextInputType.emailAddress),
      const SizedBox(height: 10),
      CheckboxListTile(contentPadding: EdgeInsets.zero, value: _selfGuardian, onChanged: (v) => setState(() => _selfGuardian = v ?? true), title: const Text('O próprio paciente é responsável', style: TextStyle(fontSize: 12))),
      if (!_selfGuardian) ...[
        TextFormField(controller: _guardian, decoration: const InputDecoration(labelText: 'Nome do responsável')),
        const SizedBox(height: 10),
        TextFormField(controller: _guardianAge, decoration: const InputDecoration(labelText: 'Idade do responsável'), keyboardType: TextInputType.number),
        const SizedBox(height: 10),
        TextFormField(controller: _guardianBirth, decoration: const InputDecoration(labelText: 'Nascimento do responsável (AAAA-MM-DD)')) ,
        const SizedBox(height: 10),
        TextFormField(controller: _guardianRelationship, decoration: const InputDecoration(labelText: 'Grau de parentesco')),
        const SizedBox(height: 10),
        TextFormField(controller: _guardianProfession, decoration: const InputDecoration(labelText: 'Profissão do responsável')),
      ],
      const SizedBox(height: 10),
      TextFormField(controller: _street, decoration: const InputDecoration(labelText: 'Rua e número')),
      const SizedBox(height: 10),
      TextFormField(controller: _neighborhood, decoration: const InputDecoration(labelText: 'Bairro')),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: _status, decoration: const InputDecoration(labelText: 'Situação'), items: const [DropdownMenuItem(value:'active',child:Text('Ativo')),DropdownMenuItem(value:'inactive',child:Text('Desativado'))], onChanged: (v) => setState(() => _status = v ?? 'active')),
    ])))),
    actions: [TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancelar')), FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)) : const Text('Salvar'))],
  );
}
