# Modelo de dados — MB-008
**Natureza:** contratos lógicos candidatos, não representação já implementada.

## Entidades, campos e migração
- Family {familyId, lineageSummary, discoveredTraitIds, ancestryRecent, currentCat}; Cat {catId,parentId,generation,traitIds,personalityId,stats,skills}.
- HeirOption {optionId,catId,traitIds,personalityId,statBonus,skillGrants,fromBoomId}; immutable dentro de BoomRecord.
- LineageEntry {catId,parentId,generation,filteredDisplayName?, traits, outcome, boomId}; compactação versionada e sumário de links sem ciclos.
- TraitCatalog {locus, id, compatibilityTags, unlockObjectiveId, visualAssetId}. Estado descoberto é set bounded por catálogo.

## Invariantes
- Perfil e revisões são autoridade do servidor. Client state visual efêmero não modifica domínio.
- IDs estáveis e catálogo validado; desconhecidos falham de forma segura ou usam fallback visual documentado, sem perder entitlement.
- Campos numéricos validam tipo, finitude, faixa; coleções têm limites. Sem persistir dados pessoais extras.
- Migração pura, versionada e testada sobre fixtures legadas. Não assumir versões novas nem editar DataStore de produção em testes.
- Qualquer mudança de schema deve definir estratégia de compatibilidade e rollback; revisão deve preservar família e escolha de BOOM.
- Orçamento de tamanho por perfil, latência e write frequency medidos antes de ativar recurso que aumenta armazenamento.

## Decisão de schema
Registrar versão de entrada/saída e source ownership no [registro de schema](../../docs/schema-registry.md) na implementação. Se não houver alteração persistente, registrar explicitamente "sem migração". Se houver, testar leitura de versão anterior, reexecução, versão desconhecida e erro de gravação.
