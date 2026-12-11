-- DoesItLive: Spanish spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own Spanish tooltips (Wowhead, tools/data/locale_tooltips.json). How they differ from English:
--   * "Cura el objetivo en 830 p. de daño durante 15 s." (Renew), "Cura el objetivo en 776 p. durante 12 s."
--     (Rejuvenation), "Sana 336 p. al objetivo y a su grupo durante 7 s." (Wild Growth). Damage reads "p. de daño de
--     las Sombras durante", which none of the healing patterns take ("p. de daño durante" is healed damage)
--   * numbers: "1.314" is a thousand three hundred and fourteen, "1,5 s" is one point five seconds

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    local text, count = desc, 1
    while count > 0 do text, count = text:gsub("(%d)%.(%d%d%d)%f[%D]", "%1%2") end
    return (text:gsub("(%d),(%d)", "%1.%2"))
end

L.register({
    tag = "esES",
    normalize = normalize,
    parseHot = L.first(
        R("(%d+) p%. durante (%d+%.?%d*) s", "ts"),              -- Rejuvenation, Regrowth, Riptide
        R("(%d+) p%. de daño durante (%d+%.?%d*) s", "ts"),      -- Renew, bandages
        R("(%d+) p%. de salud durante (%d+%.?%d*) s", "ts"),     -- food, Lightwell
        R("Sana (%d+) p%. [^%.]-durante (%d+%.?%d*) s", "ts")),  -- Wild Growth
    spells = {
        -- "Transfiere 11 p. de salud del objetivo al taumaturgo cada 3 s. Dura 30 s."
        ["Siphon Life"] = R("Transfiere (%d+) p%. de salud.-cada (%d+) s.-Dura (%d+) s", "ais"),
        -- "Transfiere 10 p. de salud cada 1 s del objetivo al taumaturgo. Dura 5 s."
        ["Drain Life"] = R("Transfiere (%d+) p%. de salud.-cada (%d+) s.-Dura (%d+) s", "ais"),
        -- "Provoca en el objetivo una enfermedad que causa 128 p. de daño de las Sombras durante 24 s."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("(%d+) p%. de daño[^%.]-durante (%d+) s", "ts")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "Cura a tu mascota en 20 p. de salud cada segundo cada vez que te concentras. Dura 5 s."
        ["Mend Pet"] = R("(%d+) p%. de salud cada segundo.-Dura (%d+) s", "as"),
        -- "Otorga 12 p. de salud a la macota del taumaturgo cada segundo durante 10 s siempre que ..."
        ["Health Funnel"] = R("(%d+) p%. de salud[^%.]-cada segundo durante (%d+) s", "as"),
        -- "... durante 5 min que cura a los miembros del grupo en 5 p. en un radio de 30 metros cada 2 segundos."
        ["Healing Stream Totem"] = L.totem("durante (%d+) min", "en (%d+) p%. [^%.]-cada (%d+) segundos", true),
        -- "... o aplica 134 p. de sanación a un aliado de forma instantánea y cada 1 s durante 2 s."
        ["Penance"] = R("(%d+) p%. de sanación a un aliado.-cada (%d+) s durante (%d+) s", "ais"),
    },
    names = {
        ["Rejuvenation"] = { "Rejuvenecimiento" }, ["Regrowth"] = { "Recrecimiento" }, ["Renew"] = { "Renovar" },
        ["Riptide"] = { "Mareas vivas" }, ["Wild Growth"] = { "Crecimiento salvaje" },
        ["Swiftmend"] = { "Arreglo rápido" }, ["Bloom"] = { "Floración" }, ["Siphon Life"] = { "Succionar vida" },
        ["Drain Life"] = { "Drenar vida" }, ["Devouring Plague"] = { "Peste devoradora" },
        ["Mend Pet"] = { "Sanar mascota" }, ["Health Funnel"] = { "Cauce de salud" },
        ["Healing Stream Totem"] = { "Tótem Corriente de sanación" }, ["Penance"] = { "Penitencia" },
        ["Lightwell"] = { "Pozo de Luz" }, ["First Aid"] = { "Primeros auxilios" }, ["Food"] = { "Comida" },
        ["Drink"] = { "Beber" },
    },
})
