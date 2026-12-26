# Verificação — MB-013
| Critério | Oráculo | Ambiente | Estado |
|---|---|---|---|
| MB-013-AC1 | Inventário confere 15 PNGs, integridade dos originais, mapa de 12 recortes e paleta do pacote; nenhuma fonte externa ou asset ausente sem registro. | Git/CI | NOT_RUN |
| MB-013-AC2 | Registro contém IDs reais de cada arquivo usado, status de moderação/permissão e evidência de carregamento na experiência autorizada; IDs fictícios nunca aprovam critério. | Creator Dashboard + DEV autorizado | NOT_RUN |
| MB-013-AC3 | Capturas de cliente real mostram o quarto do pacote, sem mundo inicial exposto, com áreas de cuidado tocáveis em ambas orientações. | Cliente Roblox real | NOT_RUN |
| MB-013-AC4 | Capturas demonstram três variantes e poses autorizadas; sem recortes errados, estiramento ou pose de pelagem incorreta. | Cliente Roblox real | NOT_RUN |
| MB-013-AC5 | Seis ícones do pacote correspondem aos alvos da cena e aparecem conforme a pertinência; carinho pelo gato e estados legíveis sem depender de cor ou duplicar controles. | Cliente Roblox real | NOT_RUN |
| MB-013-AC6 | Toque/mouse e foco/ativação do mesmo alvo demonstram ação equivalente, feedback aceito/rejeitado, ausência de duplo envio/recompensa e bloqueio de cuidado em choose; testes de regras preservados. | Luau + Studio/DEV | NOT_RUN |
| MB-013-AC7 | Jornada estágio→BOOM→escolha→nova geração e reconnect preserva regras e mostra animações/alternativa de movimento reduzido sem bloquear controle. | Studio + DEV/rejoin | NOT_RUN |
| MB-013-AC8 | Android real retrato/paisagem e teclado: zero controles essenciais inacessíveis, conteúdo sem cortes críticos e toque legível; registrar resolução, revisão e captura. | Android real | NOT_RUN |
| MB-013-AC9 | Asset indisponível/timeout/ID inválido usa fallback utilizável; gameplay segue, sem vazamento de instâncias ou log spam; reversão da apresentação preserva save. | Teste de falha + Studio/DEV | NOT_RUN |
| MB-013-AC10 | Relatório compara build e baseline em dispositivo real (FPS/frame time/memória/carregamento), inclui aprovação ART e evidência INSPECTOR; limites finais D13 documentados antes de promover. | Android real + análise ART/INSPECTOR | NOT_RUN |
## Procedimento
1. Conferir inventário e hashes, recortes e permissão real; rodar `python3 tools/check_specs.py`, compile Luau, testes existentes e novos, build Rojo conforme workflow exato.
2. Exercitar input no mesmo alvo da cena via toque, mouse e foco; ação inválida, assets ausentes, latência, troca de fase, escolha e retorno; comparar regras/saldo/XP antes/depois.
3. Em Android real: retrato/paisagem, teclado de nome, seis cuidados e carinho, gato gigante, BOOM, duas escolhas e reconexão. Capturar pacote renderizado, resolução, dispositivo, SHA e revisão DEV; não usar preview HTML como evidência Roblox.
4. Medir baseline DEV 4 e candidato no mesmo aparelho/cenário; registrar FPS/frame time/memória/load time, limites acordados em D13 e impacto no toque. Revisar ART e INSPECTOR. Aceite de pacote != aceite de runtime.
5. Sem acesso a cliente ou importação = BLOCKED; não marcar PASS fictício. Registrar FAIL/NOT_RUN, evidência e próximo passo.
