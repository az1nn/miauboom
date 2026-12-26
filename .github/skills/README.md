# Skills do MiauBoom

| Entrada | Responsabilidade |
| --- | --- |
| [Siga](siga/SKILL.md) | Retomar o projeto |
| [Evidence](evidence/SKILL.md) | Coletar e validar gates externos de release |
| [SKR](../../skills/skr/SKILL.md) | Auditar uma skill com decisões rastreáveis |
| [ORCHESTRATOR](../../skills/roblox/orchestrator/SKILL.md) | Roteamento interno do SIGA |
| [DESIGN](../../skills/roblox/design/SKILL.md) | Cuidados, progressão e economia |
| [LORE](../../skills/roblox/lore/SKILL.md) | Personagens e coerência da história |
| [SCENE](../../skills/roblox/scene/SKILL.md) | Interface, câmera, toque e área segura |
| [ART](../../skills/roblox/art/SKILL.md) | Identidade visual, ilustrações e legibilidade |
| [ARCH](../../skills/roblox/arch/SKILL.md) | Luau, fronteira cliente/servidor, Rojo e testes |
| [INSPECTOR](../../skills/roblox/inspector/SKILL.md) | Critérios de aceite e evidências da revisão |
| [REPORTER](../../skills/roblox/reporter/SKILL.md) | Handoff e próxima ação |

## Origem e manutenção

[az1nn/az1nn em 74e80292717bd592590815613e49486d4edd08d1](https://github.com/az1nn/az1nn/tree/74e80292717bd592590815613e49486d4edd08d1) fornece o SIGA em `.github/skills/siga`, o SKR em `skills/skr` e os oito papéis em `skills/godot`. O SIGA aponta para este repositório. SKR e os oito contratos de papéis foram preservados. A árvore [Roblox](../../skills/roblox/README.md) adapta caminhos, apresentação, auditoria e testes. O comando de engine Godot não se aplica.

Ao atualizar, compare com a revisão indicada, preserve os ajustes locais e execute na raiz `node skills/roblox/tests/validate-siga-modes.mjs`. A validação estática não comprova execução em dispositivo ou coordenação entre sessões.
