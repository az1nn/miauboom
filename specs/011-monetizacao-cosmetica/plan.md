# Plano de implementação — MB-011

## Intenção
Permitir suporte financeiro opcional via itens cosméticos transparentes, sem vender progresso ou explorar pressão sobre crianças.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-009, MB-002, MB-001.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/server/{EntitlementService,ReceiptHandler}.luau (novos); src/shared/PremiumCatalog.luau (novo); src/server/Save.luau; src/client/Hud.client.luau; tests/receipts.luau (novo)`

### Sequência técnica
1. Revisar política atual Roblox e decidir produto/pass/entitlement por ADR; definir catálogo sem poder.
2. Implementar allowlist e entitlement/receipt adaptador com ledger durable e testes failure/replay.
3. Integrar fluxo nativo e UX cosmética clara; garantir paridade gratuita.
4. Testar Sandbox/experiência autorizada com mecanismos oficiais, concorrência e rollback.
5. Revisar privacidade infantil, suporte/reconciliação e obter autorização explícita para flag on.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-011-AC1, MB-011-AC2, MB-011-AC3, MB-011-AC4, MB-011-AC5, MB-011-AC6, MB-011-AC7.

## Riscos e mitigação
- Fluxos de pagamento são críticos; se não houver teste oficial, permanecer OFF.
- Ledger grow/compaction pode permitir duplicação; decisão específica antes de produção.
- Mudança de política/prompt Roblox exige revalidação; não usar API de terceiros.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
