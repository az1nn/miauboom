# MB-009 — Casa, mobília e inventário permanente
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M3 · **Dependências:** MB-003, MB-005, MB-008  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Fazer a casa evoluir com a família e cada compra se tornar visível e utilizável.

## Escopo
- Inventário com móveis básicos adquiridos por moedas; slots, decoração, temas, preview, interação de objetos, persistência e reconstrução após BOOM.
- Migração de três itens atuais para propriedade permanente sem cobrar de novo nem duplicar bônus.

## Fora de escopo
- Editor livre de física, construção colaborativa, marketplace, Robux (MB-011) e vizinhança (MB-010).

## Histórias de usuário
### MB-009-US01 — P1

Como jogador, quero ver o arranhador ou almofada comprada na casa do meu gato.
### MB-009-US02 — P1

Como jogador, quero decorar e manter meus itens depois da explosão.
### MB-009-US03 — P2

Como jogador mobile, quero posicionar ou trocar decoração facilmente e desfazer alterações inválidas.

## Requisitos funcionais e invariantes
- **MB-009-FR01:** Catálogo original com itemId, categoria, preço em moedas inteiro, allowedSlots, visualAssetId e effectId opcional. Itens essenciais são gratuitos ou providos de início.
- **MB-009-FR02:** Inventário pertence à família; compra validada por saldo e ownership, débito+grant atômicos, nunca negativo; nenhum preço enviado pelo cliente é confiável.
- **MB-009-FR03:** Começar com slots semanticamente fixos (cama, brinquedo, alimentação, parede/piso, extra); preview local e commit servidor; slots e compatibilidade validados.
- **MB-009-FR04:** Ajuste de mobília não pode bloquear controles, pote, cama ou caminhos de interação. Sem transform livre arbitrário ou carregamento de assets do cliente.
- **MB-009-FR05:** Ao BOOM, efeitos cosméticos simulam peças; inventário e layout permanecem e reaparecem; escolher herdeiro não cobra novamente.
- **MB-009-FR06:** Itens legados índices 1..3 mapeados stable IDs e entitlement de efeito já aplicado; não incrementar atributos novamente.
- **MB-009-FR07:** Desbloquear cômodos/temas por marcos familiares transparentes; não exigir compra, login diário ou perda de itens. Cômodos adicionais podem ser cosméticos no primeiro slice.
- **MB-009-FR08:** Catálogo muda por versão, IDs removidos mantêm entitlement/fallback; alterações de layout persistem e podem voltar ao default por ação explícita.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-009-AC1 | Compra suficiente debita uma vez e exibe item; saldo insuficiente, item já owned, preço adulterado ou replay não debitam. | Pendente |
| MB-009-AC2 | Só item pertencente e slot permitido pode ser equipado; conflito de layout provoca reconciliação. | Pendente |
| MB-009-AC3 | BOOM/reconexão preservam moedas, inventário e disposição; gato novo usa objetos. | Pendente |
| MB-009-AC4 | Migração de owned legado mostra itens correspondentes e conserva efeitos sem duplicá-los. | Pendente |
| MB-009-AC5 | Move/redecora no mobile e preview cancelada não altera persistência; layout inválido não bloqueia controles. | Pendente |
| MB-009-AC6 | Catálogo sem asset apresenta placeholder seguro; item comprado não é perdido. | Pendente |
| MB-009-AC7 | Testes comprovam integridade de compra concorrente e restore de perfil em DataStore de teste. | Pendente |

## Indicadores de sucesso
- Uso de itens colocados, compras gratuitas bem-sucedidas, customização concluída, zero negativo/duplicação e memória mobile.

## Riscos e limites
- Inventário e dados de atributos duplicados; migration fixtures específicas.
- Assets podem afetar mobile; orçamento e fallback por item.
- Rollbacks de catálogo não devem apagar ownership.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Integração visual transversal
[MB-013](../013-visual-cozy-v1/spec.md): Reutilizar chaves semânticas do catálogo Cozy para temas e móveis; preservar layout, inventário e fallback por item. Coordenar claims, sem bloquear implementação segura por homologação externa.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-009-FR01 | MB-009-AC4, MB-009-AC6 | MB-009-T09 | NOT_RUN |
| MB-009-FR02 | MB-009-AC1, MB-009-AC7 | MB-009-T09 | NOT_RUN |
| MB-009-FR03 | MB-009-AC2, MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR04 | MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR05 | MB-009-AC3 | MB-009-T09 | NOT_RUN |
| MB-009-FR06 | MB-009-AC4 | MB-009-T09 | NOT_RUN |
| MB-009-FR07 | MB-009-AC3, MB-009-AC5 | MB-009-T09 | NOT_RUN |
| MB-009-FR08 | MB-009-AC6 | MB-009-T09 | NOT_RUN |
