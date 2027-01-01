-- DoesItLive ranks: each HoT rank's tooltip amount, remembered from the open world for use inside instances.
--
-- Inside instances Forever's tooltips give lower ranks the highest rank's healing bonus (Rejuvenation rank 1 reads
-- about 1000 instead of about 170), while they still heal for the open-world number (telifex, CurseForge, 2026-12-31;
-- Regrowth and Wild Growth too; not reproduced by us). So:
--   * In the open world every known rank's tooltip is remembered per character (DoesItLiveCharDB.ranks), cast or not:
--     on entering the world, after combat (not during it: procs), and when gear, spells or talents change.
--   * Inside an instance a rank heals for what was remembered, or its tooltip if that's lower.
--   * The highest rank keeps its live tooltip, which is right there and follows healing gained inside (flasks, loot).
--     Lower ranks don't follow it: they get little of the bonus, so the remembered number is off by little, and low.
--   * A rank with nothing remembered uses its tooltip as before (too high if it's a lower one). It's noted, so the
--     next time outside reads it.
-- Loaded after Tracking.lua, which calls it at runtime.

local _, ns = ...

local isSecret, out, tracking = ns.isSecret, ns.out, ns.tracking

local ranks = {}
ns.ranks = ranks

local SCAN_DELAY = 3 -- seconds after an event: zoning and tooltips have settled, and a burst of events is one scan
local SCAN_TRIES = 3 -- a tooltip the client hasn't loaded yet reads empty: look again this many times

-- Classic's rank IDs, for ranks the spellbook doesn't list. Only the ones you know count, and only if the client gives
-- them the right name (Forever renumbers some).
local RANK_IDS = {
    ["Rejuvenation"] = { 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299 },
    ["Regrowth"] = { 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858 },
    ["Renew"] = { 139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315 },
    ["Riptide"] = ns.locale.SPELL_IDS["Riptide"],
    ["Wild Growth"] = ns.locale.SPELL_IDS["Wild Growth"],
}

-- ranks: spell ID -> { name, total, seconds } (no total: seen, not read outside yet); top: name -> highest rank's ID
local function saved()
    DoesItLiveCharDB = DoesItLiveCharDB or {}
    local db = DoesItLiveCharDB
    db.ranks, db.top = db.ranks or {}, db.top or {}
    return db
end

-- true or false, or nil when the client doesn't say (then nothing is remembered, but what was is used).
local function insideInstance()
    if type(IsInInstance) ~= "function" then return nil end
    local ok, inside = pcall(IsInInstance)
    if not ok or isSecret(inside) then return nil end
    return inside == true or inside == 1
end

local function knows(id)
    for _, fn in ipairs({ IsPlayerSpell or false, IsSpellKnown or false }) do
        local ok, known = pcall(fn or error, id)
        if ok and not isSecret(known) and known == true then return true end
    end
    return false
end

-- The spellbook's ranks of these HoTs.
local function spellbookIDs()
    local found = {}
    local read = C_SpellBook and C_SpellBook.GetSpellBookItemInfo
    if not read then return found end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local future = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.FutureSpell
    for index = 1, 1000 do
        local ok, info = pcall(read, index, bank)
        if not ok or isSecret(info) or type(info) ~= "table" then break end
        local id, kind = info.spellID, info.itemType
        if not isSecret(id) and type(id) == "number" and not isSecret(kind) and (not future or kind ~= future)
            and RANK_IDS[ns.locale.englishName(info.name, id) or false] then
            found[#found + 1] = id
        end
    end
    return found
end

-- Reads every known rank's tooltip, outside instances and combat. Returns whether one couldn't be read.
function ranks.scan()
    if insideInstance() ~= false or ns.inCombat() then return false end
    local db, seen, best, unread, changed = saved(), {}, {}, false, {}
    local function read(id, wanted)
        if seen[id] then return end
        local name, desc = tracking.spellInfo(id)
        if not name or not RANK_IDS[name] or (wanted and name ~= wanted) then return end
        seen[id] = true
        local _, total, seconds = tracking.readSpell(name, desc)
        if not total then
            unread = true
            return
        end
        local old = db.ranks[id]
        if not old or old.total ~= total or old.seconds ~= seconds then
            changed[#changed + 1] = string.format("%s %d=%d", name, id, total)
        end
        db.ranks[id] = { name = name, total = total, seconds = seconds }
        if not best[name] or total / seconds > best[name].rate then best[name] = { id = id, rate = total / seconds } end
    end
    for _, id in ipairs(spellbookIDs()) do read(id) end
    for name, ids in pairs(RANK_IDS) do
        for _, id in ipairs(ids) do if knows(id) then read(id, name) end end
    end
    local noted = {}
    for id in pairs(db.ranks) do noted[#noted + 1] = id end
    for _, id in ipairs(noted) do read(id) end
    -- With a tooltip missing, the highest rank may be the one that's missing: then none gets its live tooltip.
    for name in pairs(RANK_IDS) do db.top[name] = not unread and best[name] and best[name].id or nil end
    if #changed > 0 then
        table.sort(changed)
        out("RANKS open-world amounts: " .. table.concat(changed, ", "))
    end
    return unread
end

local pending = false
local function scanSoon(tries)
    if pending or not (C_Timer and C_Timer.After) then return end
    pending = true
    C_Timer.After(SCAN_DELAY, function()
        pending = false
        local ok, unread = pcall(ranks.scan)
        if not ok then
            if not ranks.errorLogged then out("RANKS ERROR " .. tostring(unread), true) end
            ranks.errorLogged = true
        elseif unread and tries > 1 then
            scanSoon(tries - 1)
        end
    end)
end

local lastLogged = {} -- spell ID -> the last line logged for it

-- What a HoT being tracked heals in total over `seconds`, given its tooltip's total.
function ranks.correct(spellID, name, total, seconds)
    if not RANK_IDS[name] or type(spellID) ~= "number" or isSecret(spellID) then return total end
    local db, inside = saved(), insideInstance()
    local known = db.ranks[spellID]
    if inside == false then
        if not ns.inCombat() then
            db.ranks[spellID] = { name = name, total = total, seconds = seconds }
        elseif not known then
            db.ranks[spellID] = { name = name }
        end
        return total
    end
    if not known then
        known = { name = name }
        db.ranks[spellID] = known
    end
    if db.top[name] == spellID then return total end
    local outside = known.total and known.total * (seconds / known.seconds)
    local line = outside and string.format("open-world %d, tooltip here %d", outside, total)
        or string.format("no open-world amount yet, tooltip here %d may be too high", total)
    if lastLogged[spellID] ~= line then
        lastLogged[spellID] = line
        out(string.format("RANKS %s id=%d: %s", name, spellID, line))
    end
    return outside and math.min(outside, total) or total
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_EQUIPMENT_CHANGED", "SPELLS_CHANGED",
    "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED", "TRAIT_CONFIG_UPDATED" }) do
    pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function() scanSoon(SCAN_TRIES) end)
