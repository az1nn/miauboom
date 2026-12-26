# Matriz de critérios automatizáveis

`python3 tools/check_criteria.py` expande os 102 ACs diretamente dos `spec.md`, confere a contagem do manifesto e a existência dos oráculos locais mapeados, e sinaliza homologação real não bloqueante para desenvolvimento. `python3 tools/verify.py` executa esse validador antes de compilar. Um mapeamento não registra execução ou resultado.

## Leitura

- `LOCAL`: comportamento coberto por testes offline e/ou gates determinísticos do repositório.
- `LOCAL_AND_EXTERNAL_PENDING`: existe oráculo offline, mas a parte que exige Roblox Studio, DataStore, dispositivo, Creator Analytics, moderação ou autorização requer evidência real. Registrar indisponibilidade na verificação da spec; os gates de release MB-012 são registrados também em `evidence/external.json`.
- A matriz não transforma playtest ausente em aprovação.

| Specs | Evidência local comum | Pendências externas (ACs) |
|---|---|---|
| MB-001 | `tools/verify.py`, `tests/ac2_harness.luau`, `tests/save.luau`, `tests/schema.luau`, `tests/session_commands.luau`, `tests/session_writer.luau` | AC2–AC7 |
| MB-002 | `tests/telemetry.luau`, `tests/telemetry_funnel.luau` | AC4–AC6 |
| MB-003 | `tests/care.luau`, `tests/care_config.luau`, `tests/session_commands.luau` | AC1, AC5, AC7 |
| MB-004 | `tests/personalities.luau`, `tests/session_commands.luau` | AC1, AC4, AC5 |
| MB-005 | `tests/progress.luau`, `tests/boom.luau`, `tests/session_commands.luau` | AC4, AC5, AC7 |
| MB-006 | `tests/ftue.luau`, `tests/session_commands.luau` | AC1, AC4–AC6 |
| MB-007 | `tests/skills.luau`, `tests/progress.luau` | AC5, AC7 |
| MB-008 | `tests/lineage.luau`, `tests/boom.luau` | AC6–AC8 |
| MB-009 | `tests/inventory.luau`, `tests/boom.luau` | AC3, AC5, AC7 |
| MB-010 | `tests/visits.luau`, `tests/ac3_harness.luau` | AC1–AC8 |
| MB-011 | `tests/receipts.luau` | AC1–AC4, AC6–AC7 |
| MB-012 | `tests/release.luau`, `tests/test_release_modes.py`, `tools/check_release.py` | AC2–AC8 |
| MB-013 | `tests/cozy.luau`, `tests/session_commands.luau` | AC2–AC10 |
| MB-014 | `tests/care.luau`, `tests/cozy.luau`, `tests/client_session.luau`, `tests/session_commands.luau`, `tests/boom.luau`, `tools/verify.py` | AC1–AC6: layout e foco, contextos, BOOM, correlação gesto/comando e fallback no cliente; [oráculos por AC](../specs/014-cena-interativa/verification.md) |

## Gate externo

`tools/check_release.py --mode development` retorna `DEV_READY` com `PENDING_EXTERNAL`; `--mode release` continua estrito. `BLOCKED` em `evidence/external.json` é a classificação correta sem evidência real. A flag social, premium e asset Cozy permanece desligada por padrão.
