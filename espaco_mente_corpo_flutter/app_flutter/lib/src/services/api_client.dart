import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Repositório local para a apresentação acadêmica.
/// Não realiza nenhuma chamada HTTP e não depende do PythonAnywhere.
/// Os dados demonstrativos são armazenados no dispositivo/navegador.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static const bool isDemoMode = true;
  static const String modeLabel = 'DEMONSTRAÇÃO LOCAL';

  static const _patientsKey = 'clinic_demo_patients_v1';
  static const _appointmentsKey = 'clinic_demo_appointments_v1';
  static const _recordsKey = 'clinic_demo_records_v1';
  static const _auditKey = 'clinic_demo_audit_v1';

  static SharedPreferences? _preferences;
  static bool _initialized = false;
  static Map<String, dynamic>? _currentUser;

  static List<Map<String, dynamic>> _patients = [];
  static List<Map<String, dynamic>> _appointments = [];
  static List<Map<String, dynamic>> _clinicalRecords = [];
  static List<Map<String, dynamic>> _audit = [];

  static final List<Map<String, dynamic>> _professionals = [
    {
      'id': 1,
      'name': 'Dra. Fernanda Oliveira',
      'specialty': 'Psicologia',
      'is_active': true,
    },
    {
      'id': 2,
      'name': 'Dr. Rafael Martins',
      'specialty': 'Fisioterapia',
      'is_active': true,
    },
    {
      'id': 3,
      'name': 'Dra. Camila Souza',
      'specialty': 'Nutrição',
      'is_active': true,
    },
  ];

  static final List<Map<String, dynamic>> _specialties = [
    {'id': 1, 'name': 'Psicologia'},
    {'id': 2, 'name': 'Fisioterapia'},
    {'id': 3, 'name': 'Nutrição'},
    {'id': 4, 'name': 'Fonoaudiologia'},
    {'id': 5, 'name': 'Psicopedagogia'},
  ];

  static final List<Map<String, dynamic>> _rooms = [
    {'id': 1, 'name': 'Sala 01'},
    {'id': 2, 'name': 'Sala 02'},
    {'id': 3, 'name': 'Sala 03'},
    {'id': 4, 'name': 'Sala 04'},
  ];

  static bool get hasToken => _currentUser != null;

  /// Carrega os dados salvos localmente. Na primeira execução, cria exemplos.
  static Future<void> initialize() async {
    if (_initialized) return;

    _preferences = await SharedPreferences.getInstance();
    try {
      final patientsJson = _preferences!.getString(_patientsKey);
      final appointmentsJson = _preferences!.getString(_appointmentsKey);
      final recordsJson = _preferences!.getString(_recordsKey);
      final auditJson = _preferences!.getString(_auditKey);

      if (patientsJson == null || appointmentsJson == null || recordsJson == null || auditJson == null) {
        _seedDemoData();
        await _persist();
      } else {
        _patients = _decodeList(patientsJson);
        _appointments = _decodeList(appointmentsJson);
        _clinicalRecords = _decodeList(recordsJson);
        _audit = _decodeList(auditJson);
        if (_patients.isEmpty) {
          _seedDemoData();
          await _persist();
        }
      }
    } catch (_) {
      _seedDemoData();
      await _persist();
    }

    _initialized = true;
  }

  static List<Map<String, dynamic>> _decodeList(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> _persist() async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.setString(_patientsKey, jsonEncode(_patients));
    await prefs.setString(_appointmentsKey, jsonEncode(_appointments));
    await prefs.setString(_recordsKey, jsonEncode(_clinicalRecords));
    await prefs.setString(_auditKey, jsonEncode(_audit));
  }

  static void _seedDemoData() {
    final today = _dateOnly(DateTime.now());

    _patients = [
      {
        'id': 1,
        'full_name': 'Mariana Costa',
        'birth_date': '1991-02-14',
        'age': _age('1991-02-14'),
        'sex': 'F',
        'phone': '(81) 99999-1001',
        'cpf': '',
        'no_cpf': true,
        'email': 'mariana.exemplo@email.test',
        'self_guardian': true,
        'guardian_name': '',
        'guardian_age': null,
        'guardian_birth_date': null,
        'guardian_relationship': '',
        'guardian_profession': '',
        'street': 'Rua das Flores, 120',
        'neighborhood': 'Boa Viagem',
        'status': 'active',
      },
      {
        'id': 2,
        'full_name': 'Lucas Almeida',
        'birth_date': '2015-07-09',
        'age': _age('2015-07-09'),
        'sex': 'M',
        'phone': '(81) 99999-1002',
        'cpf': '',
        'no_cpf': true,
        'email': '',
        'self_guardian': false,
        'guardian_name': 'Patrícia Almeida',
        'guardian_age': 38,
        'guardian_birth_date': '1988-03-12',
        'guardian_relationship': 'Mãe',
        'guardian_profession': 'Professora',
        'street': 'Avenida Central, 45',
        'neighborhood': 'Jardim São Paulo',
        'status': 'active',
      },
      {
        'id': 3,
        'full_name': 'Beatriz Martins',
        'birth_date': '1985-10-30',
        'age': _age('1985-10-30'),
        'sex': 'F',
        'phone': '(81) 99999-1003',
        'cpf': '',
        'no_cpf': true,
        'email': 'beatriz.exemplo@email.test',
        'self_guardian': true,
        'guardian_name': '',
        'guardian_age': null,
        'guardian_birth_date': null,
        'guardian_relationship': '',
        'guardian_profession': '',
        'street': 'Rua do Sol, 88',
        'neighborhood': 'Ipsep',
        'status': 'inactive',
      },
    ];

    _appointments = [
      _appointmentSeed(
        id: 1,
        patientId: 1,
        professionalId: 1,
        specialtyId: 1,
        roomId: 1,
        date: today,
        time: '09:00:00',
        status: 'completed',
        modality: 'presencial',
      ),
      _appointmentSeed(
        id: 2,
        patientId: 2,
        professionalId: 2,
        specialtyId: 2,
        roomId: 2,
        date: today,
        time: '10:30:00',
        status: 'scheduled',
        modality: 'presencial',
      ),
      _appointmentSeed(
        id: 3,
        patientId: 3,
        professionalId: 3,
        specialtyId: 3,
        roomId: null,
        date: today,
        time: '14:00:00',
        status: 'confirmed',
        modality: 'online',
      ),
    ];

    _clinicalRecords = [
      {
        'id': 1,
        'patient': 1,
        'patient_name': 'Mariana Costa',
        'professional_name': 'Dra. Fernanda Oliveira',
        'content': 'Registro fictício para demonstração acadêmica. Este texto não representa informação clínica real.',
        'created_at': 'Registro de demonstração',
      },
    ];

    _audit = [
      {
        'id': 1,
        'action': 'Inicialização',
        'summary': 'Base de demonstração local preparada',
        'created_at': _nowLabel(),
      },
    ];
  }

  static Map<String, dynamic> _appointmentSeed({
    required int id,
    required int patientId,
    required int professionalId,
    required int specialtyId,
    required int? roomId,
    required String date,
    required String time,
    required String status,
    required String modality,
  }) {
    final patient = _patients.firstWhere((p) => p['id'] == patientId);
    final professional = _professionals.firstWhere((p) => p['id'] == professionalId);
    final specialty = _specialties.firstWhere((s) => s['id'] == specialtyId);
    final room = roomId == null
        ? null
        : _rooms.firstWhere((r) => r['id'] == roomId);
    return {
      'id': id,
      'patient': patientId,
      'patient_name': patient['full_name'],
      'professional': professionalId,
      'professional_name': professional['name'],
      'specialty': specialtyId,
      'specialty_name': specialty['name'],
      'room': roomId,
      'room_name': room?['name'] ?? '',
      'appointment_date': date,
      'start_time': time,
      'modality': modality,
      'status': status,
      'duration_minutes': 50,
    };
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _nowLabel() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  static int? _age(dynamic birthDate) {
    if (birthDate == null || birthDate.toString().isEmpty) return null;
    final date = DateTime.tryParse(birthDate.toString());
    if (date == null) return null;
    final today = DateTime.now();
    var value = today.year - date.year;
    if (today.month < date.month || (today.month == date.month && today.day < date.day)) {
      value--;
    }
    return value < 0 ? null : value;
  }

  static void _addAudit(String action, String summary) {
    _audit.insert(0, {
      'id': _audit.isEmpty ? 1 : (_audit.first['id'] as int) + 1,
      'action': action,
      'summary': summary,
      'created_at': _nowLabel(),
    });
    if (_audit.length > 50) _audit = _audit.take(50).toList();
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    await initialize();
    final normalized = username.trim().toLowerCase();

    if (normalized == 'amanda' && password == 'Clinica000') {
      _currentUser = {
        'id': 1,
        'username': 'Amanda',
        'name': 'Amanda',
        'specialty': 'Administradora da clínica',
        'role': 'admin',
        'is_admin': true,
        'can_access_records': true,
      };
    } else if (normalized == 'paula' && password == 'demo123') {
      _currentUser = {
        'id': 2,
        'username': 'Paula',
        'name': 'Paula',
        'specialty': 'Psicologia',
        'role': 'basic',
        'is_admin': false,
        'can_access_records': false,
      };
    } else {
      throw ApiException('Acesso demonstrativo: confira o usuário e a senha informados.');
    }

    return {'access': 'local-demo', 'refresh': 'local-demo'};
  }

  static Future<void> logout() async {
    _currentUser = null;
  }

  static Future<dynamic> get(String path) async {
    await initialize();
    final uri = Uri.parse('demo://local/${path.startsWith('/') ? path.substring(1) : path}');
    final route = uri.path.replaceFirst(RegExp(r'^/'), '');

    if (route == 'me/') {
      if (_currentUser == null) throw ApiException('Entre novamente para continuar.');
      return Map<String, dynamic>.from(_currentUser!);
    }

    if (route == 'dashboard/') {
      final today = _dateOnly(DateTime.now());
      final todayItems = _appointments
          .where((a) => a['appointment_date'] == today)
          .toList()
        ..sort((a, b) => a['start_time'].toString().compareTo(b['start_time'].toString()));
      return {
        'patients_total': _patients.length,
        'patients_active': _patients.where((p) => p['status'] == 'active').length,
        'appointments_today': todayItems.length,
        'appointments_pending': _appointments
            .where((a) => ['scheduled', 'confirmed', 'waiting'].contains(a['status']))
            .length,
        'appointments': todayItems,
      };
    }

    if (route == 'appointments/') {
      final date = uri.queryParameters['date'];
      final values = _appointments
          .where((a) => date == null || a['appointment_date'] == date)
          .toList()
        ..sort((a, b) {
          final dateCompare = a['appointment_date'].toString().compareTo(b['appointment_date'].toString());
          return dateCompare != 0
              ? dateCompare
              : a['start_time'].toString().compareTo(b['start_time'].toString());
        });
      return values.map((a) => Map<String, dynamic>.from(a)).toList();
    }

    if (route == 'patients/') {
      final status = uri.queryParameters['status'];
      final search = (uri.queryParameters['search'] ?? '').toLowerCase();
      final values = _patients.where((p) {
        final matchesStatus = status == null || p['status'] == status;
        final matchesSearch = search.isEmpty ||
            p['full_name'].toString().toLowerCase().contains(search) ||
            (p['guardian_name'] ?? '').toString().toLowerCase().contains(search) ||
            (p['phone'] ?? '').toString().toLowerCase().contains(search);
        return matchesStatus && matchesSearch;
      }).toList()
        ..sort((a, b) => a['full_name'].toString().compareTo(b['full_name'].toString()));
      return values.map((p) => Map<String, dynamic>.from(p)).toList();
    }

    if (route == 'professionals/') {
      return _professionals.map((p) => Map<String, dynamic>.from(p)).toList();
    }
    if (route == 'specialties/') {
      return _specialties.map((p) => Map<String, dynamic>.from(p)).toList();
    }
    if (route == 'rooms/') {
      return _rooms.map((p) => Map<String, dynamic>.from(p)).toList();
    }
    if (route == 'clinical-records/') {
      if (_currentUser?['can_access_records'] != true) {
        throw ApiException('Seu perfil não possui autorização para acessar prontuários.', statusCode: 403);
      }
      return _clinicalRecords.map((r) => Map<String, dynamic>.from(r)).toList();
    }
    if (route == 'admin/overview/') {
      if (_currentUser?['is_admin'] != true) {
        throw ApiException('Área disponível apenas para administradores.', statusCode: 403);
      }
      return {
        'professionals': _professionals.length,
        'specialties': _specialties.length,
        'rooms': _rooms.length,
        'active_patients': _patients.where((p) => p['status'] == 'active').length,
        'recent_audit': _audit.take(5).map((e) => Map<String, dynamic>.from(e)).toList(),
      };
    }

    throw ApiException('Recurso demonstrativo não encontrado: $route');
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    await initialize();
    final normalized = path.startsWith('/') ? path.substring(1) : path;

    if (normalized == 'patients/') {
      final id = _patients.isEmpty ? 1 : _patients.map((p) => p['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
      final patient = <String, dynamic>{
        ...body,
        'id': id,
        'age': _age(body['birth_date']),
        'status': body['status'] ?? 'active',
      };
      _patients.add(patient);
      _addAudit('Paciente cadastrado', patient['full_name'].toString());
      await _persist();
      return Map<String, dynamic>.from(patient);
    }

    if (normalized == 'appointments/') {
      final patientId = body['patient'];
      final professionalId = body['professional'];
      final specialtyId = body['specialty'];
      final patient = _findById(_patients, patientId, 'Paciente');
      final professional = _findById(_professionals, professionalId, 'Profissional');
      final specialty = _findById(_specialties, specialtyId, 'Especialidade');
      final roomId = body['room'];
      final room = roomId == null ? null : _findById(_rooms, roomId, 'Sala');
      final date = body['appointment_date']?.toString() ?? _dateOnly(DateTime.now());
      final time = body['start_time']?.toString() ?? '09:00:00';

      final conflict = _appointments.any((a) =>
          a['appointment_date'] == date &&
          a['start_time'] == time &&
          !['cancelled', 'no_show'].contains(a['status']) &&
          (a['professional'] == professionalId ||
              a['patient'] == patientId ||
              (roomId != null && a['room'] == roomId)));
      if (conflict) {
        throw ApiException('Já existe um agendamento conflitante nesse horário. Escolha outro horário.');
      }

      final id = _appointments.isEmpty ? 1 : _appointments.map((a) => a['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
      final appointment = <String, dynamic>{
        'id': id,
        'patient': patientId,
        'patient_name': patient['full_name'],
        'professional': professionalId,
        'professional_name': professional['name'],
        'specialty': specialtyId,
        'specialty_name': specialty['name'],
        'room': roomId,
        'room_name': room?['name'] ?? '',
        'appointment_date': date,
        'start_time': time,
        'modality': body['modality'] ?? 'presencial',
        'status': 'scheduled',
        'duration_minutes': 50,
      };
      _appointments.add(appointment);
      _addAudit('Agendamento criado', '${patient['full_name']} · $date $time');
      await _persist();
      return Map<String, dynamic>.from(appointment);
    }

    final actionMatch = RegExp(r'^appointments/(\d+)/(complete|cancel)/$').firstMatch(normalized);
    if (actionMatch != null) {
      final id = int.parse(actionMatch.group(1)!);
      final action = actionMatch.group(2)!;
      final appointment = _findById(_appointments, id, 'Agendamento');
      if (['completed', 'cancelled', 'no_show'].contains(appointment['status'])) {
        throw ApiException('Este agendamento já possui uma situação final.');
      }
      if (action == 'complete') {
        appointment['status'] = 'completed';
        _addAudit('Consulta realizada', appointment['patient_name'].toString());
      } else {
        if (body['confirmation']?.toString() != 'CANCELAR') {
          throw ApiException('Digite CANCELAR para confirmar a operação.');
        }
        if ((body['reason'] ?? '').toString().trim().isEmpty) {
          throw ApiException('Informe o motivo do cancelamento.');
        }
        appointment['status'] = 'cancelled';
        appointment['cancellation_reason'] = body['reason'].toString();
        _addAudit('Agendamento cancelado', '${appointment['patient_name']} · ${body['reason']}');
      }
      await _persist();
      return Map<String, dynamic>.from(appointment);
    }

    if (normalized == 'clinical-records/') {
      if (_currentUser?['can_access_records'] != true) {
        throw ApiException('Seu perfil não possui autorização para criar prontuários.', statusCode: 403);
      }
      final patient = _findById(_patients, body['patient'], 'Paciente');
      final id = _clinicalRecords.isEmpty ? 1 : _clinicalRecords.map((r) => r['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
      final record = {
        'id': id,
        'patient': patient['id'],
        'patient_name': patient['full_name'],
        'professional_name': _currentUser?['name'] ?? 'Profissional',
        'content': body['content']?.toString() ?? '',
        'created_at': _nowLabel(),
      };
      _clinicalRecords.insert(0, record);
      _addAudit('Registro clínico criado', patient['full_name'].toString());
      await _persist();
      return Map<String, dynamic>.from(record);
    }

    throw ApiException('Ação demonstrativa não encontrada: $normalized');
  }

  static Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    await initialize();
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    final patientMatch = RegExp(r'^patients/(\d+)/$').firstMatch(normalized);
    if (patientMatch == null) throw ApiException('Edição demonstrativa não encontrada: $normalized');

    final id = int.parse(patientMatch.group(1)!);
    final patient = _findById(_patients, id, 'Paciente');
    patient.addAll(body);
    patient['age'] = _age(patient['birth_date']);
    _addAudit('Cadastro de paciente atualizado', patient['full_name'].toString());
    await _persist();
    return Map<String, dynamic>.from(patient);
  }

  static Map<String, dynamic> _findById(
    List<Map<String, dynamic>> values,
    dynamic id,
    String label,
  ) {
    final numericId = id is int ? id : int.tryParse(id?.toString() ?? '');
    for (final value in values) {
      if (value['id'] == numericId) return value;
    }
    throw ApiException('$label não encontrado.');
  }
}
