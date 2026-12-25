require("./care")
local R = require("../src/shared/Rules")
local p, q = R.new(), R.new()
for _, v in { 0, 7, 1.2, 0 / 0, "1", {}, false } do
    assert(not R.apply(p, "care", v))
end
assert(not R.apply(p, "buy", 1) and not R.apply(p, "pick", 1))
assert(not R.apply(p, "train", 1) and not R.apply(p, "care", 5))
assert(R.apply(p, "care", 1) and p.cat.poop)
assert(not R.apply(p, "care", 1))
assert(R.apply(p, "care", 6) and not p.cat.poop)
assert(not R.apply(p, "care", 6) and p.coins == 10)
assert(q.coins == 0 and q.cat.xp == 0)
for i = 2, 5 do
    assert(R.apply(p, "care", i))
end
assert(p.cat.points == 1 and p.coins == 30)
assert(R.apply(p, "train", 2) and p.cat.stats[2] == 2)
assert(R.apply(p, "buy", 1) and p.coins == 0 and p.cat.stats[1] == 2)
assert(not R.apply(p, "buy", 1))
for g = 1, 50 do
    for _ = 1, 100 do
        R.tick(p)
        for i = 1, 6 do
            R.apply(p, "care", i)
        end
        if p.cat.phase == "choose" then
            break
        end
    end
    local c = p.cat
    assert(c.phase == "choose" and c.xp == R.goal and c.generation == g)
    assert(not R.apply(p, "care", 1) and not R.apply(p, "pick", 3))
    local money = p.coins
    local index = 1 + g % 2
    assert(R.apply(p, "pick", index))
    assert(not R.apply(p, "pick", index))
    assert(p.cat.generation == g + 1 and p.cat.xp == 0 and p.coins == money and p.owned["1"])
    assert(p.cat.skills[c.gifts[index]])
    for i, v in c.skills do
        if v then
            assert(p.cat.skills[i])
        end
    end
    for i, n in c.stats do
        assert(p.cat.stats[i] == math.min(10, n + (if c.gifts[index] == i then 1 else 0)))
    end
end
print("PASS: 50 gerações, isolamento, cuidados, economia, limites, pontos e herança")
local t = R.new()
t.cat.skills = { true, true, true }
assert(R.apply(t, "care", 3) and t.cat.needs[4] == 45)
assert(R.apply(t, "care", 4) and t.cat.xp == 15)
assert(R.apply(t, "care", 2) and R.apply(t, "care", 5) and t.coins == 23)
print("PASS: habilidades herdadas e efeitos")
