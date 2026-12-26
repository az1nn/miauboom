# MB-005 — Fases de crescimento e espetáculo BOOM
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M1 · **Dependências:** MB-003, MB-004  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Tornar crescimento e BOOM os momentos mais reconhecíveis da identidade do jogo, mantendo a transição geracional consistente.

## Escopo
- Fases filhote, jovem, adulto, gigante; crescimento visual e comportamento; BOOM cartunesco com variações, registro da geração e revelação de dois filhotes selecionáveis na cena.
- Transição persistente, seleção exatamente uma vez, opção de reduzir motion e retomada após reconexão.

## Fora de escopo
- Combate, dano real, morte explícita, destruir casas de terceiros, física compartilhada e genética detalhada (MB-008).

## Histórias de usuário
### MB-005-US01 — P1

Como jogador, quero perceber mudança de tamanho e comportamento durante a sessão.
### MB-005-US02 — P1

Como jogador, quero celebrar o BOOM e escolher um descendente sem perder o legado.
### MB-005-US03 — P2

Como jogador sensível a movimento, quero uma animação curta alternativa sem perder a recompensa.

## Requisitos funcionais e invariantes
- **MB-005-FR01:** GrowthConfig é única autoridade de XP/limites e stage thresholds; remover constante 120 duplicada em Room. Hipótese inicial com limite 120: jovem 30, adulto 60, gigante 90, BOOM 120.
- **MB-005-FR02:** Fases são derivadas de XP; cruzar vários limites em uma ação emite transições em ordem sem duplicar rewards.
- **MB-005-FR03:** BOOM acontece quando servidor confirma limite: fase choose, boomId estável e duas alternativas persistíveis; nenhum tick/compra/cuidado durante choose.
- **MB-005-FR04:** Cliente reproduz visual somente após confirmação, com dedupe por boomId e geração; animação não bloqueia escolha indefinidamente. Opção contextual de pular e movimento reduzido. Escolha nos próprios dois filhotes 3D em cena, com prévia legível das diferenças antes de confirmar no mesmo alvo, conforme MB-014.
- **MB-005-FR05:** Explosão limitada ao diorama em confete/props, sem dano, gore ou perda de item. Variações por personalidade e catálogo original; jogador não é punido.
- **MB-005-FR06:** Primeira hipótese: BOOM em 5–10 min de jogabilidade ativa e natural, não espera artificial; medir distribuição, frustracão e repetição antes de consolidar curva.
- **MB-005-FR07:** Registrar snapshot comemorativo mínimo (generation, size/stage, coat/personality, boomVariant, ações agregadas); sem capturar PII ou imagem de usuário automaticamente.
- **MB-005-FR08:** Escolha pick valida boomId, geração e optionId; commit idempotente do novo gato, saldo, legado e fase; preservar opções após reconnect. MB-008 amplia modelo sem alterar invariantes.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-005-AC1 | XP 29→30, 59→60, 89→90, 119→120 e cruzamentos múltiplos geram fases corretas sem exceder maxXp. | Pendente |
| MB-005-AC2 | Ao atingir limite, uma única transição choose ocorre e alternativas são estáveis após reconexão. | Pendente |
| MB-005-AC3 | Replay/conflito entre clientes não concede segunda herança nem duplica moedas; decisão consistente após save. | Pendente |
| MB-005-AC4 | BOOM muda visual, revela dois filhotes selecionáveis em cena com diferenças legíveis antes de confirmar e permite pular/reduzir o movimento com a mesma recompensa. | Pendente |
| MB-005-AC5 | Cat scale usa config única e cabe no diorama em retrato/paisagem; sem dano a avatars ou perda de decoração. | Pendente |
| MB-005-AC6 | Gato existente em choose v1 migra sem alteração de opções; legado preservado. | Pendente |
| MB-005-AC7 | Playtest mede duração até BOOM e registra ajuste com base em experiência, não tempo de retenção forçado. | Pendente |

## Indicadores de sucesso
- Tempo até estágio/BOOM; taxa de conclusão e escolha; zero duplicação em testes; qualidade visual avaliada em mobile.

## Riscos e limites
- Falha no save durante escolha; não prometer commit durável sem evidência DataStore.
- Explosão excessiva pode prejudicar desempenho/conforto; testes de partículas e opção de motion reduzido.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Integração visual transversal
Crescimento e apresentação do BOOM usam camadas/poses Cozy compatíveis ([MB-013](../013-visual-cozy-v1/spec.md)); a escolha usa dois filhotes 3D na cena, sem fichas duplicadas ([MB-014](../014-cena-interativa/spec.md)). Não alteram thresholds, herança ou autoridade. Coordenar claims, sem bloquear implementação segura por homologação externa.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-005-FR01 | MB-005-AC1, MB-005-AC5 | MB-005-T09 | NOT_RUN |
| MB-005-FR02 | MB-005-AC1 | MB-005-T09 | NOT_RUN |
| MB-005-FR03 | MB-005-AC2, MB-005-AC3 | MB-005-T09 | NOT_RUN |
| MB-005-FR04 | MB-005-AC4 | MB-005-T09 | NOT_RUN |
| MB-005-FR05 | MB-005-AC4, MB-005-AC5 | MB-005-T09 | NOT_RUN |
| MB-005-FR06 | MB-005-AC7 | MB-005-T09 | NOT_RUN |
| MB-005-FR07 | MB-005-AC2, MB-005-AC6 | MB-005-T09 | NOT_RUN |
| MB-005-FR08 | MB-005-AC2, MB-005-AC3, MB-005-AC6 | MB-005-T09 | NOT_RUN |
