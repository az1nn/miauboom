# MB-012-AC2 — evidência Studio/DataStore

Build testado: `22a86e88458a7ae3544d9c452a90e099f4fe81e2`

Adicionar aqui somente artefatos da execução real no Studio privado/DEV, sem dados de produção:

- `report.md` — ambiente, versão do Studio/Roblox, place/universe, dispositivo e timestamps;
- `journey-a.png` / `journey-a.txt` — jornada crítica completa em A;
- `isolation-b.png` / `isolation-b.txt` — isolamento A/B;
- `reconnect-choose.png` / `reconnect-choose.txt` — `boomId` e opções preservados;
- `datastore-failure.txt` — read failure, stale revision/conflict e shutdown;
- logs do Output sem UserId, nomes reais ou dados de produção.

Critérios para `PASS`:

- jornada novo → cuidado → estágio → BOOM → escolha → decoração;
- coins, XP, geração, layout e inventário de A não aparecem em B;
- reconnect em `choose` preserva as duas opções e o `boomId`;
- falhas bloqueiam/reconciliam e nunca criam perfil vazio;
- todos os checks do gate são verdadeiros e os artefatos existem.

Após preencher, atualizar `evidence/external.json` com `status: "PASS"`, `checks` completos,
artefatos relativos ao repositório e o mesmo `buildSha`. Se a execução falhar ou não puder
ser realizada, manter `BLOCKED`/`NO-GO` com razão explícita.
