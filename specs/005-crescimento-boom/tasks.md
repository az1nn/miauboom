# Tarefas SDD — MB-005
**Estado:** todas pendentes. **Marco:** M1. **Dependências:** MB-003, MB-004.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-005-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-005-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-005-T01.
- [ ] **MB-005-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-005-T02.
- [ ] **MB-005-T04** [IMPLEMENTAÇÃO] Extrair config de crescimento; testes de limiar/migração.  
  Depende de: MB-005-T03.
- [ ] **MB-005-T05** [IMPLEMENTAÇÃO] Implementar boomId, snapshot e escolha idempotente persistente, testar conflitos.  
  Depende de: MB-005-T04.
- [ ] **MB-005-T06** [IMPLEMENTAÇÃO] Criar animações estágios/BOOM e máscara de redução de movimento.  
  Depende de: MB-005-T05.
- [ ] **MB-005-T07** [IMPLEMENTAÇÃO] Integrar revelação e seleção dos filhotes na cena, retomada e desempenho mobile.  
  Depende de: MB-005-T06.
- [ ] **MB-005-T08** [IMPLEMENTAÇÃO] Calibrar curva e executar regressão de pelo menos 50 gerações.  
  Depende de: MB-005-T07.
- [ ] **MB-005-T09** [GATE] Executar e registrar todos os critérios MB-005-AC1, MB-005-AC2, MB-005-AC3, MB-005-AC4, MB-005-AC5, MB-005-AC6, MB-005-AC7; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-005-T08.
- [ ] **MB-005-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-005-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-005-AC1 | MB-005-T09 | A preencher |
| MB-005-AC2 | MB-005-T09 | A preencher |
| MB-005-AC3 | MB-005-T09 | A preencher |
| MB-005-AC4 | MB-005-T09 | A preencher |
| MB-005-AC5 | MB-005-T09 | A preencher |
| MB-005-AC6 | MB-005-T09 | A preencher |
| MB-005-AC7 | MB-005-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
