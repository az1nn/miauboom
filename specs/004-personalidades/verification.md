# Plano de testes e homologação — MB-004

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-004-AC1 | Cada uma das cinco personalidades apresenta pelo menos duas reações visuais distinguíveis e uma preferência comunicada por ícone/texto. | Studio/playtest de 5 perfis | Pendente |
| MB-004-AC2 | Cuidado essencial continua elegível para qualquer personalidade sob as mesmas pré-condições. | Unidade matriz de elegibilidade | Pendente |
| MB-004-AC3 | Reconnect e migração preservam a personalidade; id desconhecido não gera reroll. | Unidade migração + rejoin | Pendente |
| MB-004-AC4 | Interrupção de idle por cuidado ou BOOM não duplica animação nem afeta recompensas. | Studio animações + servidor | Pendente |
| MB-004-AC5 | Bagunceiro não altera inventário; cliente fraudado não aumenta moedas nem XP. | Integração adversarial + Studio | Pendente |
| MB-004-AC6 | Simulação de cada perfil mantém modificadores dentro dos limites e nenhum domina todos os cuidados. | Simulação de efeitos no Luau | Pendente |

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
- Reconhecimento da personalidade em playtest; variedade de interações; efeitos dentro de limites; ausência de vantagem dominante.

## Registro por cenário
```yaml
spec: MB-004
criterion: MB-004-AC1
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
