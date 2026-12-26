# MB-006 — Primeira sessão, acessibilidade e descoberta
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M1 · **Dependências:** MB-002, MB-003, MB-005  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Ensinar sem tutorial longo, comunicar o diferencial do BOOM e tornar o jogo compreensível em celular.

## Escopo
- FTUE contextual com primeiro cuidado, uso de objetos, crescimento, BOOM, seleção e objetivos opcionais; cena responsiva, localização pt-BR/en quando viável.
- Pistas e texto breve em contexto, ícones e contraste, foco nos alvos da cena, movimento reduzido e ausência de punição por pular tutorial; sem lista/atalhos de cuidado permanentes.

## Fora de escopo
- Diálogos longos, forçar convites/notificações, publicidade ou compras na primeira sessão.

## Histórias de usuário
### MB-006-US01 — P1

Como jogador novo, quero começar a cuidar imediatamente, sem criar conta adicional ou abrir menus.
### MB-006-US02 — P1

Como jogador que não sabe ler bem, quero entender ações por ícones, animação e feedback.
### MB-006-US03 — P2

Como jogador que retorna, quero continuar onde parei sem repetir tutorial obrigatório.

## Requisitos funcionais e invariantes
- **MB-006-FR01:** Sequência sugerida: perfil pronto -> toque de cuidado -> reação -> etapa de crescimento -> BOOM -> escolha -> convite opcional a explorar álbum/casa quando lançados.
- **MB-006-FR02:** Primeira ação em menos de 60 segundos é hipótese de UX; não usar relógio punitivo. Tutorial é pulável e reabrível no contexto de acessibilidade/tutorial, sem ficha permanente.
- **MB-006-FR03:** Ações concluem etapas somente após sucesso do servidor; persistir progresso mínimo e versão FTUE; reconexão retoma a etapa adequada, sem duplicar recompensa.
- **MB-006-FR04:** Não bloquear cuidado livre; não solicitar compra, chat, permissão ou convite para concluir tutorial.
- **MB-006-FR05:** Cena responsiva: rótulos contextuais e símbolos consistentes, texto legível no menor viewport apoiado, toque/foco confortáveis nos alvos (proposta 44px lógicos ou equivalente validado), sem sobreposição dos alvos; rolagem controlada nos contextos secundários.
- **MB-006-FR06:** Suportar retrato/paisagem, mouse/toque e teclado quando aplicável; não depender de cor/áudio e oferecer alternativas de movimento.
- **MB-006-FR07:** Promessa de ícone/thumbnail deve corresponder ao jogo publicado: gatinho crescendo e BOOM, sem conteúdo indisponível.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-006-AC1 | Jogador novo completa primeiro cuidado sem navegar a loja/atributos; playtest observa tempo e instrução necessária. | Pendente |
| MB-006-AC2 | Pular e reabrir tutorial não perde progresso nem bloqueia comandos. | Pendente |
| MB-006-AC3 | Reconexão durante choose/FTUE exibe dica correta; sem segunda recompensa. | Pendente |
| MB-006-AC4 | Alvos essenciais da cena e contextos acessíveis em retrato/paisagem, inclusive teclado de renomear, com contraste, rótulos, toque e foco/ativação. | Pendente |
| MB-006-AC5 | Motion/som desligados preservam feedback necessário e resultados do domínio. | Pendente |
| MB-006-AC6 | Funil corresponde à sequência real e nenhum passo exige Robux, convite ou chat. | Pendente |

## Indicadores de sucesso
- Abandono <60s/61–180s, time-to-first-care, compreensão independente e taxa BOOM/seleção; metas após baseline.

## Riscos e limites
- Não misturar tutorial com bloqueio de domínio; caminho livre sempre disponível.
- Teste com menores exige consentimento/ambiente seguro; não coletar PII.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Integração visual transversal
Aplicar paleta, safe area e fallback Cozy de [MB-013](../013-visual-cozy-v1/spec.md) aos alvos de [MB-014](../014-cena-interativa/spec.md). Tutorial e preferências são contextuais; não duplicar ações em fichas, listas ou abas permanentes. Coordenar claims, sem bloquear implementação segura por homologação externa.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-006-FR01 | MB-006-AC1, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR02 | MB-006-AC1, MB-006-AC2 | MB-006-T09 | NOT_RUN |
| MB-006-FR03 | MB-006-AC3, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR04 | MB-006-AC2, MB-006-AC6 | MB-006-T09 | NOT_RUN |
| MB-006-FR05 | MB-006-AC4 | MB-006-T09 | NOT_RUN |
| MB-006-FR06 | MB-006-AC4, MB-006-AC5 | MB-006-T09 | NOT_RUN |
| MB-006-FR07 | MB-006-AC4, MB-006-AC6 | MB-006-T09 | NOT_RUN |
