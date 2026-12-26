# MiauBoom

MiauBoom é um jogo Roblox. As fontes ficam em `src/` e o projeto Rojo está em `default.project.json`.

## Desenvolvimento no Roblox Studio

1. Instale o [Rojo](https://rojo.space/docs/v7/getting-started/installation/) e seu plugin para o Roblox Studio.
2. Na raiz do repositório, execute:

   ```sh
   rojo serve default.project.json
   ```

3. Abra um lugar de desenvolvimento no Studio e conecte o plugin Rojo a `localhost:34872`.
4. Para testar uma alteração, encerre a sessão de teste (**Stop**), aguarde a sincronização pelo Rojo e inicie o teste novamente (**Play**).

O arquivo `.rbxlx` é gerado pelo Rojo e não deve ser editado nem versionado. Consulte [JOGO.md](JOGO.md) para as regras do protótipo e os testes no Studio e em dispositivos.

## Verificação local

Na raiz do repositório, com Python 3 e Node.js instalados, rode os mesmos checks automatizados do CI, sem abrir o Studio:

```sh
python3 tools/verify.py
```

No Linux x86_64, a primeira execução baixa Rojo 7.5.1 e Luau 0.680 se ainda não estiverem no cache. Com o cache preenchido, o comando funciona offline. Para verificar sem baixar ferramentas, use `python3 tools/verify.py --tool-dir /caminho/para/bin` com `rojo`, `luau` e `luau-compile` dessas versões já instalados nesse diretório. A verificação automatizada não substitui os testes no Studio ou em dispositivos.

## Publicação DEV

Siga o [procedimento aprovado de publicação manual](docs/DEPLOY.md). Sincronizar pelo Rojo ou integrar alterações no Git não publica o jogo.
