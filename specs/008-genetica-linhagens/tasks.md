# Tarefas SDD — MB-008
**Estado:** todas pendentes. **Marco:** M2. **Dependências:** MB-005, MB-007.

Cada tarefa deve deixar evidência (diff, teste, ADR ou relatório) e ser pequena o suficiente para revisão. Não marcar concluída só porque uma descrição foi criada. Executar na ordem indicada salvo replanejamento explícito. Não há execução concorrente sobre os mesmos módulos de domínio/save sem coordenação e reconciliação.

## Backlog
- [ ] **MB-008-T01** [GATE] Reconciliar fontes, revisão, dependências e reproduzir baseline; registrar divergências e claims.  
  Depende de: dependências da spec.
- [ ] **MB-008-T02** [GATE] Revisar requisitos, critérios e ADRs; confirmar parâmetros, catálogo e contratos; atualizar spec antes de mudança.  
  Depende de: MB-008-T01.
- [ ] **MB-008-T03** [GATE] Criar fixtures/casos de aceitação com cenário de sucesso, fronteira e falha antes de mudanças funcionais.  
  Depende de: MB-008-T02.
- [ ] **MB-008-T04** [IMPLEMENTAÇÃO] Definir trait catalog, objetivos, regra de herança, política de armazenamento e ADRs.  
  Depende de: MB-008-T03.
- [ ] **MB-008-T05** [IMPLEMENTAÇÃO] Implementar identidades, migração, seed/opções e validação de compatibilidade.  
  Depende de: MB-008-T04.
- [ ] **MB-008-T06** [IMPLEMENTAÇÃO] Implementar commit atômico e testes de concorrência/idempotência.  
  Depende de: MB-008-T05.
- [ ] **MB-008-T07** [IMPLEMENTAÇÃO] Construir escolha comparativa e árvore/álbum paginados; registrar descoberta.  
  Depende de: MB-008-T06.
- [ ] **MB-008-T08** [IMPLEMENTAÇÃO] Stress de 1000 gerações, tamanho/latência, regressão DataStore real e playtests.  
  Depende de: MB-008-T07.
- [ ] **MB-008-T09** [GATE] Executar e registrar todos os critérios MB-008-AC1, MB-008-AC2, MB-008-AC3, MB-008-AC4, MB-008-AC5, MB-008-AC6, MB-008-AC7, MB-008-AC8; rodar testes novos, regressão, Studio e serviço real onde aplicável; falha crítica bloqueia.  
  Depende de: MB-008-T08.
- [ ] **MB-008-T10** [GATE] Atualizar docs/changelog, manifest/evidências, handoff, flags e revisar gate de saída; solicitar decisão de promoção quando necessária.  
  Depende de: MB-008-T09.

## Rastreabilidade de validação
| Critério | Tarefa que comprova | Evidência |
|---|---|---|
| MB-008-AC1 | MB-008-T09 | A preencher |
| MB-008-AC2 | MB-008-T09 | A preencher |
| MB-008-AC3 | MB-008-T09 | A preencher |
| MB-008-AC4 | MB-008-T09 | A preencher |
| MB-008-AC5 | MB-008-T09 | A preencher |
| MB-008-AC6 | MB-008-T09 | A preencher |
| MB-008-AC7 | MB-008-T09 | A preencher |
| MB-008-AC8 | MB-008-T09 | A preencher |

## Definition of Done
- [ ] Nenhum requisito obrigatório sem implementação/teste ou decisão explícita.
- [ ] Critérios verificados; falhas e bloqueios preservados.
- [ ] CI/compilação/build reproduzíveis; evidências reais quando exigidas.
- [ ] Fonte canônica e docs atualizadas; sem mudanças fora do escopo.
- [ ] Handoff e próximo passo identificados; sem merge/publicação automáticos.
