# API para o aplicativo Flutter — Espaço Mente e Corpo

Esta pasta mantém o projeto Django existente e acrescenta uma API REST autenticada por JWT para o app Flutter.

## Instalação no ambiente já hospedado

Na pasta do projeto Django, com o virtualenv ativado:

```bash
python -m pip install -r requirements.txt
python manage.py check
python manage.py migrate
```

Não é esperado que `migrate` crie novas tabelas: a API usa os modelos já existentes.

Depois, substitua/adicione os arquivos desta versão no projeto do PythonAnywhere, configure o mesmo WSGI e faça Reload em **Web**.

## Endpoints

- `POST /api/token/` — recebe `username` e `password`; retorna `access` e `refresh`.
- `POST /api/token/refresh/` — recebe `refresh`; retorna novo `access`.
- `GET /api/me/` — perfil e permissões do usuário autenticado.
- `GET /api/dashboard/` — indicadores do dia.
- `GET/POST /api/patients/` — listar, pesquisar (`?search=`), cadastrar pacientes.
- `GET /api/specialties/`, `/api/rooms/`, `/api/professionals/` — opções para formulários.
- `GET/POST /api/appointments/` — agenda e criação de agendamentos.
- `POST /api/appointments/{id}/cancel/` — requer `reason` e `confirmation: "CANCELAR"`.
- `POST /api/appointments/{id}/complete/` — marca consulta como realizada.
- `GET /api/availability/` — disponibilidades visíveis ao usuário.
- `GET/POST /api/clinical-records/` — somente usuários autorizados a prontuários.
- `GET /api/admin/overview/` — somente administrador.

Todos os endpoints, exceto emissão de token, exigem `Authorization: Bearer <access>`.

## Importante

- Faça backup do `db.sqlite3` no próprio servidor antes de substituir arquivos.
- Não publique nem envie o banco de dados para o GitHub.
- Use apenas dados fictícios durante a demonstração.
- O aplicativo móvel usa HTTPS e não depende do computador local.
