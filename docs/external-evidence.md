# Evidência externa de release

`tools/check_release.py` não converte ausência de ambiente em `PASS`. Para registrar uma
sessão real, crie `evidence/external.json` com o SHA exato do build testado:

```json
{
  "schemaVersion": 1,
  "environment": "roblox-dev-private/studio-2-clients",
  "buildSha": "<40-char-commit-sha>",
  "recordedAt": "2026-12-25T00:00:00Z",
  "gates": {
    "MB-012-AC2": {
      "status": "PASS",
      "source": "Studio private server",
      "environment": "Windows / Studio / 2 clients",
      "recordedAt": "2026-12-25T00:00:00Z",
      "checks": {
        "criticalJourney": true,
        "reconnectDuringChoose": true,
        "realDataStore": true,
        "noProductionData": true
      },
      "artifacts": ["evidence/MB-012-AC2/session-log.txt"],
      "detail": "..."
    }
  }
}
```

Regras:

- `PASS` exige `checks` totalmente verdadeiros e pelo menos um artefato existente no
  repositório; `buildSha` deve ser o `HEAD` testado.
- `BLOCKED` exige `reason` explícito e mantém o gate bloqueado.
- Evidência inválida causa `NO-GO`, não `BLOCKED` silencioso.
- Nunca use dados de produção, screenshots sem contexto ou logs de outro SHA.

Validação:

```bash
python3 tools/check_external_evidence.py --sha "$(git rev-parse HEAD)"
python3 tools/check_release.py --mode local
```

## Primeiro gate: MB-012-AC2

No Studio privado, executar com o build do SHA registrado:

1. Cliente A: jornada novo → cuidado → estágio → BOOM → escolha → decoração.
2. Cliente B: confirmar isolamento; nenhum coins/XP/generation/layout de A aparece em B.
3. Durante `choose`, reconectar A e confirmar que as duas opções e o `boomId` não mudam.
4. Forçar leitura indisponível, conflito e shutdown em dados de teste; confirmar sessão
   bloqueada/reconciliação e ausência de perfil vazio.
5. Registrar dispositivo, versão do Studio, place/universe DEV, timestamps, logs e
   screenshots em `evidence/MB-012-AC2/`.

Sem Studio/DataStore real, o resultado correto continua `BLOCKED`.
