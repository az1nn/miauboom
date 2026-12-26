# Plano de testes e homologação — MB-002

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-002-AC1 | Quando ação é aceita uma vez, evento de cuidado é emitido uma vez; rejeição não aumenta progresso medido. | Unidade + servidor | Pendente |
| MB-002-AC2 | Quando receber payload inválido ou evento repetido, sanitização/desduplicação impede campos livres e duplicação do funil. | Unidade/integração adversarial | Pendente |
| MB-002-AC3 | Quando serviço analítico falha, ações e save continuam normalmente. | Mock de falha + integração | Pendente |
| MB-002-AC4 | Quando simular 3 jornadas (completa, abandono, reconexão), relatórios e denominadores refletem os resultados sem confundir jogador e sessão. | Jornadas em Studio + Creator Analytics real | Pendente |
| MB-002-AC5 | Quando ferramenta auditada, nenhum campo sensível ou texto livre aparece. | Auditoria de schema/payload | Pendente |
| MB-002-AC6 | Quando não houver amostra/coorte suficiente, dashboard não declara melhoria ou causalidade. | Revisão de relatório / Creator Analytics | Pendente |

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
- Tempo até primeiro cuidado; first-play bounce; BOOM e heir conversion; D1/D7; erro de save; performance mobile; nenhum dado sensível nos eventos.

## Registro por cenário
```yaml
spec: MB-002
criterion: MB-002-AC1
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
