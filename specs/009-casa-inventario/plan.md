# Plano de implementação — MB-009

## Intenção
Fazer a casa evoluir com a família e cada compra se tornar visível e utilizável.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-003, MB-005, MB-008.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/{Rules,FurnitureCatalog}.luau (FurnitureCatalog novo); src/server/Save.luau; src/client/{Hud.client,Room,LayoutEditor}.luau (LayoutEditor novo); tests/inventory.luau (novo)`

### Sequência técnica
1. Definir catálogo, slots, assets originais e migração legacy ownership.
2. Implementar compra e layout server-side com validação/idempotência.
3. Criar preview/editor por slots e objetos interativos.
4. Persistir layout e renderizar reconstrução BOOM; testes móveis.
5. Validar compra/reconnect/conflitos e balancear preços por moedas.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-009-AC1, MB-009-AC2, MB-009-AC3, MB-009-AC4, MB-009-AC5, MB-009-AC6, MB-009-AC7.

## Riscos e mitigação
- Inventário e dados de atributos duplicados; migration fixtures específicas.
- Assets podem afetar mobile; orçamento e fallback por item.
- Rollbacks de catálogo não devem apagar ownership.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
