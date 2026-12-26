# Tarefas SDD — MB-001
**Estado:** todas pendentes. **Marco:** M0. **Dependências:** Nenhuma; é o ponto de entrada..

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-001-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-001-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-001-T01.
- [ ] **MB-001-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-001-T02.
- [ ] **MB-001-T04** [IMPLEMENTAÇÃO] Reconciliar fontes/CI e registrar baseline; definir inventário e evidências.  
  Depende de: MB-001-T03.
- [ ] **MB-001-T05** [IMPLEMENTAÇÃO] Criar fixtures de schema e testes de domínio/save/remotes; executar build.  
  Depende de: MB-001-T04.
- [ ] **MB-001-T06** [IMPLEMENTAÇÃO] Validar Studio desktop, mobile e dois clientes; anotar defeitos.  
  Depende de: MB-001-T05.
- [ ] **MB-001-T07** [IMPLEMENTAÇÃO] Criar universo restrito de teste, validar filtro, DataStore, concorrência/shutdown.  
  Depende de: MB-001-T06.
- [ ] **MB-001-T08** [IMPLEMENTAÇÃO] Documentar ADR de concorrência, resultados e correções; rerodar regressões.  
  Depende de: MB-001-T07.
- [ ] **MB-001-T09** [GATE] Executar e registrar todos os critérios MB-001-AC1, MB-001-AC2, MB-001-AC3, MB-001-AC4, MB-001-AC5, MB-001-AC6, MB-001-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-001-T08.
- [ ] **MB-001-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-001-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-001-AC1 | MB-001-T09 | A preencher |
| MB-001-AC2 | MB-001-T09 | A preencher |
| MB-001-AC3 | MB-001-T09 | A preencher |
| MB-001-AC4 | MB-001-T09 | A preencher |
| MB-001-AC5 | MB-001-T09 | A preencher |
| MB-001-AC6 | MB-001-T09 | A preencher |
| MB-001-AC7 | MB-001-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
