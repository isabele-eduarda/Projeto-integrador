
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
  final TextEditingController _search = TextEditingController();

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final query = _search.text.trim();

      final path = query.isEmpty
          ? 'patients/'
          : 'patients/?search=${Uri.encodeQueryComponent(query)}';

      final data = await ApiClient.get(path);

      final patients = (data as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      if (!mounted) return;

      setState(() {
        _items = patients;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _edit([Map<String, dynamic>? patient]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => PatientFormDialog(patient: patient),
    );

    if (saved == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 850;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1150),
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: desktop ? 28 : 16,
                vertical: 18,
              ),
              children: [
                _buildHeader(desktop),
                const SizedBox(height: 18),
                _buildSearch(),
                const SizedBox(height: 20),
                _buildPatientContent(desktop),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool desktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pacientes',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Cadastro e consulta de pacientes',
                style: TextStyle(
                  color: ClinicTheme.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => _edit(),
          icon: const Icon(Icons.person_add_alt_1, size: 19),
          label: Text(desktop ? 'Novo paciente' : 'Novo'),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      decoration: BoxDecoration(
        color: ClinicTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: ClinicTheme.border),
      ),
      child: TextField(
        controller: _search,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _load(),
        decoration: InputDecoration(
          hintText: 'Buscar por nome, responsável ou telefone',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Pesquisar pacientes',
            onPressed: _load,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildPatientContent(bool desktop) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return ErrorPanel(
        message: _error!,
        onRetry: _load,
      );
    }

    if (_items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 45),
        child: EmptyState(
          title: 'Nenhum paciente encontrado',
          subtitle: 'Cadastre um novo paciente ou altere a busca.',
          icon: Icons.person_search_outlined,
        ),
      );
    }

    if (!desktop) {
      return Column(
        children: _items
            .map(
              (patient) => _PatientCard(
                patient: patient,
                onTap: () => _edit(patient),
              ),
            )
            .toList(),
      );
    }

    // No computador, a lista ganha mais espaço sem alterar
    // a organização dos cartões.
    return Column(
      children: _items
          .map(
            (patient) => _PatientCard(
              patient: patient,
              onTap: () => _edit(patient),
            ),
          )
          .toList(),
    );
  }
}

// ============================================================
// CARTÃO DO PACIENTE
// ============================================================

class _PatientCard extends StatelessWidget {
  const _PatientCard({
    required this.patient,
    required this.onTap,
  });

  final Map<String, dynamic> patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 380;

    final name = patient['full_name']?.toString() ?? 'Paciente';
    final phone = patient['phone']?.toString() ?? 'Sem telefone';
    final age = patient['age'];

    final status = patient['status']?.toString() ?? 'active';

    final initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : '?';

    final patientInformation =
        '$phone · ${age == null ? 'Idade não informada' : '$age anos'}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: 13,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              CircleAvatar(
                radius: compact ? 19 : 22,
                backgroundColor:
                    ClinicTheme.green.withValues(alpha: 0.3),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Color(0xFFB9D8C4),
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Nome e informações
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      patientInformation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ClinicTheme.muted,
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Situação e seta na horizontal.
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StatusChip(status),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: ClinicTheme.muted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FORMULÁRIO DE CADASTRO E EDIÇÃO
// ============================================================

class PatientFormDialog extends StatefulWidget {
  const PatientFormDialog({
    super.key,
    this.patient,
  });

  final Map<String, dynamic>? patient;

  @override
  State<PatientFormDialog> createState() =>
      _PatientFormDialogState();
}

class _PatientFormDialogState extends State<PatientFormDialog> {
  final _key = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _birth;
  late final TextEditingController _phone;
  late final TextEditingController _cpf;
  late final TextEditingController _email;
  late final TextEditingController _guardian;
  late final TextEditingController _guardianAge;
  late final TextEditingController _guardianBirth;
  late final TextEditingController _guardianRelationship;
  late final TextEditingController _guardianProfession;
  late final TextEditingController _street;
  late final TextEditingController _neighborhood;

  String _sex = 'N';
  String _status = 'active';

  bool _noCpf = false;
  bool _selfGuardian = true;
  bool _saving = false;

  bool get _editing => widget.patient != null;

  @override
  void initState() {
    super.initState();

    final p = widget.patient ?? {};

    _name = TextEditingController(
      text: p['full_name']?.toString() ?? '',
    );

    _birth = TextEditingController(
      text: p['birth_date']?.toString() ?? '',
    );

    _phone = TextEditingController(
      text: p['phone']?.toString() ?? '',
    );

    _cpf = TextEditingController(
      text: p['cpf']?.toString() ?? '',
    );

    _email = TextEditingController(
      text: p['email']?.toString() ?? '',
    );

    _guardian = TextEditingController(
      text: p['guardian_name']?.toString() ?? '',
    );

    _guardianAge = TextEditingController(
      text: p['guardian_age']?.toString() ?? '',
    );

    _guardianBirth = TextEditingController(
      text: p['guardian_birth_date']?.toString() ?? '',
    );

    _guardianRelationship = TextEditingController(
      text: p['guardian_relationship']?.toString() ?? '',
    );

    _guardianProfession = TextEditingController(
      text: p['guardian_profession']?.toString() ?? '',
    );

    _street = TextEditingController(
      text: p['street']?.toString() ?? '',
    );

    _neighborhood = TextEditingController(
      text: p['neighborhood']?.toString() ?? '',
    );

    _sex = p['sex']?.toString() ?? 'N';
    _status = p['status']?.toString() ?? 'active';

    _noCpf = p['no_cpf'] == true;
    _selfGuardian = p['self_guardian'] != false;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _birth,
      _phone,
      _cpf,
      _email,
      _guardian,
      _guardianAge,
      _guardianBirth,
      _guardianRelationship,
      _guardianProfession,
      _street,
      _neighborhood,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_key.currentState!.validate()) return;

    setState(() => _saving = true);

    final body = <String, dynamic>{
      'full_name': _name.text.trim(),
      'birth_date': _birth.text.trim().isEmpty
          ? null
          : _birth.text.trim(),
      'sex': _sex,

      'cpf': _noCpf ? '' : _cpf.text.trim(),
      'no_cpf': _noCpf,

      'phone': _phone.text.trim(),
      'email': _email.text.trim(),

      'self_guardian': _selfGuardian,

      'guardian_name': _selfGuardian
          ? ''
          : _guardian.text.trim(),

      'guardian_age': _selfGuardian ||
              _guardianAge.text.trim().isEmpty
          ? null
          : int.tryParse(_guardianAge.text.trim()),

      'guardian_birth_date': _selfGuardian ||
              _guardianBirth.text.trim().isEmpty
          ? null
          : _guardianBirth.text.trim(),

      'guardian_relationship': _selfGuardian
          ? ''
          : _guardianRelationship.text.trim(),

      'guardian_profession': _selfGuardian
          ? ''
          : _guardianProfession.text.trim(),

      'street': _street.text.trim(),
      'neighborhood': _neighborhood.text.trim(),
      'status': _status,
    };

    try {
      if (_editing) {
        await ApiClient.patch(
          'patients/${widget.patient!['id']}/',
          body,
        );
      } else {
        await ApiClient.post('patients/', body);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);

    final dialogWidth = screen.width < 600
        ? screen.width * 0.94
        : 520.0;

    final maxContentHeight = screen.height * 0.62;

    return AlertDialog(
      backgroundColor: ClinicTheme.surface,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 20,
      ),
      title: Text(
        _editing ? 'Editar paciente' : 'Novo paciente',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
        ),
      ),

      content: SizedBox(
        width: dialogWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxContentHeight,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _key,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(
                    controller: _name,
                    label: 'Nome completo *',
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Informe o nome do paciente.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  _field(
                    controller: _birth,
                    label: 'Data de nascimento',
                    hint: 'AAAA-MM-DD',
                    keyboardType: TextInputType.datetime,
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _sex,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Sexo',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'N',
                        child: Text('Não informado'),
                      ),
                      DropdownMenuItem(
                        value: 'F',
                        child: Text('Feminino'),
                      ),
                      DropdownMenuItem(
                        value: 'M',
                        child: Text('Masculino'),
                      ),
                      DropdownMenuItem(
                        value: 'O',
                        child: Text('Outro'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _sex = value ?? 'N';
                            });
                          },
                  ),

                  const SizedBox(height: 12),

                  _field(
                    controller: _phone,
                    label: 'Telefone',
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 8),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: _noCpf,
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _noCpf = value ?? false;
                              if (_noCpf) {
                                _cpf.clear();
                              }
                            });
                          },
                    title: const Text(
                      'Paciente não possui CPF',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),

                  if (!_noCpf) ...[
                    _field(
                      controller: _cpf,
                      label: 'CPF',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                  ],

                  _field(
                    controller: _email,
                    label: 'E-mail',
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 8),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: _selfGuardian,
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _selfGuardian = value ?? true;
                            });
                          },
                    title: const Text(
                      'O próprio paciente é responsável',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),

                  if (!_selfGuardian) ...[
                    _field(
                      controller: _guardian,
                      label: 'Nome do responsável',
                    ),

                    const SizedBox(height: 12),

                    _field(
                      controller: _guardianAge,
                      label: 'Idade do responsável',
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 12),

                    _field(
                      controller: _guardianBirth,
                      label: 'Nascimento do responsável',
                      hint: 'AAAA-MM-DD',
                      keyboardType: TextInputType.datetime,
                    ),

                    const SizedBox(height: 12),

                    _field(
                      controller: _guardianRelationship,
                      label: 'Grau de parentesco',
                    ),

                    const SizedBox(height: 12),

                    _field(
                      controller: _guardianProfession,
                      label: 'Profissão do responsável',
                    ),

                    const SizedBox(height: 12),
                  ],

                  const Divider(height: 24),

                  _field(
                    controller: _street,
                    label: 'Rua e número',
                  ),

                  const SizedBox(height: 12),

                  _field(
                    controller: _neighborhood,
                    label: 'Bairro',
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Situação do paciente',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'active',
                        child: Text('Ativo'),
                      ),
                      DropdownMenuItem(
                        value: 'inactive',
                        child: Text('Desativado'),
                      ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _status = value ?? 'active';
                            });
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}
