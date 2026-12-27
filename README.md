# LibDanpielUI

One settings window for Danpiel's World of Warcraft addons: `/daddons`, in
[EllesmereUI](https://www.curseforge.com/wow/addons/ellesmereui)'s look (its palette, square switches,
one-pixel borders). Each addon registers a page; its own command (`/dlt`, `/dmo`, `/dof`, `/dde`, `/dhtl`,
`/dct`, `/sf`) and the addon menu open the window at that page. In combat the window doesn't open.

Used by [dLootTable](https://github.com/Danpiel/dLootTable),
[dMouseOverCasts](https://github.com/Danpiel/dMouseOverCasts),
[dOutfits](https://github.com/Danpiel/dOutfits), [dDisenchant](https://github.com/Danpiel/dDisenchant),
[dHideTaxiLeave](https://github.com/Danpiel/dHideTaxiLeave), [dCombatText](https://github.com/Danpiel/dCombatText), dKeep, [sFilter](https://github.com/Danpiel/sFilter),
[ChainReactionCompanion](https://github.com/Danpiel/ChainReactionCompanion) and GearSetImprover Forever.

## Embedding

Each addon carries a copy of `LibDanpielUI.lua` and loads it in its `.toc` before its interface files.
The newest copy loaded runs (`MINOR`); the tables addons keep (`style`, the accent) are filled in place,
so a copy loaded later updates them. In the addon:

```lua
local _, ns = ...
local UI = ns.DanpielUI
UI:Register("MyAddon", "My addon", function(host)
	-- runs on every visit: make the widgets once, update them after
end, { icon = "inv_misc_gear_01" })
```

Add `LibDanpielUIDB` to the addon's `## SavedVariables`: the window then opens where the player left it.

The API is listed at the top of [LibDanpielUI.lua](LibDanpielUI.lua): `Register`, `Menu`, `Section`,
`Switch`, `Setting`, `Edit`, `Choice`, `Button`, `Tabs`, `Rows`, `Text` (English, Russian, German, French), the colours in `UI.style` and `UI:Accent()`.
Optional frame methods go through `UI.Try`, as the addons' test stand-ins don't know every one.

`sync.py` copies `LibDanpielUI.lua` into the addons beside this folder (`python sync.py`;
`python sync.py --check` fails when a copy differs). `preview.html` draws the window in a browser.

Until 2.5 the library was LibForeverUI: a copy of that name loaded by an addon not updated yet shares
the same window.

## Tests and releases

`lua5.1 test.lua`, beside dLootTable (its stand-in of the game's API), dHideTaxiLeave and dDisenchant as in the
WoW folder (CI: `.github/workflows/test.yml` clones them). Versions are `2.<MINOR>`: when `MINOR` names a
version without a tag and `CHANGELOG.md` has its section, `auto-release.yml` tags it and `release.yml`
publishes `LibDanpielUI.lua` as a GitHub release.

## Licence

MIT, see [LICENSE](LICENSE).
