import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:espaco_mente_corpo_app/src/services/api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ApiException preserves its readable message', () {
    final error = ApiException('Falha demonstrativa');
    expect(error.toString(), 'Falha demonstrativa');
  });

  test('demonstração local autentica e carrega pacientes fictícios', () async {
    SharedPreferences.setMockInitialValues({});
    await ApiClient.initialize();
    await ApiClient.login('Amanda', 'Clinica000');

    final user = await ApiClient.get('me/');
    final patients = await ApiClient.get('patients/');

    expect(user['name'], 'Amanda');
    expect(user['is_admin'], isTrue);
    expect(patients, isA<List>());
    expect((patients as List).length, 3);
  });
}
