# Protocolo de implementação para agentes
**START → RECONCILE → CLASSIFY → EXECUTE → VERIFY → HANDOFF**

1. Obter status Git real, branch, SHA, working tree, claims ativos e dependências. Em ausência de Git, identificar digest e pasta canônica; não presumir conexão.
2. Classificar: RESUME (há tarefa incompleta), WATCH (depêndencia/gate bloqueado), ADVANCE (próxima spec elegível). Real state > handoff > memória > chat.
3. Ler README global, arquitetura, spec/plan/tasks/contracts/model/verification da feature e ADRs vigentes. Se constituição existente divergir, registrar conflito e parar.
4. Claim explícito por spec/task com dono, branch e arquivos; não executar trabalho simultâneo sobre dados/save/Rules sem coordenação.
5. Implementar menor slice com testes e atualização de documentação. Preservar ids, regressões e segurança. Se AC conflitante, ADR antes de implementação.
6. Verificar por revisão exata: compile, testes, build; executar Studio/serviço real exigido. Não confundir screenshot, teste simulado e homologação.
7. Handoff: estado, SHA, tarefas concluídas (evidência), pendentes, falhas, ADRs e próximos passos. Não marcar concluído se não houver evidência.
8. PR/review segue política do dono. Nenhum merge automático ou publicação pressupostos por este pacote.

## Prompt reutilizável
```text
Continue o Miau Boom em SDD. Reconciliar estado real antes de alterar.
Leia SPECKIT.md e docs/architecture.md, roadmap.md, decisions.md e a pasta da próxima spec elegível.
Valide os predecessores e registre SHA/digest, claims e critérios.
Resolva ADRs bloqueantes (peça aprovação se houver mudança material de produto).
Execute somente tarefas pendentes autorizadas, preserve invariantes, teste por critério e registre evidência.
Não declare PASS de Studio/DataStore/Roblox publicado sem ambiente real.
Não publique nem mergeie automaticamente. Ao terminar, atualize tasks.md e handoff.md e informe bloqueios/next.
```
