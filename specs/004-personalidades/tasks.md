# Tarefas SDD — MB-004
**Estado:** todas pendentes. **Marco:** M1. **Dependências:** MB-003.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-004-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-004-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-004-T01.
- [ ] **MB-004-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-004-T02.
- [ ] **MB-004-T04** [IMPLEMENTAÇÃO] Definir catálogo/personality effects, identidade visual e fixtures.  
  Depende de: MB-004-T03.
- [ ] **MB-004-T05** [IMPLEMENTAÇÃO] Implementar migração, validação e efeitos limitados no domínio.  
  Depende de: MB-004-T04.
- [ ] **MB-004-T06** [IMPLEMENTAÇÃO] Construir behavior presenter com cancelamento e objetos favoritos.  
  Depende de: MB-004-T05.
- [ ] **MB-004-T07** [IMPLEMENTAÇÃO] Integrar HUD/ícones e animações; testar os cinco perfis.  
  Depende de: MB-004-T06.
- [ ] **MB-004-T08** [IMPLEMENTAÇÃO] Testar replay, mobile, transições care/choose e ajustar balanceamento.  
  Depende de: MB-004-T07.
- [ ] **MB-004-T09** [GATE] Executar e registrar todos os critérios MB-004-AC1, MB-004-AC2, MB-004-AC3, MB-004-AC4, MB-004-AC5, MB-004-AC6; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-004-T08.
- [ ] **MB-004-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-004-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-004-AC1 | MB-004-T09 | A preencher |
| MB-004-AC2 | MB-004-T09 | A preencher |
| MB-004-AC3 | MB-004-T09 | A preencher |
| MB-004-AC4 | MB-004-T09 | A preencher |
| MB-004-AC5 | MB-004-T09 | A preencher |
| MB-004-AC6 | MB-004-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
