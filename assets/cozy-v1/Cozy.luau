local theme = {
    creme = Color3.fromHex("FFF6E5"),
    cacau = Color3.fromHex("512F29"),
    menta = Color3.fromHex("BFE4CE"),
    damasco = Color3.fromHex("FFB78A"),
    lavanda = Color3.fromHex("E4D9FA"),
    ceu = Color3.fromHex("C7E7FA"),
    sol = Color3.fromHex("FFE199"),
}
local atlas = {}
for sheet, names in pairs({
    gatos = {"laranja","cinza","creme","sono","salto","feliz"},
    acoes = {"comida","agua","brincar","dormir","xixi","coco"},
}) do
    for i, key in ipairs(names) do
        atlas[key] = {sheet = sheet, offset = Vector2.new((i-1)%3*512, math.floor((i-1)/3)*512)}
    end
end
return {colors = theme, atlas = atlas, size = Vector2.new(512,512)}
