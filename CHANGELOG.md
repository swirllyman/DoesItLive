# DoesItLive

## Unreleased

- **Follows the real ticks:** each HoT's heal now leaves the bar when the tick actually lands, and a HoT that's
  dispelled (its tick doesn't come) disappears right away instead of staying until it would have run out. Thanks to
  pelux, whose own HoT addon did this.
- **Count crits (optional):** under What to track, "Count crits (average)" adds your HoTs' usual crits to the heal
  shown, learned from how often their ticks crit. Off by default. Also pelux's idea.
- **Fix:** Swiftmend no longer removes the Rejuvenation or Regrowth from the bar: on Forever it doesn't use them up.
  Thanks to pelux.
- **Fix:** with BetterBlizzFrames' Big Healthbars on, the heal on the player frame filled only the bottom part of
  the health bar. It now covers the bar's full height, as on the target frame. Thanks to skyechuu for the report.

## v0.3.0

- **Other client languages:** your HoTs are now tracked on German, French, Spanish, Brazilian Portuguese, Russian,
  Korean and Chinese (simplified and traditional) clients too. Before, Does It Live only read English spell
  tooltips, so on any other language nothing showed. Not tried on a non-English client yet: if a HoT of yours still
  doesn't show, `/dil echo` and a cast of it print what the addon read, which helps fix it.
- **Fix:** a custom frame path (Advanced tab) with a missing middle part no longer picks up an unrelated frame.

## v0.2.0

- **Search the options:** type in the search box in the options window's title bar (`/dil`) to list every setting that
  matches, grouped by tab, and change them right there.
- **Focus frame:** the heal bar, overheal strip and plus now show on your focus's frame too, when you can assist it
  (Blizzard's, EllesmereUI's or BetterBlizzFrames' focus frame, or another addon's through Advanced > Focus health
  bar). Turn it off under Show on > Friendly focus.
- **EllesmereUI's raid and party frames:** the heal bar now shows on them too, like on Blizzard's. Their health bars
  need the default left-to-right fill: with Vertical or Inverted fill on, nothing is drawn there. Pet frames aren't
  covered yet. Thanks to kk-on-gh, who built it.
- **Bars that fill right to left** (like EllesmereUI's reversed health drain) now get the heal bar mirrored: it grows
  left from the end of the green, and the tops-off icon sits at the bar's left end. Before, it was drawn past the bar's
  right end and only the overheal strip showed, in the wrong place. Thanks to kk-on-gh, who built it.

## v0.1.1

- **Bloom:** with the Restoration talent Bloom, your Rejuvenation and Regrowth count the heal they give as they run
  out (your Spirit) in the healing still to come. Spirit is read out of combat; Swiftmend or a recast ends a HoT without
  it. Turn it off under What to track > Bloom talent.

## v0.1.0

The first release of DoesItLive, the sister addon of DoesItDie: it shows how much healing your HoTs still have to do,
right on the health bar, and whether they'll top the target off.

- **Heal bar:** from the end of the green, the healing your HoTs still have coming, shrinking with every tick. The
  part that would go past full health shows as a thin overheal strip along the bottom, so your real health stays
  readable, and a plus appears at the bar's right end when your HoTs will fill it.
- **Everywhere you heal:** your player frame, the bars under your character (personal resource display), a friendly
  target, your pet's frame, Blizzard's party and raid frames (pet rows too) and friendly nameplates. Friendly players'
  nameplates need their health bars on: untick "show only name" under friendly players in Options > Nameplates.
- **What it tracks**, in groups you can turn on and off: HoTs on others (Rejuvenation, Regrowth, Renew, Riptide, Wild
  Growth), heals on yourself (Siphon Life, Drain Life, Devouring Plague), heals on your pet (Mend Pet, Health Funnel),
  group and placed heals (Healing Stream Totem, a Lightwell's renew, Penance), and bandages, food and anything else
  whose tooltip heals over time. Amounts come from the tooltips, which already include your bonus healing. Wild
  Growth's shrinking ticks, and which party members it reached, are estimated.
- **Settings window** (`/dil`, or Options > AddOns > DoesItLive) with a live preview and presets (Default, Subtle, Per
  HoT, Juicy): where it shows, what it tracks, fill style, one color or a color per HoT, outline, effects (smooth
  motion, flash and spark when a HoT lands, glow, shine, scrolling stripes), the overheal strip, the tops-off icon and
  an optional `+830` text.
- **Works with other addons** like DoesItDie: EllesmereUI's unit frames and nameplates, BetterBlizzFrames' health bars,
  and Platynator, Threat Plates, Plater and other nameplate addons. For any other unit frame addon, pick its health
  bar on the Advanced tab.
- `/dil hots` lists the heals being tracked; `/dil bar 800` shows a fixed amount to try out the look.
