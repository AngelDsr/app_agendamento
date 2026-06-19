# AgendaEstetica

App de agendamento pessoal para iPhone, voltado a profissional autônoma de estética (design de sobrancelha, micropigmentação e depilação). Funciona 100% offline — todos os dados ficam armazenados localmente no dispositivo.

---

## Decisão técnica

**Swift/SwiftUI + SwiftData (iOS 17+)** — app nativo para iPhone, sem dependências externas.

- **SwiftData** cuida de toda a persistência local automaticamente, sem configuração de banco de dados
- **Charts** (framework nativo do iOS 16+) fornece os gráficos do dashboard
- Sem login, sem nuvem, sem internet necessária para uso diário

---

## Estrutura do projeto

```
AgendaEstetica/
├── AgendaEstetica.xcodeproj/        ← abrir este arquivo no Xcode
└── AgendaEstetica/
    ├── AgendaEsteticaApp.swift
    ├── ContentView.swift              (TabView com 5 abas)
    ├── Models/
    │   ├── Client.swift               (nome, telefone, observações)
    │   ├── Service.swift              (nome, preço padrão, duração, cor)
    │   └── Appointment.swift          (data, preço, status, lembrete)
    ├── Views/
    │   ├── Agenda/                    (calendário mensal + lista do dia + formulário)
    │   ├── Clients/                   (lista com busca, formulário, histórico + estatísticas)
    │   ├── Services/                  (lista reordenável, formulário com paleta de cores)
    │   ├── Dashboard/                 (KPIs, gráfico por dia, pizza por serviço, top clientes)
    │   ├── Import/                    (colar texto → pré-visualização → confirmar)
    │   └── Settings/                  (notificações, lembrete padrão, apagar dados)
    └── Utilities/
        ├── NotificationManager.swift
        ├── AppointmentParser.swift
        └── Extensions.swift
```

---

## Funcionalidades

| Aba | O que faz |
|---|---|
| **Agenda** | Calendário mensal com pontos indicadores + lista de horários do dia. Criar, editar, concluir e excluir agendamentos com swipe. |
| **Clientes** | Cadastro com nome, telefone e observações. Histórico completo de atendimentos e total gasto por cliente. |
| **Serviços** | Lista de serviços com preço padrão, duração e cor. Reordenável por arrastar. |
| **Resumo** | Faturamento e atendimentos por período (hoje / semana / mês / total). Gráficos de barras e pizza. Ranking de clientes. |
| **Ajustes** | Toggle de notificações push, tempo de lembrete padrão, importação de dados, apagar tudo. |

### Importação de dados

A tela de importação aceita texto colado (ex.: exportado do app Notas) no formato:

```
19/06/2026 09:00;Maria Silva;Design de Sobrancelha;80
19/06/2026 10:30;João Santos;Depilação com Cera;60
```

O separador e o formato de data são configuráveis. Uma tela de pré-visualização mostra cada linha interpretada, com destaque para erros, e permite corrigir manualmente antes de confirmar a importação.

### Serviços pré-cadastrados

Na primeira abertura o app já inclui:

| Serviço | Preço padrão | Duração |
|---|---|---|
| Design de Sobrancelha | R$ 80 | 45 min |
| Micropigmentação | R$ 350 | 180 min |
| Depilação com Cera | R$ 60 | 30 min |
| Brow Lamination | R$ 120 | 60 min |
| Henna de Sobrancelha | R$ 50 | 30 min |

---

## Como abrir no Xcode

### Requisitos

- Mac com **Xcode 15** ou superior
- Simulador ou iPhone com **iOS 17.0+**

### Passos

1. Copie a pasta `AgendaEstetica/` para o Mac
2. Dê dois cliques em **`AgendaEstetica.xcodeproj`** para abrir no Xcode
3. No seletor de destino (barra superior), escolha um simulador iPhone ou seu iPhone conectado
4. Pressione **`Cmd + R`** para compilar e rodar

> Se aparecer um erro de assinatura (_Signing_), vá em **Targets → AgendaEstetica → Signing & Capabilities**, marque _Automatically manage signing_ e selecione seu Apple ID.

---

## Paleta de cores

| Elemento | Cor |
|---|---|
| Acento principal | `#C27BA0` (malva rosado) |
| Concluído | `#27AE60` (verde) |
| Cancelado | vermelho do sistema |
| Não compareceu | laranja do sistema |
| Agendado | azul do sistema |
