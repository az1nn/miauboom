# Contratos — MB-005

## Interfaces propostas
- GrowthRules.applyXP(...) -> stageCrossings + optional BoomRecord. Não publicar efeitos antes da transição válida.
- PickIntent {generation, boomId, optionId, requestId}; resposta autoritativa com revision e gato novo ou rejeição; replays do mesmo pick não reaplicam bônus.
- Room.presentGrowth(snapshot, config) e Room.playBoom(variantId, boomId, reducedMotion) -> visual; cancelamento com geração nova.

## Regras para comandos remotos e falhas
- Payload validado no servidor (tipo, cardinalidade, tamanho, enum, fase, permissão, versão/geração, limite de frequência).
- `requestId` serve para correlação e deduplicação dentro da janela documentada. Em decisões/economia, idempotência durável conforme chave de domínio, não somente cache.
- Erros enumerados: INVALID_INPUT, STALE_GENERATION, STALE_REVISION, INVALID_PHASE, NOT_ELIGIBLE, NOT_AUTHORIZED, INSUFFICIENT_FUNDS, RATE_LIMITED, UNAVAILABLE, CONFLICT; usar somente os aplicáveis. Não vazar detalhes de outros perfis.
- Cliente aguarda/recebe confirmação e reconcilia estado; não concede recursos por conta própria.
- Compatibilidade com CatAction v0.1 avaliada antes de introduzir novo protocolo. Não enviar snapshot completo para não proprietário.
- Integridade/privacidade e política infantil são gates, nunca best effort. Telemetria e efeitos cosméticos podem degradar sem invalidar a operação principal.

Ver [contratos transversais](../../../docs/architecture.md), [ACs](../verification.md) e contrato atual no contexto de baseline.
