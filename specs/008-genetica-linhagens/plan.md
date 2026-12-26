# Plano de implementação — MB-008

## Intenção
Criar progressão familiar de longo prazo com dois descendentes significativos, registro histórico e objetivos de descoberta não predatórios.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-005, MB-007.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/{Rules,LineageRules,TraitCatalog}.luau (os dois últimos novos); src/server/Save.luau; src/client/{Hud.client,Album}.luau (Album novo); tests/lineage.luau (novo)`

### Sequência técnica
1. Definir trait catalog, objetivos, regra de herança, política de armazenamento e ADRs.
2. Implementar identidades, migração, seed/opções e validação de compatibilidade.
3. Implementar commit atômico e testes de concorrência/idempotência.
4. Construir escolha comparativa e árvore/álbum paginados; registrar descoberta.
5. Stress de 1000 gerações, tamanho/latência, regressão DataStore real e playtests.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-008-AC1, MB-008-AC2, MB-008-AC3, MB-008-AC4, MB-008-AC5, MB-008-AC6, MB-008-AC7, MB-008-AC8.

## Riscos e mitigação
- Histórico ilimitado pode exceder budget de armazenamento; limite testado e política de compactação tornam isso explícito.
- Catálogo alterado não deve invalidar descendente persistido; manter IDs históricos.
- Duas sessões com mesma revisão: garantir commit correto e reconciliação persistente.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
