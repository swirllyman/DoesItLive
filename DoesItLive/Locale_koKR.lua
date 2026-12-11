-- DoesItLive: Korean spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own Korean tooltips (Wowhead, tools/data/locale_tooltips.json). How they differ from English:
--   * the time comes first: "15초에 걸쳐 대상의 생명력을 총 830만큼 회복시킵니다." (Renew), "12초에 걸쳐 776의
--     생명력을 회복시킵니다." (Rejuvenation), "추가로 21초에 걸쳐 총 994의 생명력을 회복시킵니다." (Regrowth)
--   * healing is told from damage and mana by the words after the amount: 회복/치유 (heal), not 피해 (damage) or
--     마나 (mana)
--   * numbers: "1,132" as in English
-- Digits are spelled [0-9]: %d follows the C library's locale, under which bytes of Korean text can count as digits.

local _, ns = ...
local L = ns.locale
local R = L.reader

local function normalize(desc)
    return (desc:gsub("([0-9]),([0-9][0-9][0-9])", "%1%2"))
end

-- "<seconds>초에 걸쳐 ... <amount>..." up to the end of the sentence, when that sentence heals.
local function parseHot(desc)
    for seconds, before, amount, after in desc:gmatch("([0-9]+%.?[0-9]*)초에 걸쳐 ([^%.]-)([0-9]+)([^%.]*)") do
        local words = before .. after
        if (words:find("회복", 1, true) or words:find("치유", 1, true)) and not words:find("피해", 1, true)
            and not words:find("마나", 1, true) then
            return tonumber(amount), tonumber(seconds)
        end
    end
end

-- "대상으로부터 3초마다 11의 생명력을 흡수합니다. 30초 동안 지속됩니다." (Siphon Life, Drain Life)
local DRAIN = R("([0-9]+)초마다 ([0-9]+)의 생명력을 흡수.-([0-9]+)초 동안 지속", "ias")

L.register({
    tag = "koKR",
    normalize = normalize,
    parseHot = parseHot,
    spells = {
        ["Siphon Life"] = DRAIN,
        ["Drain Life"] = DRAIN,
        -- "적을 질병에 감염시켜 24초에 걸쳐 총 128의 암흑 피해를 입힙니다."
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("([0-9]+)초에 걸쳐 [^%.]-([0-9]+)의 [^%.]-피해", "st")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "야수에 정신을 집중하는 동안 매초마다 20의 생명력을 치료합니다. 5초 동안 지속됩니다."
        ["Mend Pet"] = R("매초마다 ([0-9]+)의 생명력.-([0-9]+)초 동안 지속", "as"),
        -- "시전자가 정신을 집중하는 동안 10초 동안 1초마다 12의 생명력을 시전자의 소환수에게 이전합니다."
        ["Health Funnel"] = R("([0-9]+)초 동안 ([0-9]+)초마다 ([0-9]+)의 생명력", "sia"),
        -- "... 생명력을 매 2초마다 5만큼 회복시키게 합니다. 5분 동안 지속됩니다."
        ["Healing Stream Totem"] = L.totem("([0-9]+)분 동안 지속", "매 ([0-9]+)초마다 ([0-9]+)만큼", false),
        -- "적에게는 즉시, 그리고 2초 동안 1초마다 45의 신성 피해를 입히며, 아군에게는 같은 주기로 134만큼 생명력을
        -- 회복시킵니다."
        ["Penance"] = function(desc)
            local seconds, interval = desc:match("([0-9]+)초 동안 ([0-9]+)초마다")
            local amount = desc:match("아군에게는[^%.]-([0-9]+)만큼")
            seconds, interval, amount = tonumber(seconds), tonumber(interval), tonumber(amount)
            if seconds and interval and amount and interval > 0 then return amount * seconds / interval, seconds, interval end
        end,
    },
    names = {
        ["Rejuvenation"] = { "회복" }, ["Regrowth"] = { "재생" }, ["Renew"] = { "소생" },
        ["Riptide"] = { "성난 해일" }, ["Wild Growth"] = { "급속 성장" }, ["Swiftmend"] = { "신속한 치유" },
        ["Bloom"] = { "피워내기" }, ["Siphon Life"] = { "생명력 착취" }, ["Drain Life"] = { "생명력 흡수" },
        ["Devouring Plague"] = { "파멸의 역병" }, ["Mend Pet"] = { "동물 치료" },
        ["Health Funnel"] = { "생명력 집중" }, ["Healing Stream Totem"] = { "치유의 토템" },
        ["Penance"] = { "회개" }, ["Lightwell"] = { "빛샘" }, ["First Aid"] = { "응급치료" },
        ["Food"] = { "음식" }, ["Drink"] = { "음료" },
    },
})
