# MB-011 — Monetização cosmética justa
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M5 · **Dependências:** MB-009, MB-002, MB-001  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Permitir suporte financeiro opcional via itens cosméticos transparentes, sem vender progresso ou explorar pressão sobre crianças.

## Escopo
- Catálogo premium de temas, acessórios, decoração e variações cosméticas de BOOM; ownership persistente, fluxo Roblox nativo, ledger e validação de recibos.
- Experiência gratuita equivalente nos cuidados, evolução, descendência e funcionalidades sociais.

## Fora de escopo
- Loot boxes, compra aleatória, rebirth pago, stats/XP pagos, penalidade de ausência, assinatura, publicidade, venda fora da plataforma, tela de pagamento própria.

## Histórias de usuário
### MB-011-US01 — P1

Como jogador, quero escolher um cosmético sabendo exatamente o que receberei e o preço pelo fluxo nativo.
### MB-011-US02 — P1

Como jogador gratuito, quero concluir toda a experiência central sem comprar nada.
### MB-011-US03 — P1

Como engenheiro, quero garantir que recibos duplicados, rejoin ou falha de save não dupliquem ou percam compras.

## Requisitos funcionais e invariantes
- **MB-011-FR01:** Nenhum cosmético oferece atributo, amplificação de moeda, chance de descendente ou vantagem de progresso; compras com moedas básicas continuam disponíveis.
- **MB-011-FR02:** Antes de integração, decidir em ADR Game Pass para entitlement permanente versus Developer Product para grant repetível; proposta inicial: entitlement permanente quando apropriado. Validar APIs/política atuais no Creator Hub.
- **MB-011-FR03:** Preços e confirmação via recursos/fluxo nativo Roblox. UI não contém countdown, falsa escassez, insistência, compra necessária ao tutorial ou recompensa por gasto.
- **MB-011-FR04:** Produto desativável por flag; catalog itemId -> product/passId allowlisted e versionado; IDs reais definidos apenas no universo autorizado, nenhum mock passa release.
- **MB-011-FR05:** Developer Product, se aprovado, concede somente via receipt server-side validado e gravado duravelmente antes da confirmação; ProcessReceipt pode reexecutar, portanto ledger idempotente por purchaseId; não confiar em prompt finished.
- **MB-011-FR06:** Game Pass, se aprovado, consulta entitlement oficial server-side; tratar cache e indisponibilidade, reconciliar após compra/reconnect; não conceder por evento cliente.
- **MB-011-FR07:** Persistência concorrente e idempotência real precisam de ADR e teste de falha: grant + ledger na mesma fronteira de consistência ou outra estratégia comprovada, sem declarar exactly-once distribuído sem evidência.
- **MB-011-FR08:** Auditoria de política/idade/privacidade, UX infantil, acessibilidade, preços atualizados e testes oficiais em experiência restrita antes de habilitar; nenhum evento personaliza oferta por dados da criança.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-011-AC1 | Gratuito realiza cuidados, BOOM, herança, álbum e funcionalidades sociais equivalentes sem Robux. | Pendente |
| MB-011-AC2 | Compra válida concede exatamente o item anunciado; preço e confirmação vêm de fluxo nativo, sem timer ou pressão. | Pendente |
| MB-011-AC3 | Recibo duplicado/ordem invertida/reconnect não duplica grant; erro de save não confirma recibo indevidamente. | Pendente |
| MB-011-AC4 | Evento de cliente ou productId desconhecido não concede item; indisponibilidade não revoga ownership previamente confirmado. | Pendente |
| MB-011-AC5 | Cosmético equipado não altera nenhum atributo/recompensa, com comparação de snapshots. | Pendente |
| MB-011-AC6 | Flag off oculta prompts novos e preserva ownership existente; suporte consegue reconciliar falha sem cobrança dupla. | Pendente |
| MB-011-AC7 | Revisão das políticas, testes de entitlement/recibo no universo de teste e autorização explícita registrados antes de ativar. | Pendente |

## Indicadores de sucesso
- 0 grants duplicados/perdidos nos testes de falha; 0 vantagem paga; compra/reconciliação e satisfação voluntária; não otimizar por gastos infantis.

## Riscos e limites
- Fluxos de pagamento são críticos; se não houver teste oficial, permanecer OFF.
- Ledger grow/compaction pode permitir duplicação; decisão específica antes de produção.
- Mudança de política/prompt Roblox exige revalidação; não usar API de terceiros.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-011-FR01 | MB-011-AC1, MB-011-AC5 | MB-011-T09 | NOT_RUN |
| MB-011-FR02 | MB-011-AC2, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR03 | MB-011-AC2, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR04 | MB-011-AC4, MB-011-AC6, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR05 | MB-011-AC3, MB-011-AC4 | MB-011-T09 | NOT_RUN |
| MB-011-FR06 | MB-011-AC4, MB-011-AC6 | MB-011-T09 | NOT_RUN |
| MB-011-FR07 | MB-011-AC3, MB-011-AC6, MB-011-AC7 | MB-011-T09 | NOT_RUN |
| MB-011-FR08 | MB-011-AC7 | MB-011-T09 | NOT_RUN |
