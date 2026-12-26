# Modelo — MB-014

| Dado | Origem | Duração e autoridade |
|---|---|---|
| Fase do gato, geração, necessidades, elegibilidade, inventário e opções de BOOM | Snapshot existente do jogador | Servidor; preserva as regras, o esquema e o isolamento existentes. |
| `boomId`, `optionId` e traços/habilidade | Opções da geração em `choose` | Servidor; não inferir raridade, traços ou geração da arte ou da ordem dos modelos. |
| Tamanho do quarto, tamanho do alvo e ancoragens | Área segura disponível, aspecto do quarto e mapa do renderer | Cliente; recomputar no resize. Seis pares normalizados no mapa por renderer. |
| Arte resolvida e fallback | Catálogo Cozy e estado de disponibilidade | Cliente; estado transitório. IDs ausentes/lentos não entram no perfil. |
| Contexto aberto, foco, prévia e mensagem breve | Intentos de UI locais | Cliente; sem moeda/XP, sem persistência nova. Prévia vale somente para o BOOM e as opções vigentes. |
| Comando pendente, revisão e ressincronização | `ClientSession` e resposta do servidor | Sessão; atualização de domínio somente pela fronteira já existente. |
| Preferências e gates | Caminho preexistente de preferências e configuração do jogo | Não ampliar flags, autorizações ou coleta de dados. |

Nenhuma migração de perfil, novo remoto, schema de save ou backend. Retirar o Playground não remove dados Roblox nem exige conversão.
