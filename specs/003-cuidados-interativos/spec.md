# MB-003 — Cuidados interativos, bem-estar e ritmo
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M1 · **Dependências:** MB-001, MB-002  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Fazer o cuidado ser agradável por si só, substituindo cliques repetitivos por interações curtas, intuitivas e sem pressão.

## Escopo
- Comida, água, brincadeira, descanso, limpeza xixi/cocô quando relevante e carinho; ações nos objetos/imagens da cena e no gato, com toque ou foco/ativação equivalente no mesmo alvo. Feedback visual/textual e som opcional.
- Balanceamento de decaimento, intervalos, necessidades, variedade e recompensa; sem punição de ausência.

## Fora de escopo
- Minigames longos, cuidado automatizado pago, deterioração offline, morte, alteração de herança.

## Histórias de usuário
### MB-003-US01 — P1

Como criança, quero tocar no pote, cama ou brinquedo para entender o cuidado sem ler instruções longas.
### MB-003-US02 — P1

Como jogador casual, quero pausar e voltar sem que o gato sofra ou que eu perca progresso.
### MB-003-US03 — P2

Como jogador com teclado ou limitações motoras, quero alternativa equivalente a arrastar.

## Requisitos funcionais e invariantes
- **MB-003-FR01:** Manter seis ações legadas e incluir carinho como interação positiva; definir se carinho dá XP em playtest, default sem XP repetível para evitar farm.
- **MB-003-FR02:** Mapear objetos/imagens e gato interativos para comando validado; gesto, toque e foco do mesmo alvo convergem para uma intenção, e a confirmação do servidor determina recompensa.
- **MB-003-FR03:** Reconfigurar decaimento em tabela única; hipótese inicial: tick 5s com perda 1–2 pontos/necessidade (versus 8 inicial); apenas sessão ativa care; limite 0..100 e nenhum cálculo offline. Ajustar após teste.
- **MB-003-FR04:** Alimentar e beber quando elegível; sujeiras pendentes precisam ser limpas, mas não bloquear toda a experiência. Propor intervalo mínimo por ação e tempo para surgimento da sujeira; validar parâmetros para evitar repetição.
- **MB-003-FR05:** Todas as ações inválidas são sem recompensa e têm feedback claro; evitar enviar repetidamente comandos cinza/desabilitados. Input acessível deve funcionar com um toque.
- **MB-003-FR06:** Diversidade pode conceder bônus limitado, transparente, sem exigir sequência diária; servidor valida janela por ciclo, sem multiplicadores exploráveis.
- **MB-003-FR07:** Necessidade baixa gera pedido amigável, nunca sofrimento ou dano; pausa/saída não pune. Redução de movimento, efeitos sonoros com volume/toggle e sem informação exclusivamente por cor.
- **MB-003-FR08:** Primeiro cuidado imediatamente disponível; tempo-alvo para mudança visível e BOOM depende de MB-005, não fixar curva final aqui.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-003-AC1 | Tocar o pote ou ativar seu alvo por foco executa o mesmo cuidado e gera a mesma recompensa exatamente uma vez. | Pendente |
| MB-003-AC2 | Ação inválida/saturada ou duplicada não rende XP/moeda; GUI evita repetição e explica motivo. | Pendente |
| MB-003-AC3 | Configuração com tick correto mantém necessidades em 0..100, e uma saída de 24h não reduz necessidades. | Pendente |
| MB-003-AC4 | Sem água/comida ou com sujeira, há pistas amigáveis e pelo menos outra ação disponível; nenhum game over. | Pendente |
| MB-003-AC5 | Arrastar brinquedo ou toque inicia feedback, energia e recompensa coerentes; o gato não atravessa objetos intencionalmente. | Pendente |
| MB-003-AC6 | Variação de cuidados recompensa dentro do cap; spam e replays não geram vantagem. | Pendente |
| MB-003-AC7 | Em retrato/paisagem, redução de movimento e toque único preservam todas as ações. | Pendente |

## Indicadores de sucesso
- Tempo do primeiro cuidado ≤ 60s como hipótese; rejeições por ação, variedade, relato de diversão e nenhuma perda offline.

## Riscos e limites
- Decaimento excessivo causa trabalho repetitivo; teste com sessões curtas, pausas e jogadores iniciantes.
- Reward farming e duplicação de remotes: replays/cooldowns server-side.
- Drag-only exclui usuários mobile; manter toque alternativo.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Integração visual transversal
[MB-013](../013-visual-cozy-v1/spec.md) fornece ícones e fallback; [MB-014](../014-cena-interativa/spec.md) incorpora os alvos aos objetos/imagens do quarto e ao gato, sem lista, ficha ou botões de cuidado paralelos. Coordenar claims sem bloquear implementação segura por homologação externa.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-003-FR01 | MB-003-AC1, MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR02 | MB-003-AC1, MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR03 | MB-003-AC3 | MB-003-T09 | NOT_RUN |
| MB-003-FR04 | MB-003-AC4, MB-003-AC5 | MB-003-T09 | NOT_RUN |
| MB-003-FR05 | MB-003-AC2 | MB-003-T09 | NOT_RUN |
| MB-003-FR06 | MB-003-AC6 | MB-003-T09 | NOT_RUN |
| MB-003-FR07 | MB-003-AC3, MB-003-AC4, MB-003-AC7 | MB-003-T09 | NOT_RUN |
| MB-003-FR08 | MB-003-AC1, MB-003-AC7 | MB-003-T09 | NOT_RUN |
