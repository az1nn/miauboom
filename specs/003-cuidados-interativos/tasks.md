# Tarefas SDD — MB-003
**Estado:** todas pendentes. **Marco:** M1. **Dependências:** MB-001, MB-002.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-003-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-003-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-003-T01.
- [ ] **MB-003-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-003-T02.
- [ ] **MB-003-T04** [IMPLEMENTAÇÃO] Auditar Rules, Hud e Room; definir config de balanceamento e matriz de elegibilidade.  
  Depende de: MB-003-T03.
- [ ] **MB-003-T05** [IMPLEMENTAÇÃO] Implementar regras puras, razão de recusa, cooldown/idempotência e testes.  
  Depende de: MB-003-T04.
- [ ] **MB-003-T06** [IMPLEMENTAÇÃO] Mapear objetos/imagens e gato a alvos de toque e foco da própria cena; animar após aceite.  
  Depende de: MB-003-T05.
- [ ] **MB-003-T07** [IMPLEMENTAÇÃO] Implementar pistas, feedback, acessibilidade e diversidade limitada.  
  Depende de: MB-003-T06.
- [ ] **MB-003-T08** [IMPLEMENTAÇÃO] Executar playtests de rotina, calibrar decaimento e registrar configuração encontrada.  
  Depende de: MB-003-T07.
- [ ] **MB-003-T09** [GATE] Executar e registrar todos os critérios MB-003-AC1, MB-003-AC2, MB-003-AC3, MB-003-AC4, MB-003-AC5, MB-003-AC6, MB-003-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-003-T08.
- [ ] **MB-003-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-003-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-003-AC1 | MB-003-T09 | A preencher |
| MB-003-AC2 | MB-003-T09 | A preencher |
| MB-003-AC3 | MB-003-T09 | A preencher |
| MB-003-AC4 | MB-003-T09 | A preencher |
| MB-003-AC5 | MB-003-T09 | A preencher |
| MB-003-AC6 | MB-003-T09 | A preencher |
| MB-003-AC7 | MB-003-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
