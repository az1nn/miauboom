# Tarefas SDD — MB-012
**Estado:** todas pendentes. **Marco:** M5. **Dependências:** MB-006, MB-008, MB-009, MB-010, MB-011, MB-013, MB-014.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-012-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-012-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-012-T01.
- [ ] **MB-012-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-012-T02.
- [ ] **MB-012-T04** [IMPLEMENTAÇÃO] Reconciliar specs, backlog, flags, SHA e evidências; fechar P0.  
  Depende de: MB-012-T03.
- [ ] **MB-012-T05** [IMPLEMENTAÇÃO] Executar matriz de jornada, falhas, mobile, multiplayer e compras quando ON.  
  Depende de: MB-012-T04.
- [ ] **MB-012-T06** [IMPLEMENTAÇÃO] Medir performance e fazer revisão de segurança, acessibilidade e assets.  
  Depende de: MB-012-T05.
- [ ] **MB-012-T07** [IMPLEMENTAÇÃO] Preparar thumbnail/descrição e painel de aquisição; exercitar runbook/rollback.  
  Depende de: MB-012-T06.
- [ ] **MB-012-T08** [IMPLEMENTAÇÃO] Gerar relatório GO/NO-GO e solicitar autorização de publicação; pós-release observar qualidade.  
  Depende de: MB-012-T07.
- [ ] **MB-012-T09** [GATE] Executar e registrar todos os critérios MB-012-AC1, MB-012-AC2, MB-012-AC3, MB-012-AC4, MB-012-AC5, MB-012-AC6, MB-012-AC7, MB-012-AC8; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-012-T08.
- [ ] **MB-012-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-012-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-012-AC1 | MB-012-T09 | A preencher |
| MB-012-AC2 | MB-012-T09 | A preencher |
| MB-012-AC3 | MB-012-T09 | A preencher |
| MB-012-AC4 | MB-012-T09 | A preencher |
| MB-012-AC5 | MB-012-T09 | A preencher |
| MB-012-AC6 | MB-012-T09 | A preencher |
| MB-012-AC7 | MB-012-T09 | A preencher |
| MB-012-AC8 | MB-012-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
