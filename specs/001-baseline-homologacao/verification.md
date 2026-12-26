# Plano de testes e homologação — MB-001

## Matriz de aceitação
| ID | Teste e oráculo | Ambiente | Resultado |
|---|---|---|---|
| MB-001-AC1 | Dado o checkout limpo, quando rodar compile, testes e Rojo, então todos passam e o artefato é produzido; report vinculado à revisão. | CI + shell limpo | Pendente |
| MB-001-AC2 | Dado dois clientes, quando A evolui, renomeia e compra, B não muda; input de geração velha não altera o gato novo. | Studio 2 clientes + teste remoto | Pendente |
| MB-001-AC3 | Dado estágio choose salvo, quando reconectar, as mesmas opções reaparecem e somente uma escolha é aceita. | DataStore real em experiência restrita | Pendente |
| MB-001-AC4 | Dado falha de leitura, versão desconhecida ou conflito, quando carregar/gravar, então não cria nem sobrescreve perfil indevidamente. | Testes de Save com falhas + DataStore real | Pendente |
| MB-001-AC5 | Dado nome hostil ou filtro indisponível, nenhum texto não filtrado é exibido em publicado. | Experiência restrita / filtro Roblox | Pendente |
| MB-001-AC6 | Dado dispositivo mobile, toda ação principal é alcançável sem cortes, incluindo teclado e escolha. | Android/iOS real + Studio | Pendente |
| MB-001-AC7 | Dado ambiente de teste privado, shutdown e retomada demonstram persistência real; evidência indisponível resulta BLOCKED, não PASS. | Experiência restrita / shutdown e rejoin | Pendente |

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
- 0 falhas nos invariantes e regressões; 100% gates críticos com evidência; cobertura de cenários, não meta arbitrária de coverage.

## Registro por cenário
```yaml
spec: MB-001
criterion: MB-001-AC1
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
