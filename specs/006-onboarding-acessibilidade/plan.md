# Plano de implementação — MB-006

## Intenção
Ensinar sem tutorial longo, comunicar o diferencial do BOOM e tornar o jogo compreensível em celular.

## Precondições
- Reconciliar SHA/código, estado de entrega e dependências: MB-002, MB-003, MB-005.
- Revisar [spec](spec.md) e registrar decisões pendentes em ADR usando o [template](../../docs/adr-template.md).
- Confirmar toolchain e APIs Roblox vigentes; não alterar código canônico se a baseline divergente não estiver resolvida.

## Arquitetura
Usar o desenho existente Rules → Main.server/Save → HUD/Room. Extrair módulos de responsabilidade única quando necessário, sem adicionar backend próprio. As novas interfaces são propostas e devem ser ajustadas ao código real com registro de decisão; não presumir que os módulos sugeridos já existem.

**Localizações candidatas:** `src/client/{Hud.client,Room}.luau; src/client/TutorialController.luau (novo); src/shared/Localization.luau (novo); src/server/Telemetry.luau; tests/ftue.luau (novo)`

### Sequência técnica
1. Mapear jornada e wireframes responsivos; revisão de conteúdo infantil.
2. Implementar state machine FTUE com eventos confirmados e dismiss/resume.
3. Refinar foco, ícones e pistas nos alvos da cena; localizar texto e manter preferências de movimento/som no contexto dispensável de MB-014.
4. Validar toque e acessibilidade em telas/dispositivos reais.
5. Executar playtests guiados e livres, medir abandono e corrigir maiores fricções.

### Estratégia de integração
- Primeiro regras puras/fixtures e testes; depois adaptador servidor/persistência; por último apresentação e validação em Studio.
- Novos comandos com schema validado, geração/revisão/idempotência quando aplicável; resultado autoritativo e feedback de erro. Consultas paginadas quando necessário.
- Aplicar alterações de schema conforme [contratos transversais](../../docs/architecture.md) e [modelo de dados](data-model.md).
- Manter feature flag de lançamento desligada até a homologação; flags não devem amputar dados existentes. Em caso de rollback incompatível com schema, manter serviço seguro e aplicar correção forward, não truncar save.

## Testes
[Plano de homologação](verification.md): unitário, regressão, integração, dispositivo real e, onde aplicável, serviço Roblox publicado de teste. Cobertura dos critérios MB-006-AC1, MB-006-AC2, MB-006-AC3, MB-006-AC4, MB-006-AC5, MB-006-AC6.

## Riscos e mitigação
- Não misturar tutorial com bloqueio de domínio; caminho livre sempre disponível.
- Teste com menores exige consentimento/ambiente seguro; não coletar PII.

## Gate de saída
1. Decisões ADR e dependências verificadas, sem conflito não resolvido.
2. Todas as ACs obrigatórias com evidência vinculada a SHA/digest do build; PASS real ou BLOCKED.
3. Compilação, testes relevantes e build Rojo passam; regressões e segurança não degradadas.
4. Documentação de release/migração atualizada; feature flag segura e rollback/reconciliação exercitados quando aplicável.
5. Handoff registra estado, evidência e próxima tarefa. Não declarar publicação autorizada por este gate.
