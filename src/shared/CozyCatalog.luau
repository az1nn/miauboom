local Cozy = {}

Cozy.version = 1
Cozy.sourceVersion = "Cozy V1 / Quarto de Sol"
Cozy.root = "assets/cozy-v1"
Cozy.files = {
    "quarto.png", "gatos.png", "acoes.png",
    "sprites/sono.png", "sprites/xixi.png", "sprites/salto.png", "sprites/laranja.png",
    "sprites/feliz.png", "sprites/dormir.png", "sprites/comida.png", "sprites/creme.png",
    "sprites/coco.png", "sprites/cinza.png", "sprites/brincar.png", "sprites/agua.png",
}

-- Metadata is generated from the checked-in PNGs.
Cozy.assetManifest = {
    ["quarto.png"] = {width = 1672, height = 941, sha256 = "f2d569620682674ce11c64e87def0c8ff58b01e43e990d85770a82eba637dcfb"},
    ["gatos.png"] = {width = 1536, height = 1024, sha256 = "72416743350d404d3d253b7aa9f90d0476efd7bb1b4d4d68022cae3c0e68a631"},
    ["acoes.png"] = {width = 1536, height = 1024, sha256 = "9be20078621f1d12c749b7621ae514cb9cda4d2816880abf911f1ad8df7e1bf5"},
    ["sprites/sono.png"] = {width = 512, height = 512, sha256 = "82f2382421a14f164cc5b539eb84b6587536462e1f03db8d23b4484ec428324a"},
    ["sprites/xixi.png"] = {width = 512, height = 512, sha256 = "6003524819001d5d6161ab9e66824dc4c1f5433ae98c81e78139258fb83fde14"},
    ["sprites/salto.png"] = {width = 512, height = 512, sha256 = "81c73d83c001afcbe6bbd020c6706f625268d295d71df466c6a8b4a05dec9147"},
    ["sprites/laranja.png"] = {width = 512, height = 512, sha256 = "626759a5b40039e4fca72adb1e0e4a8ca11f632c69b004963c577f7357a3584d"},
    ["sprites/feliz.png"] = {width = 512, height = 512, sha256 = "133bcb66ad7df79796788e3e94c2ac34dd5870f1909a5d8a884bbf629582bdfd"},
    ["sprites/dormir.png"] = {width = 512, height = 512, sha256 = "d407f09abd5457ecc1096251f303a5626bace0cdfa5bf62f699e14374cfbd5a2"},
    ["sprites/comida.png"] = {width = 512, height = 512, sha256 = "1a922ec21f0736d0bb2cb36e8f52f58f4aa7e8d0a9def73c4f53e108b11491da"},
    ["sprites/creme.png"] = {width = 512, height = 512, sha256 = "1f0c40f6b7e512c94e443d4ddb784afccb2c251ea9e483074c34c848b7c5c169"},
    ["sprites/coco.png"] = {width = 512, height = 512, sha256 = "1ff7fb740c7b2a2f2ddd58b096a7fab0565a7a4954cdf4df2648134075567050"},
    ["sprites/cinza.png"] = {width = 512, height = 512, sha256 = "e52c960f92758b98d415a0488172e002a6480ee5e9d3e71e761a7b705a367054"},
    ["sprites/brincar.png"] = {width = 512, height = 512, sha256 = "b6f0652bf6793049d961f51420d6874a7ad21ee44096d0c09ddf63345129140c"},
    ["sprites/agua.png"] = {width = 512, height = 512, sha256 = "04d33dba343be1d9b1dbe4088383c81dbbef0f9f98332fbeea7a3ffe5ac22404"},
}
Cozy.sheets = {quarto = "quarto.png", gatos = "gatos.png", acoes = "acoes.png"}
Cozy.atlas = {
    laranja = {sheet = "gatos", x = 0, y = 0}, cinza = {sheet = "gatos", x = 512, y = 0}, creme = {sheet = "gatos", x = 1024, y = 0},
    sono = {sheet = "gatos", x = 0, y = 512}, salto = {sheet = "gatos", x = 512, y = 512}, feliz = {sheet = "gatos", x = 1024, y = 512},
    comida = {sheet = "acoes", x = 0, y = 0}, agua = {sheet = "acoes", x = 512, y = 0}, brincar = {sheet = "acoes", x = 1024, y = 0},
    dormir = {sheet = "acoes", x = 0, y = 512}, xixi = {sheet = "acoes", x = 512, y = 512}, coco = {sheet = "acoes", x = 1024, y = 512},
}

-- Only reviewed Roblox image IDs may be added.
Cozy.assetIds = {
    ["quarto"] = 113875577604914,
    ["gatos"] = 126565124649473,
    ["acoes"] = 77043415733797,
}
Cozy.allowlistedAssetIds = {
    ["quarto"] = 113875577604914,
    ["gatos"] = 126565124649473,
    ["acoes"] = 77043415733797,
}
Cozy.fallback = "3d"
Cozy.palette = {
    cream = "FFF6E5", cocoa = "512F29", mint = "BFE4CE", apricot = "FFB78A",
    lavender = "E4D9FA", sky = "C7E7FA", sun = "FFE199",
}
Cozy.extractSize = 512
Cozy.keys = {"quarto", "laranja", "cinza", "creme", "sono", "salto", "feliz", "comida", "agua", "brincar", "dormir", "xixi", "coco"}
-- Scene centers in care-action order: food, water, play, sleep, pee, poop.
Cozy.hotspots = {
    ["3d"] = {{0.74, 0.78}, {0.26, 0.78}, {0.30, 0.50}, {0.70, 0.50}, {0.42, 0.79}, {0.58, 0.79}},
    illustrated = {{0.83, 0.86}, {0.16, 0.84}, {0.24, 0.54}, {0.86, 0.58}, {0.34, 0.83}, {0.66, 0.83}},
}

function Cozy.validateAssetId(id, key)
    if type(id) ~= "number" or id ~= id or id % 1 ~= 0 or id <= 0 then return false end
    if key ~= nil then
        return Cozy.allowlistedAssetIds[key] == id
    end
    for _, allowed in Cozy.allowlistedAssetIds do
        if allowed == id then return true end
    end
    return false
end

function Cozy.validateManifest()
    if #Cozy.files ~= 15 then return false, "COUNT" end
    local seen = {}
    for _, key in Cozy.files do
        if seen[key] or type(Cozy.assetManifest[key]) ~= "table" then return false, "MISSING:" .. key end
        seen[key] = true
        local entry = Cozy.assetManifest[key]
        if type(entry.width) ~= "number" or type(entry.height) ~= "number" or type(entry.sha256) ~= "string" then
            return false, "METADATA:" .. key
        end
    end
    for key, id in Cozy.assetIds do
        if not Cozy.validateAssetId(id, key) then return false, "ID:" .. key end
    end
    return true
end

function Cozy.resolve(key)
    local entry = Cozy.atlas[key]
    if not entry and key ~= "quarto" then return nil, "UNKNOWN_KEY" end
    local id = Cozy.assetIds[key]
    if Cozy.validateAssetId(id, key) then return {assetId = id, key = key} end
    if entry then
        id = Cozy.assetIds[entry.sheet]
        if Cozy.validateAssetId(id, entry.sheet) then
            local source = Cozy.assetManifest[Cozy.sheets[entry.sheet]]
            local size = Cozy.extractSize
            return {
                assetId = id, key = key, sheet = entry.sheet,
                -- Position and size the whole sheet in units of the clipping viewport.
                crop = {x = -entry.x / size, y = -entry.y / size, width = source.width / size, height = source.height / size},
            }
        end
    end
    return {fallback = Cozy.fallback, key = key, sheet = if entry then entry.sheet else key}
end

function Cozy.catSprite(coat, pose)
    if coat == "coat.gray" then return "cinza" end
    if coat == "coat.cream" then return "creme" end
    -- The three extra illustrations come from the orange cat only.
    if pose == "sleep" then return "sono" end
    if pose == "jump" then return "salto" end
    if pose == "happy" then return "feliz" end
    return "laranja"
end

function Cozy.inventory()
    return table.clone(Cozy.files)
end

return Cozy
