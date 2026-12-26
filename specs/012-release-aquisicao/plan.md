# Plano de implementação — MB-012

## Intenção
Preparar lançamento verificável, aquisição baseada em promessa verdadeira e feedback de qualidade em produção.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-006, MB-008, MB-009, MB-010, MB-011, MB-013, MB-014.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `.github/workflows/check.yml; docs/release/; src/server/FeatureFlags.luau (novo); tests/release/; assets/ (se aprovado)`

### Sequência técnica
1. Reconciliar specs, backlog, flags, SHA e evidências; fechar P0.
2. Executar matriz de jornada, falhas, mobile, multiplayer e compras quando ON.
3. Medir performance e fazer revisão de segurança, acessibilidade e assets.
4. Preparar thumbnail/descrição e painel de aquisição; exercitar runbook/rollback.
5. Gerar relatório GO/NO-GO e solicitar autorização de publicação; pós-release observar qualidade.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-012-AC1, MB-012-AC2, MB-012-AC3, MB-012-AC4, MB-012-AC5, MB-012-AC6, MB-012-AC7, MB-012-AC8.

## Riscos e mitigação
- Publicação não é automaticamente autorizada pela spec.
- Mudança de schema pode impedir rollback; exigir teste de compatibilidade.
- Amostras e fontes de aquisição variam; não prometer crescimento de jogadores.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
