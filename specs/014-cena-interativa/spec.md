# MB-014 — Cena interativa e fluxo exclusivo Studio/Rojo
**Status:** escopo aprovado pelo dono; execução e verificação rastreadas separadamente.  
**Marco:** M1 · **Prioridade:** P0 de apresentação · **Dependências técnicas:** MB-003, MB-005, MB-006, MB-013.  
**Fonte de decisão:** [princípios ratificados do projeto](../../.specify/memory/constitution.md). A homologação pendente de MB-013 não impede desenvolvimento com fallback 3D.

## Objetivo
Cuidar do gato pelo próprio quarto, não por uma ficha: selecionar o pote, o brinquedo, a cama, a sujeira ou o gato. Desenvolver e jogar somente no runtime Roblox, usando Studio + Rojo para iteração local.

## Histórias
- P0: Como jogador, toco no objeto certo ou no gato e entendo o resultado sem abrir menus, em retrato ou paisagem.
- P0: Como jogador que usa teclado ou prefere menos movimento e som, alcanço as mesmas ações e entendo pistas, resultados e opções sem depender de cor, animação ou áudio.
- P0: Depois do BOOM, vejo os dois filhotes na cena, comparo suas características e escolho um deles no próprio modelo, sem perder o legado.
- P1: Acesso nome, casa, álbum ou preferências sob demanda, sem perder o quarto para um painel permanente. Na falta de arte carregada, continuo jogando no diorama 3D.

## Requisitos funcionais
- **MB-014-FR01:** O quarto ocupa a maior área útil dentro da área segura, proporcional e sem cortes críticos em retrato/paisagem, sem revelar o mundo inicial. Não reservar lateral, ficha, lista de cuidados, abas ou barra permanente de navegação.
- **MB-014-FR02:** As seis ações (comida, água, brincar, dormir, xixi e cocô) são alvos da cena; xixi/cocô só aparecem quando a limpeza correspondente é relevante. Carinho aciona o próprio gato. Usar imagens do Cozy existentes quando disponíveis, sem badge numérico, cartão ou botão duplicado sobre a arte carregada.
- **MB-014-FR03:** Cada alvo mantém toque único, mouse e foco/ativação por teclado. Usar alvos distinguíveis e confortáveis (referência de 44 px nos tamanhos de tela suportados), rótulos/pistas breves por contexto, foco perceptível e confirmação/rejeição legível sem cor, som ou movimento obrigatórios. Tutorial e preferências não exigem ação fora da cena para cuidar.
- **MB-014-FR04:** Um ícone discreto abre uma sobreposição dispensável para nome/gestão do gato, mobília/loja, álbum, acessibilidade/tutorial e vila/premium somente conforme os gates existentes. Formulários nativos são contextuais ou fallback de arte; sobreposição bloqueia ações da cena por baixo e o retorno restaura acesso aos alvos.
- **MB-014-FR05:** BOOM é simbólico, pulável ou reduzível sem afetar progresso. Na fase de escolha, dois filhotes 3D visíveis e selecionáveis na própria cena substituem fichas de seleção. Uma primeira ativação pré-visualiza o filhote e expõe diferenças legíveis (pelagem, personalidade e habilidade recebidas); nova ativação no mesmo alvo confirma, de maneira explícita. Pré-visualizar o outro não confirma o anterior. Não autorizar cuidados por baixo da escolha.
- **MB-014-FR06:** Conservar um único caminho autoritativo por intenção: preview e feedback visual são locais; estado, recompensas e escolha final seguem o snapshot e confirmação do servidor, com pendência, rejeição, timeout e sincronização recuperável. Nunca enviar escolha na prévia; vincular a confirmação a geração/BOOM/opção vigentes. Reconexão preserva as opções e a escolha única e durável de MB-005.
- **MB-014-FR07:** Na ausência, falha ou timeout de arte, oferecer o quarto e o gato 3D Cozy com alvos equivalentes e marcadores/rótulos nativos necessários apenas no lugar da arte indisponível, sem introduzir ficha ou painel. Mesmos comandos, foco, feedback, escolha e preferências. Não depender de IDs fictícios, externos ao catálogo ou de publicação de assets para validar o fluxo local.
- **MB-014-FR08:** Reusar o atlas e o pacote MB-013 sem alterar originais ou criar dependência de arte nova. Se uma lacuna visual justificar novos assets, usar apenas arte original/autorizada com a mesma rastreabilidade, importação autorizada e fallback; este incremento não precisa deles.
- **MB-014-FR09:** Remover o Playground web como produto e ferramenta (código, entrada, scripts, testes e dependências exclusivos). O fluxo suportado é Roblox Studio + Rojo para abrir/sincronizar o projeto e o cliente Roblox para jogar; a verificação offline continua independente de Studio e de servidor/preview web.

## Invariantes e não objetivos
Não alterar regras de cuidado, progressão, herança, economia, esquema, autorização, filtragem ou privacidade infantil; flags continuam protegidas pelo servidor. Sem publicação, importação paga ou migração implícita. A interação do quarto privado não redefine a vila compartilhada. Testes/compilação locais não constituem prova visual nem de serviços Roblox reais.

## Critérios de aceitação
| ID | Resultado esperado | Estado |
|---|---|---|
| MB-014-AC1 | Em retrato e paisagem o quarto proporcional ocupa a área útil, sem painel lateral nem barras/abas permanentes; seis alvos previstos têm áreas distintas, limpeza só se relevante e carinho no gato. Arte carregada não recebe cartões, clones ou badges numéricos. | NOT_RUN |
| MB-014-AC2 | Toque, mouse e foco/teclado dão acesso equivalente aos alvos; foco, pistas e retorno são legíveis, inclusive som/movimento desligados e com teclado de nome em tela. | NOT_RUN |
| MB-014-AC3 | Uma entrada discreta abre/fecha o contexto certo, conserva opções disponíveis, esconde as protegidas quando desligadas e nunca envia ação da cena por baixo. Fechar devolve acesso à cena. | NOT_RUN |
| MB-014-AC4 | BOOM mostra dois filhotes 3D acessíveis em cena; diferenças visíveis antes de confirmar, prévia sem envio, confirmação explícita no mesmo filhote e alternativa sem movimento. Rejoin preserva opções. | NOT_RUN |
| MB-014-AC5 | Ação aceita, recusa, repetição, pendência, timeout e ressincronização preservam um comando por ativação elegível, recompensa somente confirmada e uma escolha por BOOM. | NOT_RUN |
| MB-014-AC6 | Arte carregada usa os atlas autorizados e, se desabilitada/ausente/lenta, a cena 3D mantém ações, foco, feedback e escolha sem duplicar controles ou mutar estado. | NOT_RUN |
| MB-014-AC7 | Arte original permanece íntegra, mapear fontes e origens sem registrar asset fictício; nenhum novo asset é exigido para compilar, construir por Rojo ou exercitar o fallback. | NOT_RUN |
| MB-014-AC8 | Repositório sem Playground web ativo e sem etapa/dependência de verificação dedicada a ele. Compilação, testes offline e build Rojo funcionam sem abrir Studio ou depender de preview no navegador. | NOT_RUN |

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo](data-model.md) · [Contratos](contracts/README.md) · [Verificação](verification.md) · [Handoff](handoff.md)

## Rastreabilidade FR → AC
| Requisito | Critérios vinculados | Tarefa | Estado |
|---|---|---|---|
| MB-014-FR01 | MB-014-AC1 | MB-014-T09 | NOT_RUN |
| MB-014-FR02 | MB-014-AC1, MB-014-AC2 | MB-014-T09 | NOT_RUN |
| MB-014-FR03 | MB-014-AC2, MB-014-AC3 | MB-014-T09 | NOT_RUN |
| MB-014-FR04 | MB-014-AC2, MB-014-AC3 | MB-014-T09 | NOT_RUN |
| MB-014-FR05 | MB-014-AC4, MB-014-AC5 | MB-014-T09 | NOT_RUN |
| MB-014-FR06 | MB-014-AC3, MB-014-AC4, MB-014-AC5 | MB-014-T09 | NOT_RUN |
| MB-014-FR07 | MB-014-AC1, MB-014-AC2, MB-014-AC6 | MB-014-T09 | NOT_RUN |
| MB-014-FR08 | MB-014-AC6, MB-014-AC7 | MB-014-T08 | NOT_RUN |
| MB-014-FR09 | MB-014-AC8 | MB-014-T08 | NOT_RUN |
