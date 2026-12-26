# Plano de testes e homologação — MB-009

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-009-AC1 | Compra suficiente debita uma vez e exibe item; saldo insuficiente, item já owned, preço adulterado ou replay não debitam. | Unidade + integração adversarial | Pendente |
| MB-009-AC2 | Só item pertencente e slot permitido pode ser equipado; conflito de layout provoca reconciliação. | Unidade + servidor, 2 clientes | Pendente |
| MB-009-AC3 | BOOM/reconexão preservam moedas, inventário e disposição; gato novo usa objetos. | DataStore real + Studio | Pendente |
| MB-009-AC4 | Migração de owned legado mostra itens correspondentes e conserva efeitos sem duplicá-los. | Fixture migration | Pendente |
| MB-009-AC5 | Move/redecora no mobile e preview cancelada não altera persistência; layout inválido não bloqueia controles. | Mobile real | Pendente |
| MB-009-AC6 | Catálogo sem asset apresenta placeholder seguro; item comprado não é perdido. | Studio fallback | Pendente |
| MB-009-AC7 | Testes comprovam integridade de compra concorrente e restore de perfil em DataStore de teste. | DataStore restrito / falha e concorrência | Pendente |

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
- Uso de itens colocados, compras gratuitas bem-sucedidas, customização concluída, zero negativo/duplicação e memória mobile.

## Registro por cenário
```yaml
spec: MB-009
criterion: MB-009-AC1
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
