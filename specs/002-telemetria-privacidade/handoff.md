# CAVEMAN HANDOFF v1 — MB-002

APP: Miau Boom
WORKSTREAM: MB-002 / M1 telemetria
STATE: PARTIAL — primeira implementação isolada, não homologada
MODE: ADVANCE
BASE: master 700b8602d9c4d36ec554c8f4cd6e038927000828
BRANCH: feat/mb-002-telemetry-core
CLAIM: Telemetry.luau, tests/telemetry.luau, workflow/check.yml, este handoff; sem alteração do servidor ativo ou schema.
SPEC / ADR: MB-002; D02 candidato, somente recorte reversível de catálogo.

DONE:
- PR #2 integrado em 1cc270288e57de22ed48ae8e114f9e501a6278c7; gates M0 reais pendentes não bloqueiam desenvolvimento conforme política SIGA local.
- Módulo puro server-only Telemetry (commit 621be0ad6635991780e4378706ff7047f3d05e3d), catálogo restrito: session_ready, first_care, care_completed, save_result; sem dados pessoais, texto livre, identificadores customizados ou persistência.
- Fixtures de sucesso, dedupe por sessão, rejeição de valores inválidos e falha de sink (commit ef617ac5f063d15743c9424895926b8e4d6bf8c3).
- CI inclui teste Telemetry e contrato SIGA; verificar execução exata. Não declarar AC1–AC6 PASS com base em código ou fixture não executada.

GATES:
- Nenhum envio analítico ativo, integração com Main.server e AnalyticsService não implementadas. Não publicar funcionalidade ou coletar dados reais sem homologação.
- O sink injetado deve ser não bloqueante; adaptador Roblox deverá usar entrega assíncrona bounded, rate limit e descartar falhas. Não passar payload de cliente.
- D02 ainda precisa consolidar versão/build, eventos de estágio/BOOM/herdeiro, rejeições agregadas, métricas e denominadores. Não alterar gameplay.
- M0 tem homologação real pendiente, não é bloqueio global de desenvolvimento.

NEXT:
1. Integrar observações confirmadas de R.apply/Save com feature flag OFF e adaptador assíncrono limitado; validar documentação oficial Roblox antes da API nativa.
2. Adicionar fixtures de jornadas, crescimento/BOOM e seleção, validar dedupe de funil. Preparar relatório agregado e regras de amostra insuficiente.
3. Enquanto homologação externa estiver pendente, continuar próximos incrementos compatíveis (MB-003 etc.) sem declarar validação fictícia.
4. Retomar alinhamento G1–G8 de MB-005/009/010/011 antes de implementar os domínios afetados.

VERIFY-FIRST: consultar HEADs, PRs/claims e CI por revisão, sem duplicar trabalho ou publicar automaticamente.
