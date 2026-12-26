# Tarefas SDD — MB-013
**Estado:** todas pendentes para este incremento; marco M1, prioridade P0 visual.
Cada tarefa deixa diff, teste ou evidência. Dependência de homologação não impede outras tarefas tecnicamente seguras.
- [ ] **MB-013-T01** [P0 ART/ARCH] Reconciliar HEAD, claims, Cozy originals e mapa; inventariar hashes/dimensões e baseline de referência; registrar escopo e dados ausentes. (AC1)
- [ ] **MB-013-T02** [P0 ART/SCENE] Definir contrato visual Quarto de Sol e composição responsiva; aprovar mapeamento semântico, estados e fallback sem inventar poses. (AC3–AC5/8)
- [ ] **MB-013-T03** [P0 ARCH] Projetar e implementar catálogo client-only versionado, validação estática de chaves/retângulos/IDs e fallback; testes de integridade e assets ausentes. (AC1/2/9)
- [ ] **MB-013-T04** [P0 ARCH] Preparar importação autorizada dos PNGs/atlas, rastrear moderação, direitos e associação ao universo DEV; sem gastos, segredos ou publicação não autorizados. Registrar bloqueios; continuar T05–T09 com fallback. (AC2)
- [ ] **MB-013-T05** [P0 SCENE] Integrar quarto.png ao renderer de cuidados, ajustar câmera/camadas, safe area, hotspots e remover exposição do mundo padrão. (AC3/8)
- [ ] **MB-013-T06** [P0 ART/SCENE] Integrar três variantes e poses compatíveis, mantendo escala/ancoragem, transparência e identidade do gato. (AC4/7)
- [ ] **MB-013-T07** [P0 SCENE] Aplicar ícones reais, rótulos e estados aos alvos da cena, com foco/toque nos mesmos alvos e carinho pelo gato; sem painel duplicado. (AC5/6/8)
- [ ] **MB-013-T08** [P0 SCENE/ARCH] Ligar feedback à confirmação autoritativa, dedup de toque e transições de crescimento/BOOM/pick; manter comportamento offline e motion reduzido. (AC6/7)
- [ ] **MB-013-T09** [P1 ARCH] Implementar preload limitado, detecção de falha e fallback/coleta diagnóstica; medir e otimizar alocação, memória e troca de cena; regressões automatizadas. (AC9/10)
- [ ] **MB-013-T10** [P1 INSPECTOR] Executar compile, testes de domínio e catálogo, build Rojo, revisão de diff e testes de integração disponíveis; anexar resultados por SHA. (AC1/6/9)
- [ ] **MB-013-T11** [P1 ART/INSPECTOR] Homologar IDs e experiência DEV autorizada em Android retrato/paisagem, teclado, gestos, crescimento/BOOM e comparação de performance; registrar resultado individual AC1–AC10. (Todos)
- [ ] **MB-013-T12** [P1 SIGA] Consolidar manifest/traceability/handoff, riscos e gates; pendências viram tarefa/issue rastreável e não paralisam outras frentes. Promoção somente com evidência e autorização. (Todos)
## Dependências
T01→T02→T03; T04 depende de T03 e autorização de importação quando necessária; T05/T06/T07 dependem de T02/T03, não de moderação; T08 depende de T05–T07; T09 depende de T03/T08; T10 depende de T09; T11 depende da disponibilidade de T04, T10 e cliente autorizado; T12 consolida o estado mesmo quando T11 estiver bloqueada. Coordenar claims de arquivos compartilhados.
## Done
Critérios e regressões com evidência; fallback exercitado; sem alteração de regras/save; IDs validados; arte e cliente homologados separadamente; sem deploy implícito.
