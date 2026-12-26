# MB-007 — Atributos e habilidades significativas
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M2 · **Dependências:** MB-005, MB-004  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Expandir progressão sem transformar o gato em planilha ou criar vantagens dominantes; cada habilidade muda a experiência.

## Escopo
- Preservar Força, Sorte e Carinho; propor Agilidade e Inteligência. Pontos em marcos; catálogo de habilidades funcionais e cosméticas; balanceamento de efeitos.
- Migração do perfil legado com stats 1..10, compatibilidade de itens antigos, limites e combinação previsível.

## Fora de escopo
- PvP, rankings de poder, árvore de talentos extensa, compra de poder/XP com Robux.

## Histórias de usuário
### MB-007-US01 — P1

Como jogador, quero escolher uma especialização compreensível e ver sua consequência nas atividades.
### MB-007-US02 — P1

Como jogador antigo, quero manter atributos e habilidades conquistados.
### MB-007-US03 — P2

Como jogador novo, quero entender benefícios por exemplos, sem precisar conhecer fórmulas.

## Requisitos funcionais e invariantes
- **MB-007-FR01:** Migrar stats array legado para mapa semântico: strength, luck, affection, agility, intelligence, todos 1..10; novos dois começam em 1 e antigos preservados.
- **MB-007-FR02:** Manter marcos 30/60/90 enquanto maxXP=120; usar frações de progresso ou thresholds configuráveis se mudar. Pontos de atributo não utilizados: proposta de auto-preservação como pontos da geração seguinte ou confirmação antes do BOOM; ADR obrigatório escolher opção. Default seguro candidato: armazenar pontos não gastos na família, cap 3 por transição e explicar na UI; não descartar silenciosamente.
- **MB-007-FR03:** Força modifica crescimento dentro de cap; Sorte contribui para descoberta por objetivos e moeda limitada; Carinho reduz decaimento sem zerar; Agilidade facilita atividades físicas/brincadeiras; Inteligência desbloqueia aprendizados. Não tornar um atributo requisito para cuidados essenciais.
- **MB-007-FR04:** Habilidades iniciais a preservar: Ronronar (economia energia), Caçador (+3 limpeza, avaliar renomear/localizar), Que soneca! (+3 sono). Novas candidatas: Acrobata, Explorador, Artista, Gigantismo visual, Dorminhoco; definir UX, unlock e efeito antes de ativar.
- **MB-007-FR05:** Usar effect IDs e resolver centralizado, composição aditiva limitada por cap; nenhum multiplicador infinito, efeito repetido não acumula indevidamente e custo de energia ≥0.
- **MB-007-FR06:** Habilidades desbloqueadas por ações/objetivos transparentes, não loot box paga. Exibir requisitos e benefícios antes de escolha; respeitar herança em MB-008.
- **MB-007-FR07:** Itens legados Arranhador/Guizo/Almofada mantêm efeito único; futura decoração não concede novamente stat adquirido.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-007-AC1 | Migração de stats antigos mantém valores e habilidades, novos stats começam em 1; migrate(migrate(x)) não muda resultado. | Pendente |
| MB-007-AC2 | Alocar pontos respeita saldo e cap 10; repetir requestId não debita duas vezes. | Pendente |
| MB-007-AC3 | Todas combinações representativas de atributos, itens, personalidades e skills respeitam caps, energia e satisfação. | Pendente |
| MB-007-AC4 | Unlock ocorre uma vez mediante condição, apresenta efeito claro; cliente inválido não libera skill. | Pendente |
| MB-007-AC5 | Pontos não usados seguem política ADR explicitada e testada ao BOOM, sem sumir silenciosamente; itens previamente comprados não reaplicam bônus. | Pendente |
| MB-007-AC6 | Nenhum perfil torna cuidados essenciais inacessíveis; teste de 50 gerações e economia não quebra. | Pendente |
| MB-007-AC7 | Novos atributos e habilidades aparecem com descrições localizadas e exemplos. | Pendente |

## Indicadores de sucesso
- Uso de diferentes builds, clareza de escolha e efeitos; nenhum crescimento/economia fora dos caps; ausência de build dominante universal.

## Riscos e limites
- Combinatória de efeitos e XP acelerado demais; verificar pairwise e limites matemáticos.
- Migração arrays/ids incorreta pode deslocar atributos; fixtures com valores distintos.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-007-FR01 | MB-007-AC1 | MB-007-T09 | NOT_RUN |
| MB-007-FR02 | MB-007-AC2, MB-007-AC5 | MB-007-T09 | NOT_RUN |
| MB-007-FR03 | MB-007-AC3, MB-007-AC6, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR04 | MB-007-AC4, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR05 | MB-007-AC3 | MB-007-T09 | NOT_RUN |
| MB-007-FR06 | MB-007-AC4, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR07 | MB-007-AC5, MB-007-AC6 | MB-007-T09 | NOT_RUN |
