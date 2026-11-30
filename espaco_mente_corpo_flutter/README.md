# Espaço Mente e Corpo — aplicativo Flutter + API Django

Este pacote contém o aplicativo móvel Flutter da clínica e a extensão REST necessária para conectá-lo ao sistema Django que já está publicado.

## Módulos Flutter incluídos

- Login individual com JWT e armazenamento seguro dos tokens no dispositivo.
- Visão geral com indicadores e agenda do dia.
- Pacientes: pesquisa, cadastro e edição com dados administrativos e responsável.
- Agenda: seleção de data, criação de agendamento, prevenção de conflitos no servidor, cancelamento confirmado e marcação como realizada.
- Consultas: histórico e filtros por situação.
- Área Mais: dados do usuário e resumo administrativo para administradores.
- Prontuários: somente para usuários que tenham a permissão correspondente.

## Pastas

- `app_flutter/` — código do aplicativo Flutter e logo da clínica.
- `backend_django_api/` — cópia do backend Django v2 com os endpoints REST acrescentados.

## Executar Flutter

Na pasta `app_flutter/`, usando o SDK Flutter instalado no computador:

```bash
flutter create .
flutter pub get
flutter analyze
flutter run
```

O endereço configurado da API é `https://clecio.pythonanywhere.com/api`.

## Atualizar o Django hospedado

O site Django atual continua funcionando sem alterações até a API ser instalada. Para o app acessar os mesmos registros do site, atualize os arquivos no PythonAnywhere usando os arquivos correspondentes da pasta `backend_django_api/`.

**Preserve o banco `db.sqlite3`, o WSGI, o virtualenv e a migração `core/migrations/0001_initial.py` criada no servidor.** Não substitua a pasta de migrações nem apague o banco.

Arquivos que precisam ser atualizados/adicionados:

- `core/api.py` (novo)
- `clinic/settings.py`
- `clinic/urls.py`
- `requirements.txt`

Com o ambiente virtual ativo e dentro da pasta do Django, execute:

```bash
python -m pip install -r requirements.txt
python manage.py check
python manage.py migrate
```

Depois clique em **Reload** na aba **Web** do PythonAnywhere. Os passos detalhados estão em `backend_django_api/FLUTTER_API.md`.

## Limites desta primeira versão móvel

A gestão completa de contas de profissionais, modelos de declaração, salas e especialidades permanece no painel web Django. O app já consulta profissionais, especialidades e salas existentes para novos agendamentos; inclui também indicadores de administração e acesso autorizado a prontuários.

O Flutter SDK não estava disponível no ambiente em que os arquivos foram gerados, portanto o app ainda precisa ser gerado/validado com `flutter create .`, `flutter pub get` e `flutter analyze` no computador de desenvolvimento.

Use somente dados fictícios durante testes e demonstrações. Não armazene dados reais de pacientes em uma hospedagem gratuita ou ambiente de demonstração.
