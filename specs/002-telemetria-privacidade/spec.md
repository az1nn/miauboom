# MB-002 — Telemetria, funil e qualidade
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M1 · **Dependências:** MB-001  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Medir diversão, fricção e estabilidade antes de modificar balanceamento, com dados mínimos e proteção infantil.

## Escopo
- Instrumentação de eventos de domínio confirmados pelo servidor, funil FTUE, diagnóstico de performance e dashboard Roblox Creator Analytics.
- Métricas agregadas por versão/coorte e plano de experimentos controlados, sem otimizar por pressão de uso.

## Fora de escopo
- Backend externo, coleta de nomes/chat/PII, perfilamento individual, retenção forçada e publicidade.

## Histórias de usuário
### MB-002-US01 — P1

Como game designer, quero saber onde a primeira sessão falha para melhorar a compreensão.
### MB-002-US02 — P1

Como engenheiro, quero detectar problemas de salvamento e de desempenho sem registrar dados sensíveis.
### MB-002-US03 — P2

Como responsável por produto, quero comparar versões com métricas agregadas e playtests qualitativos.

## Requisitos funcionais e invariantes
- **MB-002-FR01:** Registrar somente ações aceitas para métricas de progresso; eventos rejeitados por código de erro agregado e rate-limited.
- **MB-002-FR02:** Definir taxonomia versionada: session_ready, first_care, care_completed, growth_stage, boom_started, boom_completed, heir_selected, tutorial_step, save_result, purchase_confirmed, visit_completed (últimos só quando implementados).
- **MB-002-FR03:** Medir tempo até primeiro cuidado, abandono inicial, conclusão do primeiro BOOM, seleção de herdeiro, diversidade de cuidados, D1/D7 e sessão com amigos; denominadores e janela explicitados.
- **MB-002-FR04:** Não enviar nome, texto livre, UserId como propriedade customizada, chat, inventário bruto ou IDs de terceiros; usar serviços nativos com campos enumerados e agregados.
- **MB-002-FR05:** Falha de telemetria não impede gameplay nem salvamento; tratar limites do serviço, fila bounded, amostragem de diagnósticos e supressão de spam.
- **MB-002-FR06:** Cada experimento altera uma hipótese por vez, explicita grupo/versão, tamanho observado e métrica de qualidade; sem streak coercivo ou objetivo de maximizar minutos.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-002-AC1 | Quando ação é aceita uma vez, evento de cuidado é emitido uma vez; rejeição não aumenta progresso medido. | Pendente |
| MB-002-AC2 | Quando receber payload inválido ou evento repetido, sanitização/desduplicação impede campos livres e duplicação do funil. | Pendente |
| MB-002-AC3 | Quando serviço analítico falha, ações e save continuam normalmente. | Pendente |
| MB-002-AC4 | Quando simular 3 jornadas (completa, abandono, reconexão), relatórios e denominadores refletem os resultados sem confundir jogador e sessão. | Pendente |
| MB-002-AC5 | Quando ferramenta auditada, nenhum campo sensível ou texto livre aparece. | Pendente |
| MB-002-AC6 | Quando não houver amostra/coorte suficiente, dashboard não declara melhoria ou causalidade. | Pendente |

## Indicadores de sucesso
- Tempo até primeiro cuidado; first-play bounce; BOOM e heir conversion; D1/D7; erro de save; performance mobile; nenhum dado sensível nos eventos.

## Riscos e limites
- Ferramentas de analytics podem variar; checar documentação Roblox atual antes de usar APIs.
- Amostras pequenas e efeito sazonal podem distorcer medidas; não inferir causalidade.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-002-FR01 | MB-002-AC1, MB-002-AC2 | MB-002-T09 | NOT_RUN |
| MB-002-FR02 | MB-002-AC1, MB-002-AC4, MB-002-AC5 | MB-002-T09 | NOT_RUN |
| MB-002-FR03 | MB-002-AC4, MB-002-AC6 | MB-002-T09 | NOT_RUN |
| MB-002-FR04 | MB-002-AC2, MB-002-AC5 | MB-002-T09 | NOT_RUN |
| MB-002-FR05 | MB-002-AC3 | MB-002-T09 | NOT_RUN |
| MB-002-FR06 | MB-002-AC4, MB-002-AC6 | MB-002-T09 | NOT_RUN |
