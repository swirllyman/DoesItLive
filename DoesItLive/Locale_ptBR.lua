-- DoesItLive: Brazilian Portuguese spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own Portuguese tooltips (Wowhead, tools/data/locale_tooltips.json). How they differ from English:
--   * "Cura 830 pontos de vida do alvo ao longo de 15 s." (Renew), "Cura 89 para 103 pontos de vida de um alvo
--     aliado e mais 91 ao longo de 21 s." (Regrowth: only the part after "e mais" is over time), "Concede 445 de
--     cura a um alvo aliado ao longo de 15 s" (Riptide); damage is "de dano", never read as healing
--   * numbers: "1.132" is a thousand one hundred and thirty-two, "1,5 s" is one point five seconds

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    local text, count = desc, 1
    while count > 0 do text, count = text:gsub("(%d)%.(%d%d%d)%f[%D]", "%1%2") end
    return (text:gsub("(%d),(%d)", "%1.%2"))
end

L.register({
    tag = "ptBR",
    normalize = normalize,
    parseHot = L.first(
        R("e mais (%d+) ao longo de (%d+%.?%d*) s", "ts"),               -- Regrowth (before the next one)
        R("(%d+) pontos de vida[^%.]- ao longo de (%d+%.?%d*) s", "ts"), -- Renew, Rejuvenation, Wild Growth, bandages
        R("(%d+) de cura[^%.]- ao longo de (%d+%.?%d*) s", "ts"),        -- Riptide
        R("(%d+) de vida ao longo de (%d+%.?%d*) s", "ts")),             -- food
    spells = {
        -- "Transfere 11 pontos de vida do alvo para o lançador a cada 3 s. Dura 30 s."
        ["Siphon Life"] = R("Transfere (%d+) pontos de vida.-a cada (%d+) s.-Dura (%d+) s", "ais"),
        -- "Transfere 10 pontos de vida a cada 1 s do alvo para o lançador. Dura 5 s."
        ["Drain Life"] = R("Transfere (%d+) pontos de vida.-a cada (%d+) s.-Dura (%d+) s", "ais"),
        -- "Causa uma doença no alvo que causa 128 de dano de Sombra ao longo de 24 s."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("(%d+) de dano[^%.]- ao longo de (%d+) s", "ts")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "Cura 20 pontos de vida de seu ajudante a cada segundo enquanto você se concentra. Dura 5 s."
        ["Mend Pet"] = R("(%d+) pontos de vida[^%.]-a cada segundo.-Dura (%d+) s", "as"),
        -- "Dá 12 pontos de vida ao ajudante do lançador a cada segundo por 10 s enquanto ..."
        ["Health Funnel"] = R("(%d+) pontos de vida[^%.]-a cada segundo por (%d+) s", "as"),
        -- "... por 5 min, que cura 5 pontos de vida a cada 2 s dos integrantes do grupo ..."
        ["Healing Stream Totem"] = L.totem("por (%d+) min", "cura (%d+) pontos de vida a cada (%d+) s", true),
        -- "... ou curando 134 pontos de vida de um aliado instantaneamente e a cada 1 s por 2 s."
        ["Penance"] = R("(%d+) pontos de vida de um aliado instantaneamente e a cada (%d+) s por (%d+) s", "ais"),
    },
    names = {
        ["Rejuvenation"] = { "Rejuvenescer" }, ["Regrowth"] = { "Recrescimento" }, ["Renew"] = { "Renovar" },
        ["Riptide"] = { "Contracorrente" }, ["Wild Growth"] = { "Crescimento Silvestre" },
        ["Swiftmend"] = { "Recomposição Rápida" }, ["Bloom"] = { "Florir" }, ["Siphon Life"] = { "Sifão de Vida" },
        ["Drain Life"] = { "Drenar Vida" }, ["Devouring Plague"] = { "Peste Devoradora" },
        ["Mend Pet"] = { "Curar Ajudante" }, ["Health Funnel"] = { "Funil de Vida" },
        ["Healing Stream Totem"] = { "Totem de Torrente Curativa" }, ["Penance"] = { "Penitência" },
        ["Lightwell"] = { "Fonte de Luz" }, ["First Aid"] = { "Primeiros Socorros" }, ["Food"] = { "Comida" },
        ["Drink"] = { "Bebida" },
    },
})
