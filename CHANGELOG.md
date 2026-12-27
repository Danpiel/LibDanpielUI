# LibDanpielUI changelog

Versions are `2.<MINOR>`: the `MINOR` in `LibDanpielUI.lua`. The newest copy an addon loads runs.

## 2.7

- **Names in Russian on an English client.** The game's font file for western clients has no Cyrillic, so a
  Russian name came out as a row of boxes. Texts now have a file for every alphabet, as the game's own do.
- **`UI:Font`, `UI:FontObject` and `UI:FontLoads`** for the addons' own texts, edit boxes and button labels. A font
  file the game has not read yet is asked for again, and the texts made meanwhile take it in place.

## 2.6

- **The window has one size.** It no longer grows, shrinks or changes scale from page to page: every page
  opens in the same 660 x 600 room. A page registered without `width` and `height` fills it, one with
  them keeps its own size, and a larger one is scaled down into it.
- **The window remembers its place.** It opens where you left it, after `/reload` and on other
  characters too. The addon's .toc needs `LibDanpielUIDB` in `## SavedVariables`.
- **More languages.** `UI.Text(en, ru, de, fr)`: German and French besides Russian.
- **`UI:Edit`**: a settings row with a text box.

## 2.5

- **Renamed from LibForeverUI.** The file is `LibDanpielUI.lua`, the table `_G.LibDanpielUI_1`, an addon's
  handle `ns.DanpielUI`. A copy of the old name still loaded by another addon finds the same table
  (`_G.LibForeverUI_1` points at it), so the window stays one and the older copy steps aside.
- The first release on GitHub.

## 2.4

The settings window Danpiel's addons share (`/daddons`), in EllesmereUI's look: its dark warm panels,
borders and text in white at partial alpha, its accent (the live one when EllesmereUI is loaded, else
its default for the client) and square switches. Pages, sections, switches, settings rows, choice cards
with previews, buttons, tabs and rows.
