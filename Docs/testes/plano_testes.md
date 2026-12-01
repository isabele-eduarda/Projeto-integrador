## 1. Plano de testes
### 1.1 Objetivo
O plano de testes tem como objetivo verificar se o sistema de gerenciamento da clínica atende aos requisitos não funcionais estabelecidos, garantindo seu correto funcionamento, segurança, desempenho, integridade dos dados, usabilidade, manutenibilidade e adaptação a diferentes dispositivos.

Os testes serão realizados durante o desenvolvimento, utilizando o ambiente local do Flutter, sem a necessidade de disponibilização prévia do sistema em produção.

### 1.2 Ambiente de testes
| Item	| Descrição |
| ---   | --- | 
| Framework |	Flutter |
| Linguagem	| Dart | 
| Ambiente de desenvolvimento | Visual Studio Code |
| Execução	| Ambiente local, emulador ou dispositivo físico |
| Testes automatizados |	Flutter Test |
| Análise de desempenho	| Flutter DevTools |
| Testes de interface	| Widget Tests |
| Testes de responsividade | Emuladores e redimensionamento de tela |
| Registro das evidências	| Capturas de tela e relatórios |

### 1.4 Tipos de testes
| Tipo	| Objetivo	| Ferramenta |
| --- | --- | --- | 
| Testes unitários |	Verificar funções, métodos e regras de negócio individualmente. |	Flutter Test | 
| Testes de widgets | Verificar o comportamento dos componentes da interface. |	Flutter Test |
| Testes de desempenho | Avaliar o tempo de resposta e a renderização das telas.	| Flutter DevTools |
| Testes de segurança | Verificar permissões e restrições de acesso. | Testes automatizados e manuais | 
| Testes de usabilidade	| Avaliar a facilidade de utilização do aplicativo. | Avaliação com usuários |
| Testes de responsividade | Verificar a adaptação da interface a diferentes resoluções. | Emuladores e Flutter Web |

## 2. Casos de teste dos requisitos não funcionais

### CT-RNF-01 — Disponibilidade

| Campo	| Descrição |
| --- | --- | 
| Requisito	| RNF-01 |
| Objetivo | Verificar a disponibilidade do sistema durante o período de utilização. |
| Procedimento | Executar o aplicativo em ambiente de testes e monitorar sua disponibilidade, registrando falhas, interrupções e períodos de funcionamento. |
| Ferramenta |	Planilha de monitoramento e registros de execução. |
| Métrica |	Percentual de disponibilidade. |
| Critério de aprovação	| Disponibilidade igual ou superior a 99% no período mensal avaliado. |
| Evidência	| Planilha de monitoramento e registros de ocorrências. | 

### CT-RNF-02 — Desempenho

| Campo	| Descrição |
| --- | --- |
| Requisito	| RNF-02 |
| Objetivo	| Verificar se o aplicativo apresenta desempenho adequado durante sua utilização. |
| Procedimento	| Executar as principais funcionalidades, medir o tempo de carregamento das telas e observar o comportamento durante operações de cadastro, consulta e atualização de dados. |
| Ferramenta | Devtools |
| Métrica | Tempo de carregamento, tempo de execução das operações e desempenho da renderização. |
| Critério de aprovação	| Os tempos medidos devem respeitar os limites estabelecidos para o sistema, sem travamentos que comprometam a utilização. |
| Evidência |	Relatórios do DevTools e registros dos tempos medidos. | 

### CT-RNF-03 — Segurança

| Campo	| Descrição |
| --- | --- |
| Requisito	| RNF-03 |
| Objetivo |	Verificar se o controle de acesso respeita as permissões estabelecidas para cada perfil de usuário. |
| Procedimento	| realizar testes utilizando contas de administrador, profissional e recepcionista, verificando as funcionalidades disponíveis e as restrições de acesso.
| Ferramenta |	Flutter Test e testes manuais. | 
| Métrica |	Percentual de verificações de permissão realizadas corretamente. | 
| Critério de aprovação	| Cada perfil deve acessar somente as funcionalidades autorizadas. |
| Evidência	| Capturas de tela e relatórios dos testes de acesso. |

### CT-RNF-04 — Usabilidade

| Campo	| Descrição |
| --- | --- |
| Requisito	| RNF-04 |
| Objetivo	| Avaliar a facilidade de utilização e compreensão da interface. | 
| Procedimento |	Solicitar que usuários realizem tarefas como cadastrar pacientes, agendar consultas e visualizar a agenda, registrando dificuldades e erros. |
| Ferramenta | 	Formulário de avaliação e observação dos usuários.
| Métrica |	Taxa de conclusão das tarefas e quantidade de erros durante a utilização. |
| Critério de aprovação |	Os usuários devem conseguir concluir as tarefas propostas sem dificuldades impeditivas. |
| Evidência	| Formulários preenchidos e registros das avaliações. |

### CT-RNF-05 — Integridade dos dados

| Campo	| Descrição | 
| --- | --- | 
| Requisito	| RNF-05 |
| Objetivo	| Garantir que o aplicativo impeça o armazenamento de consultas com informações obrigatórias ausentes ou inválidas. |
| Procedimento	| Realizar testes de agendamento utilizando dados incompletos e inválidos, verificando as validações dos formulários e as restrições da camada de persistência. |
| Ferramenta |	Teste manual |
| Métrica | Quantidade de registros inválidos armazenados. | 
| Critério de aprovação	| Nenhuma consulta sem paciente, profissional, data ou horário válido poderá ser armazenada. |
| Evidência |	Relatórios de testes, capturas das mensagens de validação e registros |

Cenários de teste:

| ID |	Cenário	| Resultado esperado |
| --- | --- | --- |
| CT-RNF-05.01 | Tentar agendar sem paciente. |	Sistema impede o salvamento. |
| CT-RNF-05.02 |	Tentar agendar sem profissional. |	Sistema impede o salvamento. |
| CT-RNF-05.03 | Tentar agendar sem data. |	Sistema impede o salvamento. |
| CT-RNF-05.04 | Tentar agendar sem horário. |	Sistema impede o salvamento. |
| CT-RNF-05.05 |	Informar data ou horário inválido. |	Sistema apresenta mensagem de validação. |
| CT-RNF-05.06	| Realizar agendamento com todos os dados válidos. | Sistema permite o salvamento. |

### CT-RNF-06 — Manutenibilidade

| Campo	| Descrição |
| --- | --- |
| Requisito | RNF-06 |
| Objetivo	| Verificar se o projeto possui documentação técnica suficiente para facilitar sua compreensão e manutenção. |
| Procedimento	| Inspecionar a documentação do projeto, verificando as funcionalidades, os modelos de dados, a arquitetura, as dependências e as configurações necessárias para execução. |
| Ferramenta |	Checklist de documentação e inspeção dos arquivos do projeto. |
| Métrica | Percentual de itens obrigatórios documentados.
| Critério de aprovação | Todos os itens obrigatórios definidos no checklist devem estar documentados e atualizados. | 
| Evidência	| Documentação técnica e checklist preenchido. | 

### CT-RNF-07 — Portabilidade e responsividade

| Campo	| Descrição |
| --- | --- |
| Requisito	| RNF-07 |
| Objetivo | Verificar se a interface do aplicativo se adapta adequadamente a diferentes resoluções de tela. | 
| Procedimento |	Executar o aplicativo em diferentes tamanhos de tela, verificando a disposição dos componentes, formulários, menus, tabelas e funcionalidades. |
| Ferramenta | 	Emuladores, dispositivos físicos e Flutter DevTools. | 
| Métrica |	Percentual de telas que apresentam layout adequado nas resoluções avaliadas. |
| Critério de aprovação |	As telas devem apresentar seus elementos corretamente, sem cortes, sobreposições ou perda de funcionalidades. |
| Evidência | Capturas de tela das diferentes resoluções. |

Resoluções utilizadas:
Dispositivo	Resolução
Computador	1920 × 1080
Smartphone	375 × 812

### 3.1 Registro dos resultados

| ID do teste |	Resultado obtido |	Status | Evidência |
| --- | --- | --- | --- |
| CT-RNF-01 | A preencher |	Pendente | — |
| CT-RNF-02 | O tempo de carregamento dos elementos e o tempo de resposta a uma ação do usuário estão péssimas | Concluída | ./RNF-02-Evidencia.md |
| CT-RNF-03 | A preencher | Pendente | — | 
| CT-RNF-04	| A usabilidade está boa, porém ainda há pontos a melhorar | Concluído | ./RNF-04-Evidencia.md |
| CT-RNF-05	| O sistema possui validações de integridade em diferentes funcionalidades, principalmente nos campos considerados essenciais para o agendamento de consultas e criação de registros clínicos. Mas ainda há limitações no cadastro de pacientes, especialmente em relação à validação dos formatos dos dados informados.| Concluído | ./CT-RNF-05-Evidencia.md |
| CT-RNF-06	| 98% da documentação preenche os critérios, menos  a parte de Orientações para manutenção e evolução do sistema. |	Concluído | ./CT-RNF-07-Evidencia.md |
| CT-RNF-07	| 95% das telas possuem possuem layout adequado, menos a tela de inicio na versão desktop que apresenta os cards de dashboard excessivamente grandes ocupando a tela inteira |	Concluído | pasta imagens-Evidencias/inicio-web.jpeg |

### 4. Métricas de qualidade adotadas

| Requisito	| Métrica |	Forma de avaliação |
| --- | --- | --- |
| RNF-01 | Disponibilidade (≥ 99% ao mês) | Monitoramento do funcionamento mensal. |
| RNF-02 | Tempo de resposta (≤ 2 s)	| Medição das operações e carregamento das telas. | 
| RNF-03 | Taxa de conformidade das permissões (100%) | Verificação dos acessos por perfil. |
| RNF-04 | Taxa de conclusão das tarefas (80%) |	Avaliação com usuários. |
| RNF-05 | Quantidade de registros inválidos (0)|	Verificação da persistência dos dados. |
| RNF-06 | Percentual de documentação (99%) | Checklist documental. |
| RNF-07 | Percentual de telas responsivas (95%)	| Avaliação em  diferentes resoluções. |
