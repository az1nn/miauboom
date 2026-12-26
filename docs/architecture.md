# Arquitetura e contratos transversais
**Candidata para guiar implementação.** Base real: código legado Luau, Roblox Service, ViewportFrame/WorldModel, Rojo. Sem novo backend.

## Domínios e donos lógicos
| Domínio | Responsabilidades | Futuro candidato |
|---|---|---|
| Core | Needs/care, stats, efeitos e progressão | Rules + CareConfig + Effects |
| Family | Geração, BOOM, picks, herança, álbum | GrowthConfig + LineageRules + TraitCatalog |
| Home | Inventory, layout, catálogo | FurnitureCatalog + LayoutRules |
| Persistence | Schema, migração, revision, write consistency | Save + SchemaMigrator |
| Transport | Validação, rate limit, idempotência, snapshots | Main.server + Commands |
| Presentation | HUD, interação, animations e viewport | Hud, Room, BehaviorPresenter, CozyCatalog/Presenter (MB-013) |
| Social | Capabilities de visita, projeções, coop | VisitService |
| Commerce | Owned cosmetics, receipts e entitlements | ReceiptHandler/EntitlementService |
| Observability | Eventos, funnels e métricas | Telemetry |

```mermaid
flowchart LR
 U[HUD / Room] -->|Intenção| C[Server command boundary]
 C --> R[Rules / effects]
 R --> F[Family and lineage]
 R --> H[Inventory and layout]
 C -->|snapshot owner-only| U
 C --> P[Save / revision / migrations]
 P --> DS[(Roblox DataStore)]
 C --> T[Telemetry best effort]
 C --> V[VisitService authorization]
 V -->|Sanitized projection| O[Other client]
 N[Roblox commerce] --> E[Receipt handler]
 E --> P
```

## Apresentação Cozy V1 (MB-013)
Catálogo local versionado resolve chave semântica para Asset ID Roblox e recorte; PNG no Git não equivale a asset acessível. Renderer usa quarto e sprites do pacote, com fallback 3D, sem autoridade sobre regras. Nenhuma migração de perfil ou novo remoto para a apresentação. HUD e hotspots reutilizam o caminho de comandos; snapshot confirmado guia pose/crescimento/BOOM. Claims de Hud/Room coordenados com MB-003/005/006; futuro Home/Social reutiliza catálogo preservando mundo compartilhado.

## Protocolo e estado
- Contrato legado CatAction(action, i, generation) deve ser reconciliado. Sugestão de novo envelope: {protocolVersion, actionId, requestId, generation?, expectedRevision?, input}. Input por comando com schema estrito; nenhuma confiança em valores econômicos do cliente.
- Resposta: {requestId, status, reasonCode?, generation, revision, authoritativeDelta/snapshot?}; enviar apenas ao dono exceto projeções explicitamente públicas.
- Erro stale sincroniza estado sem alterar recursos; erro indisponível falha de forma segura; UX de pending pode ser cancelada visualmente sem cancelar commit já confirmado.
- Deduplicação efêmera limitada por sessão para spam; operação persistente de progressão/compra precisa de chave de negócio durável e política de replay. Dedupe de requestId não garante exactly-once após reconnect.
- Transições críticas: care → choose (materializar BoomRecord e opções) → care da geração seguinte (commit idempotente). Animação é somente local. Invariante de uma decisão por boomId.
- Nenhum tick offline. Clock do servidor; testes com clock/RNG injetados. Não confiar em posição/gestos do cliente.
- Rate limit por tipo/custo e jogador; número/tamanho máximo do payload; evitar log spam e DoS. Campos não finitos, enums desconhecidos, replay, fase incorreta e acesso cruzado devem ser testados.

## Persistência e concorrência
- DataStore v1 usa UpdateAsync com token de revisão; não é lock exclusivo. Reconciliar implementação antes de ampliar economia/visitas e decidir lease/session lock em ADR com TTL, fencing e recuperação se aplicável.
- Preferir agregado de família consistente para mutações correlacionadas; decidir fronteira transacional e budget por schema. Escritas condicionais e reconciliação de revisão; não declarar transação ACID entre chaves.
- BOOM/pick e compras devem possuir identidade estável e persistir estado suficiente para retomar. Recibos somente confirmados quando grant durável comprovado. Se o serviço estiver fora, adequar comando/UX sem conceder dupla recompensa.
- Migrações puras em etapas, com validação profunda antes/depois e testes idempotentes. Versionamento conforme registry; não incrementar versão por arquivo fictício. Leitura incompatível bloqueia sessão em vez de criar perfil vazio.
- Teste de falhas: save interrompido, conflito 2 clientes, timeout após write, shutdown, reconnect choose, rollback com schema avançado. Snapshot não mutável e retry bounded.
- Histórico e receipt ledger têm requisitos diferentes de retenção: compactar histórico com política explícita; ledger de pagamentos não pode apagar chave sem solução de dedupe comprovada.
- DataStore de teste isolado; nunca copiar dados reais sensíveis. Perfil é privado; visita recebe projeção allowlisted.

## Flags e config
Feature flags server-side off até gate; se desativadas, preservam dados e propriedade. Candidatos: interactiveCare, personalities, stagedBoom, ftueV2, skillsV2, lineage, homeDecor, visits, premiumCosmetics. Config de econômia/crescimento única por build, revisada/testada; catálogo com IDs imutáveis e fallback visual.

## Testes
| Camada | Objetivo |
|---|---|
| Puro Luau | regras, limites, determinismo, migração, propriedades |
| Servidor/mock | autorização, idempotência, falhas, conflitos, payloads |
| Studio | animações, gestos, HUD, dois clientes, build |
| Experiência restrita real | DataStore, texto filtrado, reconexão, política, receipts |
| Mobile real | renderização, input, teclado, frame time, memória |
| Telemetria | eventos aceitos, N/A amostra insuficiente, nenhum dado sensível |

## Segurança e release
Preservar filtro nativo Roblox, elegibilidade/idade, controle de interação e consentimento. Revisar políticas oficiais atuais antes de monetização/social/publicação. Sem chat próprio, dados pessoais ou compra de poder. Não usar assets copiados. Runbook crítico em MB-012. A baseline não confirmou publicação, Studio, DataStore real ou CI remoto.
