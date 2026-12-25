local R = {}
R.traits = { "Força", "Sorte", "Carinho" }
R.items = { "Arranhador", "Guizo dourado", "Almofada" }
R.actions = { "Comida", "Água", "Brincar", "Dormir", "Limpar xixi", "Limpar cocô" }
R.goal = 120
R.skills = { "Ronronar", "Caçador", "Que soneca!" }
R.effects = { "Brincar gasta 10 a menos de energia", "Limpezas rendem +3 moedas", "Dormir dá +3 crescimento" }
local function kitten(g, stats, coat)
    return {
        name = "Mimo",
        generation = g,
        stats = stats,
        coat = coat,
        xp = 0,
        needs = { 55, 55, 55, 55 },
        pee = false,
        poop = false,
        phase = "care",
        points = 0,
        skills = { true, false, false },
        gifts = {},
    }
end
function R.new()
    return { coins = 0, owned = {}, cat = kitten(1, { 1, 1, 1 }, 1) }
end
function R.tick(p)
    local c = p.cat
    if c.phase == "care" then
        for i, v in ipairs(c.needs) do
            c.needs[i] = math.max(0, v - math.max(3, 9 - c.stats[3]))
        end
    end
end
local function bonus(stats, i)
    stats[i] = math.min(10, stats[i] + 1)
end
local function valid(i, n)
    return type(i) == "number" and i >= 1 and i <= n and i % 1 == 0
end
function R.apply(p, action, i)
    local c = p.cat
    if c.phase == "choose" then
        if action ~= "pick" or not valid(i, 2) then
            return false, "Escolha um filhote."
        end
        local stats = table.clone(c.stats)
        bonus(stats, c.gifts[i])
        p.cat = kitten(c.generation + 1, stats, (c.coat + i - 1) % 3 + 1)
        p.cat.skills = table.clone(c.skills)
        p.cat.skills[c.gifts[i]] = true
        return true, "Casa nova! Dê um nome ao filhote."
    end
    if action == "buy" and valid(i, 3) then
        local price = 15 * (i + 1)
        if p.owned[tostring(i)] then
            return false, "Você já tem esse item."
        end
        if p.coins < price then
            return false, "Faltam moedas. Cuide do gatinho!"
        end
        if c.stats[i] >= 10 then
            return false, "Atributo no máximo."
        end
        p.coins -= price
        p.owned[tostring(i)] = true
        bonus(c.stats, i)
        return true, R.items[i] .. " adquirido! +1 " .. R.traits[i]
    end
    if action == "train" and valid(i, 3) then
        if c.points < 1 or c.stats[i] >= 10 then
            return false, "Sem pontos ou atributo no máximo."
        end
        c.points -= 1
        bonus(c.stats, i)
        return true, "+1 " .. R.traits[i]
    end
    if action ~= "care" or not valid(i, 6) then
        return false, "Ação inválida."
    end
    if i <= 4 then
        if c.needs[i] > 75 then
            return false, "Essa necessidade já está satisfeita."
        end
        if (i == 1 and c.poop) or (i == 2 and c.pee) then
            return false, "Limpe a sujeira primeiro."
        end
        if i == 3 and c.needs[4] < 20 then
            return false, "Hora de dormir!"
        end
        c.needs[i] = math.min(100, c.needs[i] + 45)
        if i == 1 then
            c.poop = true
        end
        if i == 2 then
            c.pee = true
        end
        if i == 3 then
            c.needs[4] -= if c.skills[1] then 10 else 20
        end
    elseif i == 5 and c.pee then
        c.pee = false
    elseif i == 6 and c.poop then
        c.poop = false
    else
        return false, "O chão já está limpo."
    end
    local reward = 4 + c.stats[2] + (if i >= 5 and c.skills[2] then 3 else 0)
    p.coins += reward
    local before = c.xp
    c.xp = math.min(R.goal, c.xp + 5 + c.stats[1] + (if i == 4 and c.skills[3] then 3 else 0))
    if c.xp < R.goal and math.floor(c.xp / 30) > math.floor(before / 30) then
        c.points += 1
    end
    if c.xp >= R.goal then
        c.phase = "choose"
        c.gifts = { 1 + c.generation % 3, 1 + (c.generation + 1) % 3 }
        return true, "BOOM! A casa voou. Escolha quem continua."
    end
    return true, "+" .. reward .. " moedas  •  +" .. (c.xp - before) .. " crescimento"
end
return R
