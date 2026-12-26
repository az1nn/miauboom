# MB-001 — Baseline, homologação e integridade
**Status:** PROPOSTA SDD · não implementado nem homologado  
**Marco:** M0 · **Dependências:** Nenhuma; é o ponto de entrada.  
**Baseline:** Miau Boom Roblox v0.1, contexto consolidado em 25/12/2026.  
**Fonte de verdade:** código + testes + evidências atuais, não esta proposta isoladamente.

## Objetivo
Estabelecer fonte canônica, build reproduzível e evidências reais do ciclo v0.1 antes de alterar gameplay.

## Escopo
- Reconciliação de código e artefato; CI Luau/Rojo; execução desktop/mobile e dois clientes em Studio; experiência privada para DataStore, filtro e reconexão.
- Formalizar revisão persistente e invariantes, estratégia de migração, testes de falha e segurança de RemoteEvents.

## Fora de escopo
- Novas mecânicas, publicação pública, alteração de economia e monetização.

## Histórias de usuário
### MB-001-US01 — P1

Como jogador, quero retomar meu gato após sair ou desconectar, sem perder a família ou duplicar a escolha.
### MB-001-US02 — P1

Como desenvolvedor, quero executar os mesmos testes a partir de uma revisão identificada e verificar o jogo em Studio.
### MB-001-US03 — P1

Como responsável pelo jogo infantil, quero que cada perfil seja isolado e nomes inadequados não sejam exibidos.

## Requisitos funcionais e invariantes
- **MB-001-FR01:** Identificar o repositório e branch canônicos com evidência; não assumir Git remoto. Registrar SHA ou digest do artefato original e versões de ferramentas (referência Rojo 7.5.1, Luau 0.680).
- **MB-001-FR02:** Preservar os invariantes v0.1: um gato ativo, fase care/choose, XP 0..120, atributos 1..10, uma escolha por BOOM, servidor autoritativo, nenhuma punição offline.
- **MB-001-FR03:** Executar regressão nos testes de 50 gerações, domínio, save e build; auditar CI remoto somente se existir.
- **MB-001-FR04:** Testar desktop, Android/iOS se acessíveis, retrato/paisagem, dois clientes; registrar modelo/dispositivo e resultado, sem simular evidência real.
- **MB-001-FR05:** Homologar DataStore real em universo de teste separado; falha de leitura nunca cria perfil vazio; conflito de revisão não sobrescreve progresso.
- **MB-001-FR06:** Validar schema profundo e recuperação de versão incompatível; decidir com ADR se lease distribuído é necessário antes de mudanças com valor pago, sem confundir token com lock.
- **MB-001-FR07:** Validar rate limit, comandos obsoletos, filtro nativo Roblox e shutdown; nunca expor nomes não filtrados ou dados do perfil de terceiros.

## Requisitos não funcionais
- Preservar autoridade do servidor e isolamento por família; cliente apresenta intenções e resultados confirmados.
- Respeitar dispositivos mobile, feedback claro, privacidade infantil e ausência de punição offline.
- Configurações versionadas, mudanças de schema explícitas, migração idempotente e compatibilidade de leitura definida.
- Responsabilidade de persistência centralizada, rejeições sem mutação indevida, testes determinísticos com clock/RNG injetados quando aplicável.
- Não habilitar funcionalidades novas por padrão em publicação até gate e revisão; não inventar evidências.

## Critérios de aceitação (normativos)
| ID | Cenário e resultado esperado | Estado inicial |
|---|---|---|
| MB-001-AC1 | Dado o checkout limpo, quando rodar compile, testes e Rojo, então todos passam e o artefato é produzido; report vinculado à revisão. | Pendente |
| MB-001-AC2 | Dado dois clientes, quando A evolui, renomeia e compra, B não muda; input de geração velha não altera o gato novo. | Pendente |
| MB-001-AC3 | Dado estágio choose salvo, quando reconectar, as mesmas opções reaparecem e somente uma escolha é aceita. | Pendente |
| MB-001-AC4 | Dado falha de leitura, versão desconhecida ou conflito, quando carregar/gravar, então não cria nem sobrescreve perfil indevidamente. | Pendente |
| MB-001-AC5 | Dado nome hostil ou filtro indisponível, nenhum texto não filtrado é exibido em publicado. | Pendente |
| MB-001-AC6 | Dado dispositivo mobile, toda ação principal é alcançável sem cortes, incluindo teclado e escolha. | Pendente |
| MB-001-AC7 | Dado ambiente de teste privado, shutdown e retomada demonstram persistência real; evidência indisponível resulta BLOCKED, não PASS. | Pendente |

## Indicadores de sucesso
- 0 falhas nos invariantes e regressões; 100% gates críticos com evidência; cobertura de cenários, não meta arbitrária de coverage.

## Riscos e limites
- Sem Studio ou acesso de publicação: bloquear gate real e não promover build.
- DataStore sandbox deve usar namespace isolado; não apontar para dados reais.
- Não editar somente .rbxlx gerado.

## Decisões
Os requisitos são candidatos; itens explicitamente marcados como hipótese, ADR ou proposta precisam ser ratificados e validados antes de implementação definitiva. Ao identificar incompatibilidade com a baseline, registrar decisão e bloquear dependentes, não reinterpretar silenciosamente.

## Artefatos
[Plano](plan.md) · [Tarefas](tasks.md) · [Modelo de dados](data-model.md) · [Contratos](contracts/README.md) · [Testes e homologação](verification.md)

## Rastreabilidade FR → AC (cobertura primária)
| Requisito | Critérios vinculados | Tarefa de verificação | Estado |
|---|---|---|---|
| MB-001-FR01 | MB-001-AC1 | MB-001-T09 | NOT_RUN |
| MB-001-FR02 | MB-001-AC1, MB-001-AC2, MB-001-AC3, MB-001-AC4 | MB-001-T09 | NOT_RUN |
| MB-001-FR03 | MB-001-AC1 | MB-001-T09 | NOT_RUN |
| MB-001-FR04 | MB-001-AC2, MB-001-AC6 | MB-001-T09 | NOT_RUN |
| MB-001-FR05 | MB-001-AC3, MB-001-AC4, MB-001-AC7 | MB-001-T09 | NOT_RUN |
| MB-001-FR06 | MB-001-AC4, MB-001-AC7 | MB-001-T09 | NOT_RUN |
| MB-001-FR07 | MB-001-AC2, MB-001-AC5 | MB-001-T09 | NOT_RUN |
