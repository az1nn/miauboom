# Plano de testes e homologação — MB-003

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-003-AC1 | Tocar pote e usar alternativa acessível executam o mesmo cuidado e geram a mesma recompensa exatamente uma vez. | Studio mobile + domínio | Pendente |
| MB-003-AC2 | Ação inválida/saturada ou duplicada não rende XP/moeda; GUI evita repetição e explica motivo. | Unidade + integração remotes/HUD | Pendente |
| MB-003-AC3 | Configuração com tick correto mantém necessidades em 0..100, e uma saída de 24h não reduz necessidades. | Unidade clock injetado + rejoin real | Pendente |
| MB-003-AC4 | Sem água/comida ou com sujeira, há pistas amigáveis e pelo menos outra ação disponível; nenhum game over. | Studio/playtest | Pendente |
| MB-003-AC5 | Arrastar brinquedo ou toque inicia feedback, energia e recompensa coerentes; o gato não atravessa objetos intencionalmente. | Studio mobile + domínio | Pendente |
| MB-003-AC6 | Variação de cuidados recompensa dentro do cap; spam e replays não geram vantagem. | Unidade property/replay + integração | Pendente |
| MB-003-AC7 | Em retrato/paisagem, redução de movimento e toque único preservam todas as ações. | Mobile real e Studio | Pendente |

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
- Tempo do primeiro cuidado ≤ 60s como hipótese; rejeições por ação, variedade, relato de diversão e nenhuma perda offline.

## Registro por cenário
```yaml
spec: MB-003
criterion: MB-003-AC1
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
