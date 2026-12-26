# Contratos — MB-002

## Interfaces propostas
- Telemetry.emit(event, properties): best effort server-side; whitelist de eventos/campos, tipos e cardinalidade; nunca aceita payload arbitrário do cliente.
- FTUE: funnelSession=identificador técnico efêmero gerenciado conforme API nativa, steps ordenados e deduplicados por sessão; validar APIs vigentes no momento da implementação.
- Relatório mínimo por build: ready, first care, boom, heir, bounce, D1/D7 quando disponível; ausência de amostra = N/A.

## Regras para comandos remotos e falhas
- Payload validado no servidor (tipo, cardinalidade, tamanho, enum, fase, permissão, versão/geração, limite de frequência).
- `requestId` serve para correlação e deduplicação dentro da janela documentada. Em decisões/economia, idempotência durável conforme chave de domínio, não somente cache.
- Erros enumerados: INVALID_INPUT, STALE_GENERATION, STALE_REVISION, INVALID_PHASE, NOT_ELIGIBLE, NOT_AUTHORIZED, INSUFFICIENT_FUNDS, RATE_LIMITED, UNAVAILABLE, CONFLICT; usar somente os aplicáveis. Não vazar detalhes de outros perfis.
- Cliente aguarda/recebe confirmação e reconcilia estado; não concede recursos por conta própria.
- Compatibilidade com CatAction v0.1 avaliada antes de introduzir novo protocolo. Não enviar snapshot completo para não proprietário.
- Integridade/privacidade e política infantil são gates, nunca best effort. Telemetria e efeitos cosméticos podem degradar sem invalidar a operação principal.

Ver [contratos transversais](../../../docs/architecture.md), [ACs](../verification.md) e contrato atual no contexto de baseline.
