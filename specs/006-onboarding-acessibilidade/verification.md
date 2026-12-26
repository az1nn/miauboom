# Plano de testes e homologação — MB-006

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-006-AC1 | Jogador novo completa primeiro cuidado sem navegar a loja/atributos; playtest observa tempo e instrução necessária. | Playtest mobile e desktop | Pendente |
| MB-006-AC2 | Pular e reabrir tutorial não perde progresso nem bloqueia comandos. | Studio | Pendente |
| MB-006-AC3 | Reconexão durante choose/FTUE exibe dica correta; sem segunda recompensa. | DataStore restrito + Studio | Pendente |
| MB-006-AC4 | Alvos essenciais da cena e contextos acessíveis em retrato/paisagem, inclusive teclado de renomear, com contraste, rótulos, toque e foco/ativação. | Mobile real + teclado | Pendente |
| MB-006-AC5 | Motion/som desligados preservam feedback necessário e resultados do domínio. | Studio/mobile + preferências | Pendente |
| MB-006-AC6 | Funil corresponde à sequência real e nenhum passo exige Robux, convite ou chat. | Creator Analytics real + revisão | Pendente |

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
- Abandono <60s/61–180s, time-to-first-care, compreensão independente e taxa BOOM/seleção; metas após baseline.

## Registro por cenário
```yaml
spec: MB-006
criterion: MB-006-AC1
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
