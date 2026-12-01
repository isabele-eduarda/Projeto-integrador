# Documentação Técnica

## 1. Arquitetura e Organização das Pastas
O projeto **Espaço Mente e Corpo** está organizado em três grandes frentes dentro de `Projeto-integrador-main/`:

- `Docs/`: Documentação geral (`README.md`, `Arquitetura.md`, `Descricao-Textual.md`, `Relatório TCP IP...`), registros de decisão (`adr/adr0001.md`, `adr/adr0002.md`), diagramas (`modelos/`) e plano de testes (`testes/plano_testes.md`).
- `espaco_mente_corpo_flutter/app_flutter/`: Aplicação cliente multiplataforma em Flutter.
  - `lib/main.dart`: Ponto de entrada da aplicação.
  - `lib/src/clinic_app.dart` e `lib/src/theme.dart`: Configuração do app e tema visual.
  - `lib/src/screens/`: Telas da aplicação (`login_screen.dart`, `home_shell.dart`, `dashboard_screen.dart`, `appointments_screen.dart`, `patients_screen.dart`, `consultations_screen.dart`, `clinical_records_screen.dart`, `more_screen.dart`).
  - `lib/src/services/api_client.dart`: Comunicação HTTP e integração com a API do backend.
  - `lib/src/widgets/common.dart`: Componentes visuais reutilizáveis.
  - `android/`, `ios/`, `linux/`, `macos/`, `windows/`, `web/`: Configurações específicas por plataforma.
  - `test/widget_test.dart`: Testes automatizados do Flutter.
- `espaco_mente_corpo_flutter/backend_django_api/`: Backend em Django.
  - `clinic/`: Configurações globais do projeto (`settings.py`, `urls.py`, `wsgi.py`, `asgi.py`).
  - `core/`: Domínio principal (`models.py`, `views.py`, `api.py`, `forms.py`, `services.py`, `signals.py`, `admin.py`, comandos em `management/commands/seed_clinic.py`, templates HTML e arquivos estáticos).

## 2. Classes e Modelos de Dados
### **Backend (`core/models.py`):**

#### ProfessionalProfile (Perfil profissional)

- Finalidade: Estende o usuário do sistema com papéis, permissões e informações públicas/clínicas do profissional.

- Campos principais: user (OneToOneField -> AUTH_USER_MODEL, CASCADE), role (basic / admin, padrão basic), is_professional (BooleanField, padrão True), specialty (ForeignKey -> Specialty, SET_NULL, opcional), registration (CharField), public_bio (TextField), show_on_site (BooleanField, padrão False), can_access_records (BooleanField, padrão False), created_at.

- Propriedade: is_admin (retorna True se user.is_superuser ou role == "admin").

#### Specialty (Especialidade)

- Finalidade: Catálogo de especialidades ou serviços oferecidos pela clínica.

- Campos principais: name (CharField, unique=True), description (CharField), active (BooleanField, padrão True), public_on_site (BooleanField, padrão True).

#### Patient (Paciente)

- Finalidade: Cadastro de pacientes, dados de contato/endereço, status e informações de responsável legal.

- Campos principais: full_name, birth_date, sex (F, M, O, N — padrão N), cpf, no_cpf (BooleanField), phone, email, self_guardian (BooleanField, padrão True), guardian_name, guardian_age, guardian_birth_date, guardian_relationship, guardian_profession, street, neighborhood, status (active / inactive, padrão active), notes, created_by (ForeignKey -> AUTH_USER_MODEL, SET_NULL), created_at, updated_at.

- Propriedades: age (calcula a idade atual a partir de birth_date e timezone.localdate()) e guardian_display (retorna full_name se self_guardian for verdadeiro, senão guardian_name).

### Room (Sala)

- Finalidade: Cadastro de salas físicas/atendimento e seu estado de ativação.

- Campos principais: name (CharField, unique=True), active (BooleanField, padrão True).

#### ProfessionalAvailability (Disponibilidade profissional)

- Finalidade: Regras recorrentes de agenda/disponibilidade semanal por profissional, faixa de horário, modalidade e sala.

- Campos principais: professional (ForeignKey -> AUTH_USER_MODEL, CASCADE), weekday (0 a 6, Segunda a Domingo), start_time, end_time, modality (presencial, online, domicilio — padrão presencial), room (ForeignKey -> Room, SET_NULL, opcional), active (BooleanField, padrão True).

#### Appointment (Consulta)

- Finalidade: Representa o agendamento e o ciclo de vida da consulta clínica.

- Campos principais: patient (ForeignKey -> Patient, PROTECT), professional (ForeignKey -> AUTH_USER_MODEL, PROTECT), specialty (ForeignKey -> Specialty, PROTECT), appointment_date, start_time, end_time (opcional), modality (presencial, online, domicilio — padrão presencial), room (ForeignKey -> Room, SET_NULL, opcional), status (scheduled, confirmed, waiting, completed, cancelled, no_show — padrão scheduled), observation, cancellation_reason, cancelled_by (ForeignKey -> AUTH_USER_MODEL, SET_NULL), cancelled_at, created_by (ForeignKey -> AUTH_USER_MODEL, SET_NULL), created_at, updated_at.

#### AttendanceTemplate (Modelo de declaração)

- Finalidade: Modelos reutilizáveis de texto para emissão de declarações de comparecimento/atendimento, com controle de ativação e exclusão lógica (is_deleted).

- Campos principais: name, body, active (BooleanField, padrão True), is_deleted (BooleanField, padrão False), updated_at.

#### AttendanceDeclaration (Declaração emitida)

- Finalidade: Registra declarações emitidas a partir de uma consulta e um modelo, armazenando snapshots imutáveis dos dados no momento da emissão.

- Campos principais: appointment (ForeignKey -> Appointment, PROTECT), template (ForeignKey -> AttendanceTemplate, PROTECT), patient_name_snapshot, date_snapshot, start_snapshot, end_snapshot (opcional), body_snapshot, issued_by (ForeignKey -> AUTH_USER_MODEL, SET_NULL), issued_at.

#### ClinicalRecord (Registro clínico)

- Finalidade: Prontuário / evolução clínica vinculada ao paciente, ao profissional responsável e opcionalmente a uma consulta.

- Campos principais: patient (ForeignKey -> Patient, PROTECT), professional (ForeignKey -> AUTH_USER_MODEL, PROTECT), appointment (ForeignKey -> Appointment, SET_NULL, opcional), content, created_at, updated_at.

#### AuditEvent (Registro de auditoria)

- Finalidade: Trilha de auditoria para ações realizadas no sistema.

- Campos principais: user (ForeignKey -> AUTH_USER_MODEL, SET_NULL, opcional), action, object_type, object_id (opcional), summary, created_at.

### **Camada de API e Formulários (`core/api.py`, `core/forms.py`):** 
#### Camada de API REST (`core/api.py`)
A API expõe os recursos utilizados pelo aplicativo Flutter sob autenticação (`IsAuthenticated`), com controle de perfil via `is_clinic_admin` (`IsClinicAdmin`) e `has_clinical_access` (`HasClinicalAccess`):

- **Perfil e Painel:** `MeAPIView` (dados e permissões do usuário logado), `DashboardAPIView` (indicadores do dia e próximas consultas não canceladas) e `AdminOverviewAPIView` (métricas administrativas e últimos 10 eventos de `AuditEvent`, restrito a administradores).
- **Cadastros de Apoio:** `SpecialtyViewSet`, `RoomViewSet` e `ProfessionalViewSet` (somente leitura, filtrando registros ativos/profissionais habilitados).
- **Pacientes:** `PatientViewSet` (`GET`, `POST`, `PUT`, `PATCH`) com busca por `search` e filtro por `status`, preenchendo `created_by` e registrando auditoria via `log_event`.
- **Consultas:** `AppointmentViewSet` (`GET`, `POST`, `PUT`, `PATCH`, além de `cancel` e `complete`), aplicando duração padrão de 50 minutos quando `end_time` é omitido, checando conflitos com `appointment_conflict`, exigindo `reason` e confirmação `"CANCELAR"` no cancelamento e registrando eventos de auditoria.
- **Disponibilidade e Prontuários:** `AvailabilityViewSet` (somente leitura) e `ClinicalRecordViewSet` (`GET`, `POST`, protegido por `HasClinicalAccess`), restringindo dados ao profissional logado quando não é administrador.

#### Formulários e Validações Web (`core/forms.py`)
A camada de formulários aplica validações de integridade e filtros de seleção antes da persistência no Django:

- **Pacientes (`PatientForm`):** zera `cpf` quando `no_cpf` é verdadeiro; limpa dados de responsável quando `self_guardian` é verdadeiro ou exige `guardian_name` caso contrário.
- **Agendamentos e Disponibilidades (`AppointmentForm`, `AvailabilityForm`):** filtram profissionais ativos habilitados (`is_professional=True`), especialidades e salas ativas, validam `end_time > start_time` e, em `AvailabilityForm`, restringem usuários não administradores ao próprio perfil profissional.
- **Profissionais (`ProfessionalCreateForm`, `ProfessionalEditForm`):** sincronizam dados de conta (`User`) e perfil clínico/administrativo (`ProfessionalProfile`), incluindo nível de acesso, permissão de prontuários (`can_access_records`), recebimento de agendamentos (`is_professional`) e exibição pública (`show_on_site`).
- **Cadastros e Prontuários (`AttendanceTemplateForm`, `SpecialtyForm`, `RoomForm`, `ClinicalRecordForm`):** estruturam os campos de modelos de declaração, especialidades, salas e registros clínicos (filtrando pacientes ativos em `ClinicalRecordForm`).

### **Frontend Flutter (`lib/src/services/api_client.dart`)
#### Camada de Dados do Aplicativo Flutter (`lib/src/services/api_client.dart`)
A camada de acesso a dados do Flutter concentra-se em `ApiClient` e `ApiException`:

- **Modo de Operação e Persistência:** `ApiClient` está configurado com `isDemoMode = true` (`DEMONSTRAÇÃO LOCAL`), sem chamadas HTTP externas; os dados são mantidos em memória e persistidos localmente via `SharedPreferences` nas chaves `clinic_demo_patients_v1`, `clinic_demo_appointments_v1`, `clinic_demo_records_v1` e `clinic_demo_audit_v1`, com carga inicial automática em `_seedDemoData()`.
- **Sessão e Perfis Demonstrativos:** `login()` e `logout()` controlam `_currentUser` em memória (perfis de demonstração para `Amanda` como administradora com acesso a prontuários e `Paula` como perfil básico sem acesso a prontuários), aplicando bloqueios (`statusCode: 403`) em `clinical-records/` e `admin/overview/`.
- **Rotas e Regras Implementadas:**
  - `get`: `me/`, `dashboard/`, `appointments/` (filtro por `date`), `patients/` (filtros por `status` e `search`), `professionals/`, `specialties/`, `rooms/`, `clinical-records/` e `admin/overview/`.
  - `post`: `patients/`, `appointments/` (com checagem local de conflito no mesmo dia/horário e `duration_minutes: 50`), `appointments/<id>/complete`, `appointments/<id>/cancel` (exigindo `confirmation == 'CANCELAR'` e `reason` preenchido) e `clinical-records/`.
  - `patch`: atualização de `patients/<id>/` com recálculo de `age`.
- **Evolução para Integração Remota:** Ao conectar o Flutter ao backend Django (`core/api.py`), deve-se substituir a simulação local e as credenciais fixas pela integração HTTP autenticada e alinhar filtros e validações com a API REST.
- 
## 3. Estrutura do Banco de Dados
- ### **Modelagem e Migrações:** 
#### Derivada dos modelos em `core/models.py` e das migrações do Django (aplicadas via `python manage.py migrate`).
- ### **Dados Iniciais / Seed:**
#### Carga Inicial / Seed de Dados (`core/management/commands/seed_clinic.py`)
O comando de gerenciamento `seed_clinic` popula os registros iniciais necessários para o funcionamento do sistema de forma idempotente (`get_or_create`):

- **Especialidades (`Specialty`):** cadastra as 10 especialidades padrão (*Fisioterapia*, *Estética*, *Psicologia*, *Clínico*, *Nutrição*, *Fonoaudiologia*, *Psicopedagogia*, *Neuropsicopedagogia*, *Pneumologista* e *Saúde do Adolescente*) com `public_on_site=True` e `active=True`.
- **Modelo de Declaração (`AttendanceTemplate`):** cria o modelo `"Declaração padrão de comparecimento"` (`active=True`, `is_deleted=False`) com os marcadores `{{ paciente }}`, `{{ clinica }}`, `{{ endereco }}`, `{{ data }}`, `{{ hora_inicio }}`, `{{ hora_fim }}` e `{{ servico }}`.
- **Execução:** rodar após `python manage.py migrate` via `python manage.py seed_clinic` (verificando o caminho de importação do módulo `core.models` conforme o diretório de execução).

- ### **Integridade e Auditoria:** 
- #### Sinais e Sincronização de Perfil (`core/signals.py`)
O sinal `post_save` conectado a `User` (`ensure_professional_profile`) garante a consistência automática entre o usuário e seu `ProfessionalProfile`:

- **Criação de usuário:** cria o `ProfessionalProfile` via `get_or_create`, atribuindo perfil administrativo (`ROLE_ADMIN`) e acesso a prontuários (`can_access_records=True`) para superusuários (com `is_professional=False` por padrão), ou perfil básico (`ROLE_BASIC`) e `is_professional=True` para usuários comuns.
- **Atualização de superusuário:** caso um usuário existente marcado como `is_superuser` não possua `role == ROLE_ADMIN` no perfil, promove automaticamente `role` para `ROLE_ADMIN` (`update_fields=["role"]`).

## 4. Instalação do Flutter e Dependências

### Flutter localmente
1. Acesse `espaco_mente_corpo_flutter/app_flutter/README.md`
2. Leia as intruções de instalação para rodar o projeto

### Backend (Django / Python)
1. Acesse `espaco_mente_corpo_flutter/backend_django_api/FLUTTER_API.md`.
2. Leia as intruções de instalação para rodar o projeto