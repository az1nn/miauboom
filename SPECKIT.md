# Miau Boom — SDD backlog v0.2
**Atualizado:** 26/12/2026 · **Produto:** Cat for Kids / Miau Boom · **Plataforma:** Roblox · **Status:** backlog documental; implementação e homologação registradas separadamente.

Backlog v0.2 integrado ao repositório com scripts Bash e modelos do GitHub Spec Kit. O contexto v0.1 é histórico. Verifique código, testes e CI antes de registrar progresso.

## Inventário
- 14 specs, cada uma com spec.md, plan.md, tasks.md, data-model.md, contracts/README.md, verification.md e handoff.md.
- 109 requisitos funcionais explicitados, 102 critérios de aceitação e 142 tarefas.
- Roadmap, manifesto JSON, arquitetura, matriz de rastreabilidade, registro de schema, template ADR, baseline e fontes de benchmark.

| Spec | Marco | Escopo | Dependência | FR | AC |
|---|---|---|---|---:|---:|
| [MB-001](specs/001-baseline-homologacao/spec.md) | M0 | Baseline, homologação e integridade | — | 7 | 7 |
| [MB-002](specs/002-telemetria-privacidade/spec.md) | M1 | Telemetria, funil e qualidade | MB-001 | 6 | 6 |
| [MB-003](specs/003-cuidados-interativos/spec.md) | M1 | Cuidados interativos, bem-estar e ritmo | MB-001, MB-002 | 8 | 7 |
| [MB-004](specs/004-personalidades/spec.md) | M1 | Personalidades e comportamento | MB-003 | 7 | 6 |
| [MB-005](specs/005-crescimento-boom/spec.md) | M1 | Fases de crescimento e espetáculo BOOM | MB-003, MB-004 | 8 | 7 |
| [MB-006](specs/006-onboarding-acessibilidade/spec.md) | M1 | Primeira sessão, acessibilidade e descoberta | MB-002, MB-003, MB-005 | 7 | 6 |
| [MB-013](specs/013-visual-cozy-v1/spec.md) | M1 (P0 visual) | Evolução visual Cozy V1, assets reais no Roblox | MB-001 | 10 | 10 |
| [MB-014](specs/014-cena-interativa/spec.md) | M1 (P0 visual) | Cena interativa; desenvolvimento só em Studio/Rojo | MB-003, MB-005, MB-006, MB-013 | 9 | 8 |
| [MB-007](specs/007-atributos-habilidades/spec.md) | M2 | Atributos e habilidades significativas | MB-005, MB-004 | 7 | 7 |
| [MB-008](specs/008-genetica-linhagens/spec.md) | M2 | Genética, herança, álbum e linhagens | MB-005, MB-007 | 8 | 8 |
| [MB-009](specs/009-casa-inventario/spec.md) | M3 | Casa, mobília e inventário permanente | MB-003, MB-005, MB-008 | 8 | 7 |
| [MB-010](specs/010-vizinhanca-multiplayer/spec.md) | M4 | Vizinhança e convivência segura | MB-009, MB-008, MB-002 | 8 | 8 |
| [MB-011](specs/011-monetizacao-cosmetica/spec.md) | M5 | Monetização cosmética justa | MB-009, MB-002, MB-001 | 8 | 7 |
| [MB-012](specs/012-release-aquisicao/spec.md) | M5 | Release, performance e aquisição ética | MB-006, MB-008, MB-009, MB-010, MB-011, MB-013, MB-014 | 8 | 8 |

## Incremento visual prioritário (26/12/2026)
MB-013 integra o pacote original Cozy V1 ao runtime, em paralelo lógico com M1, coordenando claims de Hud/Room. Não confundir os PNGs preservados e a adaptação 3D já publicada com imagens realmente carregadas no Roblox. A homologação pendente não impede desenvolvimento seguro; MB-012 exige evidência visual para release, salvo decisão explícita sobre subset.

MB-014 aplica duas decisões ratificadas: cuidado pelos objetos/imagens e gato, sem ficha lateral/abas, e Studio + Rojo como único fluxo interativo local, sem Playground web. Usa MB-013 para a arte/fallback e preserva cuidado, BOOM, acessibilidade e funções contextuais. Studio/mobile comprovam apresentação e input; não bloqueiam o gate de desenvolvimento offline.

## Como usar em SDD
1. Confira o estado da branch, PRs e dependências antes de trabalhar.
2. Valide o inventário com `python3 tools/check_specs.py`.
3. Leia [architecture.md](docs/architecture.md), [constituição](.specify/memory/constitution.md), [roadmap.md](docs/roadmap.md) e [baseline](references/MIAU_BOOM_CONTEXTO.md).
4. Comece em MB-001. Em cada spec, valide `spec.md`, depois `plan.md`, implemente por `tasks.md`, teste por `verification.md` e registre `handoff.md`.
5. Se já usar GitHub Spec Kit, associe a pasta da feature ativa à spec antes dos comandos de planejamento/implementação. Não rode um gerador que sobrescreva os documentos; compare e preserve requisitos e ACs.
6. Uma branch/PR por spec ou incremento coerente, com testes e referência à spec e revisão. Não faça merge nem publique automaticamente, exceto política aprovada pelo dono.
7. Separe o gate local (`python3 tools/verify.py`) da homologação em Studio, dispositivo e serviços Roblox reais. Pendência externa não impede desenvolvimento seguro e testes offline não aprovam visuais, input, persistência ou pagamentos reais.

## Sobre as propostas
A identidade original permanece: um gato ativo, progresso por cuidado, BOOM cartunesco, dois descendentes, escolha de um, legado permanente. Este pacote **propõe** ampliação de regras; não afirma homologação ou aprovação individual de todos os parâmetros. Decisões candidatas (duração, curvas, novas habilidades, genética, multiplayer, monetização) ficam rastreadas por ADR. A integração documental não publica o jogo.

## Documentos globais
- [Roadmap](docs/roadmap.md)
- [Arquitetura e domínios](docs/architecture.md)
- [Constituição: princípios ratificados e propostas](.specify/memory/constitution.md)
- [Matriz de rastreabilidade](docs/traceability.md)
- [Registro de schema e migração](docs/schema-registry.md)
- [Decisões pendentes](docs/decisions.md)
- [Guia de execução para agentes](docs/agent-handoff.md)
- [Benchmark e fontes](references/benchmark.md)
- [Contexto v0.1 preservado](references/MIAU_BOOM_CONTEXTO.md)

## Uso local

Use Bash e Python 3 na raiz. Os [scripts e modelos oficiais](https://github.com/github/spec-kit/tree/571736d35db0f0611f2faf90bc0703f2eb632670) estão em `.specify/` com [licença MIT](.specify/LICENSE). Este recorte funciona sem instalar a CLI ou configurar um agente. Não registra comandos de chat.

```bash
python3 tools/check_specs.py
export SPECIFY_FEATURE_DIRECTORY=specs/001-baseline-homologacao
.specify/scripts/bash/check-prerequisites.sh --json --require-tasks --include-tasks
```

Para mudar de spec, exporte o caminho correspondente no mesmo terminal. A seleção local em `.specify/feature.json` fica fora do Git. Para ensaiar uma nova feature sem gravar arquivos, use o comando abaixo.

```bash
unset SPECIFY_FEATURE_DIRECTORY
.specify/scripts/bash/create-new-feature.sh --dry-run --json --short-name exemplo "Exemplo"
```

Para criar de fato, substitua o exemplo e retire `--dry-run` em uma branch dedicada. Use `setup-plan.sh` da mesma pasta para inicializar o plano novo. Complete os sete documentos conforme MB-001, atualize manifest.json, a matriz e o roadmap. Preserve IDs existentes. O validador confere estrutura e contagens, sem certificar gameplay.

## Primeira execução de MB-001

Referência inicial em az1nn/miauboom, master, d7a3965. Confira [JOGO.md](JOGO.md) e [workflow](.github/workflows/check.yml) na revisão em teste. Inclua também `luau tests/care.luau` na verificação local. Registre em [handoff](specs/001-baseline-homologacao/handoff.md) o SHA, ferramentas, resultados e evidências de Studio, Android e persistência. Verifique se o diorama ocupa toda a tela sem expor o mundo inicial e se os controles permanecem acessíveis após rotação. Serviços inacessíveis ficam bloqueados. A [publicação DEV](docs/DEPLOY.md) é uma operação separada.
