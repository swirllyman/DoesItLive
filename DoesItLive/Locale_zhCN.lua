-- DoesItLive: Chinese (zhCN and zhTW) spell descriptions and names. Registers itself with Locale.lua.
-- Forever's own Simplified Chinese tooltips (Wowhead, tools/data/locale_tooltips.json). Wowhead has no Traditional
-- Chinese for Forever; DoesItDie found the zhTW client's text to be the same wording in traditional characters
-- (its issue #20), so the traditional characters the patterns use are turned into simplified ones first
-- (TRADITIONAL; unverified on a zhTW client). How it differs from English:
--   * "治疗目标，在15秒内恢复总计830点生命值。" (Renew), "并在21秒内恢复额外的994点生命值。" (Regrowth): seconds,
--     then 恢复 (restore) and the amount of 点生命值 (health); damage is 点伤害, mana 点法力值
--   * numbers: "1,132" as in English
-- Digits are spelled [0-9]: %d follows the C library's locale, under which bytes of Chinese text can count as digits.
-- No bracket sets of Chinese characters either: Lua's patterns work on bytes.

local _, ns = ...
local L = ns.locale
local R = L.reader

local TRADITIONAL = {
    ["內"] = "内", ["復"] = "复", ["點"] = "点", ["將"] = "将", ["標"] = "标", ["續"] = "续", ["鐘"] = "钟",
    ["為"] = "为", ["來"] = "来", ["複"] = "复", ["總"] = "总", ["計"] = "计", ["額"] = "额", ["轉"] = "转",
    ["給"] = "给", ["寵"] = "宠", ["療"] = "疗", ["傷"] = "伤", ["圖"] = "图",
    ["騰"] = "腾",
}

local function normalize(desc)
    desc = desc:gsub("[\192-\255][\128-\191]*", TRADITIONAL)
    return (desc:gsub("([0-9]),([0-9][0-9][0-9])", "%1%2"))
end

-- "在<seconds>秒内...恢复...<amount>点生命值"
local function parseHot(desc)
    local seconds, between, amount = desc:match("([0-9]+%.?[0-9]*)秒内(.-)([0-9]+)点生命值")
    if seconds and between:find("恢复", 1, true) and not between:find("伤害", 1, true) then
        return tonumber(amount), tonumber(seconds)
    end
end

L.register({
    tag = "zhCN",
    normalize = normalize,
    parseHot = parseHot,
    spells = {
        -- "每3秒将目标的11点生命值转移给施法者，持续30秒。"
        -- "每1秒从目标身上吸取10点生命值并转移给施法者，持续5秒。"
        ["Siphon Life"] = R("每([0-9]+)秒.-([0-9]+)点生命值.-持续([0-9]+)秒", "ias"),
        ["Drain Life"] = R("每([0-9]+)秒.-([0-9]+)点生命值.-持续([0-9]+)秒", "ias"),
        -- "使目标患上疾病，在24秒内造成总计128点暗影伤害，并为施法者恢复等量的生命值。"
        ["Devouring Plague"] = function(desc)
            local total, seconds = L.reader("([0-9]+)秒内造成.-([0-9]+)点", "st")(desc)
            if total then return total, seconds, 3 end
        end,
        -- "集中注意力为宠物治疗，令其每秒恢复20点生命值。持续5秒。"
        ["Mend Pet"] = R("每秒.-([0-9]+)点生命值.-持续([0-9]+)秒", "as"),
        -- "只要施法者持续引导，就会每秒为施法者的宠物恢复12点生命值，持续10秒。"
        ["Health Funnel"] = R("每秒.-([0-9]+)点生命值.-持续([0-9]+)秒", "as"),
        -- "...每2秒对半径30码范围内的所有小队成员恢复5点生命值，持续5分钟。"
        ["Healing Stream Totem"] = L.totem("持续([0-9]+)分钟", "每([0-9]+)秒.-恢复([0-9]+)点生命值", false),
        -- "...或为一名盟友恢复134点生命值，并在接下来的2秒内每1秒重复一次效果。"
        ["Penance"] = R("盟友恢复([0-9]+)点生命值.-([0-9]+)秒内每([0-9]+)秒", "asi"),
    },
    names = {
        ["Rejuvenation"] = { "回春术", "回春術" }, ["Regrowth"] = { "愈合" }, ["Renew"] = { "恢复", "恢復" },
        ["Riptide"] = { "激流" }, ["Wild Growth"] = { "野性成长", "野性成長" },
        ["Swiftmend"] = { "迅捷治愈", "迅捷治癒" }, ["Bloom"] = { "绽放", "綻放" },
        ["Siphon Life"] = { "生命虹吸" }, ["Drain Life"] = { "吸取生命" },
        ["Devouring Plague"] = { "噬灵瘟疫", "噬靈瘟疫" }, ["Mend Pet"] = { "治疗宠物", "治療寵物" },
        ["Health Funnel"] = { "生命通道" }, ["Healing Stream Totem"] = { "治疗之泉图腾", "治療之泉圖騰" },
        ["Penance"] = { "苦修" }, ["Lightwell"] = { "光明之泉" }, ["First Aid"] = { "急救" },
        ["Food"] = { "进食", "進食" }, ["Drink"] = { "喝水" },
    },
})
