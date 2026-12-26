# Plano de implementação — MB-001

## Intenção
Estabelecer fonte canônica, build reproduzível e evidências reais do ciclo v0.1 antes de alterar gameplay.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: Nenhuma; é o ponto de entrada..
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/Rules.luau; src/server/Main.server.luau; src/server/Save.luau; tests/{progress,save}.luau; .github/workflows/check.yml; default.project.json`

### Sequência técnica
1. Reconciliar fontes/CI e registrar baseline; definir inventário e evidências.
2. Criar fixtures de schema e testes de domínio/save/remotes; executar build.
3. Validar Studio desktop, mobile e dois clientes; anotar defeitos.
4. Criar universo restrito de teste, validar filtro, DataStore, concorrência/shutdown.
5. Documentar ADR de concorrência, resultados e correções; rerodar regressões.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-001-AC1, MB-001-AC2, MB-001-AC3, MB-001-AC4, MB-001-AC5, MB-001-AC6, MB-001-AC7.

## Riscos e mitigação
- Sem Studio ou acesso de publicação: bloquear gate real e não promover build.
- DataStore sandbox deve usar namespace isolado; não apontar para dados reais.
- Não editar somente .rbxlx gerado.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
