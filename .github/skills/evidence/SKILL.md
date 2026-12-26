---
name: evidence
version: "1"
description: Reconciliar, coletar, validar e registrar evidências externas do release Roblox sem fabricar PASS.
canonical_source: ".github/skills/evidence/SKILL.md"
storage_policy: "repository-only"
---

# EVIDENCE — fluxo de homologação externa

Use esta skill sempre que o trabalho envolver `evidence`, Studio, DataStore,
multiplayer, dispositivo, rollback, moderação, Analytics, autorização, release ou
qualquer gate `MB-012-AC2..AC8`.

## Objetivo

Remover `BLOCKED` somente com evidência observável ligada ao SHA testado. A conexão
Rojo com o host Windows é canal de sincronização; não é evidência de homologação por
si só.

Invariantes:

- nunca inventar logs, screenshots, métricas, autorização ou PASS;
- nunca usar dados de produção;
- nunca tratar rehearsal local como validação Roblox real;
- falha reproduzida é `NO-GO`, ausência de ambiente é `BLOCKED`;
- `buildSha` deve ser exatamente o build executado;
- flags sociais, premium e Cozy permanecem seguras/desligadas até os gates reais;
- não tocar `aftman.toml` sem revisão explícita;
- não fazer deploy enquanto o release gate não retornar `GO`.

## Reconciliação obrigatória

Na raiz do repositório:

1. Ler `HANDOFF.md`, `docs/spec-prioritaria-gates-externos.md` e
   `docs/external-evidence.md`.
2. Obter o SHA do build:

   ```bash
   git rev-parse HEAD
   ```

3. Ler `evidence/external.json` se existir.
4. Confirmar o canal Rojo/Studio disponível. Se já validado, não repetir o teste de
   conectividade; registrar que ele não substitui os cenários abaixo.
5. Classificar cada gate como `PASS`, `BLOCKED` ou `NO-GO` com motivo e próximo passo.

## Ordem dos gates

### P0 — MB-012-AC2: jornada crítica e DataStore

No Studio privado/DEV, com o SHA registrado:

- executar novo → cuidado → estágio → BOOM → escolha → decoração;
- provar isolamento A/B de coins, XP, geração, layout e inventário;
- reconectar durante `choose` e preservar `boomId` e as duas opções;
- exercitar read failure, conflict/stale revision e shutdown;
- confirmar bloqueio/reconciliação e ausência de perfil vazio.

Artefatos mínimos: relatório, logs, screenshots contextualizados, versão do Studio,
dispositivo, place/universe DEV e timestamps.

### P0 — MB-012-AC3: social, projeção e coop

Testar 2, 4 e 8 jogadores:

- opt-in, consentimento, revoke, leave, disconnect e TTL;
- projeção sem coins, stats, UserId, texto livre ou nome não filtrado;
- `view`/reação predefinida permitidos;
- `care`, `buy`, `place` e `pick` do dono rejeitados para visitantes;
- ajudante recebe no máximo +1 moeda; dono recebe no máximo +1 crescimento;
- crescimento comunitário limitado a 95% do máximo; apenas o dono conclui BOOM;
- qualquer falha retorna para a casa solo.

### P1 — MB-012-AC4: aparelho alvo

No aparelho real, acordado, em portrait e landscape, registrar fabricante/modelo/OS,
versão Roblox, SHA, resolução, load time, FPS/frame time, memória, crashes, input
stalls e os fluxos cuidado, BOOM, choose, decoração e reconnect. Não extrapolar um
aparelho para outro.

### P1 — MB-012-AC5: kill switch e rollback

Com dados existentes:

1. desligar `visits`, `premiumCosmetics` e `cozyAssets`;
2. reconectar e provar preservação de perfil, inventário, família e ownership;
3. executar rollback forward-only por `git revert` no build DEV;
4. provar leitura do schema anterior sem downgrade destrutivo.

Guardar SHA antes/depois, logs e snapshots confirmados.

### P2 — MB-012-AC6: segurança e acessibilidade

Anexar checklist assinado cobrindo filtro de nomes, snapshots sociais, classificação
infantil, moderação, licenças/assets, thumbnail, safe area, teclado, portrait/
landscape, alvo mínimo, reduced motion, som e ausência de progressão paga, chat,
convite ou loja obrigatórios.

### P2 — MB-012-AC7: Creator Analytics

No universo privado, exportar schema/version e eventos. Validar allowlist sem UserId,
nome, texto livre, inventário bruto ou terceiros; denominadores/coortes D1/D7;
`N/A` quando a amostra for menor que 30; sink indisponível sem bloquear gameplay.

### P0 final — MB-012-AC8: autorização

Registrar autorização explícita do proprietário para o SHA testado, com identidade,
timestamp, ambiente, escopo DEV/público e referência ao artefato. Sem autorização,
permanece `BLOCKED`.

## Registro dos artefatos

Criar, conforme aplicável:

- `evidence/MB-012-AC2/`
- `evidence/MB-012-AC3/`
- `evidence/MB-012-AC4/`
- `evidence/MB-012-AC5/`
- `evidence/MB-012-AC6/`
- `evidence/MB-012-AC7/`
- `evidence/MB-012-AC8/`
- `evidence/external.json`

Cada gate deve conter `status`, `source`, `environment`, `recordedAt` e:

- `PASS`: `checks` com todos os valores `true` e pelo menos um artefato existente;
- `BLOCKED`: `reason` explícito, sem checks falsos apresentados como sucesso;
- `NO-GO`: usar quando a evidência demonstra falha ou o manifesto é inválido.

Não reaproveitar artefato de outro SHA, ambiente ou sessão.

## Validação final

Durante o desenvolvimento, após cada alteração:

```bash
python3 tests/test_external_evidence.py
python3 tools/check_external_evidence.py --sha "$(git rev-parse HEAD)"
python3 tools/check_release.py --mode development
```

`DEV_READY` significa que a implementação local está liberada para continuar e que
existem pendências externas listadas em `PENDING_EXTERNAL`. Não tratar isso como
autorização de publicação.

Antes de `/deploy`, executar o gate estrito:

```bash
python3 tools/check_release.py --mode release
```

Só aceitar `GO` quando todos os gates necessários estiverem comprovados e AC8 estiver
autorizado. `BLOCKED` ou `NO-GO` no modo `release` impede a publicação.

## Formato de saída

Sempre terminar com:

1. tabela dos gates e status;
2. artefatos aceitos e ausentes;
3. comandos executados e resultado;
4. próximo gate prioritário;
5. bloqueio explícito, se houver.
