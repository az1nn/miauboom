# MB-013 — Evolução visual Cozy V1 e integração dos assets Roblox
**Status:** backlog autorizado documentalmente; implementação e homologação pendentes.
**Marco:** M1 · **Prioridade:** P0 de apresentação · **Dependência técnica:** MB-001 (baseline de cliente disponível; homologação não bloqueia desenvolvimento).
**Fonte visual:** [Cozy V1 / Quarto de Sol](../../assets/cozy-v1/) aprovado como arte no [handoff anterior](../../docs/handoffs/cozy.md), PR #4.

## Objetivo
Transformar a tela de cuidados em uma experiência cozy coerente com o pacote já aprovado, usando suas imagens no runtime real, não apenas uma interpretação geométrica. Público prioritário 6–12 anos, sem excluir demais.

## Baseline comprovada
PR #4 integrou o pacote e a adaptação 3D. DEV revisão 4 (workflow [#18](https://github.com/az1nn/miauboom/actions/runs/51872331803)) publicou a adaptação, **não** os PNGs: atlas fora do Rojo, sem Asset IDs atribuídos no handoff. O baseline documental não comprova homologação mobile.
A arte possui quarto.png, gatos.png, acoes.png, recortes em sprites/ e Cozy.luau (paleta creme/cacau/menta/damasco/lavanda/céu/sol; grade 3×2 de 512 px). Usar as fontes exatas sem redesenhar substitutos ou prometer poses inexistentes.

## Histórias
- P0: Como jogador, vejo o gatinho ilustrado em seu cantinho cozy, sem o mundo inicial, e cuido dele pelos alvos com imagens integradas ao quarto e pelo próprio gato.
- P0: Como jogador mobile, consigo realizar todas as ações e escolher um herdeiro mesmo com tela pequena, rotação ou falha de asset.
- P1: Como responsável, consigo manter arte, integração e homologação rastreáveis até o build publicado.

## Requisitos funcionais
- **MB-013-FR01:** Pacote canônico — Inventariar os 15 PNGs em assets/cozy-v1 (quarto, gatos, ações e 12 recortes) e Cozy.luau; preservar bytes originais, registrar nomes, dimensões, hashes, origem e versão; derivados não sobrescrevem originais.
- **MB-013-FR02:** Registro Roblox — Mapear chaves semânticas a Asset IDs aprovados e utilizáveis no universo DEV; verificar permissão, moderação e carregamento no cliente. Não inventar IDs nem usar URL GitHub como textura.
- **MB-013-FR03:** Quarto cozy — Usar quarto.png como arte de fundo ou camada de composição efetivamente renderizada; preencher área útil de cuidados sem mostrar mundo/ilha/avatar inicial. Preservar perspectiva e proporção, áreas seguras, objetos interativos e contraste.
- **MB-013-FR04:** Gatos ilustrados — Renderizar os recortes laranja, cinza e creme, e poses sono, salto e feliz quando compatíveis com variante (extras atuais apenas laranja). Preservar proporção, transparência, expressão e escala por crescimento. Não inventar cor/traço hereditário; variante vem de estado autorizado ou default visual.
- **MB-013-FR05:** Arte de cuidado — Usar seis ícones PNG comida, água, brincar, dormir, xixi e cocô nos alvos correspondentes da cena, com limpeza somente quando relevante e rótulos/feedback contextuais sem badges ou fichas permanentes. O próprio gato é o alvo de carinho, também acessível por foco.
- **MB-013-FR06:** Interação — Toque, mouse e foco/ativação no mesmo alvo do diorama usam o caminho validado pelo servidor, sem disparo duplo ou controles paralelos. Desabilitar cuidado enquanto modal/choose ou comando pendente conforme contrato vigente; feedback visual não concede moeda/XP.
- **MB-013-FR07:** Animação e transição — Animar reação confirmada, sono, salto, crescimento e BOOM simbólico; escolha via dois filhotes 3D na cena, conforme MB-014. Usar poses extras somente quando disponíveis, com fallback em outras pelagens. Respeitar movimento reduzido, reconexão e uma decisão por geração; sem mudar regras MB-005.
- **MB-013-FR08:** Responsividade — Layout mobile-first em retrato/paisagem com safe area, teclado e escala adaptativa; seis ações, nome, status e escolha alcançáveis, sem depender só de cor ou gesto; sem deformar atlas ou bloquear toque.
- **MB-013-FR09:** Resiliência — Preload dos recursos essenciais com timeout e fallback 3D Cozy atual, sem impedir cuidado quando imagem ausente, rejeitada ou lenta; recuperar sem duplicar instâncias/conexões e sem aceitar assetId arbitrário de cliente. Registrar estado e causa sem PII.
- **MB-013-FR10:** Desempenho e evolução — Medir tempo de carregamento, frame time, FPS e memória em aparelho alvo; comparar com revisão DEV 4, documentar limites D13/MB-012 e otimizar sem degradar ação. Separar apresentação de domínio para reuso posterior em casas/vila, sem substituir G3/G7/G8.

## Fora de escopo / invariantes
Sem alteração da economia, progressão, genética, persistência, modelo de autorização, Robux ou vila física aprovada. Sem novos gastos ou publicação implícita. MB-003/004/005/006 fornecem regras e UX; [MB-014](../014-cena-interativa/spec.md) define o uso da arte como interface na cena, sem ficha/controles duplicados; MB-008/009/010/011 reutilizam contratos visuais quando implementadas; MB-012 consolida a evidência de release. O quarto de cuidados não redefine o mundo multiplayer.

## Critérios de aceitação
| ID | Resultado esperado | Estado |
|---|---|---|
| MB-013-AC1 | Inventário confere 15 PNGs, integridade dos originais, mapa de 12 recortes e paleta do pacote; nenhuma fonte externa ou asset ausente sem registro. | NOT_RUN |
| MB-013-AC2 | Registro contém IDs reais de cada arquivo usado, status de moderação/permissão e evidência de carregamento na experiência autorizada; IDs fictícios nunca aprovam critério. | NOT_RUN |
| MB-013-AC3 | Capturas de cliente real mostram o quarto do pacote, sem mundo inicial exposto, com áreas de cuidado tocáveis em ambas orientações. | NOT_RUN |
| MB-013-AC4 | Capturas demonstram três variantes e poses autorizadas; sem recortes errados, estiramento ou pose de pelagem incorreta. | NOT_RUN |
| MB-013-AC5 | Seis ícones do pacote correspondem aos alvos da cena e aparecem conforme a pertinência; carinho pelo gato e estados legíveis sem depender de cor ou duplicar controles. | NOT_RUN |
| MB-013-AC6 | Toque/mouse e foco/ativação do mesmo alvo demonstram ação equivalente, feedback aceito/rejeitado, ausência de duplo envio/recompensa e bloqueio de cuidado em choose; testes de regras preservados. | NOT_RUN |
| MB-013-AC7 | Jornada estágio→BOOM→escolha→nova geração e reconnect preserva regras e mostra animações/alternativa de movimento reduzido sem bloquear controle. | NOT_RUN |
| MB-013-AC8 | Android real retrato/paisagem e teclado: zero controles essenciais inacessíveis, conteúdo sem cortes críticos e toque legível; registrar resolução, revisão e captura. | NOT_RUN |
| MB-013-AC9 | Asset indisponível/timeout/ID inválido usa fallback utilizável; gameplay segue, sem vazamento de instâncias ou log spam; reversão da apresentação preserva save. | NOT_RUN |
| MB-013-AC10 | Relatório compara build e baseline em dispositivo real (FPS/frame time/memória/carregamento), inclui aprovação ART e evidência INSPECTOR; limites finais D13 documentados antes de promover. | NOT_RUN |

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo](data-model.md) · [Contratos](contracts/README.md) · [Verificação](verification.md) · [Handoff](handoff.md)

## Rastreabilidade FR → AC
| Requisito | Critérios vinculados | Tarefa | Estado |
|---|---|---|---|
| MB-013-FR01 | MB-013-AC1 | MB-013-T11 | NOT_RUN |
| MB-013-FR02 | MB-013-AC2, MB-013-AC9 | MB-013-T11 | NOT_RUN |
| MB-013-FR03 | MB-013-AC3, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR04 | MB-013-AC4, MB-013-AC7 | MB-013-T11 | NOT_RUN |
| MB-013-FR05 | MB-013-AC5, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR06 | MB-013-AC6 | MB-013-T11 | NOT_RUN |
| MB-013-FR07 | MB-013-AC7 | MB-013-T11 | NOT_RUN |
| MB-013-FR08 | MB-013-AC3, MB-013-AC5, MB-013-AC8 | MB-013-T11 | NOT_RUN |
| MB-013-FR09 | MB-013-AC2, MB-013-AC9 | MB-013-T11 | NOT_RUN |
| MB-013-FR10 | MB-013-AC9, MB-013-AC10 | MB-013-T11 | NOT_RUN |
