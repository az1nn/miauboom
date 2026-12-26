# Runbook de release (MB-012)

Este runbook opera somente o ambiente DEV privado. Não restaure DataStore nem publique
sem autorização explícita. O estado `BLOCKED` significa evidência ausente, não aprovação.

## Gate local

Na raiz do repositório:

```bash
python3 tools/check_release.py --mode local
```

- `GO`: todos os gates observáveis localmente e as evidências fornecidas estão válidos.
- `NO-GO`: corrija a falha; não promova.
- `BLOCKED`: registre o dispositivo/ambiente que falta e mantenha a experiência privada.

O modo local não simula Studio, mobile, DataStore real, Analytics, moderação,
performance ou autorização do proprietário.

## DataStore: leitura, conflito e shutdown

1. Reproduza primeiro com um store fake em teste, nunca com a chave de produção.
2. Em `UNAVAILABLE` de leitura, mantenha o perfil fechado e ofereça retry limitado;
   não crie perfil vazio nem sobrescreva o registro.
3. Em `CONFLICT`/`STALE_REVISION`, descarte somente o snapshot local obsoleto,
   reabra/reconcilie o servidor e repita a operação idempotente uma vez.
4. No shutdown, aguarde apenas writes bounded; registre a falha e preserve o último
   snapshot confirmado. Não faça restauração cega nem downgrade de schema.

Exercite os casos determinísticos antes da sessão privada:

```bash
luau tests/save.luau
luau tests/server_boundary.luau
```

## Entitlement e receipt

Game Pass cosmético permanece OFF até o gate MB-011. Nunca aceite `productId`, preço
ou entitlement do cliente. Em qualquer timeout/erro do serviço, retorne `UNAVAILABLE`
e não conceda nada. Grave `purchaseId` e ownership de forma durável antes de confirmar;
replays devem retornar o resultado já confirmado, sem segundo grant. Entitlement já
confirmado não é revogado por falha temporária. Validar com:

```bash
luau tests/receipts.luau
```

## Crash e performance

No aparelho alvo acordado, registre SHA/revisão, dispositivo, orientação, load time,
frame time/FPS, memória, crash e input stalls durante cuidado e BOOM. Um crash, input
stall ou regressão crítica bloqueia promoção; não extrapole a hipótese de 30 FPS para
outro hardware. Anexe o perfil ao manifesto e rode novamente o gate local.

## Kill switch

Desligue somente flags de apresentação/social/premium no servidor (`visits`,
`premiumCosmetics`, `cozyAssets`). Preserve perfil, inventário, família e ownership;
reconecte e confirme que o caminho solo continua utilizável. Nunca use kill switch para
apagar dados ou conceder compensação automática. Depois investigue e adicione evidência
real ao manifesto.

## Rollback e incompatibilidade

1. Pare a promoção e preserve o SHA, logs e snapshot confirmado.
2. Reverta o código com `git revert <sha>` (não reescreva histórico) e reconstrua o
   artefato em DEV privado.
3. Faça rollback **forward-only**: o escritor atual deve continuar lendo o schema mais
   antigo; não reduza `version`, não trunque histórico e não restaure dados sem fixture
   e verificação de ownership.
4. Se o schema for incompatível, mantenha a sessão bloqueada (`INCOMPATIBLE`), aplique
   uma correção compatível para frente e só então reabra. Registre o novo SHA e rode:

```bash
python3 tools/check_release.py --mode local
luau tests/release.luau
```

Um build DEV bem-sucedido não autoriza publicação pública.
