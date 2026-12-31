# Ideal Dungeon Level Explorer

**Status:** Published — v1.3.1 live on [CurseForge](https://www.curseforge.com/wow/addons/ideal-dungeon-level-explorer), [Wago](https://addons.wago.io/addons/ideal-dungeon-level-explorer) and [WoWInterface](https://www.wowinterface.com/downloads/info27403-IdealDungeonLevelExplorer.html).

**One and done, no quest left behind.**

Ideal Dungeon Level Explorer is a lightweight reference built specifically for WoW Forever — not a port of anything. It works out of the box on sensible defaults: install it, and it is already doing its job.

### Description

#### What it does

For every dungeon in WoW Forever, IDLE tells you the two levels that matter: the level you can pick up all of its quests, and the ideal level you can finish them all. Wait for the right level, run the dungeon once, and never go back because a quest chain turned up two levels later.

#### Features

- **Pick up ALL** — the level at which you can pick up every quest a dungeon has for your faction
- **Complete ALL** — the ideal level you can finish them all
- Both factions covered — the panel, the level-up notices and the Titan plugin all read your character's faction themselves; no button, no toggle, no setting
- Level-up notifications the moment a dungeon's pickup or ideal level opens, with a tick in the panel to silence them
- Shift+click a row to mark a dungeon Done, per character; Done dungeons stop counting and stop notifying
- Click a row to open that dungeon in the Dungeon Journal addon, if you have it
- Its own small bar — "IDLE: N ready" on screen whether or not you run Titan Panel, with a tooltip showing what's in your window now and what opens next; it snaps to the other Ideal bars into one strip — drag the strip to move it, pull a bar away to break it loose — both sides disconnect and the gap closes — drop it back to snap in, middle included; Lock bar and Snap ticks in the right-click menu and panel, hide it from any right-click menu
- Optional Titan Panel plugin — the same readout and tooltip on your Titan bar
- A resizable panel — drag the grip marks on its top or bottom edge to see more dungeons at once; it remembers the height
- A minimap button (drag it where you like, or hide it from the panel) and one slash command: /idle

#### How it works

One small panel, sorted by completion level. Each row sits on a coloured bar showing the dungeon's state against your level: red — not ready yet · gold — you can pick up all the quests but can't finish them all yet · green — the ideal level · grey — outleveled · blue — marked Done. Dungeons your faction has no quests for say so plainly ("no Horde quests" / "no Ally quests").

Example: Wailing Caverns — at level 15 you can pick up all of its quests; at 19, its ideal level, you can finish them all in one run. IDLE tracks that window for every dungeon, for your character, as you level.

The numbers are the game's own Forever quest data, cross-checked against Forever sources and audited end to end — both factions, every dungeon — in December 2026. A handful of Complete ALL figures, the four Scarlet Monastery wings, are judgement calls on the same pattern the rest of the table follows, because no source publishes a per-wing figure. If you find a number that disagrees with the live game, the live game wins — tell us in the Comments.

IDLE has no dependencies and tracks no quests — it answers one question: when to run each dungeon so one run covers every quest. If you run Titan Panel, the plugin appears on its own; without Titan, IDLE is complete as it stands. The Dungeon Journal click is the same — there if you have it, never required. Level-60 endgame chains, class-only quests and attunements are excluded from the pickup numbers.

To install: unzip so the `IdealDungeonLevelExplorer` folder sits in `World of Warcraft/_forever_/Interface/AddOns/` — the folder name must be exactly `IdealDungeonLevelExplorer`. The CurseForge app handles this for you. Upgrading is automatic: your Done marks and settings carry over on their own.

### The Ideal Family

Every Ideal addon by Thaxtin: https://www.curseforge.com/members/IdealThaxtin

- **Ideal Reminder System (IRS)** — Buff, weapon-enchant and item reminders for WoW Forever. Auto class presets, party Soulstone tracking, and click-to-add custom reminders — no IDs to type.
- **Ideal Monster Observation Bank (IMOB)** — Quietly learns the truth about WoW Forever mobs — what they cast, what they drop, and whether they run — from real fights, and banks it for your tooltips.
- **Ideal Gold Overview, Live Display (IGOLD)** — Your gold, day by day: today's net, yesterday, this week and this month, every character's balance and the all-characters total.
- **Ideal One-Click Purveyor, Evaluator & Net (IOPEN)** — Shows whether the profession items in your bags are worth more disenchanted or sold — labelled prices on every bag tooltip, and one click to process them.

### Bug Report Template

Reporting a problem? Copy this and fill it in — and post it in CurseForge Comments:
Version:
What happened:
What you expected instead:
Screenshot or error text, if you have it:
