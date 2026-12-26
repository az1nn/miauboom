# Contratos — MB-011

## Interfaces propostas
- PromptPurchase(itemId) -> apenas UI nativa após resolução allowlist; sem preço/recibo arbitrário do cliente.
- ReceiptHandler(receiptInfo) -> PurchaseGranted somente após grant durável ou já confirmado; falha/ausência -> estado retry apropriado da API vigente.
- EntitlementService.verify(platformId) -> official owned/not_owned/unavailable; unavailable não apaga item já confirmado.
- Cosmetic equip reutiliza PlaceFurniture/appearance, sem stats.

## Regras para comandos remotos e falhas
- Payload validado no servidor (tipo, cardinalidade, tamanho, enum, fase, permissão, versão/geração, limite de frequência).
- `requestId` serve para correlação e deduplicação dentro da janela documentada. Em decisões/economia, idempotência durável conforme chave de domínio, não somente cache.
- Erros enumerados: INVALID_INPUT, STALE_GENERATION, STALE_REVISION, INVALID_PHASE, NOT_ELIGIBLE, NOT_AUTHORIZED, INSUFFICIENT_FUNDS, RATE_LIMITED, UNAVAILABLE, CONFLICT; usar somente os aplicáveis. Não vazar detalhes de outros perfis.
- Cliente aguarda/recebe confirmação e reconcilia estado; não concede recursos por conta própria.
- Compatibilidade com CatAction v0.1 avaliada antes de introduzir novo protocolo. Não enviar snapshot completo para não proprietário.
- Integridade/privacidade e política infantil são gates, nunca best effort. Telemetria e efeitos cosméticos podem degradar sem invalidar a operação principal.

Ver [contratos transversais](../../../docs/architecture.md), [ACs](../verification.md) e contrato atual no contexto de baseline.
