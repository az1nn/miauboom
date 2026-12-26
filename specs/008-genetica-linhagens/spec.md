# MB-008 — Genética, herança, álbum e linhagens
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M2 · **Dependências:** MB-005, MB-007  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Criar progressão familiar de longo prazo com dois descendentes significativos, registro histórico e objetivos de descoberta não predatórios.

## Escopo
- IDs estáveis e características herdáveis (pelagem, olhos, cauda, personalidade e habilidades); geração determinística de duas alternativas, álbum e árvore genealógica.
- Descobertas por objetivos transparentes, comparação de descendentes, preservação do gato predecessor e filho não selecionado como memória.

## Fora de escopo
- Dois gatos ativos simultâneos, trocas/cruzamentos entre jogadores, gacha pago, genética biológica realista, probabilidades de Robux.

## Histórias de usuário
### MB-008-US01 — P1

Como jogador, quero comparar dois filhotes e decidir qual continua a família.
### MB-008-US02 — P1

Como jogador, quero rever minhas gerações e as características descobertas.
### MB-008-US03 — P2

Como colecionador, quero saber como desbloquear características por atividades variadas, sem depender de compras aleatórias.

## Requisitos funcionais e invariantes
- **MB-008-FR01:** Cada gato recebe catId estável único por família e parentId opcional; geração monotônica. O fundador tem origem sem pai; histórico antigo sem dados não é inventado.
- **MB-008-FR02:** Cada BOOM produz exatamente 2 opções distintas quando catálogo permite; seed do servidor persistida ou opções completas armazenadas antes de mostrar; não rerrolar ao reconectar, trocar servidor ou repetir pedido.
- **MB-008-FR03:** Modelo genético simples de traits por locus (pelagem, olhos, cauda) com catálogo de compatibilidade visual, herança canônica e mutação/descoberta limitada. Regra real de seleção deve ser versionada e aprovada em ADR; candidato: preferir traços parentais + opção alternativa de catálogo desbloqueado por objetivos.
- **MB-008-FR04:** Cada opção explicita benefícios, personalidade e aparência; stats/skills legados persistem, bônus do herdeiro ≤ cap. Herança não permite perda arbitrária do legado.
- **MB-008-FR05:** A seleção registra predecessor e ambas as opções com status selected/not_selected; apenas escolhido vira gato ativo. O não escolhido é memória, não pet negociável/ativo.
- **MB-008-FR06:** Álbum exibe genealogia, características inéditas e marcos, sem ranking de raridade paga; descoberta por objetivos visíveis, sem FOMO.
- **MB-008-FR07:** Controlar tamanho DataStore: histórico detalhado bounded (proposta últimas 50 gerações, decisão por teste de tamanho), resumos/índices permanentes compactos e contador total; não descartar registro sem comunicação e política ADR.
- **MB-008-FR08:** Migração v1 em choose preserva opções já determinadas antes de aplicar novo gerador. Replays não alteram seed ou histórico. Identidade de legado sem nome filtrado não é compartilhada.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-008-AC1 | Geração de opções é determinística para o mesmo boomId/seed/catalogVersion; reconectar mostra as mesmas duas. | Pendente |
| MB-008-AC2 | As opções são válidas e comparáveis; traits e assets compatíveis, stats no cap e benefícios conhecidos antes de selecionar. | Pendente |
| MB-008-AC3 | Dois picks concorrentes/replay resultam em uma única geração, predecessor registrado uma vez e um único gato ativo. | Pendente |
| MB-008-AC4 | Álbum mostra predecessor, escolhido e não escolhido como memória; histórico v1 ausente não é fabricado. | Pendente |
| MB-008-AC5 | Objetivos liberam traits previstos gratuitamente, sem compra nem reroll pago. | Pendente |
| MB-008-AC6 | Teste de 1000 gerações e snapshot serializado respeita orçamento/política de tamanho, consulta paginada e compactação coerente. | Pendente |
| MB-008-AC7 | Migração de choose legado mantém as alternativas observadas; falha de persistência não apaga história nem concede herança dupla. | Pendente |
| MB-008-AC8 | Troca de versão de catálogo não muda opções de BOOM já materializadas; traits descontinuados têm fallback visual documentado. | Pendente |

## Indicadores de sucesso
- Taxa de escolha, diversidade de traits/objetivos, consultas ao álbum, invariantes em 1000 gerações; feedback qualitativo sobre vínculo.

## Riscos e limites
- Histórico ilimitado pode exceder budget de armazenamento; limite testado e política de compactação tornam isso explícito.
- Catálogo alterado não deve invalidar descendente persistido; manter IDs históricos.
- Duas sessões com mesma revisão: garantir commit correto e reconciliação persistente.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-008-FR01 | MB-008-AC4, MB-008-AC6 | MB-008-T09 | NOT_RUN |
| MB-008-FR02 | MB-008-AC1, MB-008-AC2 | MB-008-T09 | NOT_RUN |
| MB-008-FR03 | MB-008-AC1, MB-008-AC2, MB-008-AC5, MB-008-AC8 | MB-008-T09 | NOT_RUN |
| MB-008-FR04 | MB-008-AC2, MB-008-AC3 | MB-008-T09 | NOT_RUN |
| MB-008-FR05 | MB-008-AC3, MB-008-AC4 | MB-008-T09 | NOT_RUN |
| MB-008-FR06 | MB-008-AC4, MB-008-AC5 | MB-008-T09 | NOT_RUN |
| MB-008-FR07 | MB-008-AC6 | MB-008-T09 | NOT_RUN |
| MB-008-FR08 | MB-008-AC7, MB-008-AC8 | MB-008-T09 | NOT_RUN |
