# Tarefas SDD — MB-002
**Estado:** todas pendentes. **Marco:** M1. **Dependências:** MB-001.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-002-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-002-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-002-T01.
- [ ] **MB-002-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-002-T02.
- [ ] **MB-002-T04** [IMPLEMENTAÇÃO] Definir catálogo de eventos e métricas/ADR de privacidade.  
  Depende de: MB-002-T03.
- [ ] **MB-002-T05** [IMPLEMENTAÇÃO] Implementar interface adaptadora testável e validação de payload.  
  Depende de: MB-002-T04.
- [ ] **MB-002-T06** [IMPLEMENTAÇÃO] Instrumentar v0.1 em pontos confirmados e testes de falha/desduplicação.  
  Depende de: MB-002-T05.
- [ ] **MB-002-T07** [IMPLEMENTAÇÃO] Configurar Creator Analytics na experiência de teste e validar jornadas.  
  Depende de: MB-002-T06.
- [ ] **MB-002-T08** [IMPLEMENTAÇÃO] Criar protocolo de experimentos e relatório de leitura por versão.  
  Depende de: MB-002-T07.
- [ ] **MB-002-T09** [GATE] Executar e registrar todos os critérios MB-002-AC1, MB-002-AC2, MB-002-AC3, MB-002-AC4, MB-002-AC5, MB-002-AC6; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-002-T08.
- [ ] **MB-002-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-002-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-002-AC1 | MB-002-T09 | A preencher |
| MB-002-AC2 | MB-002-T09 | A preencher |
| MB-002-AC3 | MB-002-T09 | A preencher |
| MB-002-AC4 | MB-002-T09 | A preencher |
| MB-002-AC5 | MB-002-T09 | A preencher |
| MB-002-AC6 | MB-002-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
