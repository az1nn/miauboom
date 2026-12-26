# Modelo de dados — MB-002
**Natureza:** contratos lógicos candidatos, não representação já implementada.

## Entidades, campos e migração
- Envelope de evento: schemaVersion, event, buildVersion, categorical properties, timestamps/elapsed por sessão quando necessário. Não persistir histórico analítico no perfil do gato.
- Dicionário de métricas: first_care_latency = duração ready→first_care; first_boom_rate = novos elegíveis que concluem / novos elegíveis; D1/D7 via coortes nativas.

## Invariantes
- Perfil e revisões são autoridade do servidor. Client state visual efêmero não modifica domínio.
- IDs estáveis e catálogo validado; desconhecidos falham de forma segura ou usam fallback visual documentado, sem perder entitlement.
- Campos numéricos validam tipo, finitude, faixa; coleções têm limites. Sem persistir dados pessoais extras.
- Migração pura, versionada e testada sobre fixtures legadas. Não assumir versões novas nem editar DataStore de produção em testes.
- Qualquer mudança de schema deve definir estratégia de compatibilidade e rollback; revisão deve preservar família e escolha de BOOM.
- Orçamento de tamanho por perfil, latência e write frequency medidos antes de ativar recurso que aumenta armazenamento.

## Decisão de schema
Registrar versão de entrada/saída e source ownership no [registro de schema](../../docs/schema-registry.md) na implementação. Se não houver alteração persistente, registrar explicitamente "sem migração". Se houver, testar leitura de versão anterior, reexecução, versão desconhecida e erro de gravação.
