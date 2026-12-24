# Changelog - Ideal Dungeon Level Explorer

The single source for this addon's release notes. The in-game What's New tab and the store listings draw from the current entry here. This file carries the published line only: each release's changes since the one before it.

## 1.3.1

- **Tooltip colours:** bar, minimap and Titan tooltips now render identical colours (cream information, grey click lines, gold header) instead of each surface tinting its own way.

## 1.3.0
- **IDLE's own bar:** the ready count now sits on a small standalone bar, on screen by default whether or not Titan Panel is running — the same readout, tooltip and clicks as the Titan and minimap buttons (left click panel, middle click Legacy Challenges, right click Options). Shift + left click and hold drags it; the position is saved. Hide or bring it back with `/idle bar`, the panel's Show bar tick, or the Show bar tick in either right-click menu. The bar never hides itself.
- **Hook line:** the addon's one-liner is now "One and done, no quest left behind." — in the store summaries, the .toc notes and under the title on the About tab.
- **Resizable panel:** drag the grip marks on the panel's top or bottom edge to make it taller or shorter — more dungeons on screen at once, or a smaller panel. The height is remembered. Both edges carry a handle, so the panel grows away from your Titan Panel bar whichever end of the screen it sits on, and neither edge can slide underneath it.
- **Clicks:** middle click is gone from the Titan readout, minimap button and bar. The bar shows or hides from the Show bar tick in any right-click menu, the panel tick, or /idle bar.

## 1.2.0
- **Legacy column:** the dungeon list gains an LC column — LC1, LC2, LC3 for the Legacy Challenge tiers, read from the game itself (never a hard-coded list), and a tag lights when your account's Legacy Challenges show that dungeon complete. Display only: Legacy state never writes a Done mark.
- **Legacy view:** an All / Legacy toggle on the legend row swaps the list to the challenges themselves — criteria as the game words them, grouped by challenge, with real completion state and IDLE's pickup/complete levels beside every dungeon that maps to exactly one.
- **Legacy Challenges button:** a button in the panel's tab row, beside the Dungeons tab, opens the game's Legacy Challenges window; the Titan and minimap buttons open it too, with a middle click (both tooltips say so).
- **Next-change line:** the panel names the next level at which the list changes and what changes there — the line the Titan tooltip has always carried, now in the panel.
- **Closing-soon marker:** the window dungeon whose window closes soonest is bracketed » like this « (ties share it) — run that one first.
- **Legacy flag on the ding:** when a level-up brings an uncompleted Legacy dungeon into the window, the notice names it with its tier.
- **Chat stays clean:** level-up notices are banner and sound only — the chat announcements (ding lines, login catch-up, the once-per-update line) are deleted, not gated. Nothing prints to your chat unless you asked it something.
- **Done marks carry across (fix):** the 1.1.0 settings-store move could leave a player's Done marks behind in the old store when the new one already existed; the move is now a merge, so any marks the old store holds reach the new one on load, untouched where the new store already has its own.
- **Full-name character key (fix):** Done marks are keyed by the character's full name — on Forever the name call returns the surname separately and it was being dropped, so two characters sharing a first name could share one Done set. Marks banked under the old first-name key copy across on login.

## 1.1.0
- **Titan tooltip name, once:** the Titan tooltip printed its name line twice (Titan renders the registered title itself, and the tooltip text repeated it); the name now appears once, at the top.
- **Titan readout fix:** the Titan bar could sit on your old level right after a ding (it re-read your level and the re-read lagged); it now updates with the level the ding itself carried.
- **Minimap right-click menu + drag guard:** the minimap button's right-click opens its own menu (Open Panel, Notify on level-up — no Hide entry; the panel tick is the only hide), its tooltip states its clicks grouped by button, and a drag that moved the button no longer fires its click.
- **Footer:** the panel signature takes its final form — "An Ideal addon by Thaxtin — Ideal Dungeon Level Explorer (/idle)", width-limited to the panel.
- **Text pages scroll inside their text:** the About and What's New pages could be scrolled far past the end of their words, until the text was lost off the top (the client does not limit the scroll offset on its own). Every scroll on those pages now stops at the last line, and both pages now start right under the tabs instead of leaving a gap above the text. The dungeon list never had either fault.
- **Titan "Ideal" category assurance:** Titan pairs its two category lists by position when it builds the plugin menu; IDLE now guarantees its "Ideal" label and its filing key sit at the same position in both lists, and corrects its stored category in Titan's plugin record if anything left it filed elsewhere (Thaxtin's live catch: IDLE sat under Information with an Ideal heading present).
- **Titan right-click menu:** the button's right-click menu opens now (Titan's current menu system needs a function the registry never carried), with an Open Panel entry that calls the same toggle as the left-click, above Titan's own standard options. The plugin also lives under the family "Ideal" heading in Titan's plugin menu, and its plugin-list name is the full addon name.
- **Family panel standard:** the tabs live inside the panel in the house button kit with the gold active-tab underline; the dungeon list gains a visible scrollbar (it hides itself when the whole list fits); the About page is rebuilt in the family's spaced blocks with the data-verified line and the published family list; What's New is trimmed to post-publish entries with its Published line; the footer drops its description.
- The AddOns list shows the coloured Ideal seal; the crimson pupil stays on the minimap button and the Titan readout. Settings now live under the full-name store (migrated automatically on first load).

## 1.0.0
- **First release — published December 6, 2026.** For every WoW Forever dungeon, the level you can pick up all of its quests, and the ideal level you can finish them all: the full table for both factions (read automatically from your character), level-up notices with a centre-screen banner, per-character Done marks, a Titan Panel readout, a hideable minimap button, and a click through to the Dungeon Journal. The icon is the crimson pupil — Blizzard's dungeon glyph is a pupil, not an eye — deep crimson with a gold ring, on the minimap button and the Titan readout.
