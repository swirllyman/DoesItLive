-- DoesItLive: other client languages
-- Tracking.lua reads English spell descriptions and keeps HoTs under their English names (HOTS, the options'
-- spell list, colors). This file lets other languages add their own wording for the same readings, and turns a
-- spell's name in any language into its English one. Each language is one file (Locale_deDE.lua, ...) loaded after
-- this one and before Tracking.lua, which calls
--
--     ns.locale.register({
--         tag = "deDE",
--         normalize = function(desc) ... end,  -- its number formats to Lua's ("1.132" -> "1132"), before the rest
--         parseHot = function(desc) ... end,   -- total healing and seconds of "heals N over S sec", or nil
--         spells = {                           -- English name -> function(desc): total, seconds, seconds per tick
--             ["Siphon Life"] = function(desc) ... end, ...  -- for the spells whose tooltip isn't "N over S sec"
--         },
--         names = { ["Renew"] = { "Erneuerung" }, ... },  -- English name -> names in this language
--     })
--
-- A language's parseHot reads healing only (never damage or mana): it also decides whether an unknown spell, a
-- bandage or food heals over time. The English patterns in Tracking.lua always run first and are unchanged.
-- Descriptions they don't read go to every registered language in registration order, whatever GetLocale() says:
-- one language's patterns can't match another's text (DoesItDie found GetLocale() answering enUS on a German client).
-- The wording is Forever's own tooltips from Wowhead's tooltip API (tools/data/locale_tooltips.json); none of it is
-- verified on a non-English client yet, except Russian Renew (a player's /dil echo, 2026-12-06).

local _, ns = ...

local L = { languages = {} }
ns.locale = L

function L.register(language)
    assert(type(language) == "table" and type(language.tag) == "string", "DoesItLive: a language needs a tag")
    table.insert(L.languages, language)
end

---------------------------------------------------------------------------
-- Names
---------------------------------------------------------------------------

-- Spell IDs of the spells Tracking.lua and Settings.lua know by name: Classic rank 1, plus Forever's own ranks
-- where they have their own IDs (Wowhead, Forever data). Every rank of a spell shares its name, so one ID gives the
-- client's name for all of them; the casts' own IDs are checked first.
L.SPELL_IDS = {
    ["Rejuvenation"] = { 774 }, ["Regrowth"] = { 8936 }, ["Renew"] = { 139 },
    ["Riptide"] = { 408521, 1239242, 1239243 }, ["Wild Growth"] = { 408120, 1238214, 1238215 },
    ["Swiftmend"] = { 18562 }, ["Bloom"] = { 1328621 },
    ["Siphon Life"] = { 18265 }, ["Drain Life"] = { 689 }, ["Devouring Plague"] = { 2944 },
    ["Mend Pet"] = { 136 }, ["Health Funnel"] = { 755 },
    ["Healing Stream Totem"] = { 5394 }, ["Penance"] = { 402174, 1240720, 1240721 },
    ["Lightwell"] = { 724 }, ["Lightwell Renew"] = { 7001 },
    ["First Aid"] = { 746 }, ["Food"] = { 433 }, ["Drink"] = { 430 },
}

local byID, byName = {}, {}   -- spell ID -> English name; another language's name -> English name
local namesOf = {}            -- English name -> { name = true, ... } in every language known
local clientNamesAdded = false

local function addName(english, name)
    if type(name) ~= "string" or name == "" then return end
    namesOf[english] = namesOf[english] or { [english] = true }
    namesOf[english][name] = true
    if name ~= english and byName[name] == nil then byName[name] = english end
end

for english, ids in pairs(L.SPELL_IDS) do
    addName(english, english)
    for _, id in ipairs(ids) do byID[id] = english end
end

-- The registered languages' names and, once the client can answer, its own name for each known ID (whatever the
-- language: this covers languages without a file too). Returns what was added, for the log.
function L.addNames(getName)
    for _, language in ipairs(L.languages) do
        for english, names in pairs(language.names or {}) do
            for _, name in ipairs(names) do addName(english, name) end
        end
    end
    local added = {}
    if getName and not clientNamesAdded then
        for english, ids in pairs(L.SPELL_IDS) do
            for _, id in ipairs(ids) do
                local ok, name = pcall(getName, id)
                if ok and type(name) == "string" and name ~= "" and not (ns.isSecret and ns.isSecret(name)) then
                    if name ~= english and byName[name] == nil then added[#added + 1] = name .. " = " .. english end
                    addName(english, name)
                    clientNamesAdded = true
                end
            end
        end
    end
    table.sort(added)
    return added
end

-- The English name of a spell from its name in the client's language (and its ID, when known); the name itself
-- when it's English already or unknown.
function L.englishName(name, spellID)
    if type(spellID) == "number" and not (ns.isSecret and ns.isSecret(spellID)) and byID[spellID] then
        return byID[spellID]
    end
    if type(name) ~= "string" or (ns.isSecret and ns.isSecret(name)) then return name end
    return byName[name] or name
end

-- Whether `name` is the English spell's name in any known language.
function L.isName(english, name)
    local names = namesOf[english]
    return names ~= nil and type(name) == "string" and not (ns.isSecret and ns.isSecret(name)) and names[name] == true
end

-- Every known name of the English spell (English first).
function L.names(english)
    local list = { english }
    for name in pairs(namesOf[english] or {}) do
        if name ~= english then list[#list + 1] = name end
    end
    return list
end

---------------------------------------------------------------------------
-- Descriptions
---------------------------------------------------------------------------

-- The first registered language that reads `desc` as healing over time: total, seconds, the language's tag.
function L.parseHot(desc)
    if type(desc) ~= "string" then return nil end
    for _, language in ipairs(L.languages) do
        if language.parseHot then
            local total, seconds = language.parseHot(language.normalize and language.normalize(desc) or desc)
            total, seconds = tonumber(total), tonumber(seconds)
            if total and seconds and total > 0 and seconds > 0 then return total, seconds, language.tag end
        end
    end
end

-- A spell whose tooltip isn't "N over S sec" (Tracking.lua's HOTS entries with their own reader), in the first
-- language that reads it: total, seconds, seconds per tick.
function L.parseSpell(english, desc)
    if type(desc) ~= "string" then return nil end
    for _, language in ipairs(L.languages) do
        local read = language.spells and language.spells[english]
        if read then
            local total, seconds, interval = read(language.normalize and language.normalize(desc) or desc)
            total, seconds, interval = tonumber(total), tonumber(seconds), tonumber(interval)
            if total and seconds and total > 0 and seconds > 0 then return total, seconds, interval end
        end
    end
end

-- Readers for the usual shapes, so the language files stay lists of patterns. `order` names what the pattern's
-- captures are, by letter: a(mount per tick), t(otal), s(econds), i(nterval), m(inutes). Missing interval = 1.
function L.reader(pattern, order)
    return function(desc)
        local caps = { desc:match(pattern) }
        if #caps == 0 then return nil end
        local v = {}
        for k = 1, #order do v[order:sub(k, k)] = tonumber(caps[k]) end
        local seconds = v.s or (v.m and v.m * 60)
        local interval = v.i or 1
        if not seconds or interval <= 0 then return nil end
        local total = v.t or (v.a and v.a * seconds / interval)
        if not total then return nil end
        return total, seconds, interval
    end
end

-- Several readers: the first that reads it.
function L.first(...)
    local readers = { ... }
    return function(desc)
        for _, read in ipairs(readers) do
            local total, seconds, interval = read(desc)
            if total then return total, seconds, interval end
        end
    end
end

-- Readers that need two separate matches (Healing Stream Totem: "for 5 min" and "5 every 2 seconds").
function L.totem(minutesPattern, amountPattern, amountFirst)
    return function(desc)
        local minutes = tonumber(desc:match(minutesPattern))
        local x, y = desc:match(amountPattern)
        local amount, interval = tonumber(x), tonumber(y)
        if not amountFirst then amount, interval = interval, amount end
        if minutes and amount and interval and interval > 0 then
            return amount * minutes * 60 / interval, minutes * 60, interval
        end
    end
end

-- Whether to log a description nothing read (once per spell per session), so a play session collects the wording
-- of a language that isn't read yet. Only text that doesn't look English.
local ENGLISH_WORDS = { the = true, heals = true, health = true, ["and"] = true, ["for"] = true, over = true,
    of = true, to = true, your = true, you = true, damage = true }
local loggedUnread = {}
function L.shouldLogUnread(spellID, desc)
    if type(desc) ~= "string" or desc == "" or loggedUnread[spellID or desc] then return false end
    for word in desc:gmatch("%a+") do
        if ENGLISH_WORDS[word:lower()] then return false end
    end
    loggedUnread[spellID or desc] = true
    return true
end
