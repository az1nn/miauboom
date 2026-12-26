# Tarefas SDD — MB-007
**Estado:** todas pendentes. **Marco:** M2. **Dependências:** MB-005, MB-004.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-007-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-007-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-007-T01.
- [ ] **MB-007-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-007-T02.
- [ ] **MB-007-T04** [IMPLEMENTAÇÃO] Decidir ADR de pontos remanescentes, cap de efeitos e catálogo mínimo desbloqueável.  
  Depende de: MB-007-T03.
- [ ] **MB-007-T05** [IMPLEMENTAÇÃO] Implementar migração de stats/skills com fixtures e resolver de efeitos puro.  
  Depende de: MB-007-T04.
- [ ] **MB-007-T06** [IMPLEMENTAÇÃO] Implementar train e unlock com testes de fronteira/replay/combinações.  
  Depende de: MB-007-T05.
- [ ] **MB-007-T07** [IMPLEMENTAÇÃO] Atualizar HUD e integração com interações/personality, sem quebrar v1.  
  Depende de: MB-007-T06.
- [ ] **MB-007-T08** [IMPLEMENTAÇÃO] Executar simulação econômica/50 gerações; calibrar por playtests.  
  Depende de: MB-007-T07.
- [ ] **MB-007-T09** [GATE] Executar e registrar todos os critérios MB-007-AC1, MB-007-AC2, MB-007-AC3, MB-007-AC4, MB-007-AC5, MB-007-AC6, MB-007-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-007-T08.
- [ ] **MB-007-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-007-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-007-AC1 | MB-007-T09 | A preencher |
| MB-007-AC2 | MB-007-T09 | A preencher |
| MB-007-AC3 | MB-007-T09 | A preencher |
| MB-007-AC4 | MB-007-T09 | A preencher |
| MB-007-AC5 | MB-007-T09 | A preencher |
| MB-007-AC6 | MB-007-T09 | A preencher |
| MB-007-AC7 | MB-007-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
