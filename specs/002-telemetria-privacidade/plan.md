# Plano de implementação — MB-002

## Intenção
Medir diversão, fricção e estabilidade antes de modificar balanceamento, com dados mínimos e proteção infantil.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-001.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/server/Telemetry.luau (novo); src/server/Main.server.luau; tests/telemetry.luau (novo); docs/analytics/`

### Sequência técnica
1. Definir catálogo de eventos e métricas/ADR de privacidade.
2. Implementar interface adaptadora testável e validação de payload.
3. Instrumentar v0.1 em pontos confirmados e testes de falha/desduplicação.
4. Configurar Creator Analytics na experiência de teste e validar jornadas.
5. Criar protocolo de experimentos e relatório de leitura por versão.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-002-AC1, MB-002-AC2, MB-002-AC3, MB-002-AC4, MB-002-AC5, MB-002-AC6.

## Riscos e mitigação
- Ferramentas de analytics podem variar; checar documentação Roblox atual antes de usar APIs.
- Amostras pequenas e efeito sazonal podem distorcer medidas; não inferir causalidade.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
