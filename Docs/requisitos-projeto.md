# Especificação de Requisitos — Sistema de Gestão e Agendamento Espaço Mente e Corpo

- **Projeto Integrador (PI) — Engenharia e Qualidade de Software**
- **Versão:** 2.0 — revisão de requisitos e alinhamento com a implementação
- **Data da revisão:** 30/11/2026
- **Status do documento:** versão de trabalho para validação da equipe e da clínica
- **Documento anterior:** `Docs/requisitos-projeto.md` (versão 1.0, 23/09/2026)

> **Nota de rastreabilidade:** esta revisão preserva a visão, os stakeholders, as histórias e os requisitos da primeira versão, mas atualiza o escopo com as decisões posteriores da equipe e com a inspeção do pacote Django v2 usado como referência na publicação. Os estados de implementação descritos abaixo se referem a esse snapshot do código (`clinic/` e `core/`), e não substituem uma conferência final da branch que será entregue no GitHub. Um requisito marcado como implementado ainda precisa ter sua evidência de teste anexada antes de ser considerado validado.

---

## 1. Identificação do projeto e da equipe

- **Nome do projeto:** Espaço Mente e Corpo — Sistema de Gestão e Agendamento da Clínica Integrada.
- **Instituição/turma:** preencher conforme a identificação oficial da disciplina.
- **Repositório GitHub:** inserir a URL definitiva do repositório da equipe.
- **Versão do produto considerada nesta especificação:** sistema web Django v2; aplicativo Flutter mantido como demonstração acadêmica independente.

### 1.1 Integrantes

- Clécio Almeida
- Isabele Eduarda Barbosa Macedo
- Adrian Victor
- Iuri Allexander Barreto
- João Braga Salgado
- Juliane Andrade da Silva

> A equipe deve confirmar a grafia oficial dos nomes e completar a turma e a instituição antes da entrega.

### 1.2 Visão do problema

A clínica Espaço Mente e Corpo utiliza ou utilizava registros físicos, planilhas extensas e processos descentralizados para controlar pacientes, profissionais e agendamentos. Esse cenário dificulta localizar informações, manter cadastros consistentes, visualizar a disponibilidade dos profissionais e acompanhar o histórico de atendimentos. A recepção e os profissionais são os principais usuários operacionais afetados, enquanto a administração necessita de informações confiáveis para acompanhar a operação.

A versão inicial do levantamento estabeleceu como metas reduzir em 30% o tempo de atendimento da recepção e em 60% o retrabalho relacionado a cadastros e organização de agendamentos. Essas metas permanecem como **objetivos a medir**, não como resultados já comprovados. Para demonstrá-las, a equipe deverá definir uma linha de base, medir amostras antes/depois e documentar método, período e quantidade de observações.

### 1.3 Objetivo geral

Desenvolver e documentar um sistema web para apoiar a gestão operacional da clínica, centralizando o cadastro administrativo de pacientes, a gestão de profissionais, a organização da agenda, o controle de disponibilidade, o histórico de consultas, a emissão de declarações de comparecimento e o controle de acesso às informações clínicas.

### 1.4 Objetivos específicos

1. Centralizar o cadastro e a pesquisa de pacientes.
2. Permitir que a equipe autorizada visualize e organize os agendamentos.
3. Manter agendas gerais e individuais e cadastrar disponibilidades semanais.
4. Reduzir conflitos de horário de profissionais, pacientes e salas.
5. Registrar cancelamentos e manter o histórico das consultas.
6. Administrar contas individuais e perfis de acesso.
7. Restringir o acesso aos prontuários a pessoas autorizadas.
8. Gerar declarações de comparecimento a partir de atendimentos realizados.
9. Disponibilizar uma página institucional com informações da clínica e contato por WhatsApp.
10. Manter registros de auditoria das principais operações administrativas e operacionais.

### 1.5 Descrição resumida da solução e circulação dos dados

O produto oficial é uma aplicação web desenvolvida em Python com Django, utilizando templates HTML, CSS e JavaScript, autenticação baseada em sessão do Django e persistência em banco SQLite na configuração analisada. A aplicação é hospedada no PythonAnywhere. O profissional acessa o endereço HTTPS pelo navegador; o navegador envia uma requisição ao servidor; as views e formulários Django validam e processam a operação; o ORM consulta ou atualiza o SQLite; e o servidor devolve uma página ou resposta ao navegador.

O código Django analisado não contém uma API REST/JSON para o aplicativo Flutter. O Flutter foi definido separadamente como protótipo demonstrativo acadêmico, com dados fictícios e funcionamento local/offline, sem sincronização com o banco da clínica. O botão de WhatsApp do site é um link externo (`wa.me`), não uma integração por API do WhatsApp.

---

## 2. Stakeholders e atores

### 2.1 Mapa de stakeholders

| ID | Stakeholder | Tipo | Necessidade/interesse | Influência | Participação no sistema atual |
|---|---|---|---|---|---|
| SH-01 | Recepcionista | Usuário operacional | Localizar/cadastrar pacientes, consultar dados administrativos e organizar agendamentos | Média | Usuário autenticado com perfil Básico ou Administrador |
| SH-02 | Profissionais da saúde | Usuário operacional | Consultar agenda, visualizar dados necessários ao atendimento e registrar informações clínicas quando autorizados | Média | Conta individual; acesso a prontuários depende de autorização específica |
| SH-03 | Paciente | Beneficiário/cliente | Solicitar informações e atendimento, receber orientação sobre contato e horários | Baixa | Não possui conta nem área de autoagendamento na versão atual; contato público é direcionado ao WhatsApp |
| SH-04 | Proprietária/direção da clínica | Patrocinador/gestor | Administrar operação, equipe, especialidades, salas e documentos institucionais | Alta | Perfil Administrador |
| SH-05 | Suporte/administrador do sistema | Operação técnica | Apoiar contas, permissões e manutenção | Média | Administração pelo sistema e, para manutenção técnica, ferramentas Django/infraestrutura |
| SH-06 | Responsável por conformidade/jurídico | Conformidade | Orientar tratamento de dados pessoais e dados pessoais sensíveis | Alta | Stakeholder consultivo; não possui módulo jurídico específico |

### 2.2 Atores do sistema

- **Visitante do site público:** consulta informações institucionais, especialidades e profissionais publicados e utiliza o link de contato.
- **Usuário Básico:** acessa Recepção, Agenda (incluindo disponibilidade conforme seu escopo), Consultas e Pacientes. Não gerencia usuários nem áreas administrativas. O acesso a prontuários não é concedido por padrão; exige autorização específica.
- **Administrador:** gerencia profissionais, perfis, permissões, modelos de declaração, especialidades, salas e auditoria, além das áreas operacionais.
- **Profissional autorizado a prontuários:** usuário com permissão `can_access_records`; pode acessar o módulo clínico conforme as regras de autorização.
- **Paciente:** não é ator autenticado na versão web atual; não possui portal ou autoagendamento.

### 2.3 Técnicas de elicitação

A versão inicial registra entrevista com stakeholders como técnica utilizada. A equipe deve manter evidências da elicitação que realmente ocorreu (data, participantes, pauta, ata ou resumo validado). A referência visual de agenda/planilha enviada pela clínica também foi utilizada para identificar campos e fluxos, mas as regras definitivas de duração, salas e disponibilidade ainda precisam de validação da clínica.

### 2.4 Conflitos, decisões e pendências de validação

A versão inicial declara não terem ocorrido conflitos entre stakeholders. Na revisão, ficam registradas as seguintes decisões que precisam ser confirmadas pela clínica:

1. Se todas as especialidades usam a mesma grade semanal ou se cada uma possui horários/regras próprios.
2. Se as salas são compartilhadas entre todas as especialidades e quais salas devem existir (a referência visual sugeria salas numeradas, mas a quantidade/nomenclatura final não foi confirmada).
3. Qual é a duração padrão de cada modalidade/especialidade e se há intervalos entre atendimentos.
4. Como registrar endereço/detalhes do atendimento domiciliar e dados do atendimento online.
5. Qual é o texto institucional definitivo da declaração de comparecimento e quais dados devem constar nela.
6. Qual é o endereço institucional completo e definitivo a publicar no site.
7. Se o paciente terá autoagendamento ou se todos os agendamentos continuarão sendo feitos pela equipe.
8. Se serão necessárias notificações/lembretes de consultas e por qual canal.

---

## 3. Escopo do produto

### 3.1 Incluído no escopo da versão web atual

- Site público institucional com apresentação da clínica, especialidades, profissionais publicados e contato.
- Login individual de profissionais/colaboradores.
- Perfis Básico e Administrador.
- Recepção com pesquisa de pacientes por nome ou responsável.
- Cadastro, edição e desativação de pacientes.
- Listagem de pacientes, indicadores total/ativos/desativados e exportação CSV.
- Agenda diária geral e individual.
- Cadastro de disponibilidade semanal por profissional, dia, horário, modalidade e sala.
- Agendamento de consulta com paciente, profissional, especialidade/serviço, data, horário, modalidade e sala opcional.
- Verificação de sobreposição de horários para profissional, paciente e sala, considerando os estados ativos de agendamento.
- Cancelamento com motivo, confirmação digitada e preservação do registro.
- Histórico de consultas e marcação de atendimento como realizado.
- Modelos de declaração de comparecimento e emissão/impressão de declarações.
- Prontuário em texto, protegido por permissão específica.
- Administração de profissionais, perfis e permissões.
- Listagem/cadastro de especialidades e salas.
- Registro de eventos de auditoria para operações relevantes.

### 3.2 Fora do escopo ou não disponível na versão atual

- Portal do paciente com conta própria, consulta de prontuário ou autoagendamento público.
- Integração de API REST entre Flutter e Django; o Flutter demonstrativo é independente e local.
- Integração de WhatsApp Business API, envio automático de mensagens ou confirmação automatizada; atualmente há link externo de contato.
- Lembretes automáticos de consultas (previstos para fase futura).
- Upload, anexação ou armazenamento de documentos pessoais, exames, fotos ou arquivos de pacientes. Essa exclusão é intencional e deve ser preservada.
- Financeiro, pagamentos, faturamento, convênios, estoque, folha de pagamento ou gestão contábil.
- Teleconsulta com vídeo embutido ou plataforma de videoconferência.
- Aplicativo Flutter como cliente de produção conectado ao banco real.
- Dashboard mensal com indicadores consolidados — solicitado na especificação inicial, mas não presente no Django v2 analisado; permanece como item a decidir/implementar.
- Remarcação de uma consulta existente por edição — prevista no documento inicial, mas não há fluxo próprio de remarcação no Django v2 analisado.

### 3.3 Aplicativo Flutter demonstrativo

O aplicativo Flutter foi separado do produto web oficial para fins de demonstração acadêmica. O pacote local analisado utiliza `SharedPreferences` para persistir dados demonstrativos no navegador/dispositivo; inclui dados iniciais fictícios de pacientes, profissionais, salas, especialidades, consultas, registros clínicos e auditoria. O cliente local declara modo de demonstração e não realiza chamadas HTTP à API nem ao PythonAnywhere. Os dados não sincronizam com o banco SQLite da clínica. Seu objetivo é demonstrar interface mobile e fluxos de navegação, não substituir nem alterar o sistema Django oficial. A primeira execução ainda exige que as dependências Flutter sejam baixadas; depois disso, o uso demonstrativo pode ocorrer sem internet no Edge/dispositivo, desde que a execução local e as dependências estejam disponíveis.

---

## 4. Arquitetura e tecnologias de referência

### 4.1 Implementação Django analisada

| Elemento | Tecnologia/descrição | Situação observada |
|---|---|---|
| Linguagem do backend | Python | Utilizada |
| Framework web | Django 5.2.x (ambiente publicado reportou 5.2.19) | Utilizado |
| Runtime de referência | Python 3.12 (ambiente publicado reportou 3.12.8) | Utilizado |
| Interface web | Templates Django, HTML, CSS e JavaScript | Utilizada |
| Persistência | SQLite (`db.sqlite3`) via Django ORM | Configuração analisada |
| Autenticação | Autenticação nativa Django baseada em sessão | Utilizada; não é JWT |
| Servidor de aplicação | WSGI no PythonAnywhere | Utilizado na publicação |
| Hospedagem | PythonAnywhere, conta Beginner gratuita na demonstração | Publicado; limites do plano devem ser considerados |
| Comunicação externa | HTTPS no domínio `clecio.pythonanywhere.com` | Endereço publicado e acessado por HTTPS |
| Arquivos estáticos | CSS, imagens e logo servidos pelo mapeamento/staticfiles | Configurados na hospedagem |
| API REST/JSON | Não identificada no código Django v2 analisado | Não implementada nesse snapshot |
| Testes automatizados do app | Não foi identificado `core/tests.py` no pacote analisado | Artefato a criar |

### 4.2 Componentes e responsabilidades do código

- `clinic/settings.py`: configurações gerais, aplicações, middleware, banco, idioma, fuso horário e arquivos estáticos.
- `clinic/urls.py`: rotas web da aplicação.
- `core/models.py`: entidades e relacionamentos persistidos.
- `core/forms.py`: formulários e validações de entrada.
- `core/views.py`: processamento das requisições e controle dos fluxos.
- `core/services.py`: regras de conflito de agendamento, auditoria e geração de texto de declaração.
- `core/signals.py`: criação automática do perfil profissional associado ao usuário.
- `core/templates/core/`: telas HTML.
- `core/static/core/`: CSS e imagem da marca.
- `core/management/commands/seed_clinic.py`: carga inicial de especialidades e modelo de declaração.

### 4.3 Fluxo de dados — exemplo de cadastro

1. Um colaborador abre a página de cadastro no navegador.
2. O navegador envia os dados do formulário ao servidor por HTTPS.
3. O Django recebe a requisição pela rota correspondente.
4. `PatientForm` valida os campos e regras condicionais (por exemplo, CPF opcional e responsável).
5. A view salva o objeto `Patient` por meio do ORM no SQLite.
6. Um evento de auditoria é registrado para o cadastro.
7. O Django redireciona o usuário para a Recepção e apresenta mensagem de sucesso.

### 4.4 Hospedagem e restrições operacionais

A demonstração foi publicada em `https://clecio.pythonanywhere.com/`. O painel da conta gratuita exibido pela equipe indicou 100 segundos de CPU por dia, 512 MB de armazenamento e necessidade de renovação mensal do período de hospedagem mediante acesso ao painel. Esses limites são próprios do plano gratuito observado e não constituem garantia de desempenho ou disponibilidade.

### 4.5 Dados iniciais e informações institucionais

- A carga inicial `seed_clinic` cadastra as especialidades/serviços: Fisioterapia, Estética, Psicologia, Clínico, Nutrição, Fonoaudiologia, Psicopedagogia, Neuropsicopedagogia, Pneumologista e Saúde do Adolescente. A clínica precisa validar a nomenclatura e a lista final.
- O projeto inclui a imagem da logo fornecida para a clínica.
- O número de WhatsApp utilizado no link institucional é (81) 99152-3595.
- O endereço registrado no código é Avenida São Paulo, nº 206 — Jardim São Paulo, Recife/PE. Confirmar complemento, CEP e texto oficial antes de publicação definitiva.
- A referência visual da agenda indicava salas numeradas (incluindo 01 a 04); a quantidade, nomes e compartilhamento entre especialidades ainda precisam confirmação. O sistema permite cadastrar salas, mas o seed não cria automaticamente todas essas salas.

O sistema foi utilizado para demonstração. Antes de operar com dados reais, a equipe e a clínica devem realizar revisão de segurança, permissões, backups, política de privacidade, capacidade da hospedagem e adequação do banco de dados. Não se deve afirmar que o produto está certificado ou plenamente adequado à LGPD apenas por possuir autenticação e HTTPS.

---

## 5. Requisitos funcionais

### 5.1 Convenção de status de implementação

- **Implementado no snapshot:** há modelo, view/form ou fluxo correspondente no código Django v2 analisado.
- **Parcial / requer validação:** existe parte do fluxo, mas há lacuna funcional, de autorização ou de validação.
- **Planejado / não implementado:** consta do levantamento ou de decisões do projeto, mas não foi identificado no código analisado.
- **Fora do escopo atual:** não será fornecido nesta versão, salvo decisão posterior da equipe/clinica.

O status não substitui teste de aceitação. A equipe deve executar os casos de teste e anexar evidências.

### 5.2 Catálogo de requisitos funcionais

| ID | Requisito | Prioridade | Estado no Django v2 analisado |
|---|---|---|---|
| RF-01 | Cadastrar pacientes | Must | Implementado |
| RF-02 | Cadastrar, editar e desativar profissionais/contas | Must | Implementado |
| RF-03 | Consultar a agenda individual do profissional | Must | Parcial — a tela individual restringe por profissional; o escopo das demais telas precisa de revisão |
| RF-04 | Cancelar consulta com justificativa e confirmação | Must | Parcial — fluxo existe; autorização por escopo de profissional precisa revisão |
| RF-05 | Exibir dashboard mensal com consultas realizadas, pacientes ativos e especialidades mais procuradas | Could | Planejado/não implementado |
| RF-06 | Criar agendamento de consulta | Must | Parcial — criação e conflitos implementados; validação obrigatória contra a disponibilidade semanal ainda não ocorre |
| RF-07 | Alterar situação cadastral do paciente (ativo/desativado) | Must | Implementado |
| RF-08 | Administrar contas e perfis de acesso | Must | Implementado |
| RF-09 | Pesquisar paciente por nome ou responsável na Recepção | Must | Implementado |
| RF-10 | Editar cadastro de paciente | Must | Implementado |
| RF-11 | Listar pacientes, exibir totais/ativos/desativados e exportar CSV | Should | Implementado |
| RF-12 | Cadastrar e alternar disponibilidades semanais por profissional | Should | Parcial — regras são cadastradas; a grade é referência visual e não bloqueia sozinha agendamentos fora da disponibilidade |
| RF-13 | Consultar agenda geral por dia e filtros e agenda individual | Must | Parcial — filtros/telas existem; escopo de visualização de usuário Básico precisa revisão de autorização |
| RF-14 | Consultar histórico de consultas por paciente/responsável, período e status | Should | Parcial — filtros existem; a consulta atualmente não restringe todos os resultados ao profissional autenticado |
| RF-15 | Registrar/atualizar o estado da consulta | Must | Parcial — modelo contempla estados; a interface própria permite marcar como realizada, mas não oferece todos os fluxos de transição |
| RF-16 | Criar, editar, ativar/desativar e excluir logicamente modelos de declaração | Should | Implementado |
| RF-17 | Emitir e imprimir declaração após atendimento realizado | Should | Implementado |
| RF-18 | Registrar informações clínicas em prontuário com permissão específica | Must | Parcial — existe controle de entrada `can_access_records`; escopo de dados e autoria precisa de revisão de segurança |
| RF-19 | Exibir site institucional, especialidades, profissionais publicados e contato | Should | Implementado |
| RF-20 | Cadastrar e consultar especialidades e salas | Should | Parcial — cadastro/listagem existem; edição e desativação completas pela interface própria não foram identificadas |
| RF-21 | Registrar eventos de auditoria de operações relevantes | Should | Parcial — há registros para ações selecionadas; a cobertura não é integral |
| RF-22 | Remarcar uma consulta existente, preservando histórico da alteração | Should | Planejado/não implementado como fluxo próprio |
| RF-23 | Permitir que o paciente realize autoagendamento pelo site | Could | Fora do escopo atual; o site orienta contato pelo WhatsApp |
| RF-24 | Enviar lembretes/confirmar consultas automaticamente por WhatsApp | Could | Fase futura; não existe integração com WhatsApp Business API |

### 5.3 Requisitos detalhados e critérios de aceitação

#### RF-01 — Cadastrar pacientes

**Descrição:** o sistema deve permitir que usuário autenticado registre um paciente com dados administrativos, sem anexar documentos pessoais.

**Campos previstos no modelo atual:** nome completo; data de nascimento; sexo; CPF opcional ou indicação de que não possui CPF; telefone; e-mail; identificação do próprio paciente como responsável ou dados do responsável (nome, idade, data de nascimento, parentesco e profissão); rua e número; bairro; situação (ativo/desativado); observações administrativas.

**Regras complementares:** a idade é calculada a partir da data de nascimento, não digitada como campo independente. Ao marcar “não possui CPF”, o CPF deve ser esvaziado. Ao indicar que o próprio paciente é responsável, os campos do responsável devem ser esvaziados/ignorados. O sistema não deve solicitar renda, estado civil, escolaridade, indicação, histórico clínico em formulário cadastral ou anexos de documentos nesta versão.

**Critérios de aceitação:**
- Dado que um usuário autenticado abre o cadastro, quando informa os campos obrigatórios e salva, então o paciente é persistido e uma mensagem de sucesso é exibida.
- Quando o usuário marca que não possui CPF, então o campo CPF é salvo vazio.
- Quando o usuário marca que o próprio paciente é responsável, então os dados do responsável não são exigidos nem mantidos.
- Quando a data de nascimento está informada, então a idade exibida é calculada considerando mês e dia atuais.
- Depois de salvar um novo paciente, o sistema retorna à Recepção.

**Observação de validação:** no modelo analisado, nome é obrigatório, mas nascimento, telefone, sexo informado, CPF e e-mail têm permissões de ausência/default. A clínica deve confirmar quais campos devem ser obrigatórios; não alterar a especificação para obrigatório sem decisão formal.

#### RF-02 — Gerenciar profissionais e contas

**Descrição:** somente Administrador pode criar e editar contas individuais de profissionais/colaboradores, definir nível Básico/Administrador, especialidade, registro profissional, capacidade de receber agendamentos, exibição no site e permissão de prontuário.

**Critérios de aceitação:**
- Usuário não administrador não acessa a administração de profissionais.
- Administrador cria conta com usuário, senha e dados de identificação.
- Administrador seleciona papel e permissões adicionais.
- Administrador pode desativar a conta sem apagar o histórico relacionado.
- Conta inativa não deve autenticar nem receber novos agendamentos.

#### RF-03 — Consultar agenda individual

**Descrição:** profissional deve conseguir visualizar os agendamentos da data selecionada vinculados a si, com horário, paciente, serviço/especialidade, sala, modalidade e estado.

**Critérios de aceitação:**
- Ao selecionar a visualização individual, usuário Básico vê somente sua própria agenda.
- Administrador pode escolher um profissional ou consultar o conjunto da clínica.
- A data deve ser exibida com dia da semana e data no padrão brasileiro.
- A consulta deve respeitar os filtros selecionados sem revelar agendas que o usuário não tem autorização para consultar.

#### RF-04 — Cancelar consulta

**Descrição:** usuário autorizado deve cancelar agendamento ainda ativo por tela de confirmação específica.

**Critérios de aceitação:**
- A tela apresenta paciente, data, horário e profissional.
- O motivo é obrigatório e pode receber detalhe complementar.
- A confirmação exige a digitação de `CANCELAR`.
- O sistema altera o estado para Cancelada, registra usuário e data/hora do cancelamento e mantém o agendamento no histórico.
- Não permite cancelar novamente uma consulta já cancelada, realizada ou marcada como não comparecimento.
- O acesso à ação deve ser limitado por perfil e escopo autorizado; essa validação precisa ser revisada no código atual.

#### RF-05 — Dashboard mensal (pendente)

**Descrição:** oferecer ao Administrador indicadores mensais de quantidade de consultas realizadas, pacientes ativos e serviços/especialidades mais procurados.

**Critérios de aceitação propostos:**
- Administrador seleciona mês/período.
- O sistema apresenta total de consultas realizadas, total de pacientes ativos no critério definido e distribuição por especialidade/serviço.
- Os indicadores permitem identificar o período e a regra de contagem.
- Usuário Básico não acessa indicadores administrativos que não lhe foram autorizados.

**Estado:** o Django v2 possui totais de pacientes na tela Pacientes, mas não foi identificado dashboard mensal consolidado. Requer decisão de prioridade e implementação.

#### RF-06 — Criar agendamento

**Descrição:** usuário autenticado deve criar consulta para paciente ativo, profissional ativo que possa receber agendamentos, especialidade/serviço, data, horário inicial/final, modalidade e sala opcional.

**Critérios de aceitação:**
- O formulário permite selecionar paciente existente e profissional ativo.
- A origem pela Recepção pode preencher previamente o paciente selecionado.
- A modalidade pode ser Presencial, Online ou Domicílio.
- O horário final, quando informado, deve ser posterior ao inicial.
- Quando o horário final não é informado, o código atual aplica duração técnica padrão de 50 minutos; essa duração precisa ser confirmada formalmente pela clínica.
- Ao salvar, o agendamento aparece na agenda e no histórico.
- O agendamento deve respeitar a disponibilidade semanal validada da clínica; essa última validação ainda não está implementada no código analisado.

#### RF-07 — Alterar situação do paciente

**Descrição:** usuário autorizado deve alterar a situação cadastral entre Ativo e Desativado, sem excluir fisicamente o histórico.

**Critérios de aceitação:**
- Paciente desativado continua consultável no histórico/lista, mas não aparece como opção para novo agendamento.
- Paciente ativo pode ser selecionado no agendamento.

#### RF-08 — Administrar contas e perfis

**Descrição:** Administrador cria e mantém contas individuais e controla perfis e permissões.

**Perfis definidos:**
- Básico: Recepção, Agenda, Consultas e Pacientes; disponibilidade dentro da área de Agenda conforme escopo individual. Não gerencia contas, profissionais ou Administração. Prontuários apenas com autorização explícita.
- Administrador: acesso às áreas operacionais e administrativas, gestão de profissionais, permissões, modelos de declaração, especialidades, salas e auditoria. O acesso administrativo ao prontuário é permitido pelo código atual.

**Critérios de aceitação:**
- Login exige credenciais individuais.
- Usuário Básico não acessa funções administrativas por URL direta.
- Usuário sem `can_access_records` não acessa prontuários.
- Administrador pode conceder ou retirar autorização de prontuários.
- A checagem de permissões precisa ocorrer no servidor, não apenas por ocultação de menus.

#### RF-09 — Pesquisar paciente na Recepção

**Descrição:** permitir pesquisa por nome do paciente ou nome do responsável.

**Critérios de aceitação:**
- A pesquisa aceita correspondência parcial.
- O resultado apresenta nome, idade quando disponível, sexo e situação.
- Deve existir acesso à edição e opção de iniciar agendamento com paciente previamente selecionado.

#### RF-10 — Editar cadastro de paciente

**Descrição:** usuário autenticado autorizado pode abrir cadastro existente, atualizar dados administrativos e salvar.

**Critérios de aceitação:**
- O formulário carrega dados atuais.
- As validações de CPF/responsável continuam aplicadas.
- O sistema retorna à Recepção após salvar e exibe confirmação.
- A ação gera registro de auditoria.

#### RF-11 — Listagem, indicadores e exportação CSV

**Descrição:** apresentar listagem pesquisável, contagens de total/ativos/desativados e exportação dos registros filtrados em CSV.

**Critérios de aceitação:**
- Os contadores correspondem aos registros armazenados.
- A exportação usa os filtros de pesquisa aplicados.
- O arquivo contém cabeçalhos compreensíveis e codificação compatível com planilhas.
- O acesso à exportação deve ser autorizado e auditável conforme política da clínica.

#### RF-12 — Gerenciar disponibilidade semanal

**Descrição:** cadastrar janelas recorrentes por profissional, dia da semana, início, fim, modalidade e sala opcional; permitir ativar/desativar a regra.

**Critérios de aceitação:**
- O horário final deve ser posterior ao inicial.
- Usuário Básico gerencia somente a própria disponibilidade; Administrador pode gerenciar a equipe.
- A agenda pode mostrar intervalos ocupados e livres derivados das regras e consultas.
- Antes de considerar a disponibilidade como bloqueio efetivo de agendamento, o sistema deve validar que a consulta está dentro de uma janela ativa. Essa validação está pendente no código analisado.

#### RF-13 — Agenda geral e filtros

**Descrição:** Administrador consulta ocupação geral da clínica; usuários Básicos consultam apenas o escopo autorizado. Filtros previstos: data, profissional, estado e busca por paciente/responsável.

**Critérios de aceitação:**
- A agenda identifica a data e o dia da semana.
- Cada consulta apresenta horário, paciente, profissional, especialidade/serviço, sala, modalidade e estado.
- Administrador pode selecionar profissional ou visualizar todos.
- Usuário Básico não deve obter dados de agendas alheias por URL ou filtro não autorizado.

#### RF-14 — Histórico de consultas

**Descrição:** consultar consultas agendadas, confirmadas, aguardando, realizadas, canceladas e não comparecimentos, com filtros de paciente/responsável, período e estado.

**Critérios de aceitação:**
- Os filtros podem ser combinados.
- Consultas canceladas e não comparecimentos permanecem no histórico.
- O escopo dos resultados respeita as permissões de usuário definidas pela clínica.

#### RF-15 — Atualizar estado da consulta

**Estados previstos no modelo:** Agendada, Confirmada, Aguardando, Realizada, Cancelada e Não compareceu.

**Critérios de aceitação:**
- O sistema mantém o estado atual da consulta.
- Consulta pode ser marcada como Realizada por ação autorizada.
- A declaração de comparecimento somente fica disponível após o estado Realizada.
- As transições válidas entre os demais estados precisam ser definidas e disponibilizadas em interface própria; no código analisado, os estados existem no modelo, mas a tela oferece principalmente a ação de marcar como realizada.

#### RF-16 — Gerenciar modelos de declaração

**Descrição:** Administrador cria, edita, ativa/desativa e exclui logicamente modelos de declaração.

**Critérios de aceitação:**
- Somente Administrador altera modelos.
- Modelo desativado ou excluído logicamente não aparece para nova emissão.
- Declarações já emitidas permanecem disponíveis com o texto original.

#### RF-17 — Emitir e imprimir declaração de comparecimento

**Descrição:** usuário autorizado emite declaração vinculada a consulta realizada.

**Critérios de aceitação:**
- Não é possível emitir declaração para consulta ainda não realizada.
- O texto substitui os marcadores: `{{ paciente }}`, `{{ data }}`, `{{ dia_semana }}`, `{{ hora_inicio }}`, `{{ hora_fim }}`, `{{ profissional }}`, `{{ servico }}`, `{{ clinica }}` e `{{ endereco }}`.
- A declaração salva cópia do nome do paciente, data, horários e corpo do documento para preservar a versão emitida.
- A declaração pode ser visualizada e impressa.
- A declaração não deve conter diagnóstico ou conteúdo de prontuário.

#### RF-18 — Prontuário/registro clínico

**Descrição:** permitir criar e consultar registros clínicos em texto, vinculados a paciente e profissional, com consulta opcional associada.

**Critérios de aceitação:**
- Apenas Administrador ou usuário com autorização explícita `can_access_records` pode entrar no módulo.
- O sistema registra autor, paciente, conteúdo e datas de criação/atualização.
- A visualização deve respeitar o escopo de autorização definido pela clínica e pela função profissional.
- Não existe upload/anexo de arquivos nesta versão.
- A política de quais profissionais podem consultar registros de outros profissionais/pacientes deve ser validada antes do uso real.

#### RF-19 — Site institucional público

**Descrição:** apresentar a clínica, informações institucionais, especialidades/serviços ativos publicados, profissionais ativos autorizados para exibição e meio de contato.

**Critérios de aceitação:**
- A página exibe marca/logo e apresentação da clínica.
- Especialidades e profissionais são carregados dos cadastros marcados para publicação.
- O link de WhatsApp abre conversa externa no número informado pela clínica: (81) 99152-3595 (`https://wa.me/5581991523595`).
- O endereço mostrado atualmente é Avenida São Paulo, nº 206 — Jardim São Paulo, Recife/PE; a clínica deve confirmar o endereço completo antes de manter/publicar.
- A página não realiza autoagendamento; direciona ao contato.

#### RF-20 — Gerenciar especialidades e salas

**Descrição:** Administrador cadastra e consulta especialidades/serviços e salas. Os modelos possuem atributos de situação ativa; especialidades também podem ser marcadas para exibição pública.

**Critérios de aceitação:**
- Especialidades têm nome, descrição, situação ativa e opção de exibição pública.
- Salas têm nome e situação ativa.
- Registros inativos não devem estar disponíveis para novos agendamentos.
- A interface própria atual permite listar/cadastrar; edição e desativação completas devem ser implementadas/testadas ou feitas por ferramenta administrativa controlada, conforme decisão da equipe.

#### RF-21 — Auditoria

**Descrição:** registrar ações relevantes de criação/alteração/cancelamento/emissão e ações administrativas, identificando usuário, tipo de objeto, identificador, resumo e data/hora.

**Critérios de aceitação:**
- As ações incluídas na política de auditoria geram evento.
- O evento identifica usuário e objeto quando aplicável.
- A consulta à auditoria é restrita ao Administrador.
- A equipe deve documentar quais ações são auditadas; o código atual registra eventos selecionados, não todas as leituras/consultas.

#### RF-22 — Remarcar consulta (pendente)

**Descrição:** permitir alterar data/horário/profissional de uma consulta existente com validação de conflitos e registro da alteração, sem apagar o histórico anterior.

**Estado:** não foi identificado fluxo de edição/remarcação no Django v2 analisado. O fluxo atual permite cancelar e criar outro agendamento, mas isso não deve ser descrito como remarcação implementada.

#### RF-23 — Autoagendamento público pelo paciente (fora do escopo atual)

**Descrição original:** permitir que o paciente solicite/agende um horário sem intermediação da recepção.

**Estado:** não disponível. O paciente é stakeholder externo, mas não possui conta, portal ou agendamento público. O site encaminha ao WhatsApp. A inclusão depende de decisão da clínica e de análise de autenticação, validação de identidade e proteção de dados.

#### RF-24 — Lembretes automáticos (fase futura)

**Descrição:** enviar lembretes/confirmar consultas por canal autorizado, possivelmente WhatsApp.

**Estado:** fase futura, sem integração automática implementada. O link `wa.me` atual apenas abre canal externo e não comprova envio automático.

---

## 6. Requisitos não funcionais e qualidade — referência ISO/IEC 25010

Os requisitos abaixo descrevem metas de qualidade. Alguns são características já apoiadas pelo código; outros são metas ainda não medidas. A referência à ISO/IEC 25010 é uma associação às características de qualidade, não declaração de certificação ou conformidade integral.

| ID | Característica de qualidade | Requisito | Critério/métrica de aceitação | Estado |
|---|---|---|---|---|
| RNF-01 | Segurança — controle de acesso | Toda funcionalidade interna deve exigir autenticação; áreas administrativas e prontuários devem validar permissões no servidor. | Testes negativos por perfil devem receber acesso negado e não revelar dados. | Parcial; há decorators, mas o escopo de agenda/consultas/cancelamento/prontuário precisa revisão |
| RNF-02 | Segurança — autenticação | Cada colaborador deve possuir conta individual; senhas devem ser armazenadas pelo mecanismo seguro do Django, não em texto puro. | Verificar login individual e armazenamento hash; testar conta desativada. | Implementado pelo framework; testar configuração real |
| RNF-03 | Segurança — comunicação | A comunicação externa com o site deve utilizar HTTPS. | Acesso ao domínio com HTTPS e certificado válido; verificar redirecionamento HTTP→HTTPS e configuração do host. | HTTPS observado; política de redirecionamento deve ser confirmada |
| RNF-04 | Segurança — proteção de sessão/formulários | Aplicar proteção CSRF nas operações de formulário e cookies de sessão protegidos. | Verificar middleware CSRF, cookies e respostas a POST sem token. | Middleware/flags HTTPOnly identificados; hardening completo pendente |
| RNF-05 | Segurança e privacidade | Minimizar dados coletados, não armazenar anexos de documentos e restringir dados clínicos aos usuários autorizados. | Revisão de formulários, banco, views e testes de permissão. | Parcial; não há anexos, mas política e autorização exigem revisão |
| RNF-06 | Eficiência de desempenho | Meta inicial: pelo menos 95% das consultas de agenda respondendo em até 2 segundos com até 50 usuários simultâneos. | Teste de carga documentado, com ambiente, amostra, mediana e p95. | Não medido; meta herdada da versão inicial, precisa ser validada com a hospedagem |
| RNF-07 | Confiabilidade/disponibilidade | Meta inicial proposta de disponibilidade mensal de 99%. A versão antiga também cita 99,5% entre 07h e 19h. | Definir uma única meta, fonte de medição, período, manutenção e responsável. | Pendente: metas antigas são conflitantes e plano gratuito não oferece SLA comprovado |
| RNF-08 | Usabilidade | O fluxo de agendamento deve minimizar navegação e apresentar rótulos, mensagens e validações compreensíveis. A versão inicial propôs “até 3 cliques”. | Definir quais ações contam como clique; medir com usuários da recepção; entrada de dados não deve ser confundida com navegação. | Parcial/não medido; meta de três cliques precisa ser operacionalizada |
| RNF-09 | Usabilidade/acessibilidade | Páginas devem ser legíveis e utilizáveis em resoluções comuns de computador e celular. | Testes de responsividade nos tamanhos definidos e verificação de contraste/foco/labels. | Precisa de testes documentados |
| RNF-10 | Confiabilidade/integridade | O sistema deve preservar pacientes, agendamentos, cancelamentos e declarações após nova sessão/reinicialização do servidor. | Teste de persistência e restauração a partir de backup. | Persistência SQLite implementada; backup/restauração não comprovados |
| RNF-11 | Manutenibilidade | Código deve manter separação entre modelos, formulários, views, serviços, templates e arquivos estáticos. | Revisão estrutural; documentação de instalação; análise estática e testes automatizados. | Estrutura modular identificada; testes automatizados do app ainda precisam ser criados |
| RNF-12 | Portabilidade | A aplicação deve poder ser instalada em ambiente compatível com Python 3.12 e Django 5.2.x, com dependências documentadas. | Instalação limpa a partir do repositório e execução de `manage.py check`/testes. | Testado no ambiente Windows e PythonAnywhere reportado; validar clone limpo |
| RNF-13 | Compatibilidade | A interface web deve funcionar nos navegadores definidos pela equipe e nas versões suportadas. | Matriz de navegadores e testes manuais. | Pendente de matriz/evidência |
| RNF-14 | Auditabilidade | Operações críticas devem ser rastreáveis por usuário, objeto, ação e horário. | Lista de eventos esperados versus eventos persistidos; teste de consulta restrita ao Administrador. | Parcial |
| RNF-15 | Eficiência de armazenamento | Banco, arquivos estáticos e logs devem ser monitorados e mantidos dentro da capacidade do plano de hospedagem. | Registrar consumo de disco e limites de CPU/armazenamento. | Monitoramento manual pelo painel; rotina de alerta não identificada |
| RNF-16 | Localização | Interface, datas e horários devem utilizar português do Brasil e fuso horário de Recife. | Conferir `LANGUAGE_CODE`, `TIME_ZONE` e apresentação de data/dia da semana. | Implementado na configuração analisada |

### 6.1 Conflitos e decisões pendentes sobre NFR

1. **Disponibilidade:** a versão 1.0 estabelece 99% mensal; uma melhoria de história cita 99,5% no horário comercial. A equipe e o patrocinador devem selecionar uma meta única. Não apresentar nenhuma delas como disponibilidade já alcançada.
2. **Desempenho:** a meta de 95% das consultas em até 2 segundos para 50 usuários simultâneos precisa de teste de carga. O plano gratuito do PythonAnywhere mostrado à equipe possui limite diário de CPU e armazenamento, portanto a meta não é garantida pela infraestrutura atual.
3. **Usabilidade:** “agendamento em até três cliques” deve ser definido como quantidade de ações de navegação, sem contar digitação de campos, ou substituído por uma métrica validável.
4. **LGPD:** o requisito de domínio não significa que o software esteja automaticamente em conformidade. É necessário definir base legal, aviso de privacidade, retenção, exercício de direitos, gestão de incidentes e responsáveis com apoio da clínica/jurídico.

---

## 7. Requisitos de domínio, regras de negócio e restrições

### 7.1 Requisitos de domínio

| ID | Requisito de domínio |
|---|---|
| RD-01 | O tratamento de dados pessoais deve observar a legislação aplicável, incluindo a LGPD, com orientação da clínica e responsável jurídico. |
| RD-02 | Informações clínicas são dados pessoais sensíveis e devem ter acesso mais restrito que os dados administrativos de cadastro. |
| RD-03 | A declaração de comparecimento deve comprovar presença e horário, sem expor diagnóstico ou conteúdo clínico. |
| RD-04 | A clínica define especialidades, profissionais, salas, duração, modalidade e regras de agenda; a equipe de desenvolvimento não deve inventar regras operacionais. |
| RD-05 | O cadastro deve coletar apenas os dados administrativos necessários ao funcionamento acordado. |

### 7.2 Regras de negócio

| ID | Regra |
|---|---|
| RN-01 | A idade do paciente é calculada pela data de nascimento quando esta estiver preenchida. |
| RN-02 | CPF é opcional; a opção “não possui CPF” mantém o campo vazio. |
| RN-03 | O paciente pode ser seu próprio responsável; nesse caso os campos de responsável não são exigidos. |
| RN-04 | Paciente desativado permanece no histórico, mas não deve ser selecionável para novo agendamento. |
| RN-05 | Somente profissional/usuário ativo e marcado como apto a receber agendamentos pode ser selecionado. |
| RN-06 | O horário final, quando informado, deve ser posterior ao horário inicial. |
| RN-07 | Se o horário final não for informado, o código analisado calcula 50 minutos; a clínica deve confirmar ou alterar essa duração antes de adotar como regra oficial. |
| RN-08 | Agendamentos nos estados Agendada, Confirmada e Aguardando são considerados ocupantes para verificação de conflito. |
| RN-09 | Não pode haver sobreposição para o mesmo profissional, paciente ou sala em agendamentos ativos. |
| RN-10 | Consultas Canceladas, Realizadas ou Não compareceu não devem bloquear novo horário pelo mecanismo atual de conflito. |
| RN-11 | A disponibilidade semanal é cadastrada por dia, horário, modalidade e sala. |
| RN-12 | A visualização dos intervalos livres na agenda é uma referência calculada a partir das regras e agendamentos; na implementação atual, não é uma validação obrigatória no salvamento. |
| RN-13 | Usuário Básico pode selecionar qualquer profissional ativo ao criar agendamento, conforme decisão já alinhada; seu perfil limita módulos administrativos, não a escolha do profissional. |
| RN-14 | Cancelamento exige motivo e confirmação digitada `CANCELAR`; usuário, data/hora e motivo são preservados. |
| RN-15 | Consulta Cancelada, Realizada ou Não compareceu não pode ser cancelada novamente pelo fluxo atual. |
| RN-16 | A declaração de comparecimento somente pode ser emitida para consulta marcada como Realizada. |
| RN-17 | A declaração emitida guarda uma cópia do texto e dos dados essenciais para preservar o conteúdo mesmo após alteração/inativação do modelo. |
| RN-18 | Modelo de declaração excluído é desativado e marcado logicamente; não se apagam declarações já emitidas. |
| RN-19 | Administrador gerencia usuários e áreas administrativas; usuário Básico não deve fazê-lo. |
| RN-20 | O acesso a prontuários depende de permissão específica; o menu oculto não substitui a validação no servidor. |
| RN-21 | Não são anexados nem armazenados documentos pessoais, exames ou arquivos do paciente. |
| RN-22 | O site público utiliza dados de especialidades/profissionais marcados para exibição; o endereço e conteúdo institucional devem ser confirmados pela clínica. |
| RN-23 | O link de WhatsApp abre um serviço externo; não representa envio automático nem integração via API. |
| RN-24 | Flutter demonstrativo utiliza dados fictícios e não compartilha banco de dados com o Django oficial. |

### 7.3 Restrições técnicas e operacionais

- Backend oficial: Python 3.12.x e Django 5.2.x no ambiente de referência.
- Persistência atual: SQLite. A escolha de banco para produção de longo prazo deve ser revisada conforme volume, concorrência, backup e política de hospedagem.
- Hospedagem de demonstração: PythonAnywhere, plano gratuito com limitações de CPU, armazenamento e renovação periódica.
- O projeto não deve versionar `db.sqlite3`, segredos, credenciais, arquivos de ambiente ou dados pessoais reais.
- A migração `core/migrations/0001_initial.py` foi gerada durante a preparação da hospedagem quando o ZIP não continha a migração inicial. A equipe deve verificar se o arquivo de migração foi incluído e versionado no repositório. Novos ambientes devem executar `migrate`; não devem depender de gerar migração manualmente no servidor.
- O repositório deve conter o código Django que corresponde à versão publicada. A branch `main` mostrada à equipe exibia `Docs/` e `espaco_mente_corpo_flutter/`, sem mostrar `clinic/`, `core/` e `manage.py` na raiz visível. É necessário confirmar em qual branch/pasta está o backend e consolidar o código-fonte no local definido para a entrega.
- A aplicação Flutter é demonstrativa e não deve ser descrita como cliente API integrado enquanto continuar offline.
- Não inserir dados reais de pacientes no aplicativo Flutter de demonstração.

---

## 8. Histórias de usuário

As histórias abaixo atualizam as histórias da versão inicial, mantendo o foco nos papéis realmente disponíveis no produto.

| ID | História | Requisitos relacionados | Prioridade |
|---|---|---|---|
| US-01 | Como recepcionista, quero cadastrar paciente com dados administrativos necessários para iniciar seu atendimento e permitir o agendamento. | RF-01 | Must |
| US-02 | Como recepcionista, quero localizar paciente por nome ou responsável e abrir seu cadastro para evitar duplicidade de busca e retrabalho. | RF-09, RF-10 | Must |
| US-03 | Como profissional, quero consultar minha agenda por dia para organizar minha rotina de atendimentos. | RF-03, RF-13 | Must |
| US-04 | Como usuário autorizado, quero agendar atendimento para paciente, profissional, data, horário, modalidade e sala para organizar a operação da clínica. | RF-06 | Must |
| US-05 | Como usuário autorizado, quero cancelar consulta com justificativa para manter a agenda correta e preservar histórico. | RF-04 | Must |
| US-06 | Como colaborador, quero consultar o histórico de consultas com filtros para acompanhar o andamento dos atendimentos. | RF-14, RF-15 | Should |
| US-07 | Como Administrador, quero criar e desativar contas e definir perfis/permissões para controlar o acesso. | RF-02, RF-08 | Must |
| US-08 | Como Administrador, quero autorizar individualmente o acesso ao prontuário para proteger informações clínicas. | RF-18 | Must |
| US-09 | Como Administrador, quero manter modelos de declaração para padronizar documentos emitidos pela clínica. | RF-16 | Should |
| US-10 | Como usuário autorizado, quero emitir declaração após atendimento realizado para comprovar comparecimento. | RF-17 | Should |
| US-11 | Como profissional/Administrador, quero cadastrar disponibilidades recorrentes para organizar a grade de atendimento. | RF-12, RF-13 | Should |
| US-12 | Como Administrador, quero consultar indicadores mensais da clínica para acompanhar a operação. | RF-05 | Could — pendente |
| US-13 | Como visitante, quero visualizar informações institucionais e um canal de contato para conhecer a clínica e solicitar orientação. | RF-19 | Should |
| US-14 | Como Administrador, quero consultar registros de auditoria para acompanhar operações relevantes. | RF-21 | Should |
| US-15 | Como usuário autorizado, quero remarcar uma consulta sem perder o histórico anterior. | RF-22 | Should — pendente |

### 8.1 Critérios INVEST

A equipe deve reavaliar as histórias após a revisão de escopo e manter a avaliação INVEST (Independente, Negociável, Valiosa, Estimável, Pequena e Testável) apenas quando houver justificativa. A tabela de INVEST da versão 1.0 pode ser mantida no histórico, mas deve ser atualizada para IDs e histórias desta versão; não copiar as marcações antigas sem reavaliá-las.

---

## 9. Priorização do backlog — MoSCoW

| Prioridade | Requisitos/funcionalidades | Justificativa |
|---|---|---|
| Must have | RF-01, RF-02, RF-03, RF-04, RF-06, RF-07, RF-08, RF-09, RF-10, RF-13, RF-18 | Base para cadastro, acesso, agendamento e proteção dos dados clínicos |
| Should have | RF-11, RF-12, RF-14, RF-15, RF-16, RF-17, RF-19, RF-20, RF-21 | Apoiam operação, histórico, disponibilidade, documentos e apresentação institucional |
| Could have | RF-05 dashboard mensal, RF-22 remarcação | Melhorias úteis, não necessárias para o fluxo mínimo já demonstrado |
| Won't have nesta versão | RF-23 autoagendamento público; RF-24 lembretes automáticos | Exigem escopo, regras, integração e avaliação de segurança adicionais |

> A prioridade deve ser confirmada pela equipe e pela clínica. O backlog não significa que todos os itens Must estão concluídos; a coluna de estado de implementação da seção 5 mostra as lacunas identificadas.

---

## 10. Matriz de rastreabilidade

A matriz conecta requisitos a histórias, entidades/código e testes planejados. Os identificadores CT são propostas para o plano de testes; devem ser atualizados após a execução e anexação das evidências.

| Requisito | História | Modelos/componentes principais | Evidência/teste previsto | Estado |
|---|---|---|---|---|
| RF-01 | US-01 | `Patient`, `PatientForm`, `paciente_novo` | CT-01, CT-02, CT-03 | Implementado; testar |
| RF-02 | US-07 | `ProfessionalProfile`, `ProfessionalCreateForm`, `profissional_novo` | CT-15, CT-16 | Implementado; testar |
| RF-03 | US-03 | `Appointment`, `agenda` (view individual) | CT-10, CT-11 | Parcial; revisar escopo |
| RF-04 | US-05 | `Appointment`, `agendamento_cancelar` | CT-12, CT-13 | Parcial; revisar permissão |
| RF-05 | US-12 | Indicadores derivados de `Appointment`, `Patient`, `Specialty` | CT-25 | Planejado |
| RF-06 | US-04 | `Appointment`, `AppointmentForm`, `appointment_conflict` | CT-07, CT-08, CT-09 | Parcial; regra de disponibilidade pendente |
| RF-07 | US-01 | `Patient.status` | CT-04 | Implementado; testar |
| RF-08 | US-07/US-08 | `ProfessionalProfile`, `is_admin`, `admin_required`, `clinical_access_required` | CT-14, CT-16, CT-17 | Parcial; testar acesso por URL |
| RF-09 | US-02 | `recepcao` | CT-05 | Implementado; testar |
| RF-10 | US-02 | `PatientForm`, `paciente_editar` | CT-06 | Implementado; testar |
| RF-11 | US-02 | `pacientes`, exportação CSV | CT-18 | Implementado; testar |
| RF-12 | US-11 | `ProfessionalAvailability`, `AvailabilityForm` | CT-19, CT-20 | Parcial |
| RF-13 | US-03/US-11 | `agenda`, `Appointment`, `ProfessionalAvailability` | CT-10, CT-11, CT-21 | Parcial; revisar escopo |
| RF-14 | US-06 | `consultas`, `Appointment` | CT-22 | Parcial; revisar escopo |
| RF-15 | US-06 | `Appointment.status`, `consulta_realizar` | CT-23 | Parcial |
| RF-16 | US-09 | `AttendanceTemplate`, views de modelo | CT-26 | Implementado; testar |
| RF-17 | US-10 | `AttendanceDeclaration`, `render_attendance_text` | CT-27, CT-28 | Implementado; testar |
| RF-18 | US-08 | `ClinicalRecord`, `clinical_access_required` | CT-17, CT-29 | Parcial; revisar autorização |
| RF-19 | US-13 | `home`, `Specialty`, `ProfessionalProfile` | CT-30 | Implementado; confirmar dados institucionais |
| RF-20 | US-07 | `Room`, `Specialty`, formulários administrativos | CT-31 | Parcial |
| RF-21 | US-14 | `AuditEvent`, `log_event`, `auditoria` | CT-32 | Parcial |
| RF-22 | US-15 | A implementar | CT-33 | Planejado |
| RF-23 | — | A implementar, fora de escopo | — | Fora do escopo atual |
| RF-24 | — | Integração externa futura | — | Fase futura |

---

## 11. Plano inicial de testes e critérios de qualidade

### 11.1 Estratégia de teste

- **Testes funcionais:** cadastro, edição, pesquisa, agendamento, cancelamento, histórico, declaração, disponibilidade e site público.
- **Testes de autorização:** usuário anônimo, Básico, Administrador e usuário Básico com/sem permissão de prontuário.
- **Testes de validação:** CPF, responsável, horários, campos obrigatórios e estados permitidos.
- **Testes de integração:** interação view/form/model/banco, persistência após nova sessão e emissão de declaração.
- **Testes de interface/usabilidade:** telas em computador/celular, legibilidade e fluxo da recepção.
- **Testes não funcionais:** tempo de resposta, carga, disponibilidade, compatibilidade e recuperação de backup.
- **Testes de regressão:** repetir testes críticos após mudanças em modelos, permissões e agendamento.

### 11.2 Casos de teste iniciais

| ID | Cenário | Resultado esperado |
|---|---|---|
| CT-01 | Cadastrar paciente com os dados mínimos definidos | Registro salvo e mensagem de sucesso |
| CT-02 | Marcar “não possui CPF” | CPF fica vazio e cadastro é aceito |
| CT-03 | Marcar paciente como próprio responsável | Campos de responsável não são exigidos |
| CT-04 | Desativar paciente e tentar selecioná-lo em novo agendamento | Paciente permanece no histórico e não aparece como opção ativa |
| CT-05 | Pesquisar por parte do nome do paciente/responsável | Resultados correspondentes são exibidos |
| CT-06 | Editar cadastro existente | Dados são atualizados e usuário retorna à Recepção |
| CT-07 | Criar agendamento em horário sem conflito | Agendamento é salvo e exibido na agenda |
| CT-08 | Criar agendamento sobrepondo outro do mesmo profissional | Sistema bloqueia com mensagem de conflito |
| CT-09 | Criar agendamento sobrepondo outro do mesmo paciente ou sala | Sistema bloqueia com mensagem de conflito |
| CT-10 | Profissional abrir agenda individual | Exibe somente a agenda individual autorizada |
| CT-11 | Usuário Básico tentar filtrar agenda de outro profissional | Acesso aos dados não autorizados é negado |
| CT-12 | Cancelar consulta sem motivo ou sem digitar `CANCELAR` | Cancelamento não é concluído |
| CT-13 | Cancelar consulta válida | Estado muda para Cancelada, motivo/autor/data são salvos e histórico permanece |
| CT-14 | Usuário Básico acessar Administração diretamente pela URL | Acesso negado |
| CT-15 | Usuário Básico tentar criar/editar profissional | Acesso negado |
| CT-16 | Administrador criar e desativar conta | Conta é criada/atualizada e desativação impede autenticação |
| CT-17 | Usuário sem autorização tentar abrir prontuários por URL | Acesso negado |
| CT-18 | Exportar CSV com filtro aplicado | CSV contém registros correspondentes e cabeçalhos corretos |
| CT-19 | Cadastrar disponibilidade semanal com horário final anterior ao inicial | Formulário impede gravação |
| CT-20 | Agendar fora de disponibilidade semanal | **Critério pendente de implementação:** a versão atual ainda pode permitir; após correção, deverá bloquear |
| CT-21 | Usuário Básico consultar agenda geral sem autorização | Não deve visualizar agenda de outros profissionais |
| CT-22 | Consultar histórico por período/estado | Apenas registros dentro dos filtros e do escopo autorizado são exibidos |
| CT-23 | Marcar atendimento como realizado | Estado muda para Realizada; operação é registrada |
| CT-24 | Alterar consulta para Confirmada, Aguardando ou Não compareceu | **Pendente:** implementar transições de estado e validar histórico |
| CT-25 | Consultar dashboard mensal | **Pendente:** apresentar métricas consistentes após implementação |
| CT-26 | Desativar/excluir logicamente modelo de declaração | Modelo deixa de ser oferecido para emissão |
| CT-27 | Emitir declaração de consulta não realizada | Sistema impede emissão |
| CT-28 | Emitir declaração de consulta realizada | Texto é gerado, salvo como snapshot e pode ser impresso |
| CT-29 | Usuário autorizado criar registro clínico | Registro é salvo com paciente, profissional e data |
| CT-30 | Visitante abrir site público e clicar no WhatsApp | Conteúdo institucional aparece e link abre contato externo correto |
| CT-31 | Consultar/cadastrar especialidades e salas | Dados são persistidos e itens inativos não são usados em novos agendamentos |
| CT-32 | Executar operação auditada e abrir auditoria como Básico | Evento é registrado; usuário Básico não acessa auditoria |
| CT-33 | Remarcar consulta existente | **Pendente:** preservar vínculo/histórico e validar conflitos |

### 11.3 Métricas propostas

| Métrica | Como calcular | Meta/estado |
|---|---|---|
| Taxa de aprovação dos testes | Casos aprovados ÷ casos executados × 100 | Medir após execução; não há resultado consolidado nesta revisão |
| Cobertura de requisitos testados | Requisitos com ao menos um teste executado ÷ requisitos testáveis × 100 | Meta sugerida pela equipe; definir valor após inventário |
| Tempo de resposta da agenda | Medir tempo de resposta em amostra controlada e calcular mediana/p95 | Meta histórica p95 ≤ 2 s; ainda não comprovada |
| Redução do tempo de recepção | Comparar tempo médio antes/depois com mesma tarefa e amostra comparável | Objetivo inicial de 30%; ainda não medido |
| Redução de retrabalho | Comparar ocorrências de retrabalho antes/depois | Objetivo inicial de 60%; ainda não medido |
| Disponibilidade | Tempo disponível ÷ tempo total considerado × 100 | Definir entre 99% mensal e 99,5% em horário comercial; conflito pendente |
| Defeitos por severidade | Quantidade de defeitos críticos, altos, médios e baixos | Registrar durante testes e correções |
| Sucesso de backup/restauração | Backup restaurado com integridade ÷ testes de restauração | Exigir pelo menos um teste de restauração documentado antes de dados reais |

### 11.4 Evidências obrigatórias

Para cada caso executado, anexar captura de tela ou log com:
- ID do teste;
- data e ambiente (local/hospedagem);
- perfil utilizado (sem expor senha);
- dados de teste fictícios;
- passos executados;
- resultado esperado e resultado obtido;
- status (Aprovado/Reprovado/Bloqueado);
- observação e defeito aberto, se houver.

Não usar dados reais de pacientes nas evidências acadêmicas. Ocultar e-mails, telefones, CPF, nomes reais e qualquer credencial.

---

## 12. Riscos, lacunas e plano de correção técnica

A inspeção do Django v2 identificou os pontos abaixo. Eles não devem ser escondidos na documentação: devem virar tarefas rastreáveis da equipe.

| ID | Risco/lacuna observada | Impacto | Ação recomendada antes de produção/entrega final |
|---|---|---|---|
| GAP-01 | Agenda geral e histórico consultam conjuntos amplos; algumas views não aplicam escopo por profissional para usuário Básico. | Exposição de dados administrativos/agenda além do necessário. | Definir política por perfil e aplicar filtros de autorização em todas as views e ações. |
| GAP-02 | Cancelamento, marcar consulta como realizada e emitir/imprimir declaração não demonstram escopo de autorização específico por profissional. | Usuário autenticado pode agir sobre consulta fora de seu escopo. | Definir papéis autorizados e validar objeto/escopo no servidor. |
| GAP-03 | Disponibilidade semanal é exibida, mas não é validada ao salvar agendamento. | Agendamento fora dos horários cadastrados. | Implementar validação de pertencimento a janela ativa e regras de modalidade/sala. |
| GAP-04 | Duração padrão de 50 minutos está codificada quando horário final não é informado, sem confirmação registrada da clínica. | Agenda incorreta para serviços com durações diferentes. | Obter regra oficial por especialidade/modalidade e parametrizar duração. |
| GAP-05 | RF-05 dashboard mensal não existe na interface Django v2 analisada. | Requisito antigo sem implementação. | Confirmar prioridade; implementar ou registrar formalmente como fora da versão. |
| GAP-06 | Não há fluxo próprio de remarcação de consultas. | Necessidade original não atendida. | Definir política de remarcação e criar fluxo com histórico, ou retirar formalmente do escopo. |
| GAP-07 | Estados Confirmada, Aguardando e Não compareceu estão no modelo, mas não há fluxo próprio completo para todas as transições. | Histórico/status podem ficar inconsistentes. | Definir transições válidas e construir interface e testes. |
| GAP-08 | Interface própria de especialidades/salas não oferece todas as operações de edição/desativação identificadas como desejáveis. | Manutenção administrativa limitada. | Implementar CRUD necessário ou documentar o uso restrito do painel Django. |
| GAP-09 | Auditoria cobre ações selecionadas, não há garantia de registro de toda ação crítica. | Rastreabilidade incompleta. | Definir catálogo de eventos e testar cada evento. |
| GAP-10 | Não foi identificado arquivo de testes automatizados do app `core` no pacote analisado. | Falta de regressão automatizada. | Criar `core/tests.py` ou pacote `core/tests/` e executar `python manage.py test`. |
| GAP-11 | O pacote Django v2 usado na hospedagem não continha migração inicial do app `core`; ela foi gerada no ambiente remoto durante a publicação. | Clone do repositório pode não reproduzir banco/migrações. | Confirmar que `core/migrations/0001_initial.py` está versionado e testar instalação limpa. |
| GAP-12 | A captura da branch `main` mostra Docs e Flutter, sem backend Django visível na raiz. | Repositório pode não conter todo o código oficial no branch entregue. | Identificar branch/pasta do backend e consolidar o código executável no GitHub. |
| GAP-13 | `db.sqlite3` foi apontado anteriormente como possível arquivo versionado em branch de trabalho. | Exposição de dados/contas e inconsistência de banco. | Verificar todas as branches e o histórico; ignorar o arquivo. Se houver dados reais no histórico público, seguir procedimento de resposta e remoção de histórico. |
| GAP-14 | Metas de disponibilidade conflitantes e desempenho ainda não medido. | Requisitos não verificáveis/compromissos não comprovados. | Validar metas com patrocinador e medir em ambiente definido. |
| GAP-15 | Dados institucionais e regras de funcionamento (endereço, salas, duração, agenda por especialidade) ainda precisam confirmação. | Informação pública ou agendamento incorreto. | Obter validação formal da clínica e registrar ata/decisão. |

---

## 13. Definição de Pronto (DoR) e Definição de Concluído (DoD)

### 13.1 Definition of Ready (DoR)

Uma história/requisito está pronto para desenvolvimento quando:
1. possui ID e descrição objetiva;
2. tem stakeholder/fonte identificados;
3. possui prioridade definida;
4. possui critérios de aceitação verificáveis;
5. suas regras e dependências foram discutidas;
6. não existem dúvidas impeditivas sobre os dados ou o fluxo;
7. possui relação com modelo/diagrama ou componente esperado.

### 13.2 Definition of Done (DoD)

Uma funcionalidade só deve ser marcada como concluída quando:
1. código está versionado na branch acordada;
2. migrações necessárias estão no repositório;
3. validações e permissões ocorrem no servidor;
4. casos de teste associados foram executados;
5. evidências foram anexadas;
6. documentação e matriz foram atualizadas;
7. não há defeito crítico conhecido sem registro;
8. revisão de outro integrante foi realizada quando aplicável.

---

## 14. Organização recomendada no GitHub

A estrutura do repositório pode preservar as pastas e arquivos já existentes (`Docs/adr`, `Docs/modelos`, `Arquitetura.md`, `Descricao-Textual.md`, `requisitos-projeto.md`) e acrescentar os artefatos faltantes. Não mover `clinic/`, `core/` ou `manage.py` para dentro de outra pasta sem ajustar configurações e instruções de execução.

```text
repositorio/
├── Docs/
│   ├── adr/
│   ├── modelos/
│   ├── Arquitetura.md
│   ├── Descricao-Textual.md
│   ├── requisitos-projeto.md
│   ├── requisitos-nao-funcionais.md        # opcional se separado
│   └── matriz-rastreabilidade.md           # opcional se separado
├── modelagem/
│   ├── casos-de-uso/
│   ├── classes/
│   ├── sequencia/
│   ├── atividades/
│   └── banco-de-dados/
├── testes/
│   ├── plano-de-testes.md
│   ├── casos-de-teste.md
│   ├── metricas-de-qualidade.md
│   └── evidencias/
├── clinic/                                 # backend Django, se raiz adotada
├── core/                                   # backend Django, se raiz adotada
├── manage.py
├── requirements.txt
├── espaco_mente_corpo_flutter/              # demonstração acadêmica independente
├── .gitignore
└── README.md
```

### 14.1 Conteúdo mínimo do README

- nome, objetivo e escopo do projeto;
- integrantes e turma;
- arquitetura e tecnologias;
- instruções de instalação e execução do Django;
- instruções de execução do Flutter demonstrativo, identificando que é offline;
- URL da demonstração web, sem credenciais;
- índice para requisitos, modelagem, plano de testes, casos e evidências;
- observação de que `db.sqlite3`, chaves, senhas e dados pessoais não devem ser versionados.

### 14.2 Histórico de commits

A equipe deve manter commits reais, pequenos e descritivos, identificando a contribuição de cada integrante. Exemplos:

```text
docs: revisa requisitos funcionais e não funcionais
docs: atualiza matriz de rastreabilidade
modelagem: adiciona diagrama de casos de uso
modelagem: adiciona DER do banco de dados
tests: adiciona testes de cadastro de pacientes
tests: documenta evidências do fluxo de agendamento
fix: restringe consulta de agenda por perfil
fix: valida agendamento dentro da disponibilidade
```

Não criar commits artificiais apenas para aumentar a quantidade. O histórico deve refletir contribuições efetivas.

---

## 15. Referência do modelo de dados para os diagramas

Os diagramas de classes e DER devem partir das entidades efetivamente existentes no Django v2 analisado:

| Entidade | Responsabilidade | Relacionamentos principais |
|---|---|---|
| User (Django) | Conta de autenticação | Um usuário possui um `ProfessionalProfile`; pode criar pacientes/agendamentos e registrar auditoria |
| ProfessionalProfile | Papel e dados profissionais | Um-para-um com User; opcionalmente ligado a Specialty |
| Patient | Cadastro administrativo | Um paciente possui vários Appointment e ClinicalRecord |
| Specialty | Especialidade/serviço | Relaciona-se a profissionais e agendamentos |
| Room | Sala física | Pode estar relacionada a disponibilidades e agendamentos |
| ProfessionalAvailability | Janela semanal de disponibilidade | Pertence a User e pode referenciar Room |
| Appointment | Agendamento/consulta | Liga Patient, profissional (User), Specialty e Room opcional; registra criador/cancelador |
| AttendanceTemplate | Modelo de declaração | Possui várias AttendanceDeclaration |
| AttendanceDeclaration | Documento efetivamente emitido | Liga Appointment, Template e usuário emissor; guarda snapshots |
| ClinicalRecord | Registro clínico em texto | Liga Patient, profissional e Appointment opcional |
| AuditEvent | Histórico de operação | Liga usuário opcional e identifica objeto por tipo/ID |

**Relacionamentos e observações:**
- `Appointment.patient` usa proteção contra exclusão do paciente (`PROTECT`).
- `Appointment.professional` e `Appointment.specialty` também usam proteção contra exclusão.
- `Appointment.room` pode ficar sem sala (`SET_NULL`).
- `AttendanceDeclaration` preserva cópia do texto emitido e dados do atendimento, além de referenciar o modelo utilizado.
- `ClinicalRecord` guarda texto clínico; não há campo de arquivo/anexo.
- `AuditEvent` guarda ação, tipo/ID do objeto, resumo e data/hora.

O DER final deve ser gerado a partir dos models/migrações da branch que será entregue, não somente desta tabela textual.

---

## 16. Histórico de revisão

| Versão | Data | Alteração |
|---|---|---|
| 1.0 | 23/09/2026 | Especificação inicial: visão do problema, stakeholders, RF/RNF, histórias, critérios, MoSCoW e rastreabilidade inicial. |
| 2.0 | 30/11/2026 | Revisão de escopo e requisitos com as decisões posteriores da clínica e inspeção do snapshot Django v2; inclusão de estados de implementação, lacunas, arquitetura real, regras, Flutter demonstrativo separado, matriz e testes propostos. |

---

## 17. Aprovação e validação

Antes de considerar esta especificação aprovada, a equipe deverá:

- validar os requisitos e prioridades internamente;
- confirmar com a clínica endereço, especialidades, duração de atendimento, salas, modalidade e regras de agenda;
- definir se dashboard, remarcação e autoagendamento entram no escopo desta entrega;
- revisar os pontos de autorização e segurança identificados na seção 12;
- conferir se o backend Django, suas migrações e o README estão na branch pública/privada submetida;
- executar e documentar os casos de teste.

| Responsável | Papel | Aprovação | Data |
|---|---|---|---|
| Representante da equipe | Equipe de desenvolvimento | Pendente | — |
| Representante da clínica | Stakeholder/validação de negócio | Pendente | — |
| Docente/orientador (se aplicável) | Validação acadêmica | Pendente | — |

**Fim da especificação.**
