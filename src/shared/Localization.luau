-- Small, deterministic catalog shared by presentation and tests.
-- Portuguese is the canonical locale; English is a complete fallback.
local Localization = {}

Localization.defaultLocale = "pt-BR"
Localization.fallbackLocale = "en"

Localization.catalog = {
    ["pt-BR"] = {
        ["loading"] = "Preparando a casinha...",
        ["wallet.coins"] = "{count} moedas",
        ["ftue.ready"] = "Conheça seu gatinho",
        ["ftue.first_care"] = "Faça um carinho ou escolha um cuidado",
        ["ftue.growth"] = "Continue cuidando para ajudar no crescimento",
        ["ftue.boom"] = "A casa está pequena demais!",
        ["ftue.choose"] = "Escolha um filhote para continuar a linhagem",
        ["ftue.explore"] = "Explore sua nova casinha",
        ["ftue.skip"] = "Pular tutorial",
        ["ftue.reopen"] = "Abrir tutorial",
        ["ftue.invalid_transition"] = "Complete o passo atual primeiro",
        ["ftue.unknown_version"] = "Este tutorial precisa ser atualizado",
        ["accessibility.reduced_motion"] = "Reduzir movimento",
        ["accessibility.sound"] = "Sons",
        ["accessibility.safe_area"] = "Área segura",
        ["reason.unconfirmed"] = "Aguardando confirmação",
        ["reason.INVALID_INPUT"] = "Não foi possível entender essa ação",
        ["reason.STALE_GENERATION"] = "Esse gato já mudou de geração",
        ["reason.STALE_REVISION"] = "Esse estado já foi atualizado",
        ["reason.INVALID_PHASE"] = "Essa ação não está disponível agora",
        ["reason.NOT_ELIGIBLE"] = "Complete o passo atual primeiro",
        ["reason.NOT_AUTHORIZED"] = "Essa ação não está autorizada",
        ["reason.INSUFFICIENT_FUNDS"] = "Você não tem moedas suficientes",
        ["reason.NOT_OWNED"] = "Item não adquirido",
        ["reason.RATE_LIMITED"] = "Aguarde um instante",
        ["reason.UNAVAILABLE"] = "Indisponível no momento",
        ["reason.CONFLICT"] = "Outra alteração foi confirmada primeiro",
    },
    en = {
        ["loading"] = "Preparing your home...",
        ["wallet.coins"] = "{count} coins",
        ["ftue.ready"] = "Meet your kitten",
        ["ftue.first_care"] = "Pet your cat or choose a care action",
        ["ftue.growth"] = "Keep caring to help your kitten grow",
        ["ftue.boom"] = "The house is too small now!",
        ["ftue.choose"] = "Choose a kitten to continue the lineage",
        ["ftue.explore"] = "Explore your new home",
        ["ftue.skip"] = "Skip tutorial",
        ["ftue.reopen"] = "Open tutorial",
        ["ftue.invalid_transition"] = "Complete the current step first",
        ["ftue.unknown_version"] = "This tutorial needs an update",
        ["accessibility.reduced_motion"] = "Reduce motion",
        ["accessibility.sound"] = "Sound",
        ["accessibility.safe_area"] = "Safe area",
        ["reason.unconfirmed"] = "Waiting for confirmation",
        ["reason.INVALID_INPUT"] = "That action could not be understood",
        ["reason.STALE_GENERATION"] = "This cat has already changed generations",
        ["reason.STALE_REVISION"] = "This state was already updated",
        ["reason.INVALID_PHASE"] = "That action is not available now",
        ["reason.NOT_ELIGIBLE"] = "That action is not available yet",
        ["reason.NOT_AUTHORIZED"] = "That action is not authorized",
        ["reason.INSUFFICIENT_FUNDS"] = "You do not have enough coins",
        ["reason.NOT_OWNED"] = "Item not owned",
        ["reason.RATE_LIMITED"] = "Please wait a moment",
        ["reason.UNAVAILABLE"] = "Unavailable right now",
        ["reason.CONFLICT"] = "Another change was confirmed first",
    },
}

local function localeTable(locale)
    if type(locale) ~= "string" then
        return nil
    end
    if Localization.catalog[locale] then
        return Localization.catalog[locale]
    end
    local language = string.lower(string.sub(locale, 1, 2))
    for name, values in Localization.catalog do
        if string.lower(string.sub(name, 1, 2)) == language then
            return values
        end
    end
    return nil
end

function Localization.get(key, locale)
    if type(key) ~= "string" or #key == 0 then
        return nil
    end
    local selected = localeTable(locale) or Localization.catalog[Localization.defaultLocale]
    return selected[key] or Localization.catalog[Localization.fallbackLocale][key] or key
end

Localization.t = Localization.get

return Localization
