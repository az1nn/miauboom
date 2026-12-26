# MB-010 — Vizinhança e convivência segura
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M4 · **Dependências:** MB-009, MB-008, MB-002  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Adicionar presença social e convivência com amigos preservando a autonomia da família e segurança infantil.

## Escopo
- Primeiro slice: espaço comum com casas/avatares e visita opt-in ao layout publicado; projeção pública mínima, gatos visíveis, parque e atividades cooperativas simples.
- Visitas entre amigos via mecanismos autorizados Roblox, permissões de entrada, reações predefinidas e BOOM de observação opcional.

## Fora de escopo
- Trading, cruzamento, chat próprio, DM, gorjetas, mensagens livres, destruição alheia, ranking e acesso ao perfil privado.

## Histórias de usuário
### MB-010-US01 — P1

Como jogador, quero convidar ou visitar amigos de forma voluntária e controlável.
### MB-010-US02 — P1

Como dono, quero impedir que visitantes modifiquem meu gato, moedas ou móveis.
### MB-010-US03 — P2

Como visitante, quero brincar junto com atividades simples, conhecer aparência de gatos e sair quando quiser.

## Requisitos funcionais e invariantes
- **MB-010-FR01:** Diorama atual é local e não vira automaticamente Workspace. ADR obrigatório iniciar com hub leve e snapshots de visita read-only renderizados, ou plots físicos instanciados server-side após prova de orçamento; manter casa solo independente.
- **MB-010-FR02:** Entrada default privada/amigos autorizados conforme política Roblox e idade/contexto; visitar exige consentimento/permissão do anfitrião ou projeção explicitamente publicada. Revogar acesso expulsa visitante da sessão.
- **MB-010-FR03:** Projeção pública: avatar/gato visual, geração resumida, layout autorizado e nome apenas se filtrado e permitido; nunca moedas, stats privados, texto não filtrado, UserId como texto ou perfil integral.
- **MB-010-FR04:** Toda mutação é autorizada pelo owner e validada no servidor; visitante não alimenta, evolui, compra ou destrói pet/casa alheios. Atividade cooperativa concede recompensa individual limitada e confirmada por servidor.
- **MB-010-FR05:** Interações sociais por ações predefinidas e limites anti-spam, sem chat próprio; verificar controles nativos Roblox, mute/block/report e configurações de idade/políticas vigentes.
- **MB-010-FR06:** Não exigir convite para avançar. Offline do anfitrião permite apenas visão publicada read-only se consentido; revogação e visibilidade consistentes, sem edição compartilhada.
- **MB-010-FR07:** BOOM compartilhado é visual e limitado à área do dono; visitantes podem desligar efeitos e não perdem progresso.
- **MB-010-FR08:** Desconexão, teleport ou lotação retorna a casa solo com perfil intacto; preservar autoridade de persistência/lease e evitar duas sessões econômicas concorrentes.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-010-AC1 | Visitante autorizado vê somente projeção permitida; não autorizado ou bloqueado recebe erro genérico. | Pendente |
| MB-010-AC2 | Visitante forja care, buy, place ou pick para anfitrião: nenhum estado alheio muda. | Pendente |
| MB-010-AC3 | Revogar permissão/leave/disconnect encerra acesso e retorna casa solo sem perda/duplicação. | Pendente |
| MB-010-AC4 | BOOM visual observado não afeta outros pets, casas, avatars ou moedas. | Pendente |
| MB-010-AC5 | Dois clientes completam atividade cooperativa; cada recompensa é única e limitada; replay não recompensa. | Pendente |
| MB-010-AC6 | Auditoria mostra ausência de conteúdo livre e dados privados; controles nativos moderados testados em experiência privada. | Pendente |
| MB-010-AC7 | Teste com cap alvo inicial proposto de 8 jogadores e mobile mede CPU/memória/latência, e fallback solo funciona sob erro. | Pendente |
| MB-010-AC8 | Nenhuma ação de gameplay é condicionada à presença de amigo, mensagem ou convite. | Pendente |

## Indicadores de sucesso
- Visitas voluntárias concluídas e co-play agregado; 0 vazamentos/mutações cruzadas; desempenho e desconexão sob carga.

## Riscos e limites
- Impacto alto em arquitetura; entrega fatiada e feature flag default off.
- Teleport/duas sessões podem gerar conflito de gravação; resolver lease/reconciliação antes de lançamento.
- Interações com desconhecidos exigem revisão específica de segurança/idade; não liberar até gate.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-010-FR01 | MB-010-AC1, MB-010-AC7 | MB-010-T09 | NOT_RUN |
| MB-010-FR02 | MB-010-AC1, MB-010-AC3 | MB-010-T09 | NOT_RUN |
| MB-010-FR03 | MB-010-AC1, MB-010-AC6 | MB-010-T09 | NOT_RUN |
| MB-010-FR04 | MB-010-AC2, MB-010-AC5 | MB-010-T09 | NOT_RUN |
| MB-010-FR05 | MB-010-AC6 | MB-010-T09 | NOT_RUN |
| MB-010-FR06 | MB-010-AC1, MB-010-AC3, MB-010-AC8 | MB-010-T09 | NOT_RUN |
| MB-010-FR07 | MB-010-AC4 | MB-010-T09 | NOT_RUN |
| MB-010-FR08 | MB-010-AC3, MB-010-AC7 | MB-010-T09 | NOT_RUN |
