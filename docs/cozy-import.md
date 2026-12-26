# Importação dos assets Cozy V1

Os três IDs registrados ficam em `src/shared/CozyCatalog.luau`. Rojo sincroniza o código, mas não envia PNG para o catálogo Roblox nem concede acesso aos assets.

## O que importar

O cliente usa um fundo e dois atlas:

- `assets/cozy-v1/quarto.png` → chave `quarto`
- `assets/cozy-v1/gatos.png` → chave `gatos`
- `assets/cozy-v1/acoes.png` → chave `acoes`

Os 12 PNGs em `assets/cozy-v1/sprites/` são recortes de referência; não precisam de upload. O cliente recorta um gato, pose ou ícone de cada vez nas grades de 3 colunas por 2 linhas de `gatos` e `acoes`. O recorte é proporcional à grade, então continua alinhado mesmo se a Roblox redimensionar a imagem. `quarto` usa a imagem inteira.

## Upload Roblox

1. Mantenha a experiência DEV privada.
2. No Roblox Studio, abra **View → Asset Manager → Bulk Import** e selecione os três PNGs; ou use o **Creator Dashboard → Development Items → Images**.
3. Aguarde cada item ficar aprovado/moderado.
4. Copie o número do asset de cada imagem. Não use Place ID, Universe ID ou IDs de áudio.
5. Rode na raiz do repositório:

```bash
python3 tools/import_cozy_ids.py --ids '{"quarto":1234567890,"gatos":1234567891,"acoes":1234567892}'
python3 tools/verify.py
```

Substitua os números pelos IDs reais. O comando não faz upload, não consulta a Roblox e não inventa IDs; apenas registra os IDs fornecidos em `assetIds` e `allowlistedAssetIds` depois de validar o formato.

Para validar sem editar:

```bash
python3 tools/import_cozy_ids.py --check --ids-file /tmp/cozy-ids.json
```

Formato de `/tmp/cozy-ids.json`:

```json
{"quarto": 1234567890, "gatos": 1234567891, "acoes": 1234567892}
```

## Conferir no Studio

Sincronize as fontes pelo plugin Rojo antes de iniciar um novo **Play**. Se abriu um `.rbxlx` exportado, **Stop → Play** não atualiza os scripts: abra o build novo gerado por `python3 tools/verify.py --artifact MiauBoom-Cozy-Preview.rbxlx`.

Na aba **Cliente**, selecione `Players → seu jogador → PlayerGui → MiauBoom` no Explorer. Em **Properties → Attributes**, `CozyState` e `CozyReason` descrevem o carregamento, `CozyAssets` detalha a resposta por atlas e `CozyRoomMode`/`CozyRoomReason` dizem qual cena foi aplicada e por quê. Num perfil novo, com quarto e gato carregados, o modo deve ser `illustrated`, mesmo que o atlas de ações falhe. Decoração, visitas, traços sem ilustração e BOOM continuam usando 3D.

Se o **Output** indicar falta de permissão para um asset restrito, confira o [acesso da experiência DEV no Creator Dashboard](https://create.roblox.com/docs/projects/assets/privacy#to-games). Use o *Universe ID* da experiência para conceder acesso; não torne os assets públicos só para o teste. A miniatura pública de um asset não confirma que o cliente consegue carregá-lo na experiência.

Moderação, carregamento no cliente real e desempenho não bloqueiam a verificação local.
