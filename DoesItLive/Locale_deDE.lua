-- DoesItLive: German spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own German tooltips (Wowhead, tools/data/locale_tooltips.json). How they differ from English:
--   * the time comes first: "Heilt das Ziel 15 Sek. lang um 830 Schadenspunkt(e)." (Renew), "Heilt beim Ziel
--     12 Sek. lang 776 Punkt(e) Schaden." (Rejuvenation), "im Verlauf von 15 Sek. um 445 Gesundheit" (Riptide)
--   * numbers: "1.132" is a thousand one hundred and thirty-two, "7,1 Sek." is seven point one seconds
-- Damage reads "Punkt(e) Schattenschaden", healing "Punkt(e) Schaden" (healed damage), so the two never mix.

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    local text, count = desc, 1
    while count > 0 do text, count = text:gsub("(%d)%.(%d%d%d)%f[%D]", "%1%2") end
    return (text:gsub("(%d),(%d)", "%1.%2"))
end

L.register({
    tag = "deDE",
    normalize = normalize,
    parseHot = L.first(
        R("über (%d+%.?%d*) Sek%. um weitere (%d+)", "st"),                      -- Regrowth
        R("(%d+%.?%d*) Sek%. lang um (%d+) Schadenspunkt", "st"),                -- Renew
        R("(%d+%.?%d*) Sek%. lang (%d+) Punkt%(e%) Schaden%f[%A]", "st"),        -- Rejuvenation, bandages
        R("im Verlauf von (%d+%.?%d*) Sek%. um (%d+) Gesundheit", "st"),         -- Riptide, Wild Growth
        R("im Verlauf von (%d+%.?%d*) Sek%. (%d+) Punkt%(e%) Gesundheit", "st"), -- food
        R("im Verlauf von (%d+%.?%d*) Sek%. (%d+) Gesundheit", "st")),           -- Lightwell's renew
    spells = {
        -- "Überträgt alle 3 Sek. 11 Gesundheit vom Ziel auf den Zaubernden. Hält 30 Sek. lang an."
        ["Siphon Life"] = R("alle (%d+) Sek%. (%d+) Gesundheit.-Hält (%d+) Sek", "ias"),
        ["Drain Life"] = R("alle (%d+) Sek%. (%d+) Gesundheit.-Hält (%d+) Sek", "ias"),
        -- "Infiziert das Ziel mit einer Krankheit und fügt so 24 Sek. lang 128 Punkt(e) Schattenschaden zu."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("(%d+) Sek%. lang (%d+) Punkt", "st")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "Heilt Euer Tier pro Sekunde um 20 Punkt(e) Gesundheit, während Ihr fokussiert. Hält 5 Sek. lang an."
        ["Mend Pet"] = R("pro Sekunde um (%d+) .-Hält (%d+) Sek", "as"),
        -- "Gewährt dem Begleiter des Zaubernden 10 Sek. lang pro Sekunde 12 Gesundheit, solange ..."
        ["Health Funnel"] = R("(%d+) Sek%. lang pro Sekunde (%d+) Gesundheit", "sa"),
        -- "Beschwört 5 Min. lang ein Totem ..., das Gruppenmitglieder ... alle 2 Sekunden um 5 Punkt(e) heilt."
        ["Healing Stream Totem"] = L.totem("(%d+) Min%.", "alle (%d+) Sekunden um (%d+) Punkt", false),
        -- "... oder ein verbündetes Ziel sofort sowie 2 Sek. lang alle 1 Sek. um 134 Gesundheit heilt."
        ["Penance"] = R("sofort sowie (%d+) Sek%. lang alle (%d+) Sek%. um (%d+) Gesundheit", "sia"),
    },
    names = {
        ["Rejuvenation"] = { "Verjüngung" }, ["Regrowth"] = { "Nachwachsen" }, ["Renew"] = { "Erneuerung" },
        ["Riptide"] = { "Springflut" }, ["Wild Growth"] = { "Wildwuchs" }, ["Swiftmend"] = { "Rasche Heilung" },
        ["Bloom"] = { "Blüte" }, ["Siphon Life"] = { "Lebensentzug" }, ["Drain Life"] = { "Blutsauger" },
        ["Devouring Plague"] = { "Verschlingende Seuche" }, ["Mend Pet"] = { "Tier heilen" },
        ["Health Funnel"] = { "Lebenslinie" }, ["Healing Stream Totem"] = { "Totem des heilenden Flusses" },
        ["Penance"] = { "Sühne" }, ["Lightwell"] = { "Brunnen des Lichts" }, ["First Aid"] = { "Erste Hilfe" },
        ["Food"] = { "Essen" }, ["Drink"] = { "Trinken" },
    },
})
