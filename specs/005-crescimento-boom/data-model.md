# Modelo de dados — MB-005
**Natureza:** contratos lógicos candidatos, não representação já implementada.

## Entidades, campos e migração
- GrowthConfig {maxXp, stages, scaleCurve}; stage derivado. BoomRecord {boomId, generation, status, options[2], variantId, snapshot}; choose é estado persistido.
- Transição: care -> choose (server) -> care da geração+1; apresentação animating/ready local não é fase de domínio.
- Schema migratório: perfil antigo em choose recupera alternativas usando regra legado e id determinístico, sem rerrolar.

## Invariantes
- Perfil e revisões são autoridade do servidor. Client state visual efêmero não modifica domínio.
- IDs estáveis e catálogo validado; desconhecidos falham de forma segura ou usam fallback visual documentado, sem perder entitlement.
- Campos numéricos validam tipo, finitude, faixa; coleções têm limites. Sem persistir dados pessoais extras.
- Migração pura, versionada e testada sobre fixtures legadas. Não assumir versões novas nem editar DataStore de produção em testes.
- Qualquer mudança de schema deve definir estratégia de compatibilidade e rollback; revisão deve preservar família e escolha de BOOM.
- Orçamento de tamanho por perfil, latência e write frequency medidos antes de ativar recurso que aumenta armazenamento.

## Decisão de schema
Registrar versão de entrada/saída e source ownership no [registro de schema](../../docs/schema-registry.md) na implementação. Se não houver alteração persistente, registrar explicitamente "sem migração". Se houver, testar leitura de versão anterior, reexecução, versão desconhecida e erro de gravação.
