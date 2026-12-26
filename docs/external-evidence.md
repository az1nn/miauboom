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

- `PASS` exige todos os checks específicos do gate ([lista canônica](../tools/check_external_evidence.py)),
  valores verdadeiros e pelo menos um artefato existente no repositório; `buildSha`
  deve ser o `HEAD` testado.
- `BLOCKED` exige `reason` explícito e mantém o gate bloqueado.
- Evidência inválida é reportada explicitamente e causa `NO-GO` no modo estrito.
- Nunca use dados de produção, screenshots sem contexto ou logs de outro SHA.

Validação:

```bash
python3 tools/check_external_evidence.py --sha "$(git rev-parse HEAD)"
python3 tools/check_release.py --mode development
```

`development` é não bloqueante: com implementação local válida e flags externas
seguras, evidência ausente ou inválida retorna `DEV_READY` e lista `PENDING_EXTERNAL`.
Falhas locais ou flags ativadas sem evidência continuam `NO-GO`.

Antes de `/deploy`, usar o gate estrito:

```bash
python3 tools/check_release.py --mode release
```

`release` retorna `GO` somente quando todos os gates necessários estão comprovados;
`BLOCKED`/`NO-GO` retorna código diferente de zero e impede publicação.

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

## Próximos gates

### MB-012-AC3 — social/multiplayer

No mesmo build DEV privado, testar 2, 4 e 8 jogadores:

- opt-in, consentimento, revogação, saída e desconexão;
- projeção sem coins, stats, UserId, nome não filtrado ou comandos do dono;
- `view`/reação predefinida permitidos; `care`, `buy`, `place` e `pick` do dono rejeitados;
- coop limitado a +1 moeda para ajudante, +1 crescimento para dono, cap de 95% e BOOM somente pelo dono;
- fallback solo após qualquer falha.

### MB-012-AC4 — performance do dispositivo alvo

Registrar no aparelho acordado, para portrait e landscape:

- fabricante/modelo/OS, versão do Roblox, SHA e resolução;
- load time, FPS/frame time, memória, crash count e input stalls;
- cuidado, BOOM, `choose`, decoração e reconnect;
- perfil bruto exportado como artefato. Não converter medição ausente em meta universal.

### MB-012-AC5 — kill switch e rollback

No DEV privado:

1. Com dados existentes, desligar `visits`, `premiumCosmetics` e `cozyAssets`.
2. Reconectar e confirmar perfil, inventário, família e entitlements preservados.
3. Reconstruir o build anterior por `git revert`, validar leitura do schema antigo e
   ownership, sem downgrade destrutivo.
4. Anexar SHA antes/depois, logs e snapshots confirmados.

### MB-012-AC6 — revisão humana, segurança e acessibilidade

Anexar checklist assinado para:

- filtro de nomes e snapshots sociais;
- classificação infantil, moderação, assets/licenças e thumbnail;
- safe area, teclado, portrait/landscape, alvo mínimo, reduced motion e som;
- ausência de chat/convite/loja obrigatórios e ausência de progressão paga.

### MB-012-AC7 — Creator Analytics

No universo privado, exportar eventos e schema/version:

- taxonomy allowlisted, sem UserId, nome, texto livre, inventário bruto ou terceiros;
- denominadores de sessão/coorte e janelas D1/D7;
- amostra abaixo de 30 reportada como `N/A`;
- sink indisponível sem bloquear gameplay.

### MB-012-AC8 — autorização do proprietário

Registrar autorização explícita do proprietário do universo para o SHA testado,
com identidade, timestamp, ambiente, escopo DEV/público e referência ao artefato.
Sem essa autorização, o resultado obrigatório é `BLOCKED`.
