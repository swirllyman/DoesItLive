-- DoesItLive: French spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own French tooltips (Wowhead, tools/data/locale_tooltips.json). How they differ from English:
--   * "Rend 830 points de vie à la cible en 15 sec." (Renew), "... puis pour 994 points supplémentaires pendant
--     21 sec." (Regrowth); damage is "points de dégâts", so it never reads as healing
--   * numbers: "1 132" (a space, often a non-breaking one) is a thousand one hundred and thirty-two, "1,5" is one
--     point five. Lua's %s doesn't take a non-breaking space (DoesItDie PR #15), so they're made plain first.

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    desc = desc:gsub("\194\160", " "):gsub("\226\128\175", " ")
    desc = desc:gsub("(%d) (%d%d%d)%f[%D]", "%1%2")
    return (desc:gsub("(%d),(%d)", "%1.%2"))
end

L.register({
    tag = "frFR",
    normalize = normalize,
    parseHot = L.first(
        R("pour (%d+) points supplémentaires pendant (%d+%.?%d*) sec", "ts"), -- Regrowth
        R("(%d+) points de vie[^%.]- en (%d+%.?%d*) sec", "ts")),             -- Renew, Rejuvenation, bandages, food...
    spells = {
        -- "Transfère 11 points de vie de la cible vers le lanceur ou la lanceuse toutes les 3 s. Dure 30 sec."
        ["Siphon Life"] = R("Transfère (%d+) points de vie.-toutes les (%d+) s%. Dure (%d+) sec", "ais"),
        ["Drain Life"] = R("Transfère (%d+) points de vie.-toutes les (%d+) s%. Dure (%d+) sec", "ais"),
        -- "La cible contracte une maladie qui lui inflige 128 points de dégâts d'Ombre en 24 sec."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("(%d+) points de dégâts[^%.]- en (%d+) sec", "ts")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "Rend à votre familier 20 points de vie par seconde tant que vous vous focalisez sur le sort. Dure 5 sec."
        ["Mend Pet"] = R("(%d+) points de vie par seconde.-Dure (%d+) sec", "as"),
        -- "Rend 12 points de vie toutes les secondes au familier du personnage lanceur pendant 10 sec ..."
        ["Health Funnel"] = R("(%d+) points de vie toutes les secondes[^%.]-pendant (%d+) sec", "as"),
        -- "... pendant 5 min. Il soigne tous les membres du groupe de 5 points de vie toutes les 2 secondes ..."
        ["Healing Stream Totem"] = L.totem("pendant (%d+) min", "(%d+) points de vie toutes les (%d+) secondes", true),
        -- "... ou rend 134 points de vie à un personnage allié instantanément et toutes les 1 s pendant 2 sec."
        ["Penance"] = R("(%d+) points de vie à un personnage allié instantanément et toutes les (%d+) s pendant (%d+) sec",
            "ais"),
    },
    names = {
        ["Rejuvenation"] = { "Récupération" }, ["Regrowth"] = { "Rétablissement" }, ["Renew"] = { "Rénovation" },
        ["Riptide"] = { "Remous" }, ["Wild Growth"] = { "Croissance sauvage" }, ["Swiftmend"] = { "Prompte guérison" },
        ["Bloom"] = { "Floraison" }, ["Siphon Life"] = { "Siphon de vie" }, ["Drain Life"] = { "Drain de vie" },
        ["Devouring Plague"] = { "Peste dévorante" }, ["Mend Pet"] = { "Guérison du familier" },
        ["Health Funnel"] = { "Captation de vie" }, ["Healing Stream Totem"] = { "Totem guérisseur" },
        ["Penance"] = { "Pénitence" }, ["Lightwell"] = { "Puits de lumière" }, ["First Aid"] = { "Premiers soins" },
        ["Food"] = { "Nourriture" }, ["Drink"] = { "Boisson" },
    },
})
