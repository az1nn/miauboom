# Decisões pendentes — registrar em ADR antes de consolidar
| ID | Spec | Decisão | Candidato / condição |
|---|---|---|---|
| D01 | MB-001 | Revisão otimista vs lease com fencing | Auditar risco real; decidir antes de compras/social |
| D02 | MB-002 | Taxonomia e limites de telemetry | Eventos mínimos, agregados, nativos |
| D03 | MB-003 | Decaimento, elegibilidade, bônus de variedade e carinho | Tick 5s, perda 1–2, sem farm de carinho; playtest |
| D04 | MB-004 | Personalidade inicial e cap de efeitos | Default estável, sem reroll |
| D05 | MB-005 | Curva, escala e tempo até BOOM | 30/60/90/120; hipótese 5–10 min |
| D06 | MB-006 | Config acessível e passos do tutorial | Pulável, touch e feedback; validar dispositivos |
| D07 | MB-007 | Pontos não usados e equilíbrio de skills | Bank família limitado a 3 por transição como candidato; confirmar ou escolher alternativa |
| D08 | MB-008 | Herança, catálogo e desbloqueio | Seed/opções estáveis, sem raridade paga |
| D09 | MB-008 | Retenção do álbum e tamanho de save | 50 gerações detalhadas como hipótese; medir e manter resumo |
| D10 | MB-009 | Slots, quantidade de rooms, catálogo e moedas | Layout fixo inicial; preservar ganhos legados |
| D11 | MB-010 | Hub com projeções vs plots físicos, cap | Plots físicos em vila dinâmica (G3/G7/G8); capacidade ainda pendente |
| D12 | MB-011 | Pass/Developer Product e receipt ledger | Preferir entitlement permanente quando apropriado; validar APIs e política |
| D13 | MB-012 | Dispositivos alvo, orçamento, gates, subset publicável | Hipótese ≥30 FPS normal, validar aparelho e revisão de segurança |
| D14 | Global | Arte original e faixa etária específica | G1: 6–12 anos prioritário, demais idades permitidas; arte final segue gate próprio |

Decisões de mercado e números de visitas são referências, não metas nem evidência causal. G1–G8 abaixo estão aprovadas pelo proprietário; demais decisões continuam pendentes. Após ratificação, referenciar ADR e revisar specs impactadas.

## Grilling aprovado — 26/12/2026

| ID | Escolha | Decisão normativa |
|---|---|---|
| G1 | D | Público principal 6–12 anos, aberto a outras idades. |
| G2 | A | Monetização exclusivamente cosmética; melhorias de gameplay apenas com moeda obtida jogando. |
| G3 | C | Mundo multiplayer compartilhado. |
| G4 | C | Cuidado comunitário aberto, sujeito a controles de segurança e antiabuso. |
| G5 | B | Cuidado comunitário válido concede crescimento ao gato e moedas ao dono e ajudante. |
| G6 | C | Ajuda comunitária limitada a 95% do crescimento máximo; somente cuidado do dono conclui BOOM. |
| G7 | A | Vila cozy com casas individuais e circulação livre. |
| G8 | B | Terrenos atribuídos por sessão; perfil, gato, casa e personalizações persistidos. |

Autorização C: consolidar, validar gates e iniciar implementação em ordem de dependências. Sem autorização implícita de publicação. G1–G8 prevalecem sobre propostas conflitantes; revisar MB-005, MB-009, MB-010, MB-011 e contratos antes de implementar. Valores de recompensa do ajudante, limites antiabuso, capacidade e estratégia de atomicidade entre perfis ainda não definidos. M0/MB-001 permanece gate de entrada.
