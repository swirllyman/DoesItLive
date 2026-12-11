"""Runs WoW: Forever's own tooltips in every client language (tools/data/locale_tooltips.json, from Wowhead's
tooltip API) through the real tracking code (Tracking.lua with Locale.lua and every language file the .toc loads),
and checks what it would track: the spell's English name from its local one, and the total, seconds and tick
interval it reads. English patterns run first, as in game, so this also checks that no language's patterns misread
another's text (damage, mana, direct heals). Then a Russian Renew is cast and must show up on the bar.

    pip install lupa
    python tools/test_locale.py
"""
import json
import locale
import os
import sys

locale.setlocale(locale.LC_CTYPE, "C")  # as in WoW: Lua's %d and %s follow the C library's locale

import lupa.lua51 as lupa51  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import test_load  # noqa: E402
import test_tracking  # noqa: E402

DATA = json.load(open(os.path.join(HERE, "data", "locale_tooltips.json"), encoding="utf-8"))

# The spell IDs the tooltips were fetched with (Locale.lua's SPELL_IDS has the ones the addon uses).
SPELL_IDS = {
    "Rejuvenation": 774, "Regrowth": 8936, "Regrowth 9": 9858, "Renew": 139, "Riptide": 408521,
    "Wild Growth": 408120, "Siphon Life": 18265, "Drain Life": 689, "Devouring Plague": 2944, "Mend Pet": 136,
    "Health Funnel": 755, "Healing Stream Totem": 5394, "Penance": 402174, "Swiftmend": 18562, "Bloom": 1328621,
    "Lightwell": 724, "First Aid": 746, "Heavy Runecloth": 18610, "Food": 433, "Drink": 430, "Corruption": 172,
    "Flash Heal": 2061, "Tranquility": 740, "Holy Nova": 15237, "Prayer of Healing": 596,
}

# English name each key's spell is kept under.
ENGLISH = {"Regrowth 9": "Regrowth", "Heavy Runecloth": "First Aid"}

# What should be tracked: (total, seconds, seconds per tick), or None for nothing. Bandages and food say different
# amounts in English (Forever's own numbers) than in the other languages (Classic's), hence the second table.
EXPECTED = {
    "Rejuvenation": (32, 12, 3), "Regrowth": (91, 21, 3), "Regrowth 9": (994, 21, 3), "Renew": (45, 15, 3),
    "Riptide": (445, 15, 3), "Wild Growth": (336, 7, 1), "Siphon Life": (110, 30, 3), "Drain Life": (50, 5, 1),
    "Devouring Plague": (128, 24, 3), "Mend Pet": (100, 5, 1), "Health Funnel": (120, 10, 1),
    "Healing Stream Totem": (750, 300, 2), "Penance": (268, 2, 1),
    "First Aid": (84, 6, 3), "Heavy Runecloth": (2504, 8, 1), "Food": (73, 18, 3),
    # Not healing over time (or not ours to show): nothing.
    "Swiftmend": None, "Bloom": None, "Lightwell": None, "Drink": None, "Corruption": None, "Flash Heal": None,
    "Tranquility": None, "Holy Nova": None, "Prayer of Healing": None,
}
NOT_OURS = {"Corruption", "Flash Heal", "Tranquility", "Holy Nova", "Prayer of Healing"}  # names not in Locale.lua
EXPECTED_NOT_ENGLISH = {"First Aid": (66, 6, 3), "Heavy Runecloth": (2000, 8, 1), "Food": (59, 18, 3)}

# Extra cases: what the game may print that Wowhead doesn't.
EXTRA = [
    # A Russian player's /dil echo (CurseForge, 2026-12-06).
    ("ruRU", "Обновление", "Излечение цели на 50 ед. в течение 15 сек.", "Renew", (50, 15, 3)),
    # "ё" for "е" (ещё), and a thousands separator (plain and non-breaking space).
    ("ruRU", "Восстановление", "Исцеление дружественной цели на 989 в 1 103 ед. и ещё 1 094 ед. в течение 21 сек.",
     "Regrowth", (1094, 21, 3)),
    # Thousands separators and decimal commas.
    ("deDE", "Verjüngung", "Heilt beim Ziel 12 Sek. lang 1.776 Punkt(e) Schaden.", "Rejuvenation", (1776, 12, 3)),
    ("esES", "Renovar", "Cura el objetivo en 1.830 p. de daño durante 15 s.", "Renew", (1830, 15, 3)),
    ("ptBR", "Renovar", "Cura 1.830 pontos de vida do alvo ao longo de 15 s.", "Renew", (1830, 15, 3)),
    ("frFR", "Rénovation", "Rend 1 830 points de vie à la cible en 15 sec.", "Renew", (1830, 15, 3)),
    ("koKR", "소생", "15초에 걸쳐 대상의 생명력을 총 1,830만큼 회복시킵니다.", "Renew", (1830, 15, 3)),
    ("zhCN", "恢复", "治疗目标，在15秒内恢复总计1,830点生命值。", "Renew", (1830, 15, 3)),
    # Traditional Chinese (zhTW): the same wording in traditional characters (unverified on a zhTW client).
    ("zhCN", "回春術", "治療目標，在12秒內恢復總計776點生命值。", "Rejuvenation", (776, 12, 3)),
    ("zhCN", "愈合", "治療友方目標，恢復89至103點生命值，並在21秒內恢復額外的91點生命值。", "Regrowth", (91, 21, 3)),
    ("zhCN", "生命虹吸", "每3秒將目標的11點生命值轉移給施法者，持續30秒。", "Siphon Life", (110, 30, 3)),
]


def main():
    os.environ["LC_ALL"] = "C"
    lua = lupa51.LuaRuntime(unpack_returned_tuples=True)
    lua.execute(test_load.FAKE_WOW)
    lua.execute(test_tracking.SETUP)
    ns = test_load.load_addon(lua)
    lua.globals().T = ns.tracking
    lua.globals().NS = ns
    lua.execute('fireEvent("ADDON_LOADED", "DoesItLive")')
    read = lua.eval("""function(name, desc)
        local spec, total, seconds, interval = T.readSpell(name, desc)
        if not total then return nil end
        return total, seconds, interval
    end""")
    english_name = ns.locale.englishName
    failures, checked = [], 0

    def check(where, local_name, desc, english, wanted, spell_id=None):
        nonlocal checked
        checked += 1
        got_name = english_name(local_name, spell_id)
        if got_name != english:
            failures.append(f"{where}: {local_name!r} is kept as {got_name!r}, wanted {english!r}")
            return
        result = read(got_name, desc)
        got = None if result is None else tuple(round(v, 3) for v in result)
        if got != wanted:
            failures.append(f"{where}: {desc!r}\n    got {got}, wanted {wanted}")

    for tag, cases in DATA.items():
        if tag.startswith("_"):
            continue
        for key, (local_name, desc) in sorted(cases.items()):
            wanted = EXPECTED[key]
            if tag != "enUS":
                wanted = EXPECTED_NOT_ENGLISH.get(key, wanted)
            english = local_name if key in NOT_OURS else ENGLISH.get(key, key)  # not ours: no English name known
            # By name alone (a rank whose ID isn't known), and by name and ID.
            check(f"{tag} {key}", local_name, desc, english, wanted)
            if key not in NOT_OURS:
                check(f"{tag} {key} (id)", local_name, desc, english, wanted, SPELL_IDS[key])
    for tag, local_name, desc, english, wanted in EXTRA:
        check(f"{tag} extra", local_name, desc, english, wanted)

    # No name stands for two spells.
    seen = {}
    for tag, cases in DATA.items():
        if tag.startswith("_"):
            continue
        for key, (local_name, _) in cases.items():
            if key in NOT_OURS:
                continue
            english = ENGLISH.get(key, key)
            if seen.setdefault(local_name, english) != english:
                failures.append(f"{local_name!r} is both {seen[local_name]} and {english}")

    # A Russian client end to end: Renew cast on yourself shows on your bar, under its English name, and the Bloom
    # talent is found by its Russian name.
    scenario = r"""
    spells[139] = { "Обновление", "Излечение цели на 50 ед. в течение 15 сек." }
    spells[774] = { "Омоложение", "Излечение цели на 32 ед. в течение 12 сек." }
    cast(139, "Joe Gg")
    local left = T.remaining("player")
    if math.floor(left + 0.5) ~= 50 then error("Russian Renew on the player: " .. tostring(left)) end
    local found
    for _, line in ipairs(DoesItLiveDB.log) do if line:find("ESTIMATE Renew on", 1, true) then found = true end end
    if not found then error("no ESTIMATE Renew line") end
    -- Out of combat its aura (by its Russian name) keeps it.
    aura("player", 139, 15, clock + 15)
    T.checkUnit("player")
    if math.floor(T.remaining("player") + 0.5) ~= 50 then error("the Russian aura dropped Renew") end
    -- Bloom by the talent tree's Russian name.
    GetNumTalentTabs = function() return 1 end
    GetNumTalents = function() return 1 end
    GetTalentInfo = function() return "Цветение", "", 1, 1, 1 end
    T.updateBloom()
    if not T.bloomState.known then error("Bloom by its Russian name wasn't found") end
    """
    try:
        lua.execute(scenario)
    except lupa51.LuaError as e:
        failures.append("Russian scenario: " + str(e).splitlines()[0])

    if failures:
        print("\n".join(failures))
        print(f"FAILED: {len(failures)} of {checked} cases")
        sys.exit(1)
    print(f"OK: {checked} tooltips in {len([t for t in DATA if not t.startswith('_')])} languages, "
          "and a Russian Renew end to end")


if __name__ == "__main__":
    main()
