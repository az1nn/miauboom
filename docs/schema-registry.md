# Registro de schema e compatibilidade
**Baseline conhecida:** wrapper version=1, token, data; DataStore MiauBoom_v1; família coins/owned, cat em arrays e campos legados. O nome do datastore não determina sozinho a versão do schema.

| Mudança candidata | Spec | Campos/entidades | Status |
|---|---|---|---|
| Validar v1, estratégia de revisão | MB-001 | version/token/data | Pendente |
| Sem histórico analítico no perfil | MB-002 | envelope efêmero | Pendente |
| Necessidades/interações | MB-003 | config, needs/dirty | Definir se migração |
| Personalidade | MB-004 | personalityId | Pendente |
| BOOM persistível e fases | MB-005 | BoomRecord, options, stage derivado | Pendente |
| Tutorial/preferências | MB-006 | FTUE/preferences | Pendente |
| Stats semânticos/Habilidades | MB-007 | stats map, skills set, pontos | Pendente |
| Genética e família | MB-008 | catId, traitIds, lineage, summary | Pendente |
| Casa e propriedade | MB-009 | inventory, layout, legacy effects | Pendente |
| Política de visita | MB-010 | visibility/projection (sessões efêmeras) | Pendente |
| Cosméticos pagos | MB-011 | entitlements, durable ledger | Pendente |
| Catálogo Cozy V1 | MB-013 | Manifesto visual client-only; sem alteração de DataStore | Sem migração planejada |
| Release | MB-012 | manifest, compatible versions | Pendente |

Versões de saída NÃO foram pré-alocadas: cada mudança que alterar persistência deve reconciliar versão real e registrar número monotônico, não presumir implementação sequencial ou uma versão por spec. Preferir leitores que reconheçam versões anteriores e migração serial; flag OFF preserva dados. Cada migração precisa fixtures v1 e intermediárias, teste de ausência/campo inválido, teste de reexecução e teste de downgrade/rollback planejado.

## Registro de implementação
| Schema anterior | Schema novo | Migrator | Compatibilidade de leitura | Rollback/forward recovery | Evidência |
|---|---|---|---|---|---|
| 1 | A definir | A definir | A definir | A definir | A preencher |

## Invariante de migração
Propriedade, moedas, habilidades já adquiridas, geração e alternativas em choose não podem sumir nem ser reaplicadas. Para histórico não existente na baseline, informar ausência em vez de inventar ancestrais.
