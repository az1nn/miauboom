# Tarefas SDD — MB-011
**Estado:** todas pendentes. **Marco:** M5. **Dependências:** MB-009, MB-002, MB-001.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-011-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-011-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-011-T01.
- [ ] **MB-011-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-011-T02.
- [ ] **MB-011-T04** [IMPLEMENTAÇÃO] Revisar política atual Roblox e decidir produto/pass/entitlement por ADR; definir catálogo sem poder.  
  Depende de: MB-011-T03.
- [ ] **MB-011-T05** [IMPLEMENTAÇÃO] Implementar allowlist e entitlement/receipt adaptador com ledger durable e testes failure/replay.  
  Depende de: MB-011-T04.
- [ ] **MB-011-T06** [IMPLEMENTAÇÃO] Integrar fluxo nativo e UX cosmética clara; garantir paridade gratuita.  
  Depende de: MB-011-T05.
- [ ] **MB-011-T07** [IMPLEMENTAÇÃO] Testar Sandbox/experiência autorizada com mecanismos oficiais, concorrência e rollback.  
  Depende de: MB-011-T06.
- [ ] **MB-011-T08** [IMPLEMENTAÇÃO] Revisar privacidade infantil, suporte/reconciliação e obter autorização explícita para flag on.  
  Depende de: MB-011-T07.
- [ ] **MB-011-T09** [GATE] Executar e registrar todos os critérios MB-011-AC1, MB-011-AC2, MB-011-AC3, MB-011-AC4, MB-011-AC5, MB-011-AC6, MB-011-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-011-T08.
- [ ] **MB-011-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-011-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-011-AC1 | MB-011-T09 | A preencher |
| MB-011-AC2 | MB-011-T09 | A preencher |
| MB-011-AC3 | MB-011-T09 | A preencher |
| MB-011-AC4 | MB-011-T09 | A preencher |
| MB-011-AC5 | MB-011-T09 | A preencher |
| MB-011-AC6 | MB-011-T09 | A preencher |
| MB-011-AC7 | MB-011-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
