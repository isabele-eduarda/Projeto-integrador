# Espaço Mente e Corpo — Aplicativo Flutter (demonstração local)

Este pacote contém o aplicativo Flutter para apresentação acadêmica. Ele funciona em modo **100% local**, sem chamar a API do PythonAnywhere ou o backend Django oficial.

## O que está incluído

- Login demonstrativo (Administrador e Profissional).
- Visão geral com indicadores e agenda do dia.
- Cadastro, pesquisa e edição de pacientes fictícios.
- Agendamento, conclusão e cancelamento de consultas fictícias.
- Histórico de consultas.
- Prontuário demonstrativo com controle simples de perfil.
- Resumo administrativo e auditoria simulada.
- Banco local de demonstração usando SharedPreferences.

## Acessos demonstrativos

| Perfil | Usuário | Senha |
|---|---|---|
| Administrador | `Amanda` | `Clinica000` |
| Profissional | `Paula` | `Demo123` |

Todos os nomes, telefones e registros iniciais são fictícios. Não utilize dados reais de pacientes.

## Executar no Windows usando Edge

Requisitos: Flutter instalado e Edge disponível. O Android SDK e o Visual Studio não são necessários para executar no Edge.

No PowerShell, dentro desta pasta (`app_flutter`):

```powershell
flutter pub get
flutter analyze
flutter run -d edge
```

O Flutter abre o aplicativo em uma URL local de desenvolvimento. Não é o site publicado e não depende do PythonAnywhere. Depois que as dependências forem baixadas, a demonstração não faz requisições externas.

## Executar em Windows Desktop

Para gerar a versão desktop Windows, instale o Visual Studio com a carga de trabalho **Desktop development with C++** e execute:

```powershell
flutter run -d windows
```

## Dados locais

Os cadastros demonstrativos são gravados localmente no armazenamento do aplicativo/navegador. Eles permanecem após fechar e abrir novamente no mesmo perfil do Edge/dispositivo. Limpar os dados do navegador ou desinstalar o app pode apagá-los.

## Importante: separar demonstração e sistema oficial

- **Flutter:** protótipo acadêmico local, com dados fictícios.
- **Django:** sistema oficial da clínica, hospedado separadamente.

Este aplicativo não envia nem sincroniza informações com o Django. As duas soluções permanecem independentes.
