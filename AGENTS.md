# MiauBoom · Roblox e Luau

## Retomada

Ao receber `Siga`, carregue [.github/skills/siga/SKILL.md](.github/skills/siga/SKILL.md). É a única definição de retomada. Consulte o [catálogo](.github/skills/README.md) e use [ORCHESTRATOR](skills/roblox/orchestrator/SKILL.md) como referência interna de processo. A [Constituição da árvore](skills/roblox/CONSTITUTION.md) é um rascunho. Preserve as decisões humanas pendentes.

1. Reconcilie a branch, HEAD, diferenças locais, PRs, checks, escopos em uso e o handoff do trabalho. Compare a branch com master. Identifique sobreposição antes de editar. Se houver disputa, verifique o responsável e evite duplicação.
2. Consulte JOGO.md e, quando presentes na revisão, SPECKIT.md, .specify/memory/constitution.md, docs/roadmap.md e a pasta em specs/ com spec.md, plan.md e tasks.md. Distinga conteúdo em PR de conteúdo integrado.
3. Escolha um único modo do SIGA. Em `Siga ARCH` ou outro foco, leia também o SKILL.md correspondente no catálogo. Para `Siga` sem foco, selecione os papéis pelo trabalho encontrado. Use INSPECTOR para avaliar os critérios e REPORTER para consolidar a retomada.
4. Registre um único CAVEMAN HANDOFF v1 por frente em `docs/handoffs/<frente>.md` ou atualize o artefato versionado já usado. Inclua revisão avaliada, escopo, evidência, pendências e próximo passo. Nunca use memória do chat como registro oficial.

## Auditoria

Para `SKR <nome>`, carregue [skills/skr/SKILL.md](skills/skr/SKILL.md) e a skill alvo. Reconcilie o Spec Kit e o roadmap antes de registrar decisões. Preserve opções híbridas e Outro.

## Verificação e entrega

- Skills e roteamento usam `node skills/roblox/tests/validate-siga-modes.mjs`.
- Para o jogo, confira os comandos de .github/workflows/check.yml na revisão em análise. Verifique código Luau e build Rojo. Para mudanças visuais ou de toque, registre evidência no cliente Roblox e identifique dispositivo e revisão. Playground.html é uma cópia e pode estar desatualizado.
- Siga não solicita publicação. Para `/deploy`, consulte [docs/DEPLOY.md](docs/DEPLOY.md) e confira a autorização e o destino antes de executar. Preserve segredos no ambiente do GitHub.
