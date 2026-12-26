# Rastreabilidade de requisitos, critérios e tarefas

A matriz operacional atual está em [`criteria-matrix.md`](criteria-matrix.md) e é validada por
`python3 tools/check_criteria.py`. As tabelas preservam os IDs existentes e incluem
MB-014 (14 specs, 109 requisitos, 102 critérios e 142 tarefas). `NOT_RUN` não indica ausência
de cobertura offline. Partes externas não bloqueiam desenvolvimento local e só viram
`PASS` com evidência real vinculada ao SHA.

| Spec | Marco | Título | Requisitos | Critérios | Estado |
|---|---|---|---|---|---|
| MB-001 | M0 | Baseline, homologação e integridade | MB-001-FR01…FR07 | MB-001-AC1…AC7 | NOT_STARTED |
| MB-002 | M1 | Telemetria, funil e qualidade | MB-002-FR01…FR06 | MB-002-AC1…AC6 | NOT_STARTED |
| MB-003 | M1 | Cuidados interativos, bem-estar e ritmo | MB-003-FR01…FR08 | MB-003-AC1…AC7 | NOT_STARTED |
| MB-004 | M1 | Personalidades e comportamento | MB-004-FR01…FR07 | MB-004-AC1…AC6 | NOT_STARTED |
| MB-005 | M1 | Fases de crescimento e espetáculo BOOM | MB-005-FR01…FR08 | MB-005-AC1…AC7 | NOT_STARTED |
| MB-006 | M1 | Primeira sessão, acessibilidade e descoberta | MB-006-FR01…FR07 | MB-006-AC1…AC6 | NOT_STARTED |
| MB-013 | M1 | Evolução visual Cozy V1 e integração dos assets Roblox | MB-013-FR01…FR10 | MB-013-AC1…AC10 | NOT_STARTED |
| MB-014 | M1 | Cena interativa e fluxo exclusivo Studio/Rojo | MB-014-FR01…FR09 | MB-014-AC1…AC8 | IN_PROGRESS |
| MB-007 | M2 | Atributos e habilidades significativas | MB-007-FR01…FR07 | MB-007-AC1…AC7 | NOT_STARTED |
| MB-008 | M2 | Genética, herança, álbum e linhagens | MB-008-FR01…FR08 | MB-008-AC1…AC8 | NOT_STARTED |
| MB-009 | M3 | Casa, mobília e inventário permanente | MB-009-FR01…FR08 | MB-009-AC1…AC7 | NOT_STARTED |
| MB-010 | M4 | Vizinhança e convivência segura | MB-010-FR01…FR08 | MB-010-AC1…AC8 | NOT_STARTED |
| MB-011 | M5 | Monetização cosmética justa | MB-011-FR01…FR08 | MB-011-AC1…AC7 | NOT_STARTED |
| MB-012 | M5 | Release, performance e aquisição ética | MB-012-FR01…FR08 | MB-012-AC1…AC8 | NOT_STARTED |

## Matriz de validação por critério
| Critério | Plano de evidência | Task | Estado |
|---|---|---|---|
| MB-001-AC1 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC2 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC3 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC4 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC5 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC6 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-001-AC7 | [verification](../specs/001-baseline-homologacao/verification.md) | MB-001-T09 | NOT_RUN |
| MB-002-AC1 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-002-AC2 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-002-AC3 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-002-AC4 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-002-AC5 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-002-AC6 | [verification](../specs/002-telemetria-privacidade/verification.md) | MB-002-T09 | NOT_RUN |
| MB-003-AC1 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC2 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC3 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC4 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC5 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC6 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-003-AC7 | [verification](../specs/003-cuidados-interativos/verification.md) | MB-003-T09 | NOT_RUN |
| MB-004-AC1 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-004-AC2 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-004-AC3 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-004-AC4 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-004-AC5 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-004-AC6 | [verification](../specs/004-personalidades/verification.md) | MB-004-T09 | NOT_RUN |
| MB-005-AC1 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC2 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC3 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC4 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC5 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC6 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-005-AC7 | [verification](../specs/005-crescimento-boom/verification.md) | MB-005-T09 | NOT_RUN |
| MB-006-AC1 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-006-AC2 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-006-AC3 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-006-AC4 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-006-AC5 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-006-AC6 | [verification](../specs/006-onboarding-acessibilidade/verification.md) | MB-006-T09 | NOT_RUN |
| MB-007-AC1 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC2 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC3 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC4 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC5 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC6 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-007-AC7 | [verification](../specs/007-atributos-habilidades/verification.md) | MB-007-T09 | NOT_RUN |
| MB-008-AC1 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC2 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC3 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC4 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC5 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC6 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC7 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-008-AC8 | [verification](../specs/008-genetica-linhagens/verification.md) | MB-008-T09 | NOT_RUN |
| MB-009-AC1 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC2 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC3 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC4 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC5 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC6 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-009-AC7 | [verification](../specs/009-casa-inventario/verification.md) | MB-009-T09 | NOT_RUN |
| MB-010-AC1 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC2 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC3 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC4 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC5 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC6 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC7 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-010-AC8 | [verification](../specs/010-vizinhanca-multiplayer/verification.md) | MB-010-T09 | NOT_RUN |
| MB-011-AC1 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC2 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC3 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC4 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC5 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC6 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-011-AC7 | [verification](../specs/011-monetizacao-cosmetica/verification.md) | MB-011-T09 | NOT_RUN |
| MB-012-AC1 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC2 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC3 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC4 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC5 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC6 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC7 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-012-AC8 | [verification](../specs/012-release-aquisicao/verification.md) | MB-012-T09 | NOT_RUN |
| MB-013-AC1 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC2 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC3 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC4 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC5 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC6 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC7 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC8 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC9 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-013-AC10 | [verification](../specs/013-visual-cozy-v1/verification.md) | MB-013-T11 | NOT_RUN |
| MB-014-AC1 | [Layout/toque](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC2 | [Acessibilidade](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC3 | [Contextos e gates](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC4 | [BOOM/filhotes](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC5 | [Autoridade e sincronização](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC6 | [Atlas/fallback](../specs/014-cena-interativa/verification.md) | MB-014-T08, MB-014-T09 | NOT_RUN |
| MB-014-AC7 | [Integridade da arte](../specs/014-cena-interativa/verification.md) | MB-014-T08 | NOT_RUN |
| MB-014-AC8 | [Build Rojo sem Playground](../specs/014-cena-interativa/verification.md) | MB-014-T08 | NOT_RUN |

Todos critérios estão pendentes. A matriz é inventário normativo de cobertura, não relatório de teste. Para cada FR, manter vínculo explícito com AC(s) na implementação; se requisito não coberto, incluir caso antes de fechar spec.

## Cobertura primária FR → AC
| Requisito | Critérios vinculados | Task | Estado |
|---|---|---|---|
| MB-001-FR01 | MB-001-AC1 | MB-001-T09 | NOT_RUN |
| MB-001-FR02 | MB-001-AC1, MB-001-AC2, MB-001-AC3, MB-001-AC4 | MB-001-T09 | NOT_RUN |
| MB-001-FR03 | MB-001-AC1 | MB-001-T09 | NOT_RUN |
| MB-001-FR04 | MB-001-AC2, MB-001-AC6 | MB-001-T09 | NOT_RUN |
| MB-001-FR05 | MB-001-AC3, MB-001-AC4, MB-001-AC7 | MB-001-T09 | NOT_RUN |
| MB-001-FR06 | MB-001-AC4, MB-001-AC7 | MB-001-T09 | NOT_RUN |
| MB-001-FR07 | MB-001-AC2, MB-001-AC5 | MB-001-T09 | NOT_RUN |
| MB-002-FR01 | MB-002-AC1, MB-002-AC2 | MB-002-T09 | NOT_RUN |
| MB-002-FR02 | MB-002-AC1, MB-002-AC4, MB-002-AC5 | MB-002-T09 | NOT_RUN |
| MB-002-FR03 | MB-002-AC4, MB-002-AC6 | MB-002-T09 | NOT_RUN |
| MB-002-FR04 | MB-002-AC2, MB-002-AC5 | MB-002-T09 | NOT_RUN |
| MB-002-FR05 | MB-002-AC3 | MB-002-T09 | NOT_RUN |
| MB-002-FR06 | MB-002-AC4, MB-002-AC6 | MB-002-T09 | NOT_RUN |
| MB-003-FR01 | MB-003-AC1, MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR02 | MB-003-AC1, MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR03 | MB-003-AC3 | MB-003-T09 | NOT_RUN |
| MB-003-FR04 | MB-003-AC4, MB-003-AC5 | MB-003-T09 | NOT_RUN |
| MB-003-FR05 | MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR06 | MB-003-AC6 | MB-003-T09 | NOT_RUN |
| MB-003-FR07 | MB-003-AC3, MB-003-AC4, MB-003-AC7 | MB-003-T09 | NOT_RUN |
| MB-003-FR08 | MB-003-AC1, MB-003-AC7 | MB-003-T09 | NOT_RUN |
| MB-004-FR01 | MB-004-AC1, MB-004-AC3 | MB-004-T09 | NOT_RUN |
| MB-004-FR02 | MB-004-AC2, MB-004-AC6 | MB-004-T09 | NOT_RUN |
| MB-004-FR03 | MB-004-AC3 | MB-004-T09 | NOT_RUN |
| MB-004-FR04 | MB-004-AC4, MB-004-AC5 | MB-004-T09 | NOT_RUN |
| MB-004-FR05 | MB-004-AC5 | MB-004-T09 | NOT_RUN |
| MB-004-FR06 | MB-004-AC4 | MB-004-T09 | NOT_RUN |
| MB-004-FR07 | MB-004-AC2, MB-004-AC6 | MB-004-T09 | NOT_RUN |
| MB-005-FR01 | MB-005-AC1, MB-005-AC5 | MB-005-T09 | NOT_RUN |
| MB-005-FR02 | MB-005-AC1 | MB-005-T09 | NOT_RUN |
| MB-005-FR03 | MB-005-AC2, MB-005-AC3 | MB-005-T09 | NOT_RUN |
| MB-005-FR04 | MB-005-AC4 | MB-005-T09 | NOT_RUN |
| MB-005-FR05 | MB-005-AC4, MB-005-AC5 | MB-005-T09 | NOT_RUN |
| MB-005-FR06 | MB-005-AC7 | MB-005-T09 | NOT_RUN |
| MB-005-FR07 | MB-005-AC2, MB-005-AC6 | MB-005-T09 | NOT_RUN |
| MB-005-FR08 | MB-005-AC2, MB-005-AC3, MB-005-AC6 | MB-005-T09 | NOT_RUN |
| MB-006-FR01 | MB-006-AC1, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR02 | MB-006-AC1, MB-006-AC2 | MB-006-T09 | NOT_RUN |
| MB-006-FR03 | MB-006-AC3, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR04 | MB-006-AC2, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR05 | MB-006-AC4 | MB-006-T09 | NOT_RUN |
| MB-006-FR06 | MB-006-AC4, MB-006-AC5 | MB-006-T09 | NOT_RUN |
| MB-006-FR07 | MB-006-AC4, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-007-FR01 | MB-007-AC1 | MB-007-T09 | NOT_RUN |
| MB-007-FR02 | MB-007-AC2, MB-007-AC5 | MB-007-T09 | NOT_RUN |
| MB-007-FR03 | MB-007-AC3, MB-007-AC6, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR04 | MB-007-AC4, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR05 | MB-007-AC3 | MB-007-T09 | NOT_RUN |
| MB-007-FR06 | MB-007-AC4, MB-007-AC7 | MB-007-T09 | NOT_RUN |
| MB-007-FR07 | MB-007-AC5, MB-007-AC6 | MB-007-T09 | NOT_RUN |
| MB-008-FR01 | MB-008-AC4, MB-008-AC6 | MB-008-T09 | NOT_RUN |
| MB-008-FR02 | MB-008-AC1, MB-008-AC2 | MB-008-T09 | NOT_RUN |
| MB-008-FR03 | MB-008-AC1, MB-008-AC2, MB-008-AC5, MB-008-AC8 | MB-008-T09 | NOT_RUN |
| MB-008-FR04 | MB-008-AC2, MB-008-AC3 | MB-008-T09 | NOT_RUN |
| MB-008-FR05 | MB-008-AC3, MB-008-AC4 | MB-008-T09 | NOT_RUN |
| MB-008-FR06 | MB-008-AC4, MB-008-AC5 | MB-008-T09 | NOT_RUN |
| MB-008-FR07 | MB-008-AC6 | MB-008-T09 | NOT_RUN |
| MB-008-FR08 | MB-008-AC7, MB-008-AC8 | MB-008-T09 | NOT_RUN |
| MB-009-FR01 | MB-009-AC4, MB-009-AC6 | MB-009-T09 | NOT_RUN |
| MB-009-FR02 | MB-009-AC1, MB-009-AC7 | MB-009-T09 | NOT_RUN |
| MB-009-FR03 | MB-009-AC2, MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR04 | MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR05 | MB-009-AC3 | MB-009-T09 | NOT_RUN |
| MB-009-FR06 | MB-009-AC4 | MB-009-T09 | NOT_RUN |
| MB-009-FR07 | MB-009-AC3, MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR08 | MB-009-AC6 | MB-009-T09 | NOT_RUN |
| MB-010-FR01 | MB-010-AC1, MB-010-AC7 | MB-010-T09 | NOT_RUN |
| MB-010-FR02 | MB-010-AC1, MB-010-AC3 | MB-010-T09 | NOT_RUN |
| MB-010-FR03 | MB-010-AC1, MB-010-AC6 | MB-010-T09 | NOT_RUN |
| MB-010-FR04 | MB-010-AC2, MB-010-AC5 | MB-010-T09 | NOT_RUN |
| MB-010-FR05 | MB-010-AC6 | MB-010-T09 | NOT_RUN |
| MB-010-FR06 | MB-010-AC1, MB-010-AC3, MB-010-AC8 | MB-010-T09 | NOT_RUN |
| MB-010-FR07 | MB-010-AC4 | MB-010-T09 | NOT_RUN |
| MB-010-FR08 | MB-010-AC3, MB-010-AC7 | MB-010-T09 | NOT_RUN |
| MB-011-FR01 | MB-011-AC1, MB-011-AC5 | MB-011-T09 | NOT_RUN |
| MB-011-FR02 | MB-011-AC2, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR03 | MB-011-AC2, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR04 | MB-011-AC4, MB-011-AC6, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR05 | MB-011-AC3, MB-011-AC4 | MB-011-T09 | NOT_RUN |
| MB-011-FR06 | MB-011-AC4, MB-011-AC6 | MB-011-T09 | NOT_RUN |
| MB-011-FR07 | MB-011-AC3, MB-011-AC6, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR08 | MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-012-FR01 | MB-012-AC1 | MB-012-T09 | NOT_RUN |
| MB-012-FR02 | MB-012-AC2, MB-012-AC3 | MB-012-T09 | NOT_RUN |
| MB-012-FR03 | MB-012-AC4 | MB-012-T09 | NOT_RUN |
| MB-012-FR04 | MB-012-AC5 | MB-012-T09 | NOT_RUN |
| MB-012-FR05 | MB-012-AC6 | MB-012-T09 | NOT_RUN |
| MB-012-FR06 | MB-012-AC6 | MB-012-T09 | NOT_RUN |
| MB-012-FR07 | MB-012-AC7 | MB-012-T09 | NOT_RUN |
| MB-012-FR08 | MB-012-AC8 | MB-012-T09 | NOT_RUN |
| MB-013-FR01 | MB-013-AC1 | MB-013-T11 | NOT_RUN |
| MB-013-FR02 | MB-013-AC2, MB-013-AC9 | MB-013-T11 | NOT_RUN |
| MB-013-FR03 | MB-013-AC3, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR04 | MB-013-AC4, MB-013-AC7 | MB-013-T11 | NOT_RUN |
| MB-013-FR05 | MB-013-AC5, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR06 | MB-013-AC6 | MB-013-T11 | NOT_RUN |
| MB-013-FR07 | MB-013-AC7 | MB-013-T11 | NOT_RUN |
| MB-013-FR08 | MB-013-AC3, MB-013-AC5, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR09 | MB-013-AC2, MB-013-AC9 | MB-013-T11 | NOT_RUN |
| MB-013-FR10 | MB-013-AC9, MB-013-AC10 | MB-013-T11 | NOT_RUN |
| MB-014-FR01 | MB-014-AC1 | MB-014-T09 | NOT_RUN |
| MB-014-FR02 | MB-014-AC1, MB-014-AC2 | MB-014-T09 | NOT_RUN |
| MB-014-FR03 | MB-014-AC2, MB-014-AC3 | MB-014-T09 | NOT_RUN |
| MB-014-FR04 | MB-014-AC2, MB-014-AC3 | MB-014-T09 | NOT_RUN |
| MB-014-FR05 | MB-014-AC4, MB-014-AC5 | MB-014-T09 | NOT_RUN |
| MB-014-FR06 | MB-014-AC3, MB-014-AC4, MB-014-AC5 | MB-014-T09 | NOT_RUN |
| MB-014-FR07 | MB-014-AC1, MB-014-AC2, MB-014-AC6 | MB-014-T09 | NOT_RUN |
| MB-014-FR08 | MB-014-AC6, MB-014-AC7 | MB-014-T08 | NOT_RUN |
| MB-014-FR09 | MB-014-AC8 | MB-014-T08 | NOT_RUN |
