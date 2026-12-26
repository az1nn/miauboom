local Care = require("../src/client/Care")
local Cozy = require("../src/shared/CozyCatalog")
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
-- Available pixels after outer margins, heading and feedback.
local budgets = {
    {1512, 608, 44}, {1370, 497, 44}, {336, 557, 44},
    {366, 761, 44}, {820, 252, 44}, {288, 397, 44},
    {744, 941, 44}, {1000, 685, 44}, {696, 637, 44},
    {366, 180, 44}, {366, 110, 1}, {480, 64, 1},
    {366, 0, 0}, {366, -20, 0}, {0, 400, 0},
}
local epsilon = 1e-6
for _, budget in budgets do
    local availableWidth, availableHeight, minimumTarget = unpack(budget)
    local width, height, target = Care.layout(availableWidth, availableHeight)
    if minimumTarget == 0 then
        assert(width == 0 and height == 0 and target == 0)
    else
        assert(width > 0 and width <= availableWidth + epsilon)
        assert(height > 0 and height <= availableHeight + epsilon)
        assert(math.abs(height - width * 941 / 1672) < epsilon)
        assert(math.abs(width - availableWidth) < epsilon or math.abs(height - availableHeight) < epsilon)
        assert(target >= minimumTarget)
    end

    local radius = target / 2
    for _, mode in {"3d", "illustrated"} do
        local centers = Cozy.hotspots[mode]
        assert(#centers == 6)
        for i, center in ipairs(centers) do
            local x, y = center[1] * width, center[2] * height
            assert(x - radius >= -epsilon and x + radius <= width + epsilon)
            assert(y - radius >= -epsilon and y + radius <= height + epsilon)
            for j = 1, i - 1 do
                local other = centers[j]
                assert(math.abs(x - other[1] * width) + epsilon >= target
                    or math.abs(y - other[2] * height) + epsilon >= target)
            end
        end
    end
end
print(cases, "estados de cuidado e", #budgets, "áreas úteis de tela OK")
return {cases = cases}
