local Cozy = {}

Cozy.version = 1
Cozy.sourceVersion = "Cozy V1 / Quarto de Sol"
Cozy.files = {
    "quarto.png", "gatos.png", "acoes.png",
    "sprites/sono.png", "sprites/xixi.png", "sprites/salto.png", "sprites/laranja.png",
    "sprites/feliz.png", "sprites/dormir.png", "sprites/comida.png", "sprites/creme.png",
    "sprites/coco.png", "sprites/cinza.png", "sprites/brincar.png", "sprites/agua.png",
}
Cozy.assetManifest = {
    ["quarto.png"] = {width = 1672, height = 941, sha256 = "f2d569620682674ce11c64e87def0c8ff58b01e43e990d85770a82eba637dcfb"},
    ["gatos.png"] = {width = 1536, height = 1024, sha256 = "72416743350d404d3d253b7aa9f90d0476efd7bb1b4d4d68022cae3c0e68a631"},
    ["acoes.png"] = {width = 1536, height = 1024, sha256 = "9be20078621f1d12c749b7621ae514cb9cda4d2816880abf911f1ad8df7e1bf5"},
}
for _, key in {"sono", "xixi", "salto", "laranja", "feliz", "dormir", "comida", "creme", "coco", "cinza", "brincar", "agua"} do
    Cozy.assetManifest["sprites/" .. key .. ".png"] = {width = 512, height = 512}
end
Cozy.sheets = {quarto = "quarto.png", gatos = "gatos.png", acoes = "acoes.png"}
Cozy.atlas = {
    laranja = {sheet = "gatos", x = 0, y = 0}, cinza = {sheet = "gatos", x = 512, y = 0}, creme = {sheet = "gatos", x = 1024, y = 0},
    sono = {sheet = "gatos", x = 0, y = 512}, salto = {sheet = "gatos", x = 512, y = 512}, feliz = {sheet = "gatos", x = 1024, y = 512},
    comida = {sheet = "acoes", x = 0, y = 0}, agua = {sheet = "acoes", x = 512, y = 0}, brincar = {sheet = "acoes", x = 1024, y = 0},
    dormir = {sheet = "acoes", x = 0, y = 512}, xixi = {sheet = "acoes", x = 512, y = 512}, coco = {sheet = "acoes", x = 1024, y = 512},
}
Cozy.assetIds = {}
Cozy.fallback = "3d"

function Cozy.validateAssetId(id)
    return type(id) == "number" and id > 0 and id % 1 == 0
end

function Cozy.resolve(key)
    local entry = Cozy.atlas[key]
    if not entry then return nil, "UNKNOWN_KEY" end
    local id = Cozy.assetIds[key] or Cozy.assetIds[entry.sheet]
    if not Cozy.validateAssetId(id) then return {fallback = Cozy.fallback, key = key, sheet = entry.sheet} end
    return {assetId = id, key = key, sheet = entry.sheet, x = entry.x, y = entry.y}
end

function Cozy.inventory()
    return table.clone(Cozy.files)
end

return Cozy
