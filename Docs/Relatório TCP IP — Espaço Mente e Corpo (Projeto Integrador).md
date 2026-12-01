# Relatório Técnico: Modelo TCP/IP e Protocolos do Projeto Integrador

**Projeto:** Sistema de Gestão e Agendamento — Espaço Mente e Corpo

## 1. Identificação do Projeto e da Equipe

| Campo | Informação |
| --- | --- |
| Nome do Projeto (PI) | Sistema de Gestão e Agendamento — Espaço Mente e Corpo (nome temporário) |
| Turma | **Análise e Desenvolvimento de Sistemas — 4º período (manhã)** |
| Integrantes | Adrian Victor (FR047154); Clécio Almeida (FR047103); Isabele Eduarda Barbosa Macedo (FR047093); Iuri Allexander Barreto (FR047171); João Braga Salgado (FR046738); Juliane Andrade da Silva (FR047038) |
| Repositório | **https://github.com/isabele-eduarda/Qualidade-de-software** (pasta do projeto: `Qualidade-de-software-main`) |
| Evidências do ambiente | Diagrama C4 de contêineres (`Docs/modelos/diagramaC4-container.png`), endpoints da API (`backend_django_api/FLUTTER_API.md`) e a seção 5 deste relatório |

**Descrição da aplicação.** O sistema digitaliza a gestão operacional de uma clínica/ONG de saúde e bem-estar: cadastro de pacientes, agendamento, cancelamento e remarcação de consultas, agenda por profissional, prontuários com permissão individual, auditoria e dashboard administrativo. Ele é composto por três componentes: (i) um **back-end Django** (monólito modular) que contém o site público, o sistema interno acessado por navegador (templates HTML) e uma **API REST com autenticação JWT** (Django REST Framework + SimpleJWT); (ii) um **aplicativo Flutter** (mobile/web) para recepção e profissionais; e (iii) um **banco de dados relacional** (SQLite na versão atual do código; PostgreSQL definido na ADR 0002 para produção). Os dados circulam em modelo **cliente–servidor**: navegador ou app envia requisições HTTP(S) ao servidor Django, hospedado no PythonAnywhere (`https://clecio.pythonanywhere.com`); o servidor valida a sessão ou o token, aplica as regras de negócio (por exemplo, impedir conflito de horário de paciente, profissional e sala), consulta/grava no banco e devolve HTML (site) ou JSON (API).

## 2. Protocolo da Aplicação e Camada de Aplicação

**Protocolo principal: HTTP sobre TLS (HTTPS), com API REST trocando dados em JSON.**

**Protocolo utilizado e como opera.** O cliente (navegador ou app Flutter) abre uma conexão com o servidor e envia uma requisição HTTP composta por método, URL, cabeçalhos e corpo; o servidor responde com código de status, cabeçalhos e corpo. Na API do projeto:

- `POST /api/token/` recebe `username` e `password` e devolve `access` e `refresh` (JWT; access válido por 60 min e refresh por 7 dias, conforme `SIMPLE_JWT` em `settings.py`).
- As demais rotas exigem o cabeçalho `Authorization: Bearer <access>` (`IsAuthenticated` por padrão no `REST_FRAMEWORK`).
- Recursos: `GET/POST /api/patients/`, `GET/POST /api/appointments/`, `POST /api/appointments/{id}/cancel/`, `POST /api/appointments/{id}/complete/`, `GET /api/dashboard/`, `GET/POST /api/clinical-records/`, `GET /api/admin/overview/`, entre outros.
- O site interno usa HTTP com sessão Django (cookies `HttpOnly`, proteção CSRF e `X-Frame-Options: DENY`), com rotas como `/login/`, `/recepcao/`, `/agenda/` e `/pacientes/`.
- A resolução do nome do servidor é feita por **DNS** (camada de aplicação), anterior à conexão HTTP.

**Função da camada de aplicação.** No modelo TCP/IP é a camada que contém os protocolos usados diretamente pelo software. Ela define a *sintaxe e a semântica* da conversa entre processos: quais mensagens existem, como são formatadas (verbos HTTP, URLs, cabeçalhos, JSON) e o que significam (criar, consultar, cancelar). Ela não se preocupa com como os bytes chegam ao destino, tarefa das camadas inferiores. O JSON é o formato de representação dos dados (pacientes, consultas) e o TLS protege a mensagem fim a fim.

**Motivo da escolha no PI.**

1. O modelo requisição/resposta do HTTP é natural para operações de agenda (consultar horários, agendar, cancelar).
2. REST + JSON é leve e independente de plataforma: o mesmo back-end atende o navegador e o app Flutter.
3. O requisito de privacidade/LGPD do projeto exige **HTTPS em 100% do tráfego** (`Docs/Arquitetura.md`), pois há dados pessoais e de saúde.
4. JWT permite autenticação *stateless* para o app móvel, atendendo ao requisito de que 100% das funcionalidades protegidas exijam login.
5. É o protocolo suportado pelo Django, pelo Flutter e pela hospedagem escolhida, o que reduz custo e complexidade.

## 3. Análise Completa por Camadas do Modelo TCP/IP

| Camada | Protocolos/tecnologias no PI | Função principal |
| --- | --- | --- |
| Aplicação | HTTP/HTTPS, REST/JSON, JWT, DNS | Define a conversa entre app/navegador e servidor |
| Transporte | TCP (com TLS) | Conexão confiável entre processos |
| Rede | IPv4/IPv6, roteamento | Endereçamento e encaminhamento entre redes |
| Enlace | Ethernet (IEEE 802.3), Wi-Fi (IEEE 802.11), MAC, ARP | Entrega no segmento local |
| Física | Par trançado, ondas de rádio, fibra (backbone do provedor) | Transmissão dos sinais |

### 3.1 Camada de Aplicação

- **Protocolos:** HTTP/1.1 (e HTTP/2 quando negociado pelo servidor/CDN) sobre TLS; DNS para resolver `clecio.pythonanywhere.com`.
- **Portas/serviços:** **443/TCP** (HTTPS) no ambiente hospedado; **53/UDP** (DNS); **8000/TCP** (HTTP) apenas no servidor de desenvolvimento (`manage.py runserver`, `127.0.0.1`).
- **Finalidade:** transportar login, cadastros, agendamentos, consultas e indicadores entre clientes e o back-end, em HTML (site) ou JSON (API).

### 3.2 Camada de Transporte

- **Protocolo:** **TCP**. O TLS roda sobre ele para criptografia e autenticação do servidor (certificado).
- **Função:** fornecer comunicação processo a processo usando portas, com *handshake de três vias*, entrega ordenada, retransmissão de segmentos perdidos, controle de fluxo e controle de congestionamento.
- **Motivo da escolha:** operações como agendar ou cancelar uma consulta e gravar um prontuário **não toleram perda ou corrupção** de dados; um pedido de agendamento truncado poderia gerar inconsistência na agenda. A baixa latência do UDP não compensa a perda de confiabilidade, já que o tráfego é de pequeno volume e sem requisito de tempo real. O UDP aparece somente na consulta DNS.

### 3.3 Camada de Rede

- **Protocolos:** **IPv4** (e IPv6, quando disponível na rede do usuário/hospedagem), ICMP para diagnóstico e roteamento entre sistemas autônomos (BGP no núcleo da Internet, tabelas de rotas nos roteadores).
- **Funcionamento:** cada pacote recebe o endereço IP de origem (dispositivo do usuário, geralmente atrás de NAT do roteador/operadora) e o de destino (IP resolvido pelo DNS para o servidor do PythonAnywhere). Se destino e origem estão em sub-redes diferentes, o pacote vai ao *gateway* padrão e é encaminhado salto a salto por roteadores até a rede do servidor.
- **Motivo do uso:** a clínica, os profissionais (inclusive em dispositivos móveis) e o servidor estão em redes distintas, e só o IP permite a interconexão de redes heterogêneas pela Internet, sem exigir infraestrutura própria.

### 3.4 Camada de Enlace

- **Tecnologias:** **Ethernet (IEEE 802.3)** nos computadores da recepção ligados por cabo a um switch, e **Wi-Fi (IEEE 802.11)** em notebooks e smartphones conectados a um ponto de acesso/roteador. Endereçamento por **MAC**; **ARP** associa o IP do gateway ao seu MAC na rede local (IPv6 usa NDP). Em redes móveis, o enlace é provido pela operadora (4G/5G).
- **Funcionamento:** os dados da camada de rede são encapsulados em **quadros** com MAC de origem e de destino. O switch aprende os MACs por porta e encaminha o quadro só ao destinatário (ou o AP retransmite no meio sem fio com controle de acesso CSMA/CA). O quadro vai ao roteador, que o reenvia ao próximo enlace, trocando o cabeçalho a cada salto.
- **Importância:** garante a entrega confiável *dentro do segmento local* e permite o acesso do dispositivo à Internet.

### 3.5 Camada Física

- **Meios:** cabo **par trançado** (Cat5e/Cat6, conectores RJ-45) da estação ao switch; **ondas de rádio** em 2,4/5 GHz (Wi-Fi) ou rádio celular (4G/5G) para dispositivos móveis; **fibra óptica** no acesso do provedor e no backbone até o datacenter da hospedagem.
- **Sinais:** bits convertidos em sinais elétricos (Ethernet), ondas eletromagnéticas moduladas (Wi-Fi/celular) ou pulsos de luz (fibra).
- **Importância:** sem o meio físico não há conectividade; a qualidade do cabo, do sinal Wi-Fi e do enlace do provedor impacta a latência e a disponibilidade percebidas, relevantes para as metas de 99% de disponibilidade e 95% das consultas de agenda em até 2 s.

### 3.6 Encapsulamento ao longo das camadas (exemplo)

Ao agendar uma consulta no app: **JSON** do agendamento → **requisição HTTP** `POST /api/appointments/` com `Authorization: Bearer` → **TLS** → **segmento TCP** (porta de origem efêmera → 443) → **pacote IP** (IP do cliente → IP do servidor) → **quadro** Ethernet/Wi-Fi (MAC do dispositivo → MAC do gateway) → **bits** no meio físico. No servidor, o processo é inverso (desencapsulamento) até a view/serializer Django gravar no banco.

## 4. Coerência com a implementação (observações técnicas)

- **Aplicativo Flutter:** o repositório documenta o endpoint `https://clecio.pythonanywhere.com/api`, mas o `api_client.dart` da versão enviada está em **modo demonstração local** (`isDemoMode = true`), usando `SharedPreferences` sem chamadas HTTP, para apresentação acadêmica. O fluxo HTTPS/JWT descrito vale para a API Django (já implementada e documentada) e para o site web; ao desativar o modo demo, o app passa a usar esse mesmo protocolo.
- **Banco de dados:** `settings.py` usa SQLite, enquanto a ADR 0002 define PostgreSQL. O banco não participa do modelo TCP/IP entre cliente e servidor (acesso local pelo Django); se migrar para PostgreSQL em servidor separado, haveria comunicação adicional via **TCP/5432**.
- **HTTPS:** em desenvolvimento (`runserver`) o tráfego é HTTP em texto claro; em produção, o PythonAnywhere oferece TLS no domínio. O projeto ainda não define parâmetros como `SECURE_SSL_REDIRECT` e cookies `Secure`, recomendados para reforçar o requisito de HTTPS em 100% do tráfego.
- **Integração externa:** o diagrama C4 prevê um sistema externo de confirmação por HTTPS, mas não há código de integração no repositório enviado.

## 5. Evidência Técnica e Justificativa Prática

### 5.1 Diagrama de comunicação

```
[Navegador / App Flutter]  --DNS (UDP 53)-->  [Resolvedor DNS]
        |
        |  HTTPS (TLS) / TCP 443  — JSON + JWT
        v
[Wi-Fi 802.11 / Ethernet 802.3] -> [Roteador/Gateway (NAT)] -> Internet (IP, fibra)
        v
[PythonAnywhere: servidor web WSGI]
        v
[Django 5.2 + DRF + SimpleJWT]  --> regras de negócio (conflito de horários, permissões, auditoria)
        v
[Banco de dados relacional: SQLite (atual) / PostgreSQL (ADR 0002)]
```

O diagrama C4 de contêineres do projeto está em `Docs/modelos/diagramaC4-container.png` (Aplicação Web, API Back-end, Banco de dados e Sistema Externo).

### 5.2 Trecho de configuração (JWT e proteção da API)

```python
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": ("rest_framework_simplejwt.authentication.JWTAuthentication",),
    "DEFAULT_PERMISSION_CLASSES": ("rest_framework.permissions.IsAuthenticated",),
}
SIMPLE_JWT = {"ACCESS_TOKEN_LIFETIME": timedelta(minutes=60),
              "REFRESH_TOKEN_LIFETIME": timedelta(days=7),
              "AUTH_HEADER_TYPES": ("Bearer",)}
SESSION_COOKIE_HTTPONLY = True
CSRF_COOKIE_HTTPONLY = True
X_FRAME_OPTIONS = "DENY"
```

### 5.3 Teste de requisições sugerido (para gerar os prints do relatório)

```bash
# 1) Autenticação — retorna access e refresh
curl -v -X POST https://clecio.pythonanywhere.com/api/token/ \
  -H "Content-Type: application/json" \
  -d '{"username":"USUARIO_TESTE","password":"SENHA_TESTE"}'

# 2) Consulta protegida — usa o token
curl -v https://clecio.pythonanywhere.com/api/appointments/ \
  -H "Authorization: Bearer <access>"

# 3) Camadas de baixo nível
nslookup clecio.pythonanywhere.com    # DNS
traceroute clecio.pythonanywhere.com  # rede/roteamento (tracert no Windows)
```

> &#91;image: image.png\]Requisição `GET /login/` ao servidor Django hospedado no PythonAnywhere, executada com `curl -v`. Mostram-se a resolução DNS (aplicação), a conexão TCP na porta 443 entre o IP de origem e o IP 35.173.69.207 (transporte e rede), a negociação TLS (HTTPS) e a resposta `HTTP/1.1 200 OK` (aplicação).

### 5.4 Impacto das escolhas na prática

| Escolha | Impacto no desempenho, confiabilidade ou funcionamento |
| --- | --- |
| HTTPS/TLS | Cumpre o requisito de LGPD/privacidade (criptografia em trânsito), com pequeno custo de *handshake*, reduzido por reuso de conexão (keep-alive) |
| REST + JSON | Mensagens leves e interoperáveis entre navegador e app; facilita testar a meta de agenda em até 2 s |
| JWT (stateless) | O servidor não guarda sessão do app; reduz carga e simplifica a escala, porém exige expiração curta (60 min) e HTTPS para evitar roubo do token |
| TCP | Evita perdas e duplicidades em agendamentos e prontuários, contribuindo para a integridade da agenda (RN-01/RN-04) |
| IP (v4/v6) | Permite acesso de qualquer rede (clínica, casa, 4G) ao servidor hospedado |
| Ethernet/Wi-Fi | Cabo na recepção favorece estabilidade e baixa latência; Wi-Fi/4G dá mobilidade aos profissionais, com variação de qualidade do sinal |

## 6. Autoavaliação pela Rubrica

| Critério | Onde foi atendido |
| --- | --- |
| Protocolo da Aplicação (3,0) | Seção 2 |
| Cobertura das Camadas TCP/IP (4,0) | Seção 3 (cinco camadas + encapsulamento) |
| Coerência com o Projeto do PI (2,0) | Seções 1, 4 e 5 (baseadas no código e na documentação do repositório) |
| Organização e Clareza (1,0) | Estrutura obrigatória, diagrama, configuração e tabelas |

**Fontes:** repositório do projeto (`README.md`, `Docs/Arquitetura.md`, `Docs/adr/`, `Docs/requisitos-projeto.md`, `backend_django_api/clinic/settings.py`, `clinic/urls.py`, `FLUTTER_API.md`, `app_flutter/lib/src/services/api_client.dart`).
