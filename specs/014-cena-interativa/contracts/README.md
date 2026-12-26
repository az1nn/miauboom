# Contratos — MB-014

## Composição e entrada
- `Care.layout(availableWidth, availableHeight)` recebe dimensões úteis, sem o cabeçalho/rodapé de área segura já reservados pelo chamador; retorna `roomWidth, roomHeight, targetSize` em pixels, sem reservar lateral. O chamador reage à disponibilidade de teclado.
- `Cozy.hotspots["3d"|"illustrated"]` mapeia as mesmas seis chaves de cuidado a pares `{x, y}` normalizados do quarto. Sujeira ausente não tem alvo ativo. O alvo de carinho representa o gato.
- `HudWidgets.sceneButton(parent, name, activate)` usa a mesma ativação da UI nativa com toque, mouse e foco/teclado. Fundo transparente, texto vazio por padrão, imagem pelo atlas e foco perceptível; rótulo ou forma nativa quando necessário por contexto ou arte ausente. Não manter outro controle permanente do mesmo cuidado.
- Somente o contexto ativo recebe entrada. Sobreposição superior e escolha isolam alvos fora de contexto e não permitem passar o gesto à cena de cuidado.

## Comandos e estado
- Um alvo disponível manifesta a intenção existente para `ClientSession`; cada ativação elegível envia no máximo um comando. Feedback distingue pendência, aceitação, motivo de recusa e necessidade de sincronizar, sem recompensa otimista.
- Escolha: duas opções do snapshot vigente, com alvo do próprio filhote. Primeira ativação identifica e pré-visualiza, sem enviar; confirmação posterior no mesmo alvo envia o `pick` existente com `boomId` e `optionId` associados à geração/revisão confirmada. Ativar outro filhote muda só a prévia. Mudança de BOOM, perda da opção ou sync incompatível não pode confirmar a prévia antiga.
- Arte não concede ações nem traços: usar a resolução autorizada MB-013 e cair para 3D quando indisponível. Troca de renderer preserva estado e não dispara comandos. Contextos de vila e premium dependem das mesmas flags e autorizações verificadas pelo servidor.

## Toolchain e evidência
Studio + Rojo é o ambiente interativo local; cliente Roblox é a evidência de execução real. Scripts offline compilam/testam/constroem por Rojo sem servidor de preview web. Build e testes não implicam homologação visual, de input ou de serviços reais.
