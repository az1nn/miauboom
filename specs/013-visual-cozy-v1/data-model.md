# Modelo — MB-013
Dados client-only candidatos, **sem migração DataStore**.
- CozyAssetManifest {version, key, sourcePath, sourceHash, width, height, assetId?, atlasRect?, moderationStatus, fallbackKey, provenance}. IDs e status definidos apenas por processo de importação; validar retângulo dentro do atlas.
- CozyViewState {generation, phase, growthStage, variantKey, poseKey, pendingAction?, assetLoadState, reducedMotion}. Derivado de snapshots e preferências existentes; não vira autoridade de XP, moeda ou genética.
- Catalog keys: room; cat.laranja/cinza/creme; pose.sono/salto/feliz (laranja); care.comida/agua/brincar/dormir/xixi/coco. Carinho usa o alvo do próprio gato em ambos renderers, sem inventar PNG ou controle paralelo.
- Medidas por build/dispositivo (FPS/frame time/memória/load time e falhas), sem PII. Sem alterar contrato de rede/persistência; se MB-008 introduzir pelagens, mapear traits legitimados a chaves estáveis.
