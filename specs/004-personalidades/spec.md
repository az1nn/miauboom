# MB-004 — Personalidades e comportamento
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M1 · **Dependências:** MB-003  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Dar identidade perceptível a cada gato através de preferências e comportamento carismático, sem tornar uma personalidade superior universalmente.

## Escopo
- Cinco perfis iniciais: brincalhão, dorminhoco, curioso, carinhoso, bagunceiro; preferências, animações e pequenos efeitos balanceados.
- Comportamento ocioso contextual e endereçamento de objetos no diorama; integração com herança futura.

## Fora de escopo
- IA generativa, diálogo livre, personalidades que causam sofrimento, pets múltiplos ou dano de objetos.

## Histórias de usuário
### MB-004-US01 — P1

Como jogador, quero reconhecer se meu gato é curioso ou brincalhão pelo que ele faz.
### MB-004-US02 — P2

Como jogador, quero descobrir brinquedos favoritos e formas de interagir diferentes.
### MB-004-US03 — P2

Como desenvolvedor, quero adicionar personalidades via catálogo validado, sem espalhar condicionais.

## Requisitos funcionais e invariantes
- **MB-004-FR01:** Cada personalidade tem id estável, nome localizado, preferências, peso de estados ociosos, feedback e efeitos explícitos; catálogo de dados, sem código dinâmico.
- **MB-004-FR02:** Personalidade não modifica autoridade das necessidades; apenas modificadores limitados, nenhum bloqueio de cuidado essencial.
- **MB-004-FR03:** A partir de v1, fundador recebe perfil default neutro/mapeamento documentado; não rerrolar em reconexão. Personalidade de descendentes definida em MB-008.
- **MB-004-FR04:** Comportamento local decorativo é determinístico para seed visual ou independente do save; comportamento com efeito de domínio exige comando/regras servidor.
- **MB-004-FR05:** Bagunceiro pode derrubar props cosméticos visualmente, sem apagar item nem moeda; não simular dano ou sofrimento.
- **MB-004-FR06:** Animações têm cancelamento e fallback quando iniciar care/choose; evitar concorrência e clipping; sem áudio obrigatório.
- **MB-004-FR07:** Não usar raridade paga, vantagem exclusiva de personalidade, time pressure ou geração de texto livre.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-004-AC1 | Cada uma das cinco personalidades apresenta pelo menos duas reações visuais distinguíveis e uma preferência comunicada por ícone/texto. | Pendente |
| MB-004-AC2 | Cuidado essencial continua elegível para qualquer personalidade sob as mesmas pré-condições. | Pendente |
| MB-004-AC3 | Reconnect e migração preservam a personalidade; id desconhecido não gera reroll. | Pendente |
| MB-004-AC4 | Interrupção de idle por cuidado ou BOOM não duplica animação nem afeta recompensas. | Pendente |
| MB-004-AC5 | Bagunceiro não altera inventário; cliente fraudado não aumenta moedas nem XP. | Pendente |
| MB-004-AC6 | Simulação de cada perfil mantém modificadores dentro dos limites e nenhum domina todos os cuidados. | Pendente |

## Indicadores de sucesso
- Reconhecimento da personalidade em playtest; variedade de interações; efeitos dentro de limites; ausência de vantagem dominante.

## Riscos e limites
- Arte e animações podem bloquear acabamento; usar placeholder explícito até aprovação.
- Evitar combinatória de efeitos com habilidades; contrato de cap compartilhado com MB-007.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-004-FR01 | MB-004-AC1, MB-004-AC3 | MB-004-T09 | NOT_RUN |
| MB-004-FR02 | MB-004-AC2, MB-004-AC6 | MB-004-T09 | NOT_RUN |
| MB-004-FR03 | MB-004-AC3 | MB-004-T09 | NOT_RUN |
| MB-004-FR04 | MB-004-AC4, MB-004-AC5 | MB-004-T09 | NOT_RUN |
| MB-004-FR05 | MB-004-AC5 | MB-004-T09 | NOT_RUN |
| MB-004-FR06 | MB-004-AC4 | MB-004-T09 | NOT_RUN |
| MB-004-FR07 | MB-004-AC2, MB-004-AC6 | MB-004-T09 | NOT_RUN |
