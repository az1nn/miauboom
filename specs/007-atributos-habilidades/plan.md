# Plano de implementação — MB-007

## Intenção
Expandir progressão sem transformar o gato em planilha ou criar vantagens dominantes; cada habilidade muda a experiência.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-005, MB-004.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/shared/{Rules,SkillCatalog,Effects}.luau (os dois últimos novos); src/server/Save.luau; src/client/Hud.client.luau; tests/skills.luau (novo)`

### Sequência técnica
1. Decidir ADR de pontos remanescentes, cap de efeitos e catálogo mínimo desbloqueável.
2. Implementar migração de stats/skills com fixtures e resolver de efeitos puro.
3. Implementar train e unlock com testes de fronteira/replay/combinações.
4. Atualizar HUD e integração com interações/personality, sem quebrar v1.
5. Executar simulação econômica/50 gerações; calibrar por playtests.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-007-AC1, MB-007-AC2, MB-007-AC3, MB-007-AC4, MB-007-AC5, MB-007-AC6, MB-007-AC7.

## Riscos e mitigação
- Combinatória de efeitos e XP acelerado demais; verificar pairwise e limites matemáticos.
- Migração arrays/ids incorreta pode deslocar atributos; fixtures com valores distintos.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
