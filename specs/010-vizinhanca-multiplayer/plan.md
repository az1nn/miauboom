# Plano de implementação — MB-010

## Intenção
Adicionar presença social e convivência com amigos preservando a autonomia da família e segurança infantil.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-009, MB-008, MB-002.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/server/{Main.server,VisitService}.luau (VisitService novo); src/shared/PublicProjection.luau (novo); src/client/{Room,SocialHub}.luau (SocialHub novo); tests/visits.luau (novo)`

### Sequência técnica
1. ADR de modelo multiplayer/projeção, segurança e capacidade; validar política e APIs atuais Roblox.
2. Construir hub mínimo, VisitPolicy e fluxo opt-in expiração/revogação.
3. Implementar projeções sanitizadas e testes de autorização/adversariais.
4. Adicionar atividade cooperativa e BOOM opcional; testar concorrência real.
5. Medir 2/4/8 clientes em Studio/teste privado, revisar moderação e performance.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-010-AC1, MB-010-AC2, MB-010-AC3, MB-010-AC4, MB-010-AC5, MB-010-AC6, MB-010-AC7, MB-010-AC8.

## Riscos e mitigação
- Impacto alto em arquitetura; entrega fatiada e feature flag default off.
- Teleport/duas sessões podem gerar conflito de gravação; resolver lease/reconciliação antes de lançamento.
- Interações com desconhecidos exigem revisão específica de segurança/idade; não liberar até gate.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
