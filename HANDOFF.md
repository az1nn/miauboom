# Handoff — MiauBoom external gates

## Objetivo

Fechar os gates externos de `MB-012` com evidência real, começando por `MB-012-AC2`
(DataStore/jornada crítica) e seguindo para `MB-012-AC3` (social/multiplayer), sem
fabricar resultados. Só liberar deploy quando `check_release.py` produzir `GO` para
o SHA testado e houver autorização explícita do proprietário.

## Contexto

A implementação local de `MB-001..MB-013` foi concluída. O host Windows já está
validado e conectado ao checkout por Rojo; isso remove o bloqueio de conectividade,
mas não substitui a evidência do Studio/Roblox. `MB-012-AC1` está `PASS`;
`MB-012-AC2..AC8` continuam `BLOCKED` até os cenários reais, medições, revisão e
autorização serem registrados.

## Commits relevantes

- `011eb115f05bd5067f977eb5c7bdd8d3ed19af39` — implementação e validação externa.
- `2642f262d6d3ac097b467f213d84bc98e5c19e98` — checklist prioritário de AC3–AC8.
- `22a86e88458a7ae3544d9c452a90e099f4fe81e2` — correção dos imports de bootstrap e skill local de evidence.
- `aftman.toml` possui alteração não atribuída; não incluir sem revisão.

## Próximo passo obrigatório

Com o host Windows conectado pelo Rojo, abrir o Studio privado usando o SHA
`22a86e88458a7ae3544d9c452a90e099f4fe81e2`. O Rojo validado é o canal de sincronização;
o resultado do gate ainda precisa vir do Studio/Roblox:

Começar por `MB-012-AC2`:

1. Jornada crítica completa em A.
2. Isolamento entre A/B.
3. Reconnect durante `choose`, preservando `boomId` e opções.
4. Read failure, conflict/stale revision e shutdown.
5. Logs/screenshots sem dados de produção.

Depois executar `MB-012-AC3` com 2/4/8 jogadores, projeção sanitizada, capabilities,
coop bounded, revoke/leave/disconnect e fallback solo.

## Artefatos esperados

Criar:

- `evidence/MB-012-AC2/`
- `evidence/MB-012-AC3/`
- `evidence/external.json`

O JSON deve usar `buildSha` igual ao build testado. `PASS` exige checks verdadeiros e
artefatos existentes; `BLOCKED` exige razão explícita.

## Comandos

```bash
luau tests/ac2_harness.luau
luau tests/ac3_harness.luau
python3 tests/test_external_evidence.py
python3 tools/check_external_evidence.py --sha "$(git rev-parse HEAD)"
python3 tools/check_release.py --mode development
# Antes de /deploy:
python3 tools/check_release.py --mode release
```

## Arquivos de referência

- `.github/skills/evidence/SKILL.md` — fluxo obrigatório para coletar e validar evidências.
- `docs/spec-prioritaria-gates-externos.md` — ordem, critérios e artefatos de todos os gates.
- `docs/external-evidence.md` — schema de evidência e procedimento Studio.
- `docs/release-runbook.md` — DataStore, receipt, performance, kill switch e rollback.

## Estado verificado

- `check_specs.py`: PASS.
- `check_cozy_assets.py`: PASS.
- `tests/test_external_evidence.py`: PASS.
- Rehearsals AC2/AC3 locais: PASS.
- `check_release.py --mode development`: `DEV_READY`, com pendências externas listadas.
- `check_release.py --mode release`: `BLOCKED` até os gates externos serem comprovados.
