# Plano de testes e homologação — MB-008

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-008-AC1 | Geração de opções é determinística para o mesmo boomId/seed/catalogVersion; reconectar mostra as mesmas duas. | Unidade deterministic seed + rejoin | Pendente |
| MB-008-AC2 | As opções são válidas e comparáveis; traits e assets compatíveis, stats no cap e benefícios conhecidos antes de selecionar. | Unidade catálogo + HUD | Pendente |
| MB-008-AC3 | Dois picks concorrentes/replay resultam em uma única geração, predecessor registrado uma vez e um único gato ativo. | Servidor concorrente + DataStore real | Pendente |
| MB-008-AC4 | Álbum mostra predecessor, escolhido e não escolhido como memória; histórico v1 ausente não é fabricado. | Studio/álbum + fixture | Pendente |
| MB-008-AC5 | Objetivos liberam traits previstos gratuitamente, sem compra nem reroll pago. | Unidade objetivos + playtest | Pendente |
| MB-008-AC6 | Teste de 1000 gerações e snapshot serializado respeita orçamento/política de tamanho, consulta paginada e compactação coerente. | Stress Luau + tamanho serializado | Pendente |
| MB-008-AC7 | Migração de choose legado mantém as alternativas observadas; falha de persistência não apaga história nem concede herança dupla. | Fixture choose v1 + DataStore real | Pendente |
| MB-008-AC8 | Troca de versão de catálogo não muda opções de BOOM já materializadas; traits descontinuados têm fallback visual documentado. | Unidade catálogo e integração | Pendente |

## Como executar
1. Identificar SHA/digest e toolchain real, instalar ferramentas de forma reproduzível conforme baseline e CI; conferir atualizações oficiais se necessário.
2. Na raiz canônica Roblox (não nesta pasta documental), executar:
   ```sh
   luau-compile --null src/*/*.luau
   luau tests/progress.luau
   luau tests/save.luau
   rojo build -o MiauBoom.rbxlx
   ```
   Executar também todos novos testes adicionados por esta spec e pelas dependências; atualizar workflow e comando de descoberta se surgirem subpastas. Os comandos acima são referência v0.1, não garantia de existência em outras revisões.
3. Em Roblox Studio: Play, desktop/mobile em retrato/paisagem e teste de dois clientes quando aplicável. Simulações de viewport não substituem dispositivo real.
4. Para critérios envolvendo Save/DataStore/filtragem/recibos ou co-play real, usar experiência privada isolada e serviços Roblox oficiais. Sem acesso = BLOCKED, não simular PASS.
5. Guardar saída dos testes, digest do build, configuração usada, screenshots/vídeos quando consentidos sem PII e relatório de cenários. Registrar números observados e comparação contra baseline, não dados fabricados.

## Regressões obrigatórias compartilhadas
- Um gato ativo por família; uma escolha válida por BOOM; saldo nunca negativo; bounds XP/stats/needs; nenhuma recompensa para comandos inválidos.
- Ação de geração antiga não altera nova geração; replay não duplica compra/seleção; perfil de outro jogador não é alterado.
- Reconexão restaura fase e dados; falha de save/read não cria perfil em branco nem sobrescreve silenciosamente.
- Offline não pune; todo recurso pago (quando habilitado) é cosmético e nenhuma função central exige compra.
- Verificar edge cases: valores ausentes/não finitos, índices desconhecidos, rate-limit, conexões concorrentes, incapacidade de serviço, migração e flags off.

## Indicadores/evidência
- Taxa de escolha, diversidade de traits/objetivos, consultas ao álbum, invariantes em 1000 gerações; feedback qualitativo sobre vínculo.

## Registro por cenário
```yaml
spec: MB-008
criterion: MB-008-AC1
revision: PREENCHER
build_digest: PREENCHER
environment: PREENCHER
preconditions: PREENCHER
steps: []
expected: PREENCHER
observed: PREENCHER
status: NOT_RUN
evidence: []
```
