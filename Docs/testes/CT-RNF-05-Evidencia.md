#  Integridade dos dados CT-RNF-05

**Objetivo:** Verificar se o sistema realiza as validações necessárias durante o cadastro de pacientes, agendamento de consultas e criação de registros clínicos, evitando a persistência de dados inválidos ou incompletos.

**Métrica:** Quantidade 0 de registros inválidos persistidos.

---

## Teste 1 — Cadastro de pacientes

**Evidência:** `videos-Evidencias/cadastro-paciente.mp4`

**Procedimento:** Realizar o cadastro de pacientes utilizando diferentes combinações de campos preenchidos e vazios, verificando a obrigatoriedade e a validação dos dados informados.

**Resultados obtidos:**
- O sistema impede o cadastro de pacientes sem o preenchimento do nome.
- O sistema permite cadastrar pacientes sem data de nascimento, e-mail, telefone, endereço e CPF (permitido dentro do escopo).
- Não foram identificadas validações de formato para os campos de e-mail, telefone, data de nascimento e CPF.

**Conclusão:** O cadastro apresenta validação de obrigatoriedade para o campo nome, porém foram identificadas limitações na validação dos demais campos. É necessário avaliar quais informações devem ser obrigatórias e implementar validações de formato para os campos correspondentes.

## Teste 2 — Agendamento de consultas

**Evidência:** `videos-Evidencias/agendar-consulta.mp4`

**Procedimento:** Realizar agendamentos utilizando diferentes combinações de informações, verificando se o sistema impede a criação de consultas sem os dados necessários.

**Resultados obtidos:**
- O sistema impede o agendamento sem a seleção de paciente, profissional e especialidade.
- O sistema permite realizar agendamentos sem a definição de uma sala.

**Conclusão:** O sistema apresenta validação para os principais vínculos necessários ao agendamento. Entretanto, permite a criação de consultas sem a definição de sala, sendo necessário verificar se essa informação deve ser obrigatória conforme as regras de negócio.

## Teste 3 — Registro clínico

**Evidência:** `videos-Evidencias/registro-clinico.mp4`

**Procedimento:** Tentar criar registros clínicos sem vinculação a pacientes e sem o preenchimento das observações, verificando se o sistema impede o armazenamento de informações incompletas.

**Resultados obtidos:**
- O sistema impede a criação de registros clínicos sem a vinculação a um paciente.
- O sistema impede a criação de registros clínicos sem o preenchimento do campo de observação.

**Conclusão:** O registro clínico apresenta validações para os campos essenciais testados, impedindo a criação de registros sem paciente vinculado ou sem observações.

---

## Conclusão geral do teste

Os testes demonstraram que o sistema possui validações de integridade em diferentes funcionalidades, principalmente nos campos considerados essenciais para o agendamento de consultas e criação de registros clínicos.

Entretanto, foram identificadas limitações no cadastro de pacientes, especialmente em relação à validação dos formatos dos dados informados. Também foi identificada a possibilidade de realizar agendamentos sem a definição de uma sala.

Dessa forma, o requisito apresenta **atendimento parcial**, sendo necessárias melhorias nas validações para garantir maior integridade e consistência dos dados armazenados.

**Resultado:** Requer correções e novos testes para comprovar o atendimento ao critério de aprovação de zero registros inválidos persistidos.