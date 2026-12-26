# Miau Boom · protótipo Roblox

Crie uma família de gatos gigantes. A casa não aguenta para sempre.

## Primeira partida

Extraia o ZIP, abra **MiauBoom.rbxlx** no [Roblox Studio](https://create.roblox.com/docs/studio/setup) e pressione **F5** (Play). A casa é um diorama 3D desenhado no cliente quando o jogo começa. O projeto não gera avatar nem ilha de spawn. Toque no gato para fazer carinho, nos potes para alimentar e dar água, na bola para brincar, na cama para dormir e nas sujeiras para limpar. O carinho é visual e não dá moedas. Cada jogador vê a própria casa.

1. Digite um nome de até 14 caracteres e toque em **Nomear**. A primeira geração começa com o gato Mimo.
2. Dê comida e água. Limpe o cocô e o xixi que aparecerem ao lado dos potes. Brinque e coloque o gato para dormir. Os números são níveis de satisfação. Acima de 75% a ação fica indisponível. A cada cinco segundos os níveis diminuem. Não há penalidade offline.
3. Cada ação aceita rende moedas e faz o gato crescer. Aos 30, 60 e 90 pontos, distribua um ponto em **Atributos**. Antes de chegar a 120, gaste os pontos restantes. Pontos não usados desaparecem na troca de geração.
4. Abra a **Loja**. Arranhador (30), guizo dourado (45) e almofada (60) dão +1 em Força, Sorte e Carinho, respectivamente. Cada compra vale uma vez por família. São melhorias de atributos, sem mobília adicional na cena. A única moeda vem de cuidados. Sem Robux, anúncios ou pagamentos.
5. Ao atingir 120, a casa explode, o gato desaparece e surgem dois filhotes. O da esquerda e o da direita oferecem bônus diferentes. A escolha é definitiva. O outro filhote não vai para uma coleção. O escolhido começa pequeno em uma casa reconstruída, com outro nome editável.

## Herança

Ambos recebem os atributos distribuídos, as habilidades aprendidas e os benefícios dos itens. Cada opção oferece um ponto adicional no atributo indicado, até 10, e a habilidade correspondente caso ainda esteja bloqueada. Habilidades repetidas não acumulam. Moedas permanecem na família.

| Atributo | Efeito por nível | Habilidade associada |
| --- | --- | --- |
| Força | +1 crescimento por cuidado | Ronronar reduz o custo de brincar de 20 para 10 de energia |
| Sorte | +1 moeda por cuidado | Caçador rende mais 3 moedas por limpeza |
| Carinho | Reduz a queda das necessidades até o mínimo de 3 por ciclo | Que soneca! dá mais 3 de crescimento ao dormir |

Ronronar já vem com o fundador. Na primeira escolha, o filhote da esquerda oferece Caçador e o da direita oferece Que soneca! O ciclo é intencionalmente curto para testar a herança. Ao atingir todos os limites ainda é possível jogar, mas os atributos deixam de crescer.

## Arquitetura e persistência

- src/shared/Rules.luau implementa as regras puras. Para alterar o balanceamento, comece aqui. Se mudar o limite de crescimento, revise também a escala em Room.
- src/server/Main.server.luau mantém o perfil individual. CatAction recebe a ação, o índice ou nome e a geração. O servidor verifica a solicitação, calcula o resultado e responde apenas ao dono. O cliente não define saldo nem atributos.
- src/server/Save.luau usa DataStore MiauBoom_v1 nas partidas publicadas, com revisão por gravação. Salva a cada minuto, na saída e no fechamento. Se a leitura falhar, o jogador não recebe um perfil vazio. Uma gravação em conflito é cancelada e a sessão é encerrada. Queda abrupta ou falhas podem perder mudanças não gravadas. A gravação não equivale a um bloqueio exclusivo de sessão.
- src/client/Hud.client.luau mostra controles por toque ou mouse. Room.luau monta as peças, movimenta o gato e anima a explosão local. Não há dano aos avatares nem visitas entre casas.
- Studio usa somente memória. O nome de teste fica visível apenas ao próprio jogador. Em partidas publicadas o servidor usa TextService antes de aceitar o nome.

## GitHub e desenvolvimento

Crie o repositório vazio e execute na pasta que contém default.project.json, substituindo a URL.

~~~sh
git init -b main
git add .
git status
git commit -m "feat: inicia Miau Boom com cuidados e herança"
git remote add origin https://github.com/SEU_USUARIO/SEU_REPO.git
git push -u origin main
~~~

O GitHub Actions usa o mesmo comando local para verificar specs, assets, testes Python e Luau e build Rojo, sem abrir o Roblox:

~~~sh
python3 tools/verify.py
~~~

Requer Python 3, Bash e Node.js. Em Linux x86-64, o primeiro uso baixa [Rojo 7.5.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.5.1) e [Luau 0.680](https://github.com/luau-lang/luau/releases/tag/0.680), verifica os hashes e mantém os binários em cache. Em outras plataformas, informe `--tool-dir` com as versões equivalentes. Por padrão o build é temporário; `--artifact caminho.rbxlx` retém uma cópia fora do artefato da raiz. Homologação e publicação têm gates separados.

Opcionalmente rode `rojo serve` e conecte o plugin Rojo no Studio. As fontes canônicas ficam em src/ e default.project.json. Alterações feitas apenas no arquivo gerado podem se perder.

## Homologação pendente

- Testar pelo Studio em Server & Clients com dois jogadores. Renomear e comprar em A, conferir que B continua com Mimo e saldo próprio. Conferir Output sem erros.
- Verificar em celular no emulador, retrato e paisagem, incluindo teclado virtual. Conferir os dois tipos de sujeira e a animação da casa.
- Completar o primeiro ciclo. Conferir que o gato some, os dois filhotes aparecem e apenas uma escolha é aplicada. Conferir atributo extra, habilidade e saldo.
- Publicar em uma experiência separada de teste via File → Publish to Roblox, com acesso restrito. Em cliente Roblox fora do Studio, testar o filtro de nomes e a recuperação de saldo, itens e geração após sair e retornar. Repetir saindo antes de escolher o filhote.
- Antes de abrir ao público, revisar a elegibilidade no Creator Hub e testar reconexão rápida e indisponibilidade de gravação. Os testes locais usam armazenamento em memória e não validam os serviços Roblox.
