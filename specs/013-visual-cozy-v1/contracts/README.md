# Contratos — MB-013
Interfaces propostas (nomes ajustáveis ao código real):
- Catalog.resolve(key, variant?): ImageDescriptor | Fallback; chave allowlist, Asset ID conhecido e retângulo validado; sem IDs enviados por cliente ou URLs externas. Permissões/moderação verificadas fora do runtime e carregamento validado no cliente.
- Presenter.render(snapshot, preferences) é idempotente e apenas visual; fallback 3D quando carregamento falha/timeout. Troca de renderer não reenvia comandos.
- Presenter.onCareIntent(actionKey) reusa entrada autorizada de HUD/Room; valida disponibilidade, evita disparo duplo de botão/hotspot. Servidor decide resultado. Presenter.onConfirmedResult(result) aciona animação sem mutar saldo/XP.
- BOOM/choose segue contrato MB-005 e geração confirmada; cleanup de conexões e instâncias na troca de geração/screen. Redução de motion preserva feedback.
- Publish/import: verificar procedimento oficial vigente e permissão do proprietário; nunca inserir segredos ou dados pessoais no catálogo. Registrar Asset IDs reais, fonte, status e evidência de acesso DEV; fallback não equivale a aprovação da arte renderizada.
