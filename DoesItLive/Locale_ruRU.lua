-- DoesItLive: Russian spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own Russian tooltips (Wowhead, tools/data/locale_tooltips.json); Renew's matches a player's /dil echo
-- (CurseForge, 2026-12-06: "Излечение цели на 50 ед. в течение 15 сек."). How they differ from English:
--   * "Излечение цели на 830 ед. в течение 15 сек." (Renew, Rejuvenation), "... и еще 994 ед. в течение 21 сек."
--     (Regrowth), "445 ед. здоровья за 15 сек." (Riptide, Wild Growth, food); damage is "ед. урона", mana "ед. маны"
--   * "е" may be printed "ё" (еще/ещё): the patterns don't depend on it
--   * numbers: "1 132" (plain or non-breaking space) is a thousand one hundred and thirty-two, "1,5" one point five
-- Digits are spelled [0-9]: %d follows the C library's locale.

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    desc = desc:gsub("([0-9]),([0-9])", "%1.%2")
    desc = desc:gsub("([0-9])\194\160([0-9][0-9][0-9])%f[^0-9]", "%1%2")
    return (desc:gsub("([0-9]) ([0-9][0-9][0-9])%f[^0-9]", "%1%2"))
end

-- "Вы похищаете у цели 11 ед. здоровья раз в 3 сек. и восполняете себе здоровье в том же объеме. Время действия –
-- 30 сек." (Siphon Life; Drain Life the same with "раз в 1 сек.")
local DRAIN = R("похищаете у цели ([0-9]+) ед%. здоровья раз в ([0-9]+) сек.-Время действия[^0-9]*([0-9]+) сек", "ais")

L.register({
    tag = "ruRU",
    normalize = normalize,
    parseHot = L.first(
        R("([0-9]+) ед%. в течение ([0-9]+%.?[0-9]*) сек", "ts"),                -- Renew, Rejuvenation, Regrowth
        R("([0-9]+) ед%. здоровья в течение ([0-9]+%.?[0-9]*) сек", "ts"),       -- bandages, Lightwell
        R("([0-9]+) ед%. здоровья за ([0-9]+%.?[0-9]*) сек", "ts")),             -- Riptide, Wild Growth, food
    spells = {
        ["Siphon Life"] = DRAIN,
        ["Drain Life"] = DRAIN,
        -- "Болезнь, наносящая 128 ед. урона от темной магии в течение 24 сек. Исцеление применяющего заклинание ..."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("([0-9]+) ед%. урона[^%.]- в течение ([0-9]+) сек", "ts")(desc)
            if not total then total, seconds = L.reader("([0-9]+) ед%. урона[^%.]- за ([0-9]+) сек", "ts")(desc) end
            if total then return total, seconds, 3 end
        end,
        -- "При поддержании восполняет вашему питомцу 20 ед. здоровья в секунду. Время действия – 5 сек."
        ["Mend Pet"] = R("([0-9]+) ед%. здоровья в секунду.-Время действия[^0-9]*([0-9]+) сек", "as"),
        -- "Передает прислужнику 12 ед. здоровья раз в сек. в течение 10 сек. Требуется поддержание заклинания."
        ["Health Funnel"] = R("([0-9]+) ед%. здоровья раз в сек%. в течение ([0-9]+) сек", "as"),
        -- "... временем существования 5 мин., который исцеляет участников группы ... на 5 ед. здоровья раз в 2 сек."
        ["Healing Stream Totem"] = L.totem("([0-9]+) мин", "([0-9]+) ед%. здоровья раз в ([0-9]+) сек", true),
        -- "... или восполняющие союзнику 134 ед. здоровья сразу и затем еще раз в 1 сек. в течение 2 сек."
        ["Penance"] = R("союзнику ([0-9]+) ед%. здоровья.-раз в ([0-9]+) сек%. в течение ([0-9]+) сек", "ais"),
    },
    names = {
        ["Rejuvenation"] = { "Омоложение" }, ["Regrowth"] = { "Восстановление" }, ["Renew"] = { "Обновление" },
        ["Riptide"] = { "Быстрина" }, ["Wild Growth"] = { "Буйный рост" },
        ["Swiftmend"] = { "Быстрое восстановление" }, ["Bloom"] = { "Цветение" },
        ["Siphon Life"] = { "Вытягивание жизни" }, ["Drain Life"] = { "Похищение жизни" },
        ["Devouring Plague"] = { "Всепожирающая чума" }, ["Mend Pet"] = { "Лечение питомца" },
        ["Health Funnel"] = { "Канал здоровья" }, ["Healing Stream Totem"] = { "Тотем исцеляющего потока" },
        ["Penance"] = { "Исповедь" }, ["Lightwell"] = { "Колодец Света" }, ["First Aid"] = { "Первая помощь" },
        ["Food"] = { "Пища" }, ["Drink"] = { "Питье", "Питьё" },
    },
})
