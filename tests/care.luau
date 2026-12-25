local Care = require("../src/client/Care")
local Rules = require("../src/shared/Rules")

local cases = 0
for _, value in {0, 19, 20, 25, 75, 76, 100} do
    for _, energy in {0, 19, 20, 75, 76, 100} do
        for flags = 0, 3 do
            for i = 1, 6 do
                local p = Rules.new()
                p.cat.needs = {value, value, value, energy}
                p.cat.pee, p.cat.poop = flags % 2 == 1, flags >= 2
                local allowed = Care.status(p.cat, i)
                assert(allowed == Rules.apply(p, "care", i))
                cases += 1
            end
        end
    end
end
for _, size in {{1536,691}, {1394,580}, {360,640}, {390,844}, {844,335}, {320,480}, {768,1024}, {1024,768}, {720,720}} do
    local x, y = unpack(size)
    local z, w, h, sw, sh, wide = Care.layout(x,y)
    assert(sw >= 359.99 and sh >= 299.99)
    assert(math.abs(w*z - x) < 0.001 and math.abs(h*z - y) < 0.001)
    if wide then
        assert(sw + 368 <= w + 0.001 and h >= 319.99)
    else
        assert(sh + 320 <= h + 0.001 and w >= 359.99)
    end
end
print(cases, "estados de cuidado e 9 tamanhos de tela OK")
return {cases = cases}
