# Plano de testes e homologação — MB-007

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-007-AC1 | Migração de stats antigos mantém valores e habilidades, novos stats começam em 1; migrate(migrate(x)) não muda resultado. | Fixture migração | Pendente |
| MB-007-AC2 | Alocar pontos respeita saldo e cap 10; repetir requestId não debita duas vezes. | Unidade + remotes | Pendente |
| MB-007-AC3 | Todas combinações representativas de atributos, itens, personalidades e skills respeitam caps, energia e satisfação. | Unidade/property/pairwise | Pendente |
| MB-007-AC4 | Unlock ocorre uma vez mediante condição, apresenta efeito claro; cliente inválido não libera skill. | Unidade + integração adversarial | Pendente |
| MB-007-AC5 | Pontos não usados seguem política ADR explicitada e testada ao BOOM, sem sumir silenciosamente; itens previamente comprados não reaplicam bônus. | Domínio + save | Pendente |
| MB-007-AC6 | Nenhum perfil torna cuidados essenciais inacessíveis; teste de 50 gerações e economia não quebra. | Simulação 50 gerações | Pendente |
| MB-007-AC7 | Novos atributos e habilidades aparecem com descrições localizadas e exemplos. | Studio e revisão de i18n | Pendente |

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
- Uso de diferentes builds, clareza de escolha e efeitos; nenhum crescimento/economia fora dos caps; ausência de build dominante universal.

## Registro por cenário
```yaml
spec: MB-007
criterion: MB-007-AC1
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
