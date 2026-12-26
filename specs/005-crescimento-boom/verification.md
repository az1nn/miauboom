# Plano de testes e homologação — MB-005

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-005-AC1 | XP 29→30, 59→60, 89→90, 119→120 e cruzamentos múltiplos geram fases corretas sem exceder maxXp. | Unidade de fronteiras | Pendente |
| MB-005-AC2 | Ao atingir limite, uma única transição choose ocorre e alternativas são estáveis após reconexão. | Save/integração real | Pendente |
| MB-005-AC3 | Replay/conflito entre clientes não concede segunda herança nem duplica moedas; decisão consistente após save. | Servidor 2 clientes + DataStore real | Pendente |
| MB-005-AC4 | BOOM muda visual, revela dois filhotes selecionáveis em cena com diferenças legíveis antes de confirmar e permite pular/reduzir o movimento com a mesma recompensa. | Studio/mobile motion reduzido | Pendente |
| MB-005-AC5 | Cat scale usa config única e cabe no diorama em retrato/paisagem; sem dano a avatars ou perda de decoração. | Studio/mobile e regressão de domínio | Pendente |
| MB-005-AC6 | Gato existente em choose v1 migra sem alteração de opções; legado preservado. | Fixture de migração v1 + persistência | Pendente |
| MB-005-AC7 | Playtest mede duração até BOOM e registra ajuste com base em experiência, não tempo de retenção forçado. | Playtest real com métricas | Pendente |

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
- Tempo até estágio/BOOM; taxa de conclusão e escolha; zero duplicação em testes; qualidade visual avaliada em mobile.

## Registro por cenário
```yaml
spec: MB-005
criterion: MB-005-AC1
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
