# Ideal Dungeon Level Explorer (IDLE) — WoW Forever

**Status:** Published on CurseForge and Wago (v1.1.0 live).

**Holding pen:** Ruins of Lordaeron pickup level (15 vs 16) - the shipped 16 stands until a level-15 character can test the quest pickup in game.

A super lightweight in-game reference: for every dungeon, the level you can pick up **all** of its quests, and the level you can realistically **complete** them all — so you can run each dungeon once, with every quest, at the right level. No quest lists, no libraries, no dependencies.

Author: Rose (for Thaxtin)

License: MIT License — Copyright (c) 2026 Thaxtin (see the LICENSE file).

The panel carries the IDEAL seal as a faint gold watermark — the maker's mark shared across the Ideal addon family (art: `IdealMark.tga`, drawn for the family). In game, the panel's title carries the running version (read live from the addon, so it never goes stale), and its footer credits Thaxtin and points to the other Ideal addon, Ideal Reminder System.

## Use
- Click the crimson pupil button on the minimap (drag it to move it), or type `/idle`.
- Inside the panel, one controls line sits just below the legend, before the list: **Click a row: Dungeon Journal | Shift+click: mark Done**, with the **Notify on level-up** checkbox on the same line at the left, and the instruction text centred beside it.
- **Titan Panel plugin (1.3.0, optional):** if Titan Panel is installed, IDLE also appears on the bar — crimson pupil icon, "IDLE: N ready" — with a hover tooltip listing what's in your one-run window now and what opens next, and click-to-open for the panel. Fully guarded: without Titan, IDLE works exactly as before, and Titan is only an OptionalDep.
- Release notes live in [CHANGELOG.md](CHANGELOG.md).
- Each row sits on a translucent coloured bar showing its state against your character's level: **red** = not ready yet, **gold** = you can pick up all the quests but you are not high enough to finish them all yet, **green** = ideal dungeon level (the window to finish everything in one run), **grey** = you have outleveled this dungeon, **blue** = completed (marked done). A legend with the five colours sits at the top of the panel, under the title.
- Every Pick up level is filled and verified — there are no TBDs left (see Data).

## Install
1. Unzip so the `IdealDungeonLevelExplorer` folder sits in `World of Warcraft/_forever_/Interface/AddOns/`
2. Make sure `IdealDungeonLevelExplorer/IdealDungeonLevelExplorer.toc` is in that folder.
3. In game: AddOns list → enable **Ideal Dungeon Level Explorer**. It loads only on WoW Forever (interface 16001).

## Data
Both factions' quest sets, fully re-audited Dec 3, 2026: pickup levels from the Forever game database (WoWSoD / Wowhead Forever), cross-checked against Exehn's ForeverDungeonJournal data and QuestieDB, with Wowhead's published At Level scale for the complete-all column. (One earlier source, ByteTavern, was retired during the audit after producing several wrong numbers.) Rows are hand-ordered so the complete-all column climbs steadily. Level-60 endgame chain quests (Dungeon Set 2, Ahn'Qiraj scepter, Quel'Serrar), class-only quests, and attunements are excluded from the pickup numbers. Maintained monthly: sources are re-checked and the version bumped when numbers change.

## Reporting a problem

```
Reporting a problem? Copy this and fill it in — and post it in CurseForge Comments:
Version:
What happened:
What you expected instead:
Screenshot or error text, if you have it:
Dungeon:
Your faction and level:
What IDLE shows vs. what the game showed you:
A screenshot settles most number questions fast — the live game always wins.
```
