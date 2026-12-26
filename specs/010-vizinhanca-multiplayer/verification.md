# Plano de testes e homologação — MB-010

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-010-AC1 | Visitante autorizado vê somente projeção permitida; não autorizado ou bloqueado recebe erro genérico. | 2 clientes + moderação restrita | Pendente |
| MB-010-AC2 | Visitante forja care, buy, place ou pick para anfitrião: nenhum estado alheio muda. | 2 clientes / remotes adversariais | Pendente |
| MB-010-AC3 | Revogar permissão/leave/disconnect encerra acesso e retorna casa solo sem perda/duplicação. | 2+ clientes + rejoin de experiência privada | Pendente |
| MB-010-AC4 | BOOM visual observado não afeta outros pets, casas, avatars ou moedas. | Studio multi-client | Pendente |
| MB-010-AC5 | Dois clientes completam atividade cooperativa; cada recompensa é única e limitada; replay não recompensa. | Servidor multi-client + replay | Pendente |
| MB-010-AC6 | Auditoria mostra ausência de conteúdo livre e dados privados; controles nativos moderados testados em experiência privada. | Revisão de segurança + teste privado | Pendente |
| MB-010-AC7 | Teste com cap alvo inicial proposto de 8 jogadores e mobile mede CPU/memória/latência, e fallback solo funciona sob erro. | Studio 2/4/8 e mobile real | Pendente |
| MB-010-AC8 | Nenhuma ação de gameplay é condicionada à presença de amigo, mensagem ou convite. | Auditoria de fluxo + playtest solo | Pendente |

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
- Visitas voluntárias concluídas e co-play agregado; 0 vazamentos/mutações cruzadas; desempenho e desconexão sob carga.

## Registro por cenário
```yaml
spec: MB-010
criterion: MB-010-AC1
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
