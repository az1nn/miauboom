# Tarefas SDD — MB-006
**Estado:** todas pendentes. **Marco:** M1. **Dependências:** MB-002, MB-003, MB-005.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-006-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-006-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-006-T01.
- [ ] **MB-006-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-006-T02.
- [ ] **MB-006-T04** [IMPLEMENTAÇÃO] Mapear jornada e wireframes responsivos; revisão de conteúdo infantil.  
  Depende de: MB-006-T03.
- [ ] **MB-006-T05** [IMPLEMENTAÇÃO] Implementar state machine FTUE com eventos confirmados e dismiss/resume.  
  Depende de: MB-006-T04.
- [ ] **MB-006-T06** [IMPLEMENTAÇÃO] Refinar foco, ícones, pistas e localização na cena; manter ajustes de movimento/som em contexto dispensável.  
  Depende de: MB-006-T05.
- [ ] **MB-006-T07** [IMPLEMENTAÇÃO] Validar toque e acessibilidade em telas/dispositivos reais.  
  Depende de: MB-006-T06.
- [ ] **MB-006-T08** [IMPLEMENTAÇÃO] Executar playtests guiados e livres, medir abandono e corrigir maiores fricções.  
  Depende de: MB-006-T07.
- [ ] **MB-006-T09** [GATE] Executar e registrar todos os critérios MB-006-AC1, MB-006-AC2, MB-006-AC3, MB-006-AC4, MB-006-AC5, MB-006-AC6; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-006-T08.
- [ ] **MB-006-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-006-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-006-AC1 | MB-006-T09 | A preencher |
| MB-006-AC2 | MB-006-T09 | A preencher |
| MB-006-AC3 | MB-006-T09 | A preencher |
| MB-006-AC4 | MB-006-T09 | A preencher |
| MB-006-AC5 | MB-006-T09 | A preencher |
| MB-006-AC6 | MB-006-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
