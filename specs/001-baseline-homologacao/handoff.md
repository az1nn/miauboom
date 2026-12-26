# CAVEMAN HANDOFF v1 — MB-001

APP: Miau Boom
WORKSTREAM: Spec Kit / M0 — baseline e homologação
STATE: PARTIAL
MODE: RESUME
CANONICAL SOURCE: az1nn/miauboom, master; PR #2 integrado
EXECUTION_ID: siga-mb001-20261226-ci
CLAIM: MB-001-T01/T04, workflow/check.yml e este handoff; encerrada após registro, sem claim ativo.
CURRENT VERSION / HEAD: master 3f7d64f8ba47759dd4fe0f20b2971d7df03bfa2f; revisão DEV 4 permanece no SHA bde8e057dae7da88b35e97e22190980f812691aa
BASE: PR #2 integrado em 1cc270288e57de22ed48ae8e114f9e501a6278c7; #5 integrado em 3f7d64f8ba47759dd4fe0f20b2971d7df03bfa2f.
BRANCH / ENV: master; Roblox DEV Place 90294768711605
PR / MR / TASK: #2; T01/T04 iniciadas, não concluídas
SPEC / ADR: MB-001; D01 pendente; G1–G8 aprovadas em docs/decisions.md (HEAD anterior 9cca6a42).

DONE:
- PRs #1/#2/#3/#4/#5 integrados. Cozy V1 adaptado ao diorama; atlas fora do build Rojo, não afirmar uso de PNG no cliente.
- Workflow corrigido na branch #2, commit e4d31b7ac33237e251255f5ff51134ca6bd8b0be: python3 tools/check_specs.py e luau tests/care.luau passam a integrar o CI. Sem alteração de runtime ou publicação.

VERIFY:
- [Master CI #17](https://github.com/az1nn/miauboom/actions/runs/51872178399), SHA master acima: verify PASS (compilação, 50 gerações, herança, Save em memória e Rojo); publish skipped.
- [Deploy DEV #18](https://github.com/az1nn/miauboom/actions/runs/51872331803), mesmo SHA: verify e publish PASS; log de publish confirma revisão Roblox 4. Não confundir teste do publicador com publicação.
- [CI PR #2 #20](https://github.com/az1nn/miauboom/actions/runs/51962062238) PASS anterior à alteração de workflow; CI final do PR #2 #24 PASS no HEAD 0f8c4f02; [evidência](https://github.com/az1nn/miauboom/actions/runs/51962489888).
- AC1: CI anterior comprovado, conferir regressão atual; clone local falhou por cadeia TLS. AC2–AC7 não homologadas; Save em memória não comprova DataStore real.

GATES:
- PR #2 integrado; constituição candidata permanece não ratificada. Política SIGA local autoriza merges ordinários sem novas aprovações.
- G1–G8 aprovadas prevalecem; MB-010 FR01/FR04 e AC2 ainda conflitam com vila física e cuidado comunitário aberto. Alinhar MB-005/009/010/011, contratos, testes e roadmap antes de respectivas implementações. Não definir recompensas, cap, antiabuso ou atomicidade entre perfis sem decisão.
- Gate de skills e telemetria adicionados no PR #5; execução #35 in_progress na última consulta.
- M0 não homologado; desenvolvimento de M1 já iniciado sob a política contínua aprovada. Nenhuma tarefa marcada concluída sem evidência.

BLOCKERS:
- Studio/mobile, dois clientes, filtro, DataStore real e shutdown (AC2–AC7). Usuário pode validar revisão 4 em DEV.
- Clone local indisponível por TLS; não desabilitar verificação de certificados.
- CI novo a conferir.

INVARIANTS:
Servidor autoritativo, um gato ativo, offline sem punição, moedas legítimas, Robux somente cosméticos, cuidado comunitário até 95% e BOOM somente pelo dono. Sem deploy implícito ou PII.

NEXT:
1. Registrar resultados de CI por revisão e tratar falhas como correções rastreáveis.
2. Atualizar matriz MB-001 com real evidence; executar cenários DEV/Studio. Manter M0 como homologação pendente, sem bloquear desenvolvimento.
3. Alinhar documentos G1–G8 afetados. MB-002 já iniciada; continuar implementação segura em ordem técnica, sem esperar homologação M0.

VERIFY-FIRST:
Reconsultar HEAD master/PR #2, diffs, claims, workflows, logs e revisão Roblox. Não repetir deploy #18.
