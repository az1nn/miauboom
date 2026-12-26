# Plano de testes e homologação — MB-012

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-012-AC1 | Release candidato identificado contém artefato reproduzível e evidência de todas specs obrigatórias; nenhum P0 FAIL/BLOCKED. | CI + manifesto | Pendente |
| MB-012-AC2 | Jornada crítica passa em desktop/mobile e DataStore real, incluindo reconexão e choose; ferramentas teste não usam dados de produção. | Desktop/mobile e DataStore real | Pendente |
| MB-012-AC3 | 2+ clientes provam isolamento e social quando habilitado; premium habilitado somente após gate MB-011. | Multi-client / fluxo de compras se ativo | Pendente |
| MB-012-AC4 | Performance mede dispositivo alvo e limites aprovados; regressões críticas bloqueiam promoção. | Mobile real + perfil de desempenho | Pendente |
| MB-012-AC5 | Kill switch e rollback exercitados sem perda de ownership ou corrupção de schema; incompatibilidade gera bloqueio explícito. | Teste de rollback/recovery | Pendente |
| MB-012-AC6 | Assets, thumbnails, textos, segurança e classificação revisados; conteúdo apresentado existe no build. | Revisão humana de assets, segurança e texto | Pendente |
| MB-012-AC7 | Analytics mostra origem e funil por versão, amostras e N/A, sem dados sensíveis; plano de observação e resposta definido. | Creator Analytics / relatório | Pendente |
| MB-012-AC8 | Sem autorização explícita do proprietário, publicação permanece privada; relatório GO/NO-GO versionado. | Revisão GO/NO-GO | Pendente |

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
3. Sincronizar por Rojo e executar em Roblox Studio/cliente Roblox: jornada de cuidado e escolha da cena MB-014, desktop/mobile em retrato/paisagem e teste de dois clientes quando aplicável. Simulações de viewport não substituem dispositivo real. Registrar evidências visual/de entrada de MB-013/014 antes de promover, separadas do gate local.
4. Para critérios envolvendo Save/DataStore/filtragem/recibos ou co-play real, usar experiência privada isolada e serviços Roblox oficiais. Sem acesso = BLOCKED, não simular PASS.
5. Guardar saída dos testes, digest do build, configuração usada, screenshots/vídeos quando consentidos sem PII e relatório de cenários. Registrar números observados e comparação contra baseline, não dados fabricados.

## Regressões obrigatórias compartilhadas
- Um gato ativo por família; uma escolha válida por BOOM; saldo nunca negativo; bounds XP/stats/needs; nenhuma recompensa para comandos inválidos.
- Ação de geração antiga não altera nova geração; replay não duplica compra/seleção; perfil de outro jogador não é alterado.
- Reconexão restaura fase e dados; falha de save/read não cria perfil em branco nem sobrescreve silenciosamente.
- Offline não pune; todo recurso pago (quando habilitado) é cosmético e nenhuma função central exige compra.
- Verificar edge cases: valores ausentes/não finitos, índices desconhecidos, rate-limit, conexões concorrentes, incapacidade de serviço, migração e flags off.

## Indicadores/evidência
- PTR, bounce, D1/D7, first BOOM, co-play, performance, save/receipt errors; metas após baseline e sem práticas coercivas.

## Registro por cenário
```yaml
spec: MB-012
criterion: MB-012-AC1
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
