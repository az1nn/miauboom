# Plano — MB-014

## Estratégia
1. Manter `Room` e os renderers Cozy de MB-013. Aplicar uma única cena no `Hud.client`, com quarto em proporção fixa e cálculo de layout por `Care` dentro da área segura. Sem coluna reservada: as ancoragens de `CozyCatalog` definem os alvos sobre a cena em ambos os renderers.
2. Centralizar ativação e foco em `HudWidgets`. Reusar retângulos e imagens do atlas; projetar alvos distinguíveis, com texto breve em contexto e forma legível somente onde não houver asset. Mostrar limpeza apenas se pertinente; usar o gato para carinho.
3. Oferecer um ícone de contexto e usar `HudPages` para as funções secundárias já existentes. Conservar gates, preferências e validações. Isolar entrada entre cena, modal e fase choose; abrir/fechar contexto não envia uma intenção de cuidado.
4. Apresentar dois filhotes 3D e prévia legível na mesma cena de escolha. Vincular a seleção aos IDs já autorizados no snapshot; restaurar a escolha após sync/rejoin sem persistir o destaque local. `ClientSession` mantém o caminho de comando e confirmação; não criar um remoto paralelo nem mudar servidor ou schema para apresentação.
5. Retirar a implementação e os caminhos ativos do Playground web. Manter `default.project.json`/Rojo e as verificações Luau/Python do projeto; não editar `.rbxlx` gerado manualmente. A existência anterior do Playground é histórica, não parte do fluxo suportado.
6. Verificar layout puro, catálogo e regras em CLI; compilar e construir por Rojo com `tools/verify.py`. Registrar Studio/Roblox real separadamente, conforme [verificação](verification.md).

## Dependências e rollback
Usar as regras de cuidado (MB-003), escolha (MB-005), acessibilidade/FTUE (MB-006) e catálogo/fallback (MB-013) existentes. A falta de IDs autorizados ou dispositivo não impede desenvolvimento local com fallback 3D. Reverter o renderer ilustrado para 3D não modifica estado nem reintroduz o Playground. Para defeito fora do renderer, reverter a mudança de apresentação preservando protocolos, dados e flags.

## Gate
Verificação local obrigatória para integração; Studio/mobile e assets autorizados são evidências reais pendentes quando inacessíveis, não bloqueiam desenvolvimento local e não são substituíveis por captura de navegador, testes offline ou build Rojo. A promoção segue MB-012 e autorização expressa.
