# Plano de testes e homologação — MB-011

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-011-AC1 | Gratuito realiza cuidados, BOOM, herança, álbum e funcionalidades sociais equivalentes sem Robux. | Regressão gratuita E2E | Pendente |
| MB-011-AC2 | Compra válida concede exatamente o item anunciado; preço e confirmação vêm de fluxo nativo, sem timer ou pressão. | Experiência restrita, fluxo oficial | Pendente |
| MB-011-AC3 | Recibo duplicado/ordem invertida/reconnect não duplica grant; erro de save não confirma recibo indevidamente. | Testes de falha + receipt oficial em mundo restrito | Pendente |
| MB-011-AC4 | Evento de cliente ou productId desconhecido não concede item; indisponibilidade não revoga ownership previamente confirmado. | Integração adversarial + entitlement real | Pendente |
| MB-011-AC5 | Cosmético equipado não altera nenhum atributo/recompensa, com comparação de snapshots. | Unidade comparação de snapshots | Pendente |
| MB-011-AC6 | Flag off oculta prompts novos e preserva ownership existente; suporte consegue reconciliar falha sem cobrança dupla. | Flag OFF + rejoin real | Pendente |
| MB-011-AC7 | Revisão das políticas, testes de entitlement/recibo no universo de teste e autorização explícita registrados antes de ativar. | Revisão de políticas e evidência oficial | Pendente |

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
- 0 grants duplicados/perdidos nos testes de falha; 0 vantagem paga; compra/reconciliação e satisfação voluntária; não otimizar por gastos infantis.

## Registro por cenário
```yaml
spec: MB-011
criterion: MB-011-AC1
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
