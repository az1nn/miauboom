# Miau Boom — Documento de contexto do jogo

> Projeto: **Cat for Kids** · Jogo: **Miau Boom**  
> Versão de referência: protótipo Roblox v0.1 · Consolidação: 25/12/2026  
> Natureza: documento de contexto, game design, arquitetura e handoff técnico.  
> Estado: código local inspecionado e testes automatizados executados; homologação no Roblox Studio e em uma experiência publicada ainda pendentes.

## 1. Propósito deste documento

Preservar, em um único arquivo, o contexto necessário para compreender o produto, continuar seu desenvolvimento e validar mudanças sem perder as regras já implementadas.

O documento distingue três níveis de informação:

- **Implementado:** comportamento observado nas fontes atuais do projeto.
- **Diretriz:** intenção de produto registrada no `README.md` ou coerente com o foco infantil da experiência.
- **Proposta / pendência:** evolução que ainda não foi aprovada ou verificada. Não equivale a autorização de implementação.

O código-fonte e os testes são a referência operacional. Se houver divergência entre eles e este documento, reconciliar a diferença antes de alterar o produto.

## 2. Visão do produto

**Miau Boom** é um jogo casual de cuidado e evolução geracional de gatos para Roblox.

> Crie uma família de gatos gigantes. A casa não aguenta para sempre.

O jogador cuida de um gato pequeno, faz o animal crescer, acumula moedas, melhora atributos e, quando o felino fica grande demais, presencia uma explosão cartunesca da casa. Dois filhotes aparecem; o jogador escolhe apenas um para continuar a linhagem. A casa é reconstruída, o novo gato volta a ser pequeno e herda o legado da família.

A experiência combina quatro ideias:

1. **Cuidado:** comida, água, brincadeira, descanso e limpeza.
2. **Crescimento:** cada cuidado válido produz progresso e moedas.
3. **Personalização:** o jogador nomeia seu gato e escolhe melhorias.
4. **Herança:** cada geração preserva conquistas permanentes, incentivando a continuidade.

O diferencial não é simplesmente manter um pet satisfeito: é construir uma linhagem que evolui a cada ciclo, com uma consequência visual engraçada e uma escolha significativa no final.

### 2.1. Público e experiência desejada

Projeto direcionado a crianças, com experiência casual e compreensível por meio de elementos visuais, ações curtas e feedback imediato.

Diretrizes de design para preservar o caráter infantil:

- Interface simples, intuitiva e adequada a mouse e toque.
- Estética de gatos fofos, formas amigáveis e cores alegres.
- Linguagem positiva, sem descrições de sofrimento.
- Explosão humorística e não realista, sem dano ao personagem do jogador.
- Retorno à experiência sem punição offline.
- Não introduzir compras reais, publicidade, interação com desconhecidos ou mecanismos de pressão sem revisão explícita de segurança e produto.

A faixa etária específica, a direção artística final e as métricas de sucesso ainda precisam de definição formal.

## 3. Plataforma e estado atual

| Dimensão | Estado verificável |
|---|---|
| Plataforma | Roblox |
| Linguagem | Luau |
| Apresentação | Diorama 3D local em ViewportFrame |
| Controles | Interface gráfica com mouse/toque |
| Jogo inicial | Um gato por jogador; família individual |
| Multiplayer | Servidor pode hospedar jogadores, mas cada um vê e controla sua própria casa |
| Persistência Studio | Memória da sessão |
| Persistência publicada | DataStore `MiauBoom_v1` |
| Entrega local | `MiauBoom.rbxlx` |
| Empacotamento | Rojo 7.5.1 |
| Verificação | Luau 0.680; testes locais e workflow GitHub Actions |
| Repositório remoto | Não identificado/verificado nesta sessão |
| Publicação Roblox | Não confirmada |

O workspace inspecionado contém o diretório `gato/`, com código, testes, configuração e arquivo Roblox gerado. O diretório não possui metadados Git próprios. A existência da estrutura de CI não prova que um repositório remoto já esteja configurado ou que o CI remoto tenha sido executado.

## 4. Gameplay e fluxo principal

### 4.1. Primeira partida

1. O jogador entra e recebe seu perfil.
2. A primeira geração começa com o gato **Mimo**.
3. O gato aparece em uma pequena casa 3D.
4. O jogador pode nomear o gato.
5. Os níveis de satisfação diminuem ao longo da sessão.
6. O jogador escolhe os cuidados disponíveis.
7. Cada ação válida concede moedas e crescimento.
8. Pontos de atributos são concedidos em marcos de crescimento.
9. A loja oferece três melhorias permanentes.
10. Aos 120 pontos de crescimento ocorre o **BOOM**.
11. Dois filhotes aparecem e o jogador escolhe um deles.
12. Uma nova geração começa em uma casa reconstruída.

### 4.2. Core loop

```mermaid
flowchart TD
    A[Entrar na casa com um gato pequeno] --> B[Observar necessidades]
    B --> C[Escolher um cuidado]
    C --> D{Ação válida?}
    D -- Não --> B
    D -- Sim --> E[Ganhar moedas e crescimento]
    E --> F{Crescimento chegou a 120?}
    F -- Não --> G[Distribuir pontos ou comprar melhorias]
    G --> B
    F -- Sim --> H[BOOM: explosão cartunesca]
    H --> I[Dois filhotes]
    I --> J[Escolher um herdeiro]
    J --> K[Reconstruir casa e herdar melhorias]
    K --> B
```

O loop é propositalmente curto no protótipo para facilitar o teste das gerações. Não há duração de ciclo em dias de calendário, morte por abandono, penalidade offline ou tela de game over no código atual.

### 4.3. Estados do jogo

| Estado | Comportamento |
|---|---|
| `care` | Permite cuidar, nomear, distribuir pontos e comprar itens; necessidades decaem. |
| `choose` | Crescimento no limite; escolha obrigatória de um filhote; os demais comandos de gameplay são recusados. |

A animação da explosão é representação visual no cliente, não uma terceira fase persistida no domínio. A fase `choose` já é definida pelo servidor assim que o crescimento atinge 120.

## 5. Modelo do gato e da família

O progresso individual é composto por um perfil da família e o gato atualmente ativo.

### 5.1. Estado inicial

| Campo | Valor inicial |
|---|---|
| Nome | Mimo |
| Geração | 1 |
| Crescimento (XP) | 0/120 |
| Moedas | 0 |
| Força | 1/10 |
| Sorte | 1/10 |
| Carinho | 1/10 |
| Satisfação de comida, água, diversão e descanso | 55% cada |
| Sujeira de xixi | Ausente |
| Sujeira de cocô | Ausente |
| Pontos de atributos | 0 |
| Habilidade desbloqueada | Ronronar |
| Itens adquiridos | Nenhum |
| Pelagem | Índice 1 (laranja) |
| Fase | `care` |

### 5.2. Estrutura lógica do perfil

Exemplo informativo do estado inicial, correspondente às estruturas de `Rules.luau`:

```json
{
  "coins": 0,
  "owned": {},
  "cat": {
    "name": "Mimo",
    "generation": 1,
    "stats": [1, 1, 1],
    "coat": 1,
    "xp": 0,
    "needs": [55, 55, 55, 55],
    "pee": false,
    "poop": false,
    "phase": "care",
    "points": 0,
    "skills": [true, false, false],
    "gifts": []
  }
}
```

Ordem de `stats`: Força, Sorte, Carinho.  
Ordem de `needs`: comida, água, diversão, descanso/energia.  
Ordem de `skills`: Ronronar, Caçador, Que soneca!

`coins` e `owned` pertencem à família; `cat` representa a geração vigente. As chaves de itens adquiridos são os índices convertidos para texto.

## 6. Sistema de cuidados

Cada necessidade possui satisfação de 0 a 100. Não se trata de fome crescente; porcentagem alta representa uma necessidade já atendida.

| Ação | Resultado principal | Restrições |
|---|---|---|
| Comida | +45 de satisfação de comida; gera cocô | Comida ≤ 75%; sem cocô pendente |
| Água | +45 de satisfação de água; gera xixi | Água ≤ 75%; sem xixi pendente |
| Brincar | +45 de diversão; consome energia | Diversão ≤ 75%; energia ≥ 20 |
| Dormir | +45 de descanso | Descanso ≤ 75% |
| Limpar xixi | Remove a sujeira de xixi | Só quando existe xixi |
| Limpar cocô | Remove a sujeira de cocô | Só quando existe cocô |

O aumento de satisfação é limitado a 100. Brincar consome 20 de energia normalmente; com Ronronar, o consumo fica em 10. O fundador já possui essa habilidade.

### 6.1. Decaimento

Enquanto houver uma sessão ativa e o gato estiver na fase de cuidados, o servidor realiza um tick a cada 5 segundos.

A perda de satisfação de **cada** necessidade é dada por:

```text
queda_por_tick = max(3, 9 - carinho)
nova_satisfacao = max(0, satisfacao_atual - queda_por_tick)
```

Exemplos:

| Carinho | Queda por necessidade a cada 5 s |
|---|---:|
| 1 | 8 |
| 3 | 6 |
| 6 ou mais | 3 |

Na fase de escolha de filhote não há decaimento. Nenhum cálculo de tempo decorrido offline é aplicado.

### 6.2. Regras de recompensa

Todas as seis ações de cuidado válidas, inclusive limpezas, recompensam crescimento e moedas.

```text
moedas = 4 + sorte + bonus_de_limpeza
crescimento = 5 + força + bonus_de_sono

bonus_de_limpeza = 3 se Caçador estiver ativo E for limpeza; caso contrário, 0
bonus_de_sono = 3 se Que soneca! estiver ativo E for dormir; caso contrário, 0
```

No estado inicial, um cuidado válido rende +5 moedas e +6 de crescimento. Ações recusadas não devem conceder recompensas.

O crescimento é limitado a 120. O saldo é acumulado na família e não é reiniciado ao trocar de geração.

## 7. Progressão, atributos e habilidades

### 7.1. Atributos

| Atributo | Efeito por nível | Limite |
|---|---|---:|
| Força | +1 de crescimento por cuidado | 10 |
| Sorte | +1 moeda por cuidado | 10 |
| Carinho | Reduz a perda de satisfação, respeitando mínimo de 3 por tick | 10 |

O jogador recebe pontos de alocação ao cruzar 30, 60 e 90 de crescimento, desde que ainda não tenha alcançado a fase de escolha.

Cada ponto permite aumentar um atributo em 1. Pontos disponíveis não são herdados; precisam ser usados antes de chegar ao BOOM. O atributo selecionado precisa estar abaixo de 10.

### 7.2. Habilidades

| Habilidade | Efeito | Estado inicial |
|---|---|---|
| Ronronar | Reduz o custo energético de brincar de 20 para 10 | Desbloqueada |
| Caçador | Limpar xixi ou cocô rende +3 moedas | Bloqueada |
| Que soneca! | Dormir rende +3 crescimento | Bloqueada |

As habilidades são booleanas, não possuem níveis nem efeitos cumulativos. Se a opção de filhote oferece uma habilidade já ativa, ela permanece ativa, sem duplicar o benefício.

### 7.3. Economia e loja

A única moeda implementada vem das ações de cuidado.

| Item | Custo | Benefício permanente |
|---|---:|---|
| Arranhador | 30 | +1 Força |
| Guizo dourado | 45 | +1 Sorte |
| Almofada | 60 | +1 Carinho |

Uma compra é possível se:

- O jogador possui moedas suficientes.
- O item ainda não foi comprado pela família.
- O atributo correspondente está abaixo do limite.

Os itens são representados como melhorias de atributos. A implementação atual **não adiciona mobília ao diorama** após a compra. Não há Robux, compra com dinheiro real, anúncios, preços dinâmicos, trading ou loot boxes.

## 8. BOOM, filhotes e herança

### 8.1. Evento de crescimento máximo

Ao atingir 120 de crescimento:

1. O servidor muda a fase para `choose`.
2. O cliente inicia a animação de explosão da casa.
3. O gato cresce brevemente e desaparece da cena.
4. Peças da casa se afastam e caem.
5. Dois filhotes surgem ocupando as posições esquerda/direita.
6. A interface apresenta a escolha obrigatória.

O evento é uma gag visual de renovação, não uma punição para o jogador ou um combate. A representação não afeta avatares no mundo Roblox.

### 8.2. Escolha de herdeiro

Os dois filhotes recebem os atributos atuais da geração, inclusive melhorias adquiridas, e todas as habilidades desbloqueadas.

Cada filhote oferece um atributo bônus diferente e a habilidade correspondente a esse atributo. O bônus é limitado ao nível 10.

A seleção atual é determinística com base na geração `g`:

```text
opcao_esquerda = 1 + (g mod 3)
opcao_direita  = 1 + ((g + 1) mod 3)
```

A associação é:

1. Força → Ronronar
2. Sorte → Caçador
3. Carinho → Que soneca!

| Geração encerrada | Esquerda | Direita |
|---:|---|---|
| 1 | Sorte + Caçador | Carinho + Que soneca! |
| 2 | Carinho + Que soneca! | Força + Ronronar |
| 3 | Força + Ronronar | Sorte + Caçador |

O padrão se repete a cada três gerações. Não há aleatoriedade de herança no código atual.

### 8.3. Transição para nova geração

| Informação | Comportamento |
|---|---|
| Geração | +1 |
| Atributos | Herdados + bônus escolhido, limitado a 10 |
| Habilidades | Herdadas + habilidade do filhote |
| Moedas | Mantidas |
| Itens adquiridos | Mantidos |
| XP | Reiniciado em 0 |
| Necessidades | Reiniciadas em 55% |
| Sujeiras | Removidas |
| Pontos não usados | Descartados |
| Nome | Volta a Mimo; pode ser editado |
| Pelagem | Calculada conforme a opção escolhida |
| Casa | Reconstruída visualmente |
| Filhote não selecionado | Não é guardado nem colecionado |

A escolha é definitiva para aquela geração. Após selecionar, uma nova solicitação de escolha não é válida. Mesmo quando todos os atributos alcançam o limite, a experiência pode continuar por novas gerações.

## 9. Interface e direção visual

### 9.1. Layout atual

A HUD ocupa um canvas central, com diorama e controles.

- Retrato: referência de 360 × 620, diorama acima dos controles.
- Paisagem: referência de 728 × 320, diorama à esquerda e controles à direita.
- Ajuste por `UIScale` para acomodar a área disponível.
- Identificação do gato, geração e carteira de moedas no topo.
- Barra de crescimento mostrando valor entre 0 e 120.
- Linha de feedback de ações.
- Três abas: **Cuidados**, **Atributos** e **Loja**.
- Tela exclusiva para escolha do filhote quando ocorre o BOOM.

A interface dos cuidados apresenta os níveis de satisfação, as sujeiras pendentes e a opção de nomear. A aba de atributos apresenta pontos disponíveis, níveis e descrição das habilidades desbloqueadas. A loja apresenta preço e estado de aquisição.

Paleta observada no código: fundo roxo-escuro, creme, menta e dourado; cenário com tons quentes, azuis suaves e elementos arredondados.

### 9.2. Diorama 3D

O cenário é montado no cliente em `ViewportFrame` + `WorldModel`, com câmera própria.

Elementos atuais:

- Casa aberta em perspectiva, com piso, paredes, telhado parcial e janelas.
- Tapete e dois potes.
- Gato modelado com partes geométricas, olhos, orelhas, bigodes, patas e cauda.
- Três pelagens: laranja, azul-acinzentada e creme.
- Marcadores 3D de xixi e cocô.
- Movimento ocioso do gato.
- Aceno de cabeça para cuidados de comida e água.
- Pulos ao brincar.
- Inclinação corporal ao dormir.
- Crescimento proporcional ao XP.
- Explosão seguida de dois filhotes animados.

A escala do gato no código usa a fórmula `1,03 + XP / 120 × 1,62`. Portanto, uma alteração no limite de XP exige revisar esse cálculo visual.

O arquivo gerado contém a base de spawn do mundo Roblox. O diorama é montado durante a execução; não é uma casa navegável no Workspace nem um espaço compartilhado entre jogadores.

### 9.3. Personalização

O jogador pode nomear o gato com 1 a 14 caracteres Unicode, respeitando validações do servidor:

- Texto não vazio e sem caracteres de controle.
- Limite adicional de 64 bytes.
- Intervalo mínimo de 3 segundos entre tentativas.
- Filtro de texto Roblox em experiência publicada.
- Nome local não filtrado apenas em Studio.

A interface atual usa entrada de texto e ação explícita de nomear. Não existem nome de família, editor de aparência, acessórios visuais comprados, inventário de decoração ou seleção manual de pelagem.

## 10. Arquitetura de software

### 10.1. Organização das fontes

```text
gato/
├── README.md
├── default.project.json
├── .gitignore
├── .github/
│   └── workflows/check.yml
├── src/
│   ├── shared/
│   │   └── Rules.luau
│   ├── server/
│   │   ├── Main.server.luau
│   │   └── Save.luau
│   └── client/
│       ├── Hud.client.luau
│       └── Room.luau
├── tests/
│   ├── progress.luau
│   └── save.luau
└── MiauBoom.rbxlx  # artefato de build; ignorado pelo Git
```

### 10.2. Responsabilidades

| Módulo | Responsabilidade |
|---|---|
| `Rules.luau` | Domínio puro: criar perfil, tick, validar comandos, aplicar recompensas, evolução, pontos, itens e herança. |
| `Main.server.luau` | Autoridade do servidor, sessões, evento remoto, validação, filtro de nome, tick, coordenação de gravações. |
| `Save.luau` | Leitura e escrita de perfis com versão e token de revisão. |
| `Hud.client.luau` | Input, renderização de dados e navegação, feedback, transição para escolha de herdeiro. |
| `Room.luau` | Cena 3D instanciada localmente, animações, escala e representação da explosão. |
| `default.project.json` | Mapeamento Rojo para DataModel, ServerScriptService, ReplicatedStorage, StarterPlayerScripts e spawn. |

A separação permite testar as regras sem carregar Roblox Studio e evita que a apresentação seja a responsável por administrar a economia.

### 10.3. Fluxo cliente-servidor

```mermaid
flowchart LR
    HUD[HUD do jogador] -->|CatAction: comando e geração| Server[Servidor]
    Server --> Rules[Rules: valida e altera perfil]
    Rules --> Server
    Server -->|Perfil e feedback ao dono| HUD
    HUD --> Room[Diorama local]
    Server --> Save[Save: revisão e persistência]
    Save --> DS[(DataStore)]
```

O servidor determina o resultado das ações, mantém o perfil por jogador e envia o estado apenas ao cliente correspondente. O cliente não possui autoridade sobre moedas, atributos, XP ou escolha de herança.

### 10.4. Contrato de comunicação

`RemoteEvent`: `CatAction`, criado no ReplicatedStorage pelo servidor.

Entrada do cliente: `(action, i, generation)`.

| Comando | Argumento `i` | Semântica |
|---|---|---|
| `sync` | Não necessário | Solicitar sincronização do perfil |
| `care` | Inteiro 1–6 | Cuidado conforme tabela de ações |
| `train` | Inteiro 1–3 | Aplicar ponto em atributo |
| `buy` | Inteiro 1–3 | Comprar item |
| `name` | Texto | Alterar nome |
| `pick` | Inteiro 1–2 | Escolher filhote |

Resposta: perfil, mensagem opcional, identificador de ação aceita e índice opcional.

As ações normais informam a geração conhecida pelo cliente. O servidor compara com a geração vigente e ignora comandos obsoletos, devolvendo o estado atualizado. O protocolo atual possui limite básico de frequência por jogador de 0,18 s entre solicitações processadas. Não é um sistema completo de proteção contra abuso.

## 11. Persistência e consistência

### 11.1. Estratégia

- Em Studio, o perfil existe apenas em memória.
- Em experiência publicada, usa-se o DataStore `MiauBoom_v1`.
- A chave corresponde ao `UserId` em texto.
- A sessão é inicializada pela leitura persistida, ou por perfil novo apenas quando não existe registro.
- Se a leitura falhar ou a versão for incompatível, a sessão não recebe um perfil vazio como fallback.
- Salva a cada 60 segundos, ao sair e durante o encerramento do servidor.
- Cada gravação usa snapshot serializado do perfil para evitar mutação enquanto a escrita está em andamento.
- Tentativas são serializadas por sessão e repetidas até três vezes quando há exceções.
- Conflito de revisão ou falha de escrita não resolvida gera encerramento da sessão e pedido de reconexão.

Formato lógico:

```json
{
  "version": 1,
  "token": "identificador-da-revisao",
  "data": {
    "coins": 0,
    "owned": {},
    "cat": "estado completo do gato"
  }
}
```

### 11.2. Concorrência

O módulo `Save` usa `UpdateAsync` com verificação do token da revisão previamente lida. Se a revisão persistida mudou, a escrita é recusada. Repetir uma tentativa com o mesmo token é idempotente.

Isso reduz risco de sobrescrever dados de outra sessão, mas **não é um lock exclusivo ou lease distribuído**. Duas sessões podem carregar a mesma revisão; o conflito é detectado no momento de gravação.

Não há garantia de zero perda de progresso: uma queda abrupta entre gravações ou indisponibilidade de DataStore pode perder alterações ainda não persistidas.

### 11.3. Pontos de preservação

Atualmente a troca de geração faz parte do mesmo perfil persistido. A fase `choose` e suas alternativas também são dados do gato.

A expectativa funcional é que sair durante a escolha permita retomar a escolha após reconexão. Isso precisa ser homologado na experiência publicada; o teste em memória não substitui a validação do serviço real.

## 12. Segurança, privacidade e proteção do público infantil

Controles implementados:

- Processamento de regras no servidor.
- Perfil separado por jogador, com resposta enviada apenas ao dono.
- Validação de índices, fase, recursos e geração.
- Limite básico de requisições e intervalo de renomeação.
- Filtro de texto Roblox em ambiente publicado.
- Nenhuma integração financeira, chat próprio, troca entre usuários ou visita a outras casas.

Antes de lançamento público, revisar os controles de segurança e elegibilidade aplicáveis da plataforma. Avaliar também privacidade, moderação de nomes, proteção contra spam, comportamento sob falhas e acessibilidade. A ausência de chat próprio não desativa automaticamente recursos nativos do Roblox.

## 13. Desenvolvimento e entrega

### 13.1. Executar localmente

1. Abrir `MiauBoom.rbxlx` no Roblox Studio.
2. Pressionar F5 para executar.
3. Conferir o diorama criado durante a partida.
4. Alternativamente, usar o projeto Rojo para sincronizar mudanças das fontes.

Ferramentas fixadas na documentação e CI:

- Rojo 7.5.1.
- Luau 0.680.

Comandos previstos, executados na raiz do projeto com ferramentas no PATH:

```sh
luau-compile --null src/*/*.luau
luau tests/progress.luau
luau tests/save.luau
rojo build -o MiauBoom.rbxlx
```

As fontes canônicas ficam em `src/` e `default.project.json`; o arquivo `.rbxlx` é gerado. Evitar alterar exclusivamente a saída do build para não perder mudanças.

### 13.2. Pipeline

O workflow `check.yml` é acionado em push e pull request, com permissão de leitura. Instala versões fixadas das ferramentas com verificação SHA-256, compila Luau, executa os dois testes, gera o arquivo Roblox e publica um artefato de CI.

Não publica automaticamente o jogo no Roblox.

### 13.3. Evidências reais desta consolidação

Em 25/12/2026, na cópia local:

| Verificação | Resultado |
|---|---|
| Compilação dos módulos Luau | PASS |
| `tests/progress.luau` | PASS: 50 gerações, isolamento, cuidados, economia, limites, pontos e herança |
| Efeitos de habilidades | PASS |
| `tests/save.luau` | PASS: gravação, leitura, repetição, concorrência e versão incompatível em memória |
| Build Rojo | PASS: artefato gerado em caminho temporário |
| Roblox Studio em execução | Não verificado |
| Multiplayer com clientes reais | Não verificado |
| DataStore real e filtragem de texto | Não verificados |
| GitHub Actions remoto | Não verificado |
| Publicação pública | Não verificada |

Não houve alterações nas fontes do jogo durante a criação deste documento.

## 14. Critérios de aceitação e homologação

A tabela a seguir combina invariantes existentes e verificações ainda necessárias. Não substitui a suíte automatizada.

| ID | Cenário | Resultado esperado | Cobertura atual |
|---|---|---|---|
| CA-01 | Nova família | Mimo, geração 1, saldo 0, XP 0, atributos 1 e níveis 55% | Testes locais / código |
| CA-02 | Cuidado elegível | Satisfação, XP e moedas atualizados pelo servidor | Teste local |
| CA-03 | Comida/água com sujeira pendente | Ação recusada sem recompensa | Regras e teste parcial |
| CA-04 | Limpeza sem sujeira | Ação recusada | Teste local |
| CA-05 | Atributos e loja | Pontos/saldo consumidos uma vez, respeitando limites | Teste local |
| CA-06 | Crescimento máximo | BOOM visual, gato desaparece, dois filhotes surgem | Domínio testado; visual pendente |
| CA-07 | Escolha de filhote | Apenas um herdeiro; legado preservado; progresso da nova geração reiniciado | Teste local em 50 gerações |
| CA-08 | Habilidades | Efeitos de Ronronar, Caçador e Que soneca! corretos | Teste local |
| CA-09 | Dois jogadores | Renomear, comprar e evoluir A não altera B | Isolamento em memória; Studio pendente |
| CA-10 | Retrato/paisagem | HUD e teclado virtual utilizáveis, sem cortes relevantes | Pendente |
| CA-11 | Sair e retornar | Saldo, itens, geração e perfil recuperados | Persistência simulada; experiência publicada pendente |
| CA-12 | Sair na fase de escolha | Escolha recuperada sem perder ou duplicar herança | Pendente em DataStore real |
| CA-13 | Concorrência na gravação | Escrita obsoleta rejeitada; progresso não sobrescrito silenciosamente | Teste simulado; serviço real pendente |
| CA-14 | Nome inválido ou filtrado | Validação e resposta adequada, sem exibir conteúdo recusado | Pendente em experiência publicada |
| CA-15 | Reconexão e indisponibilidade | Comportamento compreensível, sem inicialização indevida de perfil vazio | Pendente |
| CA-16 | Comando de geração antiga | Não pode modificar o gato da geração seguinte | Código; teste de integração pendente |

## 15. Limitações, riscos e evolução técnica

Itens identificados durante a leitura das fontes; não são declaração de incidentes em produção.

| Prioridade sugerida | Área | Ponto de atenção |
|---|---|---|
| P0 | Homologação | Testar o fluxo integral no Studio, em particular explosão, seleção e reconstrução. |
| P0 | Persistência | Verificar DataStore real, reconexão, conflito, shutdown e retomada de `choose`. |
| P0 | Segurança | Testar filtro de texto publicado e abuso do evento remoto. |
| P1 | Interface | Botões de cuidado ficam cinza quando o nível é alto, porém continuam enviando comandos; o servidor rejeita. Avaliar feedback e inatividade visual consistente com todas as restrições. |
| P1 | Mobile | Validar dimensões, legibilidade, toque e teclado virtual em telas pequenas. |
| P1 | Testes | Ampliar cenários de integração, eventos obsoletos, falhas reais e lifecycle. |
| P1 | Persistência | Validação de schema em leitura é superficial; evolução de schema e migrações ainda não estão implementadas. |
| P2 | Arquitetura | Balanceamento visual possui constante 120 em Room além do limite definido em Rules; reduzir risco de divergência. |
| P2 | Arte | O diorama atual é procedural em peças geométricas; não existe pipeline de assets artísticos estabelecido. |
| P2 | Experiência | Ações de sono e brincadeira têm animações básicas; avaliar refinamento visual após homologação. |

A prioridade da próxima rodada deve ser validar a experiência já construída, antes de ampliar escopo. Não afirmar disponibilidade pública, estabilidade de produção ou homologação de DataStore com base apenas nos testes locais.

## 16. Roadmap sugerido (não autorizado automaticamente)

| Marco | Escopo proposto | Gate de saída |
|---|---|---|
| M0 — Baseline | Consolidar fontes, documentação e regras; identificar repositório canônico | Build reproduzível e documentação consistente |
| M1 — Homologação | Studio desktop, mobile e dois jogadores; ciclo inicial completo | CA-01 a CA-10 evidenciados |
| M2 — Persistência | Experiência de teste restrita, DataStore, filtro, reconexões | CA-11 a CA-15 evidenciados |
| M3 — UX e animação | Refinar feedback, compreensão infantil e transições sem alterar regras | Revisão visual e regressão dos cenários |
| M4 — Balanceamento | Avaliar duração de ciclos, economia, atributos e herança com playtests | Mudanças justificadas por evidência |
| M5 — Release | Segurança, critérios de publicação e validação integral | Autorização explícita e gates cumpridos |

Este é um roadmap de engenharia recomendado a partir do estado inspecionado. Fases, funcionalidades novas e a publicação não foram aprovadas por meio desta consolidação.

## 17. Contexto histórico: Meu Gatinho

Foram encontrados dois protótipos web históricos relacionados ao tema de cuidado de gatos, datados de 29/10/2026. A relação formal entre tais protótipos e o atual Miau Boom não está comprovada; por isso, suas regras não devem ser misturadas na especificação vigente.

### 17.1. Meu Gatinho V2.1

- Protótipo HTML/CSS/JavaScript de um gato virtual.
- Cenário em SVG, com objetos clicáveis e gato à direita.
- Ações de alimentar, brincar, dar banho, dormir e acariciar.
- Personalização pelo nome, inicialmente Pipoca.
- Quatro atributos de bem-estar e objetivo de 80%.
- Animações de caminhada, pulos, banho, sono e carinho.
- Replay visual sem aplicar novamente os efeitos da ação.

### 17.2. Meu Gatinho V2.2

A versão seguinte refinou o movimento, especialmente brincadeira e sono:

- Novelo com interação visual e pulos mais suaves.
- Cama ampliada para acomodar o gato.
- Pose deitada específica, respiração e símbolos de sono.
- Estado de descanso persistente na cena até que outra ação provoque o despertar.
- Identidade visual acolhedora em tons pastel.
- Suporte de teclado para objetos, mensagens acessíveis e redução de movimento configurada por preferência do sistema.

Seus parâmetros históricos eram saciedade 60%, felicidade 58%, energia 72% e higiene 75%, com bem-estar calculado como média e meta de 80%. São diferentes do modelo Miau Boom, no qual o objetivo principal é o crescimento geracional de 120 XP e os cuidados incluem água e limpeza de sujeiras.

Podem servir como referência de motion design, interação e acessibilidade, caso o usuário confirme interesse em aproveitar essas ideias. Não constituem features aprovadas ou implementadas no Roblox atual.

## 18. Fora do escopo atual

Não foram encontrados no código atual:

- Vários gatos ativos por família, coleção de filhotes ou reserva.
- Cruzamento entre jogadores, sistema de pedigree detalhado ou mercado.
- Visitação multiplayer de casas.
- Missões, mapa de mundo, minigames, ranking e conquistas online.
- Personalização de ambiente por compra de móveis.
- Inventário visual ou equipamentos equipáveis.
- Loja com moeda premium, Robux, anúncios ou compras reais.
- Backend próprio ou banco externo ao Roblox.
- Sistema de penalidade offline.
- Narrativa longa, tutorial formal ou sequência de diálogo com personagens.

A lista descreve ausência observada, não estabelece requisitos futuros nem rejeição definitiva de ideias.

## 19. Handoff para continuação

Ao retomar o desenvolvimento:

1. Reconciliar o estado real da pasta ou repositório do **Miau Boom**.
2. Confirmar versão das fontes e identificar alterações feitas após este documento.
3. Executar compilação, testes de domínio, testes de persistência e build.
4. Selecionar uma pendência de homologação ou implementação autorizada.
5. Alterar primeiramente a fonte canônica correspondente à área de responsabilidade.
6. Preservar os invariantes de autoridade do servidor, isolamento de jogadores e herança.
7. Validar o comportamento e registrar evidências reproduzíveis.
8. Atualizar documento/roadmap e guardar o artefato de build.
9. Não anunciar um recurso como pronto sem evidência de verificação.

### Invariantes essenciais

- Um único gato ativo por família.
- Uma única escolha válida por BOOM.
- O servidor é autoridade sobre o progresso.
- Nenhuma ação inválida recompensa o jogador.
- Atributos nunca ultrapassam 10.
- Crescimento nunca ultrapassa 120.
- Necessidades permanecem dentro de 0 a 100.
- Moedas, atributos, habilidades e itens da família sobrevivem à transição de geração conforme as regras.
- Mudança de geração reinicia o gato; não elimina a família.
- Falha de leitura não equivale a registro inexistente.
- A escolha de filhote não concede dois herdeiros.
- Não aplicar penalidade pelo tempo offline.

## 20. Referências e proveniência

### Fontes atuais inspecionadas

- `gato/README.md` — intenção do protótipo, instruções, herança, arquitetura e homologação.
- `gato/src/shared/Rules.luau` — regras canônicas do domínio.
- `gato/src/server/Main.server.luau` — controller do perfil e autoridade de servidor.
- `gato/src/server/Save.luau` — persistência e revisão.
- `gato/src/client/Hud.client.luau` — interface atual.
- `gato/src/client/Room.luau` — apresentação 3D e animações.
- `gato/default.project.json` — definição do projeto Rojo.
- `gato/tests/progress.luau`, `gato/tests/save.luau` — verificação automatizada.
- `gato/.github/workflows/check.yml` — pipeline de referência.

### Artefatos históricos e de entrega

- [MiauBoom-v0.1.zip](https://chatgpt.com/library?file_id=libfile_8c2e09af18b08191a2d482ef2c41a3e3&account_id=personal) — pacote localizado na Library em 25/12/2026. As regras deste documento foram verificadas na árvore local `gato/`, não por comparação byte a byte com o ZIP.
- [meu_gatinho_v2_1.html](https://chatgpt.com/library?file_id=libfile_ac6abf33e9208191a2f5d774053a8371&account_id=personal) — protótipo web histórico inspecionado.
- [meu_gatinho_v2_2.html](https://chatgpt.com/library?file_id=libfile_59bc0ea57200819187389795076f8d0d&account_id=personal) — protótipo web histórico inspecionado.

**Limite da consolidação:** o histórico completo de conversas não pôde ser recuperado nesta sessão. O contexto atual é fundamentado nas fontes existentes, no README, nos artefatos históricos acessíveis e nos testes executados. Decisões não encontradas nesses materiais permanecem pendentes de confirmação.
