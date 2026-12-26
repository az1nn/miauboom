# Plano — MB-013
## Estratégia
ART é dono da referência; SCENE da composição e toque; ARCH dos contratos, importação, fallback e desempenho; DESIGN preserva regras de cuidado; INSPECTOR comprova runtime; SIGA mantém claims e handoff.
1. Inventário do pacote e contrato de imagem; caracterizar Room/Hud e gravar baseline. Identificar versões e permissões Roblox antes de importar.
2. Criar catálogo de recursos semânticos com IDs reais somente após autorização e validação; recortes podem usar atlas (ImageRectOffset/Size) ou PNG individual conforme ensaio. Preservar fontes e escolher menor custo de carregamento com medição; registrar decisão.
3. Integrar apresentação em src/client (candidatos CozyCatalog, CozyPresenter) e somente módulos necessários de Room/Hud; manter ViewportFrame/WorldModel/3D como fallback, compor quarto e personagem via camadas UI evitando cliques interceptados. Atualizar Rojo apenas para fontes/módulos necessários; arquivo PNG no Git não significa importação.
4. Reusar callbacks/contrato de cuidados e snapshot já existentes; sincronizar pose, crescimento e animação com estado confirmado. Testar uma ação por gesto no alvo único da cena e isolamento de sobreposição/choose conforme MB-014.
5. Garantir resize, safe area, feedback textual, contraste e reduced motion. Preload com prazo limitado, placeholders e cleanup. Instrumentar métricas agregadas locais sem PII.
6. Executar compile/test/build e validar em Studio e cliente DEV autorizado (Android retrato/paisagem, teclado, BOOM/rejoin); comparar com revisão 4. Publicação via /deploy somente quando expressamente autorizada.
## Coordenação
M1 P0 transversal: T01–T03 podem começar imediatamente, T05–T09 podem avançar com placeholders/fallback durante moderação. Não conflitar claims de MB-003/005/006 sobre Room/Hud; integrar serialmente enquanto compartilharem recursos. MB-009/010 devem consumir catálogo e adaptar composição à vila física, não reutilizar quarto privado como substituto do mundo compartilhado.
## Gate
AC1–AC10 rastreados por SHA/build e evidência, ART aceita visual real, INSPECTOR comprova interação. Falhas registradas; homologação indisponível não paralisa desenvolvimento seguro. Promoção requer gates e autorização específica. Rollback alterna renderer para 3D sem apagar estado.
