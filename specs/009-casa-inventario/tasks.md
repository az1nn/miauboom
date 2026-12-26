# Tarefas SDD — MB-009
**Estado:** todas pendentes. **Marco:** M3. **Dependências:** MB-003, MB-005, MB-008.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-009-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-009-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-009-T01.
- [ ] **MB-009-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-009-T02.
- [ ] **MB-009-T04** [IMPLEMENTAÇÃO] Definir catálogo, slots, assets originais e migração legacy ownership.  
  Depende de: MB-009-T03.
- [ ] **MB-009-T05** [IMPLEMENTAÇÃO] Implementar compra e layout server-side com validação/idempotência.  
  Depende de: MB-009-T04.
- [ ] **MB-009-T06** [IMPLEMENTAÇÃO] Criar preview/editor por slots e objetos interativos.  
  Depende de: MB-009-T05.
- [ ] **MB-009-T07** [IMPLEMENTAÇÃO] Persistir layout e renderizar reconstrução BOOM; testes móveis.  
  Depende de: MB-009-T06.
- [ ] **MB-009-T08** [IMPLEMENTAÇÃO] Validar compra/reconnect/conflitos e balancear preços por moedas.  
  Depende de: MB-009-T07.
- [ ] **MB-009-T09** [GATE] Executar e registrar todos os critérios MB-009-AC1, MB-009-AC2, MB-009-AC3, MB-009-AC4, MB-009-AC5, MB-009-AC6, MB-009-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-009-T08.
- [ ] **MB-009-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-009-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-009-AC1 | MB-009-T09 | A preencher |
| MB-009-AC2 | MB-009-T09 | A preencher |
| MB-009-AC3 | MB-009-T09 | A preencher |
| MB-009-AC4 | MB-009-T09 | A preencher |
| MB-009-AC5 | MB-009-T09 | A preencher |
| MB-009-AC6 | MB-009-T09 | A preencher |
| MB-009-AC7 | MB-009-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
