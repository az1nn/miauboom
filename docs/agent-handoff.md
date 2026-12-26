# Protocolo de implementação para agentes
**START → RECONCILE → CLASSIFY → EXECUTE → VERIFY → HANDOFF**

1. Obter status Git real, branch, SHA, working tree, claims ativos e dependências. Em ausência de Git, identificar digest e pasta canônica; não presumir conexão.
2. Classificar: RESUME (há tarefa incompleta), WATCH (frente aguardando resultado), ADVANCE (próxima spec elegível). Real state > handoff > memória > chat.
3. Ler README global, arquitetura, spec/plan/tasks/contracts/model/verification da feature e ADRs vigentes. Se constituição existente divergir, registrar conflito, isolar a parte afetada e continuar tarefas compatíveis.
4. Claim explícito por spec/task com dono, branch e arquivos; não executar trabalho simultâneo sobre dados/save/Rules sem coordenação.
5. Implementar menor slice com testes e atualização de documentação. Preservar ids, regressões e segurança. Se AC conflitante, ADR antes de implementação.
6. Verificar por revisão exata: compile, testes, build; executar Studio/serviço real exigido. Não confundir screenshot, teste simulado e homologação.
7. Handoff: estado, SHA, tarefas concluídas (evidência), pendentes, falhas, ADRs e próximos passos. Não marcar concluído se não houver evidência.
8. PR/review segue política do dono. PRs ordinários mergeáveis podem ser integrados sem nova aprovação conforme política SIGA local; não publicar automaticamente. Não interromper o desenvolvimento global por CI/review/homologação pendentes.

## Prompt reutilizável
```text
Continue o Miau Boom em SDD. Reconciliar estado real antes de alterar.
Leia SPECKIT.md e docs/architecture.md, roadmap.md, decisions.md e a pasta da próxima spec elegível.
Reconcile predecessores e registre SHA/digest, claims e critérios. Dependência técnica é obrigatória, homologação pendente não impede progresso.
Resolva ADRs bloqueantes (peça aprovação se houver mudança material de produto).
Execute somente tarefas pendentes autorizadas, preserve invariantes, teste por critério e registre evidência.
Não declare PASS de Studio/DataStore/Roblox publicado sem ambiente real.
Integre PRs ordinários conforme política SIGA; não publique automaticamente. Ao terminar, atualize tasks.md e handoff.md e informe bloqueios/next.
```
