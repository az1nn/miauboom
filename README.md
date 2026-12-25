# MiauBoom Playground 0.1

Abra Playground.html no navegador. O painel inclui uma cópia do jogo e permite ler scripts e baixar o arquivo. A inspeção de outros arquivos é local e limitada a XML .rbxlx de até 5 MB. Não executa Luau nem envia o arquivo selecionado. O código dos scripts é público. A experiência Roblox pode permanecer privada.

## Publicação pelo celular

1. Crie uma experiência exclusiva para testes no Studio, mantenha o acesso restrito e copie o Place ID inicial pelo Creator Dashboard. Use um destino descartável. Cada publicação substitui o conteúdo desse lugar pelo build do repositório.
2. O código está no repositório público az1nn/miauboom. Mantenha o jogo privado na Roblox e guarde as credenciais apenas no ambiente roblox-dev. O Git ignora arquivos gerados .rbxlx. O Rojo reconstrói o lugar a partir de src e default.project.json.
3. No Creator Dashboard, crie uma chave pessoal Open Cloud com universe:publish apenas para a experiência de teste. No GitHub em Settings → Environments crie roblox-dev. Restrinja à branch padrão e configure ROBLOX_API_KEY como secret e ROBLOX_PLACE_ID como variável do ambiente. Nunca coloque a chave no HTML nem no Git.
4. Pelo painel, informe dono/repositório e abra GitHub Actions. Escolha Run workflow na branch padrão com SOMENTE-BUILD. Veja os logs e baixe o artefato MiauBoom. Push e PR também verificam o jogo sem publicar.
5. Para atualizar o jogo, execute de novo na branch padrão com PUBLICAR. Confira o job publish e a revisão confirmada. Em timeout, consulte o histórico no Roblox antes de repetir. Para restaurar, reverta as alterações no Git e publique novamente.
6. Informe o mesmo Place ID no painel e abra o jogo com a conta autorizada. Esse campo afeta somente a navegação. O acesso pelo Chrome depende do Web Play. Use o app se necessário.

## Desenvolvimento

Veja JOGO.md para testes e regras do protótipo. Após gerar MiauBoom.rbxlx na raiz, execute em web/ com Node 24:

    npm ci
    npm run build

Isso recria Playground.html com o novo jogo. O HTML não se sincroniza automaticamente. Para verificar o publicador sem rede use python3 tools/test_publish.py na raiz. A API tem limitações para certos tipos de objetos. Consulte https://create.roblox.com/docs/cloud/guides/usage-place-publishing antes de adicionar meshes e texturas especiais.
