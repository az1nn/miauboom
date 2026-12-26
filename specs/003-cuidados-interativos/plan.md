# Plano de implementação — MB-003

## Intenção
Fazer o cuidado ser agradável por si só, substituindo cliques repetitivos por interações curtas, intuitivas e sem pressão.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-001, MB-002.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/Rules.luau; src/shared/CareConfig.luau (novo); src/server/Main.server.luau; src/client/{Hud.client,Room}.luau; tests/care.luau (novo)`

### Sequência técnica
1. Auditar Rules, Hud e Room; definir config de balanceamento e matriz de elegibilidade.
2. Implementar regras puras, razão de recusa, cooldown/idempotência e testes.
3. Mapear objetos/imagens da cena e gato; toque e ativação por foco do mesmo alvo, sem controle permanente duplicado. Animar após aceite.
4. Implementar pistas, feedback, acessibilidade e diversidade limitada.
5. Executar playtests de rotina, calibrar decaimento e registrar configuração encontrada.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-003-AC1, MB-003-AC2, MB-003-AC3, MB-003-AC4, MB-003-AC5, MB-003-AC6, MB-003-AC7.

## Riscos e mitigação
- Decaimento excessivo causa trabalho repetitivo; teste com sessões curtas, pausas e jogadores iniciantes.
- Reward farming e duplicação de remotes: replays/cooldowns server-side.
- Drag-only exclui usuários mobile; manter toque alternativo.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
