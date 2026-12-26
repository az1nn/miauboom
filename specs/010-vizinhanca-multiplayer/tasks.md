# Tarefas SDD — MB-010
**Estado:** todas pendentes. **Marco:** M4. **Dependências:** MB-009, MB-008, MB-002.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-010-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-010-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-010-T01.
- [ ] **MB-010-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-010-T02.
- [ ] **MB-010-T04** [IMPLEMENTAÇÃO] ADR de modelo multiplayer/projeção, segurança e capacidade; validar política e APIs atuais Roblox.  
  Depende de: MB-010-T03.
- [ ] **MB-010-T05** [IMPLEMENTAÇÃO] Construir hub mínimo, VisitPolicy e fluxo opt-in expiração/revogação.  
  Depende de: MB-010-T04.
- [ ] **MB-010-T06** [IMPLEMENTAÇÃO] Implementar projeções sanitizadas e testes de autorização/adversariais.  
  Depende de: MB-010-T05.
- [ ] **MB-010-T07** [IMPLEMENTAÇÃO] Adicionar atividade cooperativa e BOOM opcional; testar concorrência real.  
  Depende de: MB-010-T06.
- [ ] **MB-010-T08** [IMPLEMENTAÇÃO] Medir 2/4/8 clientes em Studio/teste privado, revisar moderação e performance.  
  Depende de: MB-010-T07.
- [ ] **MB-010-T09** [GATE] Executar e registrar todos os critérios MB-010-AC1, MB-010-AC2, MB-010-AC3, MB-010-AC4, MB-010-AC5, MB-010-AC6, MB-010-AC7, MB-010-AC8; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-010-T08.
- [ ] **MB-010-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-010-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-010-AC1 | MB-010-T09 | A preencher |
| MB-010-AC2 | MB-010-T09 | A preencher |
| MB-010-AC3 | MB-010-T09 | A preencher |
| MB-010-AC4 | MB-010-T09 | A preencher |
| MB-010-AC5 | MB-010-T09 | A preencher |
| MB-010-AC6 | MB-010-T09 | A preencher |
| MB-010-AC7 | MB-010-T09 | A preencher |
| MB-010-AC8 | MB-010-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
