# Plano de implementação — MB-004

## Intenção
Dar identidade perceptível a cada gato através de preferências e comportamento carismático, sem tornar uma personalidade superior universalmente.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-003.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/PersonalityCatalog.luau (novo); src/shared/Rules.luau; src/client/BehaviorPresenter.luau (novo); src/server/Save.luau; tests/personality.luau (novo)`

### Sequência técnica
1. Definir catálogo/personality effects, identidade visual e fixtures.
2. Implementar migração, validação e efeitos limitados no domínio.
3. Construir behavior presenter com cancelamento e objetos favoritos.
4. Integrar HUD/ícones e animações; testar os cinco perfis.
5. Testar replay, mobile, transições care/choose e ajustar balanceamento.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-004-AC1, MB-004-AC2, MB-004-AC3, MB-004-AC4, MB-004-AC5, MB-004-AC6.

## Riscos e mitigação
- Arte e animações podem bloquear acabamento; usar placeholder explícito até aprovação.
- Evitar combinatória de efeitos com habilidades; contrato de cap compartilhado com MB-007.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
