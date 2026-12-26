# Plano de implementação — MB-005

## Intenção
Tornar crescimento e BOOM os momentos mais reconhecíveis da identidade do jogo, mantendo a transição geracional consistente.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-003, MB-004.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/GrowthConfig.luau (novo); Rules.luau; src/server/{Main.server,Save}.luau; src/client/{Hud.client,Room}.luau; tests/boom.luau (novo)`

### Sequência técnica
1. Extrair config de crescimento; testes de limiar/migração.
2. Implementar boomId, snapshot e escolha idempotente persistente, testar conflitos.
3. Criar animações estágios/BOOM e máscara de redução de movimento.
4. Integrar dois filhotes 3D acionáveis na cena, prévia/confirmar no mesmo alvo, retomada e desempenho mobile, conforme MB-014.
5. Calibrar curva e executar regressão de pelo menos 50 gerações.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-005-AC1, MB-005-AC2, MB-005-AC3, MB-005-AC4, MB-005-AC5, MB-005-AC6, MB-005-AC7.

## Riscos e mitigação
- Falha no save durante escolha; não prometer commit durável sem evidência DataStore.
- Explosão excessiva pode prejudicar desempenho/conforto; testes de partículas e opção de motion reduzido.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
