# MiauBoom — publicação manual (DEV)

## Registro operacional

- Repositório: `az1nn/miauboom`
- Branch padrão: `master`
- Workflow: `.github/workflows/check.yml`
- Evento: `workflow_dispatch`
- Ambiente GitHub: `roblox-dev`
- Universe ID: `8816975282`
- Place ID: `90294768711605`
- Jogo: [MiauBoom DEV](https://www.roblox.com/games/90294768711605)

A expressão `/deploy` identifica o procedimento de publicação manual solicitado para este projeto. Este documento é um registro e guia para operação humana. Não instala uma skill pessoal, não registra um comando executável e não dispara publicações.

## Publicação

1. Verifique o SHA atual da branch `master`, o resultado dos checks e o destino de teste. Verifique se já há execução de publicação em andamento; evite duplicidade.
2. Abra [MiauBoom — GitHub Actions](https://github.com/az1nn/miauboom/actions/workflows/check.yml).
3. Selecione **Run workflow**, branch `master`. Informe `PUBLICAR` em `confirm` somente quando desejar substituir a versão do lugar DEV. Para apenas gerar o build, use `SOMENTE-BUILD`.
4. Acompanhe a execução até a conclusão. Os jobs `verify` e `publish` devem concluir com sucesso. Confira a revisão publicada retornada pelo Roblox nos logs do job `publish`.
5. Registre o SHA efetivamente publicado, o link da execução, o número da revisão e eventuais pendências de homologação.

## Proteções

- A chave Open Cloud permanece no secret `ROBLOX_API_KEY` do ambiente GitHub `roblox-dev`. Não copie seu valor para arquivos, logs ou mensagens.
- A variável `ROBLOX_PLACE_ID` identifica o destino autorizado. O ambiente aceita somente a branch `master`.
- Mantenha a experiência restrita a testes. Não altere permissões ou visibilidade para realizar um deploy.
- Falha ou timeout: consulte o histórico da experiência antes de iniciar outra publicação. Não trate job ignorado como publicação concluída.
- Sucesso de publicação não comprova funcionamento em Android; valide a experiência real.

## Última evidência verificada em 25/12/2026

- SHA: `53bc4e8723558530777815f84b202d0ddc257583` (merge do PR #1).
- [Execução #6](https://github.com/az1nn/miauboom/actions/runs/51864060362): `verify` e `publish` com sucesso.
- Revisão Roblox: **3**.
