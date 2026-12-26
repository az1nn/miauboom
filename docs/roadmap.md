# Roadmap — Miau Boom SDD
## Regra de execução
Gates por feature, revisão exata, sem progresso presumido. Dependências são de domínio, não apenas de calendário. Marcos foram agrupados por entrega; não prometem prazo/datas. Nenhuma publicação automática.

**Desenvolvimento contínuo (26/12/2026):** gates de homologação registram evidências e controlam promoção/release, não impedem implementar o próximo marco quando a dependência técnica estiver pronta. A execução de PRs ordinários não exige nova aprovação; seguir a [política SIGA local](../.github/skills/siga/SKILL.md). M0 pode permanecer não homologado enquanto M1 é implementado; testes reais e falhas permanecem rastreados. Não promover funcionalidades inseguras ou sem autorização de publicação.

| Marco | Specs | Entrega verificável | Gate |
|---|---|---|---|
| M0 Baseline | MB-001 | Build, CI, Studio, isolamento e DataStore testado | MB-001 ACs; acesso real ou BLOCKED |
| M1 Core divertido | MB-002 → MB-003 → MB-004 → MB-005 → MB-006; **MB-013 → MB-014 P0 visual** | Telemetria mínima, ciclo de cuidado e BOOM na própria cena Cozy, com fallback 3D; Studio/Rojo sem Playground web | Gate local e evidência externa separada: ciclo, toque/foco/rotação, reconexão e arte real quando homologada |
| M2 Linhagem | MB-007 → MB-008 | Atributos/skills, genética, álbum e história | Migrações e stress de gerações; sem duplicações |
| M3 Casa | MB-009 | Inventário e decoração que sobrevivem ao BOOM | Compra, layout, migração e reconstrução reais |
| M4 Vizinhança | MB-010 | Visitação autorizada e atividades cooperativas | Isolamento, revogação, moderação e performance multi-cliente |
| M5 Release | MB-011, MB-012 | Monetização cosmética opcional e release | Segurança, receipts quando ativos, GO/NO-GO e autorização |

```mermaid
flowchart TD
 A[MB-001 Baseline] --> B[MB-002 Telemetria]
 A --> C[MB-003 Cuidados]
 A --> V[MB-013 Cozy V1]
 V --> X[MB-014 Cena interativa]
 V --> L
 B --> C
 C --> D[MB-004 Personalidades]
 C --> E[MB-005 BOOM]
 D --> E
 B --> F[MB-006 FTUE]
 C --> F
 E --> F
 C --> X
 E --> X
 F --> X
 D --> G[MB-007 Atributos]
 E --> G
 E --> H[MB-008 Linhagem]
 G --> H
 C --> I[MB-009 Casa]
 E --> I
 H --> I
 B --> J[MB-010 Social]
 H --> J
 I --> J
 A --> K[MB-011 Cosméticos]
 B --> K
 I --> K
 F --> L[MB-012 Release]
 X --> L
 H --> L
 I --> L
 J --> L
 K --> L
```

### Prioridade visual — MB-013
- Executar inventário, catálogo e composição de cuidados no M1 desde já, sem esperar homologação M0 ou moderação de assets. A integração de Room/Hud deve ser coordenada com MB-003/005/006; nenhum desenvolvimento concorrente conflitante.
- Gate visual: pacote renderizado no Roblox DEV, seis ícones incorporados à cena conforme o estado de limpeza, variantes/poses compatíveis, tela cheia de cuidado, Android e fallback. MB-009/010 reusam o contrato sem revogar vila compartilhada; MB-012 inclui MB-013 como dependência de release.

### Cena interativa e Studio/Rojo — MB-014
- Implementar sobre as regras existentes de MB-003/005/006 e o catálogo/renderer MB-013, usando 3D enquanto não houver homologação do asset. A interface de cuidado é a cena em ambas orientações; gestão e opções aparecem apenas em sobreposição ou contexto. BOOM apresenta dois filhotes 3D selecionáveis na cena.
- Remover o Playground web e manter a verificação/build Rojo offline. Studio/cliente Roblox e mobile real são evidência de apresentação/entrada, sem bloquear desenvolvimento local. MB-012 consolida a revisão real para promoção; sem `PASS` presumido.

### Paralelismo e conflitos
- MB-006 e MB-007 podem ser preparadas após MB-005; execução em paralelo somente com claims explícitos e escopo sem conflito em HUD/Rules/Save.
- MB-010 e MB-011 podem ser planejadas depois de MB-009; ambos afetam servidor, segurança e persistência. Integrar serialmente ou coordenar revisões.
- Mudança compartilhada de schema, catálogo, protocolo, assets ou regra exige uma autoridade e ADR antes de branches divergentes.
- MB-012 pode lançar subset apenas com revisão documentada de escopo e aprovação do dono, flags OFF para features não homologadas e ausência de dependência quebrada. Não declarar feature concluída por estar desligada.
