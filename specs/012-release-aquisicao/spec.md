# MB-012 — Release, performance e aquisição ética
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M5 · **Dependências:** MB-006, MB-008, MB-009, MB-010, MB-011, MB-013, MB-014  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Preparar lançamento verificável, aquisição baseada em promessa verdadeira e feedback de qualidade em produção.

## Escopo
- Build/release gates, testes ponta a ponta, performance mobile, proteção infantil, catálogo de assets original, localização, thumbnails/ícone e rollout controlado.
- Creator Analytics de aquisição/retorno, regressão e plano de incidentes/rollback; releases isoladas por flags.

## Fora de escopo
- Campanhas pagas automáticas, promessas de conteúdo indisponível, publicidade direcionada a menores, publicação sem aprovação.

## Histórias de usuário
### MB-012-US01 — P1

Como jogador, quero encontrar uma experiência que corresponde à thumbnail e roda bem no celular.
### MB-012-US02 — P1

Como responsável pelo produto, quero publicar somente quando integridade dos dados, moderação e UX estiverem verificadas.
### MB-012-US03 — P2

Como engenheiro, quero monitorar qualidade e reverter regressões sem perder saves ou compras.

## Requisitos funcionais e invariantes
- **MB-012-FR01:** Reconciliar todos specs aprovados e gates por SHA; flags não homologadas permanecem OFF, mas dependências obrigatórias do release precisam de decisão explícita para adiar.
- **MB-012-FR02:** Testar jornada novo→cuidado→personalidade→estágio→BOOM→herdeiro→álbum→decoração→reconnect, e social/premium quando habilitados; separar suites domain/Studio/integration/published.
- **MB-012-FR03:** Definir orçamento de performance medido no hardware real: candidato ≥30 FPS durante gameplay normal em aparelho alvo acordado, sem travamento de input/BOOM; registrar frame time, memória, load time e crash/erro. Não declarar meta universal sem dispositivo.
- **MB-012-FR04:** Runbook: erros DataStore, conflito, entitlement, crash, queda de performance; flags de kill switch e rollback de código não destrutivo; migrações forward-compatible ou plano de restauração verificado. Nunca restaurar dados cegamente.
- **MB-012-FR05:** Revisão de segurança/privacidade infantil, controles nativos, classificação/conteúdo, filtro, asset provenance, licenças, acessibilidade e moderação; verificação das políticas Roblox vigentes.
- **MB-012-FR06:** Criar ícone/thumbnail originais que representem gato gigante, BOOM e cuidado; página descreve recursos de fato presentes e não induz cliques por falsidade.
- **MB-012-FR07:** Medir descoberta orgânica: impressões/plays, PTR, bounce, D1/D7, co-play, funil por versão; interpretar com amostra e fontes. Não usar streak/perda de progresso para aumentar frequência.
- **MB-012-FR08:** Publicação pública exige autorização do proprietário, relatório GO/NO-GO e mecanismo de reversão; observar pós-release antes de campanha/expansão.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-012-AC1 | Release candidato identificado contém artefato reproduzível e evidência de todas specs obrigatórias; nenhum P0 FAIL/BLOCKED. | Pendente |
| MB-012-AC2 | Jornada crítica passa em desktop/mobile e DataStore real, incluindo reconexão e choose; ferramentas teste não usam dados de produção. | Pendente |
| MB-012-AC3 | 2+ clientes provam isolamento e social quando habilitado; premium habilitado somente após gate MB-011. | Pendente |
| MB-012-AC4 | Performance mede dispositivo alvo e limites aprovados; regressões críticas bloqueiam promoção. | Pendente |
| MB-012-AC5 | Kill switch e rollback exercitados sem perda de ownership ou corrupção de schema; incompatibilidade gera bloqueio explícito. | Pendente |
| MB-012-AC6 | Assets, thumbnails, textos, segurança e classificação revisados; conteúdo apresentado existe no build. | Pendente |
| MB-012-AC7 | Analytics mostra origem e funil por versão, amostras e N/A, sem dados sensíveis; plano de observação e resposta definido. | Pendente |
| MB-012-AC8 | Sem autorização explícita do proprietário, publicação permanece privada; relatório GO/NO-GO versionado. | Pendente |

## Indicadores de sucesso
- PTR, bounce, D1/D7, first BOOM, co-play, performance, save/receipt errors; metas após baseline e sem práticas coercivas.

## Riscos e limites
- Publicação não é automaticamente autorizada pela spec.
- Mudança de schema pode impedir rollback; exigir teste de compatibilidade.
- Amostras e fontes de aquisição variam; não prometer crescimento de jogadores.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Integração visual
Verificar as imagens reais do pacote, fallback, Android e performance de [MB-013](../013-visual-cozy-v1/spec.md), e a jornada de cuidado/escolha na cena, acessibilidade e sobreposições de [MB-014](../014-cena-interativa/spec.md) em Studio/cliente Roblox e mobile antes de promover. Build offline não valida a interface real; não anunciar sprites ausentes. Qualquer subset que adie evidência dessas dependências exige decisão explícita.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-012-FR01 | MB-012-AC1 | MB-012-T09 | NOT_RUN |
| MB-012-FR02 | MB-012-AC2, MB-012-AC3 | MB-012-T09 | NOT_RUN |
| MB-012-FR03 | MB-012-AC4 | MB-012-T09 | NOT_RUN |
| MB-012-FR04 | MB-012-AC5 | MB-012-T09 | NOT_RUN |
| MB-012-FR05 | MB-012-AC6 | MB-012-T09 | NOT_RUN |
| MB-012-FR06 | MB-012-AC6 | MB-012-T09 | NOT_RUN |
| MB-012-FR07 | MB-012-AC7 | MB-012-T09 | NOT_RUN |
| MB-012-FR08 | MB-012-AC8 | MB-012-T09 | NOT_RUN |
