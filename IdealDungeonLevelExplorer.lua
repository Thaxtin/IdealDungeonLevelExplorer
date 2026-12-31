-- IdealDungeonLevelExplorer — WoW Forever
-- A single lightweight panel: for every dungeon, the level you can pick up
-- ALL of its quests and the level you can realistically complete them all.
-- No libraries, no dependencies, no combat hooks.
-- 1.5.0: HORDE SUPPORT. The pickup column is faction-specific; the panel,
-- the level-up notifications and the Titan plugin all read the player's
-- own faction (UnitFactionGroup) and show that faction's numbers - no
-- button, no toggle, the addon simply knows. Data re-verified 2026-12-03
-- (full audit, research_notes/idle-horde-dig-20261203): Horde pickup
-- levels from the Forever game database (WoWSoD/Wowhead Forever),
-- cross-checked against Exehn's ForeverDungeonJournal data and
-- QuestieDB. Level-60 endgame chain quests (Dungeon Set 2, AQ scepter,
-- Quel'Serrar), class-only quests and attunements are excluded from the
-- pickup numbers, the same convention the Alliance table always used.
-- 1.6.0: FULL NAME + WHAT'S NEW. The folder and .toc take the addon's
-- full name, IdealDungeonLevelExplorer (Jason's ruling: the full name
-- everywhere the name is used). Internal identifiers deliberately
-- keep the short stem - the SavedVariables variable
-- (IdealDungeonLevelExplorerDB), the Titan registry id and the frame names
-- are not display names, and renaming them would orphan settings.
-- WoW names the on-disk settings FILE after the folder, though, so
-- players keep their Done marks by renaming that file to match
-- (spelled out in the What's New tab and the README). This build
-- also adds the Ideal family's What's New pattern: one chat line on
-- the first login after an update (fresh installs silent) and a
-- What's New tab in the panel.
-- 1.6.1: ABOUT TAB. A third tab carries the same static page Ideal
-- Reminder System's About tab carries - what the addon is, author,
-- license, the other Ideal addon, how-to notes - so the family
-- reads the same in both addons. /idle about opens straight at it.
-- 1.6.2: ABOUT WORDING ALIGNED TO THE FAMILY MASTER COPY
-- (~/workspace/addons/about-tab-master.md, HQ, Jason 2026-12-05):
-- the shared lines and the family one-liners now match the master
-- word-for-word, em dashes included - the About page is identical
-- on every Ideal addon except its family section and its own
-- description and notes.
-- 1.6.3: HELP LINE. The master gained a shared help line (Jason's
-- approval, 2026-12-05), verbatim on every addon, set after the
-- license line. Wording corrected by Jason the same day (1.6.4):
-- support lives in each addon's own CurseForge comments, so the
-- line reads "Questions or bugs: leave a comment on this addon's
-- CurseForge page." The About page here is one flowing text block, so
-- 1.6.5: HIDEABLE MINIMAP BUTTON (house rule, Jason 2026-12-05 -
-- and Jason pulled it forward to before launch). A "Show minimap
-- button" tick box at the panel's bottom-left, persisted as
-- 1.6.7: NEW ICON - the crimson pupil (Jason's pick from six drawn
-- candidates, 2026-12-06). Jason called the old gold Titan eye
-- "janky" and asked why the minimap button couldn't look as good
-- as Fishing Buddy's. (For the record: a custom icon never failed
-- on the minimap button - the GAME's eye failed on the Titan bar
-- in 1.3.1, which is why the drawn eye existed; the minimap button
-- wore the game's eye by Jason's November lightness call.) The
-- design Jason settled on: Blizzard's dungeon glyph is a pupil,
-- not an eye - so the icon is the pupil alone, deep crimson with
-- a gold ring, its slit broader than a dragon's. IdealEye.tga is
-- now that artwork (128x128, cut tight to its ring), and it serves
-- ALL THREE spots: Titan, the minimap button, and the AddOns-list
-- icon (.toc IconTexture). The minimap button drops the LFG-Eye
-- sprite-sheet crop for the shipped file.
-- 1.6.6: the tick box's label and the centred status line ran over
-- each other at the bottom of the panel (Jason's screenshot, live
-- on 1.6.5). The status line is now left-anchored past the label,
-- so the two never share the same strip. Jason offered the What's
-- New or About tabs as alternate homes for the tick box; not
-- needed - and About stays text-only per the family master.
-- IdealDungeonLevelExplorerDB.showMinimap; /idle is the way back in when
-- the button is hidden. The tick box lives on the Dungeons view
-- only, like the Notify box.
-- the family section already stacks and pushes the rest down -
-- the master's flow build note is met by construction.

-- The addon names itself from its own load vararg - the name the
-- game loaded this folder under - so a build can never read another
-- build's .toc by mistake (the 1.6.8-T staging fault, 2026-12-19:
-- a hardcoded name made the test build display the live version).
local ADDON = ...
-- Shared addon table (the per-addon namespace every file in this
-- folder receives): the core publishes the few functions the
-- Titan file pulls from, and Titan.lua publishes its refresh /
-- create hooks back. (Family shape: IRS's BRM table.)
local _, IDLE = ...
IDLE = IDLE or {}
IDLE.AddonName = ADDON

-- Test-build log (house rule, 2026-12-14): non-shipping builds
-- keep quiet diagnostic notes - anomalies only, capped, living in
-- the addon's own store so they ride the logout upload. Stripped
-- whole from shipping builds.
local TEST_BUILD = false  -- shipping build: anomaly log stripped
local LOG_CAP = 20
local function LogAnomaly(msg)
  if not TEST_BUILD then return end
  if type(IdealDungeonLevelExplorerDB) ~= "table" then return end
  local log = IdealDungeonLevelExplorerDB.testLog
  if type(log) ~= "table" then log = {} IdealDungeonLevelExplorerDB.testLog = log end
  log[#log + 1] = msg
  while #log > LOG_CAP do table.remove(log, 1) end
end
IDLE.LogAnomaly = LogAnomaly

-- 1.6.8 (house Rule 6): the settings store carries the full name.
-- 1.2.0: the migration is a MERGE, not an assign-if-absent. The
-- 1.1.0 form only copied when the new store did not exist at all;
-- on Thaxtin's rig the -T and live builds share both global names,
-- and the new store reached his file as a partial table first, so
-- the copy never ran and his Done marks stayed behind in the old
-- store (live miss, caught from his 2026-12-20 SavedVariables).
-- Now: any key the old store holds that the new one lacks copies
-- across on load, doneByChar deep-copied; keys the new store
-- already holds are never overwritten. The .toc keeps declaring
-- both globals until this has shipped.
local function MigrateStore()
  if type(IdealDungeonLevelExplorerDB) ~= "table" then
    IdealDungeonLevelExplorerDB = {}
  end
  if type(IdealDungeonLevelDB) ~= "table" then return end
  local new, old = IdealDungeonLevelExplorerDB, IdealDungeonLevelDB
  for k, v in pairs(old) do
    if new[k] == nil then
      if k == "doneByChar" and type(v) == "table" then
        local copy = {}
        for ck, marks in pairs(v) do
          if type(marks) == "table" then
            local m = {}
            for d, on in pairs(marks) do m[d] = on end
            copy[ck] = m
          else
            copy[ck] = marks
          end
        end
        new.doneByChar = copy
        LogAnomaly("store-merge: doneByChar copied from the legacy store")
      else
        new[k] = v
      end
    end
  end
end
MigrateStore()
IDLE.MigrateStore = MigrateStore

-- name, level range,
--   Alliance pickup-all (number or nil), Alliance pickup display,
--   Horde pickup-all (number or nil), Horde pickup display,
--   complete-all (faction-neutral: the dungeon is no easier or harder
--   by faction - only the quest sets differ)
-- Rows are hand-ordered so the complete-all column climbs steadily
-- down the table (Jason's call: manual order, no auto-sort).
-- Scarlet Monastery wing complete-all values (Graveyard 36, Library
-- 39, Armory 42; Cathedral 37 is Wowhead's published monastery-wide
-- At Level) are JASON'S DEFINITION CALLS (voice, 2026-12-03), not
-- sourced data: no source publishes a per-wing At Level, so Jason set
-- them on the boss+2 pattern the rest of the table follows (final
-- boss Thalnos 34 / Doan 37 / Herod 40, +2). Everything else in this
-- table is sourced per the 2026-12-03 audit.
local DATA = {
  { "Hall of Thanes",               "13-18", 10,  "10",              nil, "no Horde quests", 14 },
  { "Ragefire Chasm",               "13-18", nil, "no Ally quests",  9,   "9",               14 },
  { "Ruins of Lordaeron",           "15-20", 16,  "16",              16,  "16",              18 },
  { "The Deadmines",                "17-26", 16,  "16",              nil, "no Horde quests", 19 },
  { "Wailing Caverns",              "15-24", 15,  "15",              15,  "15",              19 },
  { "Shadowfang Keep",              "20-30", nil, "no Ally quests",  18,  "18",              23 },
  { "Blackfathom Deeps",            "24-32", 20,  "20",              21,  "21",              25 },
  { "The Stockade",                 "24-32", 25,  "25",              nil, "no Horde quests", 26 },
  { "Excavation Site: Wetlands",    "26-31", 24,  "24",              24,  "24",              29 },
  { "City of Dalaran",              "28-33", 24,  "24",              24,  "24",              31 },
  { "Razorfen Kraul",               "29-38", 29,  "29",              30,  "30",              31 },
  { "Gnomeregan",                   "29-38", 28,  "28",              28,  "28",              33 },
  { "Scarlet Monastery - Graveyard","28-46", nil, "no Ally quests",  30,  "30",              36 },
  { "Scarlet Monastery - Cathedral","28-46", 34,  "34",              33,  "33",              37 },
  { "Razorfen Downs",               "37-46", 39,  "39",              37,  "37",              39 },
  { "Scarlet Monastery - Library",  "28-46", 30,  "30",              28,  "28",              39 },
  { "The Drowned City",             "35-40", 34,  "34",              34,  "34",              40 },
  { "Uldaman",                      "41-51", 40,  "40",              40,  "40",              42 },
  { "Scarlet Monastery - Armory",   "28-46", 34,  "34",              33,  "33",              42 },
  { "Zul'Farrak",                   "44-54", 40,  "40",              42,  "42",              44 },
  { "Krol'dok Stronghold",          "40-45", 40,  "40",              40,  "40",              45 },
  { "Maraudon",                     "45-57", 45,  "45",              45,  "45",              46 },
  { "Sunken Temple",                "50-60", 48,  "48",              48,  "48",              51 },
  { "Alcaz Prison",                 "48-53", 48,  "48",              48,  "48",              53 },
  { "Blackrock Depths",             "52-60", 52,  "52",              52,  "52",              55 },
  { "Dire Maul - East",             "54-60", 56,  "56",              56,  "56",              56 },
  { "Lower Blackrock Spire",        "55-60", 57,  "57",              57,  "57",              60 },
  { "Upper Blackrock Spire",        "58-60", 57,  "57",              57,  "57",              60 },
  { "Dire Maul - West",             "54-60", 56,  "56",              56,  "56",              60 },
  { "Dire Maul - North",            "54-60", 56,  "56",              56,  "56",              60 },
  { "Blackmaw Hold",                "55-60", 55,  "55",              55,  "55",              60 },
  { "Shaper's Terrace",             "58-60", 55,  "55",              55,  "55",              60 },
  { "Scholomance",                  "58-60", 57,  "57",              57,  "57",              60 },
  { "Stratholme",                   "58-60", 57,  "57",              57,  "57",              60 },
}

-- ===== 1.6.8: level/secret hygiene =====
-- On this client any value the game API hands back is secret until
-- proven plain, and even comparing a secret value throws - so the
-- secrecy check comes before every use (family rule, 2026-12-14).
-- (The -T test build carried a lean anomaly log here; the shipping
-- build removes it entirely, per the house rule.)
local function IsSecret(v)
  return type(issecretvalue) == "function" and issecretvalue(v) == true
end
-- The level the last PLAYER_LEVEL_UP event carried. The event's own
-- value is trusted over a re-read: on this client a UnitLevel
-- re-read in the same moment can still return the OLD level - that
-- lag is the 1.6.7 Titan readout bug (live 2026-12-12; the ding
-- notice, which uses the carried value, was right while the bar,
-- which re-read, sat at the old count; Lab desk study 2026-12-14).
local carriedLevel = nil
local function DisplayLevel()
  local lvl = nil
  if UnitLevel then
    local v = UnitLevel("player")
    if type(v) == "number" and not IsSecret(v) then lvl = v end
  end
  if carriedLevel and (not lvl or carriedLevel > lvl) then
    return carriedLevel
  end
  return lvl or 1
end
local function AddonVersion()
  local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if getMeta then
    local ok, v = pcall(getMeta, ADDON, "Version")
    if ok and type(v) == "string" and v ~= "" then return v end
  end
  return ""
end
IDLE.AddonVersion = AddonVersion

-- (1.5.0) Faction accessors. The player's faction is read live from
-- the client every time - there is deliberately NO setting for it
-- (Jason: a button would be clunky; the addon just knows). Anything
-- that is not "Horde" reads as Alliance, which also keeps headless
-- stubs and odd clients safe.
local function PlayerFaction()
  if UnitFactionGroup then
    local f = UnitFactionGroup("player")
    if type(f) == "string" and not IsSecret(f) then
      if f == "Horde" then return "Horde" end
    end
  end
  return "Alliance"
end
local function PickupOf(entry)
  if PlayerFaction() == "Horde" then return entry[5] end
  return entry[3]
end
local function PickupDisplayOf(entry)
  if PlayerFaction() == "Horde" then return entry[6] end
  return entry[4]
end
local function CompleteOf(entry)
  return entry[7]
end

-- SavedVariables type guard (1.1.5): a damaged SV file can hold a non-table
-- root; coerce it so nothing downstream can throw on index.
if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end

local ROW_H   = 16
-- 1.3.0 panel resize (Thaxtin, 2026-12-23): handles on BOTH edges -
-- he runs Titan at the bottom, so a bottom-only handle would make
-- him drag the panel down toward his Titan bar to grow it; the top
-- handle grows it up into free space, and top-Titan players use the
-- bottom one. Height only: the 560 width fitting the longest row is
-- settled family shape. Rows start 186 from the top and must end
-- above the bottom band's 108 line, so usable rows are
-- floor((height - 294) / ROW_H) - exactly 22 at the default 646.
local PANEL_W, PANEL_H = 560, 646
local PANEL_MIN_H = 486            -- 12 rows: half the default list
local PANEL_MAX_ROWS = 40
local PANEL_MAX_H = 294 + PANEL_MAX_ROWS * ROW_H   -- 934
local PANEL_EDGE_MARGIN = 36       -- Titan bar + breathing room
local visibleRows = 22
local function RowsForHeight(h)
  return math.max(12, math.min(PANEL_MAX_ROWS, math.floor((h - 294) / ROW_H)))
end
local function ClampPanelHeight(h)
  if type(h) ~= "number" or IsSecret(h) then return PANEL_H end
  return math.max(PANEL_MIN_H, math.min(PANEL_MAX_H, math.floor(h + 0.5)))
end
local COL = { name = 10, lc = 210, range = 248, pickup = 328, complete = 438 }
local panel, rows = nil, {}
local scrollOffset = 0

-- Completed marks are per character: DB.doneByChar[charKey][dungeon].
-- 1.2.0 (HQ family check, IMAGE's catch, 2026-12-19): on Forever,
-- UnitName returns the surname as its SECOND value; a single-value
-- read silently drops it. The key now joins both returns, so two
-- characters who share a first name but not a surname no longer
-- share one Done set.
local function FullName()
  if not UnitName then return nil end
  local first, surname = UnitName("player")
  if type(first) ~= "string" or IsSecret(first) then return nil end
  if type(surname) == "string" and not IsSecret(surname) and surname ~= "" then
    return first .. " " .. surname
  end
  return first
end
local function FirstName()
  if not UnitName then return nil end
  local first = UnitName("player")
  if type(first) ~= "string" or IsSecret(first) then return nil end
  return first
end
local function KeyFor(name)
  if type(name) ~= "string" or name == "" then name = "Unknown" end
  local realm = (GetRealmName and GetRealmName()) or ""
  if type(realm) ~= "string" or IsSecret(realm) then realm = "" end
  return realm ~= "" and (name .. "-" .. realm) or name
end
local function CharKey()
  return KeyFor(FullName())
end
IDLE.CharKey = CharKey

-- One-time key migration (1.2.0): marks banked under the old
-- first-name-only key copy across to the full-name key, so the
-- surname fix does not strand them. A copy, not a move - the old
-- key stays, harmless. Runs at PLAYER_LOGIN, before anything
-- reads the marks.
local function MigrateCharKey()
  if type(IdealDungeonLevelExplorerDB) ~= "table" then return end
  local byChar = IdealDungeonLevelExplorerDB.doneByChar
  if type(byChar) ~= "table" then return end
  local full = FullName()
  if not full then return end
  local fullKey, firstKey = KeyFor(full), KeyFor(FirstName())
  if fullKey == firstKey then return end
  if type(byChar[firstKey]) == "table" and byChar[fullKey] == nil then
    local copy = {}
    for d, on in pairs(byChar[firstKey]) do copy[d] = on end
    byChar[fullKey] = copy
    LogAnomaly("key-migration: Done marks copied to the full-name key")
  end
end
IDLE.MigrateCharKey = MigrateCharKey

local function IsDone(entry)
  if type(IdealDungeonLevelExplorerDB) ~= "table" then return false end
  local byChar = IdealDungeonLevelExplorerDB.doneByChar
  if type(byChar) ~= "table" then return false end
  local mine = byChar[CharKey()]
  return type(mine) == "table" and mine[entry[1]] == true
end

-- One refresh for every readout face (Titan plugin, standalone bar):
-- both call sites (Done toggle, PLAYER_LEVEL_UP) land here, so the
-- faces can never disagree about the count.
local function RefreshReadouts()
  if IDLE.RefreshTitan then IDLE.RefreshTitan() end
  if IDLE.RefreshBar then IDLE.RefreshBar() end
end

local function ToggleDone(entry)
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  if type(IdealDungeonLevelExplorerDB.doneByChar) ~= "table" then IdealDungeonLevelExplorerDB.doneByChar = {} end
  local key = CharKey()
  if type(IdealDungeonLevelExplorerDB.doneByChar[key]) ~= "table" then IdealDungeonLevelExplorerDB.doneByChar[key] = {} end
  local mine = IdealDungeonLevelExplorerDB.doneByChar[key]
  mine[entry[1]] = not mine[entry[1]] or nil
  RefreshReadouts()
  return mine[entry[1]] == true
end

local function RowColor(entry)
  if IsDone(entry) then
    return 0.30, 0.55, 0.95        -- blue: completed (marked done)
  end
  local lvl = DisplayLevel()
  local rangeMax = tonumber(string.match(entry[2], "(%d+)$"))
  if rangeMax and lvl > rangeMax then
    return 0.45, 0.45, 0.45        -- grey: outleveled, past this dungeon's scope
  elseif lvl >= CompleteOf(entry) then
    return 0.25, 0.80, 0.35        -- green: ideal dungeon level
  elseif PickupOf(entry) and lvl >= PickupOf(entry) then
    return 0.95, 0.65, 0.15        -- gold: can pick up all quests, finishing not yet
  else
    return 0.85, 0.25, 0.22        -- red: not ready yet
  end
end

local NextOpenings  -- forward: defined with the Titan helpers below

-- ===== Legacy Challenges read (1.3.0, Thaxtin's package) =====
-- The Legacy Challenges are achievements under the hood. The scan
-- follows ForeverDungeonJournal's RPGMode mechanism (its Find /
-- Read / Criteria / Match, read at this desk 2026-12-20): walk
-- every achievement category, call an achievement a Legacy
-- challenge when at least 3 of its criteria match dungeon names
-- and at least 60% of them do, and read each criterion's done
-- flag. The challenge TITLE carries the tier (Novice / Experienced
-- / Master Spelunker -> LC1 / LC2 / LC3), so nothing is authored
-- and nothing goes stale. DISPLAY ONLY: this read never writes a
-- Done mark - Legacy completion is account-wide, IDLE's Done is
-- per character (Thaxtin's ruling, 2026-12-20). Until the read
-- lands, rows simply show no tag - never a wrong tag.
local legacyByDungeon = {}   -- [dungeon name] = { tier = n|nil, done = bool }
local legacyChallenges = {}  -- { { title, tier, rows = { { text, done, dungeons } } } }
local legacyDisplay = {}     -- the Legacy view's flattened display list
local legacyLoaded = false

local function LegacyNorm(text)
  if type(text) ~= "string" or IsSecret(text) then return "" end
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):lower()
  local first, rest = text:match("^%s*(%S+)%s+(.+)$")
  if first == "the" and rest then text = rest end
  text = text:gsub("^%s*l'", "")
  return (text:gsub("[%s%p]", ""))
end

local legacyIndex
local function BuildLegacyIndex()
  if legacyIndex then return end
  legacyIndex = {}
  local function put(key, name)
    if key == nil or key == "" then return end
    if legacyIndex[key] == nil then legacyIndex[key] = name
    elseif legacyIndex[key] ~= name then legacyIndex[key] = false end
  end
  for _, e in ipairs(DATA) do
    put(LegacyNorm(e[1]), e[1])
    local wing = e[1]:match("%-%s*(.+)$")
    if wing then put(LegacyNorm(wing), e[1]) end
  end
end

local function LegacyMatchOne(text)
  BuildLegacyIndex()
  local key = LegacyNorm(text)
  if key == "" then return nil end
  local hit = legacyIndex[key]
  if hit then return hit end
  if hit == false then return nil end
  local found, count = nil, 0
  for k, name in pairs(legacyIndex) do
    if name and #k >= 4 and key:find(k, 1, true) then
      if found ~= name then found, count = name, count + 1 end
    end
  end
  if count == 1 then return found end
  return nil
end

-- A criterion can name one dungeon, none, or - the either/or slot
-- ("Ragefire Chasm or Hall of Thanes") - two. Returns the list of
-- dungeons it speaks for (possibly empty).
local function LegacyMatchCriterion(text)
  if type(text) ~= "string" then return {} end
  if text:find("%s+[Oo]r%s+") then
    local out, seen = {}, {}
    local rest = text
    while true do
      local s, e = rest:find("%s+[Oo]r%s+")
      local side = s and rest:sub(1, s - 1) or rest
      local name = LegacyMatchOne(side)
      if name and not seen[name] then seen[name] = true out[#out + 1] = name end
      if not s then break end
      rest = rest:sub(e + 1)
    end
    if #out > 0 then return out end
  end
  local one = LegacyMatchOne(text)
  if one then return { one } end
  return {}
end

local function LegacyCriteria(id)
  local out = {}
  local ok, count = pcall(GetAchievementNumCriteria, id)
  if not ok or type(count) ~= "number" then return out end
  for j = 1, count do
    local okC, text, _, done = pcall(GetAchievementCriteriaInfo, id, j)
    if okC and type(text) == "string" and not IsSecret(text) then
      out[#out + 1] = { text = text, done = done == true }
    end
  end
  return out
end

local function LegacyTierOf(title)
  if type(title) ~= "string" then return nil end
  if title:find("Novice", 1, true) then return 1 end
  if title:find("Experienced", 1, true) then return 2 end
  if title:find("Master", 1, true) then return 3 end
  return nil
end

local function LegacyScan()
  if type(GetCategoryList) ~= "function" or type(GetAchievementInfo) ~= "function"
    or type(GetCategoryNumAchievements) ~= "function"
    or type(GetAchievementNumCriteria) ~= "function"
    or type(GetAchievementCriteriaInfo) ~= "function" then
    return false
  end
  local challenges = {}
  local okL, cats = pcall(GetCategoryList)
  if not okL or type(cats) ~= "table" then return false end
  for _, cat in ipairs(cats) do
    local okN, n = pcall(GetCategoryNumAchievements, cat, true)
    for i = 1, (okN and tonumber(n) or 0) do
      local okA, id, title = pcall(GetAchievementInfo, cat, i)
      if okA and id and type(title) == "string" and not IsSecret(title) then
        local crits = LegacyCriteria(id)
        local matched, rows = 0, {}
        for _, c in ipairs(crits) do
          local dungeons = LegacyMatchCriterion(c.text)
          if #dungeons > 0 then matched = matched + 1 end
          rows[#rows + 1] = { text = c.text, done = c.done, dungeons = dungeons }
        end
        if #crits > 0 and matched >= 3 and matched >= #crits * 0.6 then
          challenges[#challenges + 1] = { title = title, tier = LegacyTierOf(title), rows = rows }
        end
      end
    end
  end
  if #challenges == 0 then return false end
  legacyChallenges = challenges
  legacyByDungeon = {}
  for _, ch in ipairs(challenges) do
    for _, r in ipairs(ch.rows) do
      for _, name in ipairs(r.dungeons) do
        legacyByDungeon[name] = { tier = ch.tier, done = r.done }
      end
    end
  end
  legacyLoaded = true
  LogAnomaly("legacy-scan: " .. #challenges .. " challenges read")
  if IDLE.RefreshRows then IDLE.RefreshRows() end
  return true
end
IDLE.LegacyScan = LegacyScan
IDLE.LegacyInfo = function() return legacyByDungeon, legacyChallenges, legacyLoaded end

local legacyScanTries = 0
local function LegacySchedule(delay)
  if legacyLoaded then return end
  if C_Timer and C_Timer.After then
    C_Timer.After(delay, function()
      if legacyLoaded then return end
      if not LegacyScan() then
        legacyScanTries = legacyScanTries + 1
        if legacyScanTries <= 6 then LegacySchedule(10) end
      end
    end)
  else
    LegacyScan()
  end
end
local legacyWatch = CreateFrame("Frame")
for _, ev in ipairs({ "PLAYER_ENTERING_WORLD", "RECEIVED_ACHIEVEMENT_LIST",
  "CRITERIA_UPDATE", "CRITERIA_EARNED", "ACHIEVEMENT_EARNED" }) do
  pcall(legacyWatch.RegisterEvent, legacyWatch, ev)
end
legacyWatch:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_ENTERING_WORLD" then
    legacyScanTries = 0
    LegacySchedule(3)
  else
    LegacySchedule(1)
  end
end)

-- The Legacy view's display list: a gold header row per challenge,
-- then its criteria as the game words them.
local function BuildLegacyDisplay()
  local list = {}
  for _, ch in ipairs(legacyChallenges) do
    list[#list + 1] = { kind = "header", title = ch.title, tier = ch.tier }
    for _, r in ipairs(ch.rows) do
      list[#list + 1] = { kind = "crit", text = r.text, done = r.done,
        dungeons = r.dungeons, tier = ch.tier }
    end
  end
  legacyDisplay = list
end

-- Closing soonest (1.3.0): among the dungeons in the one-run
-- window, the one(s) whose window closes first - smallest range
-- maximum, ties share the marker.
local function ClosingSoon(lvl)
  local best, set = nil, {}
  for _, e in ipairs(DATA) do
    local rangeMax = tonumber(string.match(e[2], "(%d+)$"))
    if rangeMax and not IsDone(e) and lvl >= CompleteOf(e) and lvl <= rangeMax then
      if not best or rangeMax < best then best, set = rangeMax, { [e[1]] = true }
      elseif rangeMax == best then set[e[1]] = true end
    end
  end
  return set
end
IDLE.ClosingSoon = ClosingSoon

local function RefreshRows()
  if not panel then return end
  local lvl = DisplayLevel()
  local legacyMode = panel.viewMode == "legacy"
  if legacyMode then BuildLegacyDisplay() end
  if panel.status then
    if legacyMode then
      local done, total = 0, 0
      for _, ch in ipairs(legacyChallenges) do
        for _, r in ipairs(ch.rows) do
          total = total + 1
          if r.done then done = done + 1 end
        end
      end
      panel.status:SetText(string.format("Legacy Challenges: %d of %d complete (account-wide)", done, total))
    else
      local ready = 0
      for _, e in ipairs(DATA) do
        local rangeMax = tonumber(string.match(e[2], "(%d+)$"))
        if not IsDone(e) and lvl >= CompleteOf(e) and not (rangeMax and lvl > rangeMax) then ready = ready + 1 end
      end
      panel.status:SetText(string.format("At level %d, %d dungeon%s in the one-run window right now", lvl, ready, ready == 1 and " is" or "s are"))
    end
  end
  if panel.nextChange then
    if legacyMode then
      panel.nextChange:SetText("")
    else
      local best, names = NextOpenings(lvl)
      if best then
        local shown = {}
        for i = 1, math.min(3, #names) do shown[i] = names[i] end
        local text = table.concat(shown, ", ")
        if #names > 3 then text = text .. string.format(" +%d more", #names - 3) end
        panel.nextChange:SetText(string.format("Next change at level %d: %s", best, text))
      else
        panel.nextChange:SetText("No further changes - every dungeon's levels are open")
      end
    end
  end
  if panel.allToggle and panel.legacyToggle then
    panel.allToggle.label:SetTextColor(legacyMode and 0.70 or 1, legacyMode and 0.64 or 0.87, legacyMode and 0.55 or 0.60)
    panel.legacyToggle.label:SetTextColor(legacyMode and 1 or 0.70, legacyMode and 0.87 or 0.64, legacyMode and 0.60 or 0.55)
    if legacyMode then panel.allToggle.underline:Hide() panel.legacyToggle.underline:Show()
    else panel.allToggle.underline:Show() panel.legacyToggle.underline:Hide() end
  end
  local closing = legacyMode and {} or ClosingSoon(lvl)
  local offset = scrollOffset
  for i = 1, visibleRows do
    local row = rows[i]
    if legacyMode then
      local item = legacyDisplay[offset + i]
      if item then
        row:Show()
        if item.kind == "header" then
          row.entry = nil
          row.shade:SetColorTexture(0.85, 0.65, 0.25, 0.10)
          row.shade:Show()
          row.name:SetText(item.title)
          row.name:SetTextColor(1, 0.82, 0.35)
          row.lc:SetText(item.tier and ("LC" .. item.tier) or "")
          row.lc:SetTextColor(1, 0.82, 0.35)
          row.range:SetText(""); row.pickup:SetText(""); row.complete:SetText("")
        else
          local entry = nil
          if #item.dungeons == 1 then
            for _, e in ipairs(DATA) do if e[1] == item.dungeons[1] then entry = e break end end
          end
          row.entry = entry
          -- Legacy view rows carry NO dungeon-list status shading
          -- (Thaxtin's call, 2026-12-20): the borrowed colours
          -- answered the other view's question and Razorfen Downs'
          -- blue could be misread as Legacy-complete. The only
          -- signals here are the Legacy ones - "- Done" in words
          -- and the lit tag. Plain alternating shade for all rows.
          local alpha = (math.fmod(offset + i, 2) == 0) and 0.38 or 0.26
          row.shade:SetColorTexture(0.5, 0.5, 0.5, alpha * 0.5)
          row.shade:Show()
          row.name:SetText(item.text)  -- no "- Done" suffix (Thaxtin, 2026-12-20): the lit LC tag carries completion here, and the bottom line says so
          row.name:SetTextColor(0.95, 0.93, 0.88)
          if item.tier then
            row.lc:SetText("LC" .. item.tier)
            if item.done then row.lc:SetTextColor(1, 0.82, 0.35)
            else row.lc:SetTextColor(0.38, 0.36, 0.33) end
          else
            row.lc:SetText("")
          end
          if entry then
            row.range:SetText(entry[2]);    row.range:SetTextColor(0.88, 0.86, 0.80)
            row.pickup:SetText(PickupDisplayOf(entry)); row.pickup:SetTextColor(0.88, 0.86, 0.80)
            row.complete:SetText(CompleteOf(entry));    row.complete:SetTextColor(1, 1, 1)
          else
            row.range:SetText(""); row.pickup:SetText(""); row.complete:SetText("")
          end
        end
      else
        row.entry = nil
        row:Hide()
      end
    else
      local entry = DATA[offset + i]
      if entry then
        row.entry = entry
        local r, g, b = RowColor(entry)
        -- 1.2.1: the status colour is a translucent bar behind the row,
        -- not the text itself. Text stays light on the dark background
        -- on every row, so it reads cleanly whatever colour the bar
        -- behind it is. Even rows get a
        -- slightly deeper wash so adjacent rows still separate.
        local alpha = (math.fmod(offset + i, 2) == 0) and 0.38 or 0.26
        row.shade:SetColorTexture(r, g, b, alpha)
        row.shade:Show()
        local nm = entry[1]  -- no "- Done" suffix (Thaxtin, 2026-12-20): the blue row and the legend's Completed chip carry it; the bottom line states the shift+click in the same word
        if closing[entry[1]] then nm = "|cffffd200»|r " .. nm .. " |cffffd200«|r" end
        row.name:SetText(nm)
        row.name:SetTextColor(0.95, 0.93, 0.88)
        local li = legacyByDungeon[entry[1]]
        if li and li.tier then
          row.lc:SetText("LC" .. li.tier)
          if li.done then row.lc:SetTextColor(1, 0.82, 0.35)
          else row.lc:SetTextColor(0.38, 0.36, 0.33) end
        else
          row.lc:SetText("")
        end
        row.range:SetText(entry[2]);    row.range:SetTextColor(0.88, 0.86, 0.80)
        row.pickup:SetText(PickupDisplayOf(entry)); row.pickup:SetTextColor(0.88, 0.86, 0.80)
        row.complete:SetText(CompleteOf(entry));    row.complete:SetTextColor(1, 1, 1)
        row:Show()
      else
        row.entry = nil
        row:Hide()
      end
    end
  end
  for i = visibleRows + 1, #rows do
    rows[i].entry = nil
    rows[i]:Hide()
  end
end
IDLE.RefreshRows = RefreshRows

-- 1.2.2 notifications: when you ding the exact level a dungeon's
-- pickup-all or complete-all opens up, say so once - in chat (so it
-- can be scrolled back to) and as a brief centre-screen line.
-- Toggle: the panel checkbox, or /idle notify. Default ON; the choice
-- is saved in IdealDungeonLevelExplorerDB.notify.
local function NotifyChat(text)
  local frame = DEFAULT_CHAT_FRAME or ChatFrame1
  if frame and frame.AddMessage then pcall(frame.AddMessage, frame, text) end
end

local banner, bannerText, bannerElapsed
local function NotifyCenter(text)
  if not banner then
    banner = CreateFrame("Frame", nil, UIParent)
    banner:SetSize(900, 50)
    banner:SetPoint("CENTER", 0, 190)
    banner:SetFrameStrata("HIGH")
    bannerText = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    bannerText:SetPoint("CENTER")
    bannerText:SetTextColor(1, 0.82, 0)
    banner:SetScript("OnUpdate", function(self, elapsed)
      bannerElapsed = bannerElapsed + elapsed
      if bannerElapsed > 4 then
        local a = 1 - (bannerElapsed - 4) / 0.8
        if a <= 0 then self:Hide() return end
        bannerText:SetAlpha(a)
      end
    end)
    banner:Hide()
  end
  bannerText:SetText(text)
  bannerText:SetAlpha(1)
  bannerElapsed = 0
  banner:Show()
end

local function NotifySound()
  local kit = nil
  if type(SOUNDKIT) == "table" and type(SOUNDKIT.LEVEL_UP) == "number" then
    kit = SOUNDKIT.LEVEL_UP
  elseif type(LEVELUPSOUND) == "number" then
    kit = LEVELUPSOUND
  end
  if kit and PlaySound then
    pcall(PlaySound, kit, "Master")
  elseif PlaySound then
    pcall(PlaySound, 888, "Master") -- LEVEL_UP kit id, unnamed in this client
  elseif PlaySoundFile then
    pcall(PlaySoundFile, "Sound\\Interface\\LevelUp.wav", "Master")
  end
end

-- Which dungeons open exactly at a level (shared by the ding
-- announcement and the login catch-up).
local function OpeningsAt(lvl)
  local pickup, ideal = {}, {}
  for _, e in ipairs(DATA) do
    if not IsDone(e) then
      if PickupOf(e) and PickupOf(e) == lvl then pickup[#pickup + 1] = e[1] end
      if CompleteOf(e) == lvl then ideal[#ideal + 1] = e[1] end
    end
  end
  return pickup, ideal
end

local function CheckLevelNotifications(newLevel)
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  if IdealDungeonLevelExplorerDB.notify == false then return end
  local lvl = newLevel or DisplayLevel()
  IdealDungeonLevelExplorerDB.lastAnnouncedLevel = lvl
  -- Chat announcements deleted whole (Thaxtin, 2026-12-21): the
  -- ding notice is the banner and the sound, nothing prints to
  -- general chat. The Legacy flag rides the ideal banner.
  local pickup, ideal = OpeningsAt(lvl)
  if #pickup > 0 then
    NotifyCenter("IDLE: all quests now available for " .. table.concat(pickup, ", "))
  end
  if #ideal > 0 then
    -- The Legacy flag: when a ding brings a Legacy dungeon into
    -- the window and the account has not completed it, the banner
    -- says so. Silent until the achievement read has landed:
    -- never a wrong flag, never a flag for a dungeon complete.
    local flagged = {}
    if legacyLoaded then
      for _, name in ipairs(ideal) do
        local li = legacyByDungeon[name]
        if li and li.tier and not li.done then
          flagged[#flagged + 1] = name .. " (LC" .. li.tier .. ")"
        end
      end
    end
    local text = "IDLE: ideal level for " .. table.concat(ideal, ", ")
    if #flagged > 0 then
      text = text .. " - Legacy: " .. table.concat(flagged, ", ")
        .. (#flagged == 1 and " is" or " are") .. " now in your window"
      -- TEST BUILD ONLY: one log line settles the flag's live
      -- proof from the file at the next qualifying ding.
      LogAnomaly("legacy-flag: " .. table.concat(flagged, ", "))
    end
    NotifyCenter(text)
  end
  if #pickup > 0 or #ideal > 0 then NotifySound() end
end

-- 1.6.0: What's New entries (house rule 17) - newest first, capped
-- at what fits the panel page. The current version's words match
-- the README changelog entry for that version: same words, so the
-- two never drift.
local WHATS_NEW = {
  { "1.3.4", "Bar fixes: snatching IDLE out of the middle of the strip now disconnects both sides and closes the gap, the bar sits on top instead of hiding under its neighbours, and Show bar brings a stranded bar back." },
  { "1.3.3", "The bar now snaps to the other Ideal bars into one strip: drag the strip to move it, pull a bar away to break it loose, drop it back to snap in — middle included. Lock and Snap ticks live in the menu and the panel." },
  { "1.3.2", "The About page addresses now sit in gold boxes you can click to copy, and the family list is current. The minimap eye sits properly in its ring, and flipping the ticks no longer prints to chat." },
  { "1.3.1", "The bar, minimap and Titan tooltips now wear identical colours." },
  { "1.3.0", "New: IDLE has its own bar. The ready count now sits on a small bar of IDLE's own, on screen whether or not you run Titan Panel - same readout, same tooltip, same clicks: left click opens the panel, right click is Options, with a Show bar tick in the menu to show or hide the bar. The old middle click is gone from all three. Shift + left click and hold drags it where you want it, and it remembers the spot. Don't want it? Hide it with /idle bar, the Show bar tick in the panel, or the Show bar tick in either right-click menu - and bring it back the same way. The panel itself now resizes: drag the grip marks on its top or bottom edge to make it taller or shorter, and it remembers the height." },
}

-- Version tracking on login. The once-per-update chat line that
-- rode here from 1.6.0 came OFF under the chat-output rule (Jason,
-- 2026-12-21, SOP section 18): nothing intentional prints to a
-- player's general chat by default, and the What's New tab is the
-- update surface. The lastSeenVersion record stays - harmless, and
-- right if a line ever returns behind an option.
local function AnnounceUpdate()
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  local version = nil
  local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if getMeta then
    local ok, v = pcall(getMeta, ADDON, "Version")
    if ok and type(v) == "string" and v ~= "" then version = v end
  end
  if not version then return end
  if IdealDungeonLevelExplorerDB.lastSeenVersion == version then return end
  IdealDungeonLevelExplorerDB.lastSeenVersion = version
end

-- Diagnostic for /idle test: explains, for the CURRENT level, exactly
-- what the notification check sees - toggle state, openings, and any
-- openings silenced because the dungeon is marked Done.
local function TestNotifications()
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  local lvl = DisplayLevel()
  NotifyChat("|cff33ff99IDLE test:|r level " .. lvl .. " - notifications are " .. (IdealDungeonLevelExplorerDB.notify == false and "OFF" or "ON"))
  local any = false
  for _, e in ipairs(DATA) do
    local kind = nil
    if PickupOf(e) and PickupOf(e) == lvl then kind = "pick up ALL quests" end
    if CompleteOf(e) == lvl then kind = "IDEAL level" end
    if kind then
      any = true
      if IsDone(e) then
        NotifyChat("|cff33ff99IDLE test:|r " .. e[1] .. " - " .. kind .. " at this level, but marked Done, so it stays silent")
      else
        NotifyChat("|cff33ff99IDLE test:|r " .. e[1] .. " - " .. kind .. " at this level (this is what a ding shows)")
      end
    end
  end
  if not any then
    NotifyChat("|cff33ff99IDLE test:|r no dungeon opens at level " .. lvl .. " - a ding here shows nothing")
  end
  if IdealDungeonLevelExplorerDB.notify == false then return end
  local pickup, ideal = OpeningsAt(lvl)
  if #ideal > 0 then
    NotifyCenter("IDLE: ideal level for " .. table.concat(ideal, ", "))
    NotifySound()
    NotifyChat("|cff33ff99IDLE test:|r preview shown above - that banner and sound are the whole ding notice - nothing prints to chat")
  elseif #pickup > 0 then
    NotifyCenter("IDLE: all quests now available for " .. table.concat(pickup, ", "))
    NotifySound()
    NotifyChat("|cff33ff99IDLE test:|r preview shown above - that banner and sound are the whole ding notice - nothing prints to chat")
  end
end

local journalHintShown = false

local function JournalNS()
  local t = _G.ForeverDungeonJournal_NS
  if type(t) == "table" and type(t.DB) == "table" then return t end
  return nil
end

local function JournalName(entry)
  local t = JournalNS()
  if not t then return nil end
  local name = entry[1]
  local cands = {
    name,
    (name:gsub(" %- ", ": ")),
    (name:gsub("^The ", "")),
    ((name:gsub(" %- ", ": ")):gsub("^The ", "")),
  }
  if name == "Stratholme" then
    cands[#cands + 1] = "Stratholme: Living"
    cands[#cands + 1] = "Stratholme: Undead"
  end
  for _, n in ipairs(cands) do
    if t.DB[n] then return n end
  end
  return nil
end

local function OpenInJournal(entry)
  local t = JournalNS()
  if not t then
    if not journalHintShown then
      journalHintShown = true
      NotifyChat("|cff33ff99IDLE:|r Dungeon Journal is not installed, so there is nothing to open for " .. entry[1] .. ". (Shift+click a row marks it Done.)")
    end
    return
  end
  local name = JournalName(entry)
  if not name then
    -- Journal installed but this dungeon is not in its database under
    -- any known name variant: fall back to its main window.
    if SlashCmdList and SlashCmdList.FOREVERDUNGEONJOURNAL then
      pcall(SlashCmdList.FOREVERDUNGEONJOURNAL, "")
    end
    return
  end
  local function go()
    if type(t.OpenBossPage) == "function" then pcall(t.OpenBossPage, name) end
  end
  local frame = _G.ForeverDungeonJournalFrame
  if type(t.OpenBossPage) ~= "function" or not (frame and frame.IsShown and frame:IsShown()) then
    -- Journal builds its window lazily: open it via its own command first.
    if SlashCmdList and SlashCmdList.FOREVERDUNGEONJOURNAL then
      pcall(SlashCmdList.FOREVERDUNGEONJOURNAL, "")
    end
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.05, go) else go() end
end

local function SetScrollOffset(value)
  if panel and panel.viewMode == "legacy" then BuildLegacyDisplay() end
  local total = (panel and panel.viewMode == "legacy") and #legacyDisplay or #DATA
  local maxOffset = math.max(0, total - visibleRows)
  scrollOffset = math.min(maxOffset, math.max(0, value))
  RefreshRows()
  if panel and panel.listBar then
    local bar = panel.listBar
    bar:SetMinMaxValues(0, maxOffset)
    bar._syncing = true
    bar:SetValue(scrollOffset)
    bar._syncing = false
    if maxOffset > 0 then bar:Show() else bar:Hide() end
  end
end

-- ===== Ideal house style (1.4.0) =====
-- The furniture kit shared with IRS 1.6.22, constants copied from
-- its Options.lua so the twins match exactly: a hairline gold
-- edge (HOUSE_EDGE), deep red-brown button faces, pale-gold text,
-- and the seal's diamond as the family motif. Backdrop + colour
-- textures only - no new files, no libraries, still featherweight.
local HOUSE_EDGE = { 0.85, 0.65, 0.25 }
local function HouseBackdrop(frame, bgR, bgG, bgB, edge)
  frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  frame:SetBackdropColor(bgR, bgG, bgB, 1)
  frame:SetBackdropBorderColor(edge[1], edge[2], edge[3], 1)
end
local function HouseDiamond(parent, size)
  local d = parent:CreateTexture(nil, "ARTWORK")
  d:SetSize(size or 7, size or 7)
  d:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2], HOUSE_EDGE[3], 1)
  d:SetRotation(math.pi / 4)
  return d
end

local function CreatePanel()
  panel = CreateFrame("Frame", "IdealDungeonLevelPanel", UIParent, "BackdropTemplate")
  -- Saved height (1.3.0 resize): absent = the default 646. The
  -- opening size is screen-clamped so a height saved on a taller
  -- screen cannot open centred under a Titan bar on a shorter one;
  -- the saved value itself is left alone. The sanity floor on the
  -- screen read keeps a stubbed/odd height from shrinking the panel.
  local startH = ClampPanelHeight(IdealDungeonLevelExplorerDB.panelHeight)
  local screenH = UIParent and UIParent.GetHeight and UIParent:GetHeight()
  if type(screenH) == "number" and not IsSecret(screenH)
      and screenH > PANEL_MIN_H + 2 * PANEL_EDGE_MARGIN then
    startH = math.min(startH, math.floor(screenH - 2 * PANEL_EDGE_MARGIN))
  end
  panel:SetSize(PANEL_W, startH)
  visibleRows = RowsForHeight(startH)
  panel:SetPoint("CENTER")
  panel:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", panel.StartMoving)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  panel:SetClampedToScreen(true)
  tinsert(UISpecialFrames, "IdealDungeonLevelPanel")

  -- 1.2.0/1.2.1 restyle: a near-black sheet inside the dark/gold frame
  -- (Jason's call after testing the parchment version in game - the
  -- dark background, like Buff Reminder Forever's panel, reads far
  -- better), a deep-red banner behind the title, and the IDEAL seal
  -- watermark shared with IRS (see 1.2.16 note below).
  local parchment = panel:CreateTexture(nil, "BACKGROUND")
  parchment:SetPoint("TOPLEFT", 18, -18)
  parchment:SetPoint("BOTTOMRIGHT", -18, 18)
  parchment:SetColorTexture(0.04, 0.04, 0.05, 0.97)

  local watermark = panel:CreateTexture(nil, "ARTWORK")
  watermark:SetSize(300, 300)
  watermark:SetPoint("CENTER", 0, -20)
  watermark:SetTexture("Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealMark")
  watermark:SetVertexColor(1, 0.82, 0.35)
  watermark:SetAlpha(0.14)
  watermark:SetDrawLayer("ARTWORK", 7)

  -- (1.4.1, syncing IRS 1.6.23's art pass under Jason's standing
  -- order) The flat banner becomes the same DRAWN PLATE IRS wears:
  -- IdealBanner.tga copied byte-for-byte (royal red, gold
  -- pinstripes, diamond medallions), shown through three texcoord
  -- slices - fixed 104px caps, stretching centre - at IRS's exact
  -- geometry, plus its live top/bottom-centre diamonds. The seal
  -- in IdealMark.tga is likewise IRS's bolder v2 drawing, the
  -- identical file (family-wide or nothing). IdealBanner.tga is
  -- a NEW file: this build needs a full client restart on
  -- install to catalogue it.
  local bannerPath = "Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealBanner"
  local function BannerSlice(l, r)
    local t = panel:CreateTexture(nil, "ARTWORK")
    t:SetTexture(bannerPath)
    t:SetTexCoord(l, r, 0, 1)
    t:SetHeight(52)
    return t
  end
  local bLeft = BannerSlice(0, 0.125)
  bLeft:SetPoint("TOPLEFT", panel, "TOPLEFT", 20, -8)
  bLeft:SetWidth(104)
  local bRight = BannerSlice(0.875, 1)
  bRight:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -20, -8)
  bRight:SetWidth(104)
  local bCenter = BannerSlice(0.125, 0.875)
  bCenter:SetPoint("TOPLEFT", bLeft, "TOPRIGHT", 0, 0)
  bCenter:SetPoint("TOPRIGHT", bRight, "TOPLEFT", 0, 0)
  panel.bannerSlices = { left = bLeft, center = bCenter, right = bRight }
  -- (1.4.2) Two removals from Jason's 1.4.1 live screenshot:
  -- the live centre diamonds are GONE - at this plate height
  -- every centre-diamond position lands on the title or the
  -- subtitle (his words: "those top and bottom diamonds in
  -- the way of text") - and the corner-stamp logo is GONE:
  -- at 44px half off the panel's corner it read as a stray
  -- gold ring, not a mark (he had to ask what it was). The
  -- logo's future home, proposed to the IRS chat: drawn into
  -- the banner art's caps in place of the diamond medallions
  -- when the plate is redrawn. The plate's visible square
  -- patches around the medallions lived in IdealBanner.tga
  -- itself; IRS 1.6.24 redrew the plate (frameless concentric
  -- diamonds, heavier pinstripes) and 1.4.3 re-syncs that file
  -- byte-for-byte under the standing order.

  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  -- (1.4.6, syncing IRS 1.6.29) The title wears CINZEL -
  -- Jason's pick ("guild plaque"): engraved Roman capitals
  -- matching the IDEAL seal's lettering, over the velvet
  -- plate. The font ships in the addon folder (CinzelBold.ttf,
  -- SIL Open Font License - see OFL-Cinzel.txt), copied
  -- byte-for-byte from IRS, and applies to the TITLE ONLY.
  -- Defensive, IRS's pattern verbatim: if the file ever fails
  -- to load, SetFont returns false and the title falls back
  -- to the stock large font instead of going blank.
  panel.titleCinzel = title:SetFont(
    "Interface\\AddOns\\IdealDungeonLevelExplorer\\CinzelBold.ttf", 20, "")
  if not panel.titleCinzel then
    title:SetFontObject("GameFontNormalLarge")
  end
  -- Title anchor (0,-17): the settled value from IRS 1.6.25's
  -- final banner pass (the plate's pinstripes moved out to its
  -- edges, widening the text channel; -17 centres the two-line
  -- block in it). 1.4.4's -18 was one pixel off the twins' mark.
  title:SetPoint("TOP", 0, -17)
  local version = nil
  local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if getMeta then
    local ok, v = pcall(getMeta, ADDON, "Version")
    if ok and type(v) == "string" and v ~= "" then version = v end
  end
  title:SetText(version and ("Ideal Dungeon Level Explorer  v" .. version) or "Ideal Dungeon Level Explorer")
  title:SetTextColor(0.83, 0.69, 0.22) -- metallic gold (IRS 1.6.23)

  local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  sub:SetPoint("TOP", title, "BOTTOM", 0, -2)
  sub:SetText("Alliance & Horde levels verified Dec 3, 2026")  -- functional fact only: the hook lives in the description body, never shortened into a banner (description standard, 2026-12-21)
  sub:SetTextColor(1, 0.87, 0.60)

  local legendWidgets = {}
  local legend = {
    { 0.85, 0.25, 0.22, "Not ready" },
    { 0.95, 0.65, 0.15, "Pick up all quests" },
    { 0.25, 0.80, 0.35, "Ideal level" },
    { 0.45, 0.45, 0.45, "Outleveled" },
    { 0.30, 0.55, 0.95, "Completed" },
  }
  local lx = 16
  for _, item in ipairs(legend) do
    local edge = panel:CreateTexture(nil, "ARTWORK")
    edge:SetSize(12, 12)
    edge:SetPoint("TOPLEFT", lx - 1, -145)
    edge:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2], HOUSE_EDGE[3], 0.55)
    local sw = panel:CreateTexture(nil, "OVERLAY")
    sw:SetSize(10, 10)
    sw:SetPoint("TOPLEFT", lx, -146)
    sw:SetColorTexture(item[1], item[2], item[3], 1)
    local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("LEFT", sw, "RIGHT", 3, 0)
    fs:SetText(item[4])
    fs:SetTextColor(0.92, 0.90, 0.84)
    legendWidgets[#legendWidgets + 1] = edge
    legendWidgets[#legendWidgets + 1] = sw
    legendWidgets[#legendWidgets + 1] = fs
    lx = lx + 13 + fs:GetStringWidth() + 3
  end
  panel.legendWidgets = legendWidgets

  -- The explanation lines live at the BOTTOM of the panel, in
  -- the status column (Thaxtin, 2026-12-20): the top of the
  -- panel was crowded and the bottom band had the room. The
  -- first line carries the closing-soon marker's meaning too -
  -- the »...« brackets on a dungeon's name - which had been
  -- cut in an earlier shortening and is restored here.
  local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hint:SetPoint("BOTTOMLEFT", 24, 90)
  hint:SetJustifyH("LEFT")
  hint:SetText("Click a row: Dungeon Journal  |  Shift+click: mark Completed  |  »...« closes soonest")
  hint:SetTextColor(0.92, 0.90, 0.84)
  panel.hint = hint

  local hint2 = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hint2:SetPoint("BOTTOMLEFT", 24, 78)
  hint2:SetJustifyH("LEFT")
  hint2:SetText("LC1 Novice · LC2 Experienced · LC3 Master - lit = Legacy complete")
  hint2:SetTextColor(0.92, 0.90, 0.84)
  panel.hint2 = hint2

  -- 1.3.0: the All / Legacy toggle (HQ-cleared placement: the
  -- legend row's right end). A filter on the one list, not a tab.
  -- It carries the house selection pair all the same - gold
  -- underline plus label contrast (Thaxtin's catch, 2026-12-20:
  -- at this size the label contrast alone was too faint to read
  -- as a selection).
  local function ViewToggle(text, x)
    local b = CreateFrame("Button", nil, panel, "BackdropTemplate")
    b:SetSize(56, 20)
    b:SetPoint("TOPLEFT", x, -98)
    HouseBackdrop(b, 0.23, 0.06, 0.05, HOUSE_EDGE)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetAllPoints(b)
    fs:SetText(text)
    fs:SetTextColor(0.70, 0.64, 0.55)
    b:SetFontString(fs)
    b.label = fs
    local hi = b:CreateTexture()
    hi:SetAllPoints(b)
    hi:SetColorTexture(1, 0.85, 0.4, 0.16)
    b:SetHighlightTexture(hi)
    local ul = b:CreateTexture(nil, "OVERLAY")
    ul:SetSize(52, 2)
    ul:SetPoint("BOTTOM", 0, 2)
    ul:SetColorTexture(1, 0.82, 0.35, 1)
    ul:Hide()
    b.underline = ul
    legendWidgets[#legendWidgets + 1] = b
    return b
  end
  local allToggle = ViewToggle("All", 16)
  local legacyToggle = ViewToggle("Legacy", 78)
  panel.viewMode = "all"
  panel.allToggle = allToggle
  panel.legacyToggle = legacyToggle
  allToggle:SetScript("OnClick", function()
    if panel.viewMode ~= "all" then panel.viewMode = "all" SetScrollOffset(0) end
  end)
  legacyToggle:SetScript("OnClick", function()
    if panel.viewMode ~= "legacy" then panel.viewMode = "legacy" SetScrollOffset(0) end
  end)

  -- House close button (1.4.0): the stock UIPanelCloseButton was
  -- the last piece of Blizzard furniture in the panel. Same size
  -- class and spot; deep red-brown face, gold edge, pale-gold X,
  -- IRS's highlight/pushed treatment.
  local close = CreateFrame("Button", nil, panel, "BackdropTemplate")
  close:SetSize(24, 24)
  close:SetPoint("TOPRIGHT", -6, -6)
  HouseBackdrop(close, 0.23, 0.06, 0.05, HOUSE_EDGE)
  local closeFs = close:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  closeFs:SetAllPoints(close)
  closeFs:SetText("X")
  closeFs:SetTextColor(1, 0.87, 0.60)
  close:SetFontString(closeFs)
  local closeHi = close:CreateTexture()
  closeHi:SetAllPoints(close)
  closeHi:SetColorTexture(1, 0.85, 0.4, 0.16)
  close:SetHighlightTexture(closeHi)
  local closePu = close:CreateTexture()
  closePu:SetAllPoints(close)
  closePu:SetColorTexture(0, 0, 0, 0.28)
  close:SetPushedTexture(closePu)
  close:SetScript("OnClick", function() panel:Hide() end)
  panel.houseClose = close

  panel.headers = {}
  local function Header(text, x, justify)
    local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", x + 22, -168)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetText(text)
    fs:SetTextColor(1, 0.82, 0)
    panel.headers[#panel.headers + 1] = fs
    return fs
  end
  Header("Dungeon", COL.name)
  Header("LC", COL.lc)
  Header("Range", COL.range)
  Header("Pick up ALL", COL.pickup)
  Header("Complete ALL", COL.complete)

  local line = panel:CreateTexture(nil, "ARTWORK")
  line:SetPoint("TOPLEFT", 26, -182)
  line:SetPoint("TOPRIGHT", -26, -182)
  line:SetHeight(1)
  line:SetColorTexture(1, 0.82, 0, 0.5)
  panel.goldLine = line

  -- Hand-rolled scrolling (the DungeonManager pattern): fixed row frames,
  -- an offset integer, and the mouse wheel — no scroll template.
  local list = CreateFrame("Frame", nil, panel)
  list:SetPoint("TOPLEFT", 24, -186)
  -- Bottom at the rows' own 108 line, not 66: the mouse-enabled
  -- list frame extending to 66 covered the Show bar tick (76-98)
  -- and ate its clicks (Thaxtin's live catch, 2026-12-24).
  list:SetPoint("BOTTOMRIGHT", -24, 108)
  list:EnableMouse(true)
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(self, delta)
    SetScrollOffset(scrollOffset - delta * 3)
  end)
  panel.list = list

  for i = 1, PANEL_MAX_ROWS do
    local row = CreateFrame("Frame", nil, list)
    row:SetSize(494, ROW_H)
    row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    local shade = row:CreateTexture(nil, "BACKGROUND")
    shade:SetAllPoints()
    shade:SetColorTexture(0.85, 0.25, 0.22, 0.26)  -- recoloured per row in RefreshRows
    row.shade = shade
    local function Cell(x, w)
      local fs = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
      fs:SetPoint("LEFT", x, 0)
      fs:SetWidth(w)
      fs:SetJustifyH("LEFT")
      return fs
    end
    row:EnableMouse(true)
    local hover = row:CreateTexture(nil, "ARTWORK")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.22)
    hover:Hide()
    row:SetScript("OnEnter", function() hover:Show() end)
    row:SetScript("OnLeave", function() hover:Hide() end)
    row:SetScript("OnMouseDown", function(self, button)
      if button ~= "LeftButton" then return end
      if not self.entry then return end
      if IsShiftKeyDown and IsShiftKeyDown() then
        local done = ToggleDone(self.entry)
        NotifyChat("|cff33ff99IDLE:|r " .. self.entry[1] .. (done and " marked as Done" or " unmarked"))
        RefreshRows()
      else
        OpenInJournal(self.entry)
      end
    end)
    if i < PANEL_MAX_ROWS then
      local sep = row:CreateTexture(nil, "ARTWORK")
      sep:SetPoint("BOTTOMLEFT", 2, 0)
      sep:SetPoint("BOTTOMRIGHT", -2, 0)
      sep:SetHeight(1)
      sep:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2], HOUSE_EDGE[3], 0.12)
    end
    row.name     = Cell(COL.name, 196)
    row.lc       = Cell(COL.lc, 34)
    row.range    = Cell(COL.range, 65)
    row.pickup   = Cell(COL.pickup, 105)
    row.complete = Cell(COL.complete, 52)
    rows[i] = row
    if i > visibleRows then row:Hide() end
  end

  -- 1.6.8: visible scrollbar for the dungeon list (family SOP
  -- section 8, IRS's pattern) - a thin slider with a muted-gold
  -- thumb. It hides itself when the whole list fits; the mouse
  -- wheel on the list keeps working as before.
  local listBar = CreateFrame("Slider", nil, panel)
  listBar:SetOrientation("VERTICAL")
  listBar:SetWidth(10)
  listBar:SetPoint("TOPLEFT", 524, -186)
  listBar:SetPoint("BOTTOMLEFT", 524, 108)
  listBar:SetMinMaxValues(0, math.max(0, #DATA - visibleRows))
  listBar:SetValueStep(1)
  listBar:SetValue(0)
  local listThumb = listBar:CreateTexture(nil, "OVERLAY")
  listThumb:SetTexture("Interface\\Buttons\\WHITE8X8")
  listThumb:SetVertexColor(0.55, 0.48, 0.3)
  listThumb:SetSize(10, 36)
  listBar:SetThumbTexture(listThumb)
  listBar:EnableMouseWheel(true)
  listBar:SetScript("OnMouseWheel", function(_, delta)
    SetScrollOffset(scrollOffset - delta * 3)
  end)
  listBar:SetScript("OnValueChanged", function(self, value)
    if self._syncing then return end
    SetScrollOffset(math.floor(value + 0.5))
  end)
  panel.listBar = listBar

  local notifyBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  notifyBox:SetSize(22, 22)
  notifyBox:SetPoint("BOTTOMRIGHT", -20, 50)
  notifyBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.notify = self:GetChecked() and true or false
  end)
  local notifyLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  notifyLabel:SetPoint("RIGHT", notifyBox, "LEFT", -2, 0)
  notifyLabel:SetText("Notify on level-up")
  notifyLabel:SetTextColor(0.92, 0.90, 0.84)
  panel.notifyLabel = notifyLabel
  panel.notifyBox = notifyBox

  -- 1.6.5: Show-minimap-button tick box (house rule: every Ideal
  -- minimap button can be hidden from the options; /idle is the
  -- way back in). Bottom-left of the panel, on the status line's
  -- level - the controls line under the legend is full.
  local minimapBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  minimapBox:SetSize(22, 22)
  minimapBox:SetPoint("BOTTOMRIGHT", -20, 24)
  minimapBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.showMinimap = self:GetChecked() and true or false
    local b = _G["IdealDungeonLevelMinimapButton"]
    if b then
      if IdealDungeonLevelExplorerDB.showMinimap then b:Show() else b:Hide() end
    end
  end)
  local minimapLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  minimapLabel:SetPoint("RIGHT", minimapBox, "LEFT", -2, 0)
  minimapLabel:SetText("Show minimap button")
  minimapLabel:SetTextColor(0.92, 0.90, 0.84)
  panel.minimapLabel = minimapLabel
  panel.minimapBox = minimapBox

  -- 1.3.0: Show-bar tick (Thaxtin, 2026-12-23) - the standalone
  -- bar's panel face. The click lands in FlipBarShow, the one bar
  -- write every surface shares (slash, both menus, this tick), so
  -- the store, the bar and this tick can never disagree.
  local barBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  barBox:SetSize(22, 22)
  barBox:SetPoint("BOTTOMRIGHT", -20, 76)
  barBox:SetScript("OnClick", function(self)
    if IDLE.FlipBarShow then IDLE.FlipBarShow() end
  end)
  local barLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  barLabel:SetPoint("RIGHT", barBox, "LEFT", -2, 0)
  barLabel:SetText("Show bar")
  barLabel:SetTextColor(0.92, 0.90, 0.84)
  panel.barLabel = barLabel
  panel.barBox = barBox


  -- Lock/Snap in Settings too (SOP): panel ticks bottom-left.
  local snapBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  snapBox:SetSize(22, 22)
  snapBox:SetPoint("BOTTOMLEFT", 20, 50)
  snapBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.barSnapTick = self:GetChecked() and true or false
  end)
  local snapLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  snapLabel:SetPoint("LEFT", snapBox, "RIGHT", 2, 0)
  snapLabel:SetText("Snap to other Ideal bars")
  snapLabel:SetTextColor(0.92, 0.90, 0.84)
  panel.snapBox = snapBox
  local lockBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  lockBox:SetSize(22, 22)
  lockBox:SetPoint("BOTTOMLEFT", 20, 24)
  lockBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.barLocked = self:GetChecked() and true or false
  end)
  local lockLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  lockLabel:SetPoint("LEFT", lockBox, "RIGHT", 2, 0)
  lockLabel:SetText("Lock bar")
  lockLabel:SetTextColor(0.92, 0.90, 0.84)
  panel.lockBox = lockBox
  local status = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  status:SetPoint("TOPLEFT", 146, -103)  -- beside the view toggles (Thaxtin, 2026-12-20): the headline count was getting lost in the bottom stack
  status:SetJustifyH("LEFT")
  status:SetTextColor(0.92, 0.90, 0.84)
  panel.status = status

  -- 1.3.0: the next-change line, under the status line - the same
  -- computation the Titan tooltip has always shown, now in the
  -- panel itself.
  local nextChange = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  nextChange:SetPoint("TOPLEFT", 146, -124)  -- under the status line, beside the toggles (Thaxtin, 2026-12-20)
  nextChange:SetJustifyH("LEFT")
  nextChange:SetWidth(366)
  nextChange:SetWordWrap(false)
  nextChange:SetTextColor(0.70, 0.66, 0.58)
  panel.nextChange = nextChange

  local foot = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  foot:SetPoint("BOTTOM", 0, 12)
  foot:SetWidth(520)
  foot:SetJustifyH("CENTER")
  foot:SetWordWrap(false)
  foot:SetText("An Ideal addon by Thaxtin — Ideal Dungeon Level Explorer (/idle)")
  foot:SetTextColor(0.62, 0.53, 0.36)

  -- 1.6.8: the text pages ride real scroll frames (family SOP
  -- sections 8/9/11): a thin visible bar in IRS's pattern that
  -- hides itself when the page fits whole, and every page opens
  -- at its own top - the scroll resets on tab select.
  local function MakeTextPage()
    local page = CreateFrame("Frame", nil, panel)
    -- The text pages start right under the tabs (the family's
    -- -100 line, as IRS's pages do): the dungeon view's lower
    -- start is for its legend and header rows, and leaving the
    -- text pages there opened a dead gap under the tabs
    -- (Thaxtin's live catch, 2026-12-19 - "text sits low").
    page:SetPoint("TOPLEFT", 24, -100)
    page:SetPoint("BOTTOMRIGHT", -24, 66)
    local sf = CreateFrame("ScrollFrame", nil, page)
    sf:SetPoint("TOPLEFT", 0, 0)
    sf:SetPoint("BOTTOMRIGHT", -14, 0)
    local child = CreateFrame("Frame", nil, sf)
    child:SetSize(492, 396)
    sf:SetScrollChild(child)
    sf:EnableMouseWheel(true)
    local bar = CreateFrame("Slider", nil, page)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(10)
    bar:SetPoint("TOPRIGHT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", 0, 0)
    bar:SetMinMaxValues(0, 0)
    bar:SetValueStep(1)
    bar:SetValue(0)
    local thumb = bar:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
    thumb:SetVertexColor(0.55, 0.48, 0.3)
    thumb:SetSize(10, 36)
    bar:SetThumbTexture(thumb)
    -- Every scroll set goes through SetScroll, which clamps to
    -- the real range: this client's SetVerticalScroll does not
    -- clamp on its own, so an unclamped wheel could scroll the
    -- page's text clean off the top and lose it (Thaxtin's live
    -- catch, 2026-12-19 - both text pages; the dungeon list was
    -- never affected, its own offset setter already clamps).
    local function MaxOff()
      return math.max(0, child:GetHeight() - sf:GetHeight())
    end
    local function SetScroll(v)
      local m = MaxOff()
      if v < 0 then v = 0 elseif v > m then v = m end
      sf:SetVerticalScroll(v)
    end
    local function SyncBar()
      local maxOff = MaxOff()
      bar:SetMinMaxValues(0, maxOff)
      bar._syncing = true
      bar:SetValue(sf:GetVerticalScroll())
      bar._syncing = false
      if maxOff > 0 then bar:Show() else bar:Hide() end
    end
    sf:SetScript("OnMouseWheel", function(self, delta)
      SetScroll(self:GetVerticalScroll() - delta * 30)
      SyncBar()
    end)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", function(_, delta)
      SetScroll(sf:GetVerticalScroll() - delta * 30)
      SyncBar()
    end)
    bar:SetScript("OnValueChanged", function(self, value)
      if self._syncing then return end
      SetScroll(value)
    end)
    page.scrollFrame = sf
    page.child = child
    page.bar = bar
    page.SyncBar = SyncBar
    page.SetScroll = SetScroll
    page.ResetScroll = function()
      SetScroll(0)
      SyncBar()
    end
    page:Hide()
    return page
  end

  -- What's New (house rule 17 + SOP section 11): two-tier text -
  -- version in landmark gold, body in cream - capped at the last
  -- five versions, anchored at the bottom by the Published line.
  local whatsNew = MakeTextPage()
  panel.whatsNew = whatsNew
  do
    local parts = {}
    local n = 0
    for _, e in ipairs(WHATS_NEW) do
      n = n + 1
      if n > 5 then break end
      parts[#parts + 1] = "|cffffd200" .. e[1] .. "|r  " .. e[2]
    end
    parts[#parts + 1] = "Published December 6, 2026"
    local wnText = whatsNew.child:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    wnText:SetPoint("TOPLEFT", 0, 0)
    wnText:SetWidth(492)
    wnText:SetJustifyH("LEFT")
    wnText:SetTextColor(0.92, 0.90, 0.84)
    wnText:SetText(table.concat(parts, "\n\n"))
    local h = 336
    local ok, gh = pcall(function() return wnText:GetStringHeight() end)
    if ok and type(gh) == "number" and gh > 0 then h = gh + 6 end
    whatsNew.child:SetSize(492, h)
    panel.wnText = wnText
  end

  -- About tab: the family page (About master + SOP section 9) -
  -- separate wrapped blocks with real gaps between them, never
  -- packed line to line; the family section lists the other
  -- PUBLISHED Ideal addons only, names in landmark gold, and the
  -- page carries IDLE's data-verified line. The heading reads
  -- the version live, so it can never drift from the build.
  local about = MakeTextPage()
  panel.about = about
  do
    local child = about.child
    local ver = AddonVersion()
    local v = ver and (" " .. ver) or ""
    local y = 0
    local blocks = {}
    local function Block(text, font, r, g, b)
      local fs = child:CreateFontString(nil, "OVERLAY", font or "GameFontNormal")
      fs:SetPoint("TOPLEFT", 0, -y)
      fs:SetWidth(492)
      fs:SetJustifyH("LEFT")
      fs:SetTextColor(r or 0.92, g or 0.90, b or 0.84)
      fs:SetText(text)
      local h = 12
      local ok, gh = pcall(function() return fs:GetStringHeight() end)
      if ok and type(gh) == "number" and gh > 0 then h = gh end
      y = y + h + 14
      blocks[#blocks + 1] = fs
      return fs
    end
    -- The About shape (Jason, 2026-12-21, SOP section 9): nothing
    -- here describes the addon itself - they downloaded it, they
    -- know what it does. Heading, author line, the open line, the
    -- data-verified fact line, the merged pointer with the
    -- CurseForge address as copyable text, the licence, the family
    -- list with the author page address, the What's New pointer.
    local function CopyBlock(address)
      local eb = CreateFrame("EditBox", nil, child, "BackdropTemplate")
      eb:SetPoint("TOPLEFT", 0, -y)
      eb:SetSize(492, 20)
      eb:SetFontObject("GameFontNormal")
      eb:SetTextColor(1, 0.87, 0.60)
      eb:SetAutoFocus(false)
      eb:SetText(address)
      eb:SetCursorPosition(0)
      -- Gold-box field (SOP section 9, 2026-12-26): gold border,
      -- click selects for copy, typing locked - any change snaps
      -- back to the address (select/copy only).
      eb:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
      eb:SetBackdropBorderColor(1, 0.82, 0.25, 0.9)
      eb:SetTextInsets(4, 4, 0, 0)
      local locking = false
      eb:SetScript("OnTextChanged", function(self)
        if locking then return end
        if self:GetText() ~= address then
          locking = true
          self:SetText(address)
          self:HighlightText()
          locking = false
        end
      end)
      eb:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
      eb:SetScript("OnMouseUp", function(self) self:HighlightText() end)
      eb:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0) end)
      eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
      y = y + 20 + 14
      blocks[#blocks + 1] = eb
      return eb
    end
    Block("|cffffd200Ideal Dungeon Level Explorer" .. v .. "|r", "GameFontNormalLarge")
    Block("One and done, no quest left behind.", nil, 1, 0.87, 0.60)
    Block("Thaxtin, author of the Ideal addons")
    Block("Open with /idle, the minimap eye button, the bar, or the Titan Panel readout.")
    Block("Alliance & Horde levels verified Dec 3, 2026", nil, 1, 0.87, 0.60)
    Block("For full instructions, questions, or to report a problem, see this addon's page on CurseForge:")
    CopyBlock("https://www.curseforge.com/wow/addons/ideal-dungeon-level-explorer")
    Block("MIT License — Copyright (c) 2026 Thaxtin")
    Block("|cffffd200Other Ideal addons:|r")
    CopyBlock("https://www.curseforge.com/members/IdealThaxtin")
    Block("|cffffd200Ideal Reminder System (IRS)|r — Buff, weapon-enchant and item reminders for WoW Forever. Auto class presets, party Soulstone tracking, and click-to-add custom reminders — no IDs to type.")
    Block("|cffffd200Ideal Monster Observation Bank (IMOB)|r — Quietly learns the truth about WoW Forever mobs — what they cast, what they drop, and whether they run — from real fights, and banks it for your tooltips.")
    Block("|cffffd200Ideal Talent Comparison Helper (ITCH)|r — Shows you, in plain English, exactly what a talent or Legacy build does — every effect, with real numbers — and compares two builds side by side so you can see what you would gain and what you would lose.")
    Block("|cffffd200Ideal Gold Overview, Live Display (IGOLD)|r — Goblin-grade accounting. Today's net, yesterday, this week and this month, every character's balance and the all-characters total.")
    Block("|cffffd200Ideal One-Click Purveyor, Evaluator & Net (IOPEN)|r — Shows whether the profession items in your bags are worth more disenchanted or sold — labelled prices on every bag tooltip, and one click to process them.")
    Block("|cffffd200Ideal Detailed Analysis & Threat Analyzer (IDATA)|r — Damage, threat and loot-roll meters, with threat on every nameplate.")
    Block("|cffffd200Ideal Echoed Chat History, On Return (IECHO)|r — Restores your chat history in the chat window after a reload or relog — in colour, with a gold divider marking where restored lines end and live chat begins.")
    Block("What changed in each build: see the What's New tab.")
    child:SetSize(492, y + 6)
    panel.aboutBlocks = blocks
  end

  -- 1.6.8: the tabs live INSIDE the panel (family SOP section 8),
  -- under the header and before the legend, built with the house
  -- button kit (section 7): deep red-brown face, hairline gold
  -- edge, cream label. Selection is marked by the PAIR - the gold
  -- underline plus the label contrast (active cream-gold, inactive
  -- dimmed). The panel grew by the tab row's height, so the
  -- dungeon table keeps the room it always had.
  local function TabButton(text, x, w)
    local b = CreateFrame("Button", nil, panel, "BackdropTemplate")
    b:SetSize(w or 104, 24)
    b:SetPoint("TOPLEFT", x, -68)
    HouseBackdrop(b, 0.23, 0.06, 0.05, HOUSE_EDGE)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetAllPoints(b)
    fs:SetText(text)
    fs:SetTextColor(0.70, 0.64, 0.55)
    b:SetFontString(fs)
    b.label = fs
    local hi = b:CreateTexture()
    hi:SetAllPoints(b)
    hi:SetColorTexture(1, 0.85, 0.4, 0.16)
    b:SetHighlightTexture(hi)
    local pu = b:CreateTexture()
    pu:SetAllPoints(b)
    pu:SetColorTexture(0, 0, 0, 0.28)
    b:SetPushedTexture(pu)
    local ul = b:CreateTexture(nil, "OVERLAY")
    ul:SetSize((w or 104) - 4, 2)
    ul:SetPoint("BOTTOM", 0, 2)
    ul:SetColorTexture(1, 0.82, 0.35, 1)
    ul:Hide()
    b.underline = ul
    return b
  end
  local dungeonsTab = TabButton("Dungeons", 16)
  -- 1.2.0 (scope item 24, Thaxtin's placement): the Legacy
  -- Challenges hand-off sits in the tab row, SECOND - Dungeons /
  -- Legacy Challenges / What's New / About. It is an action, not
  -- a view, so it never takes the tab selection pair: its label
  -- keeps the house kit colour and its underline never shows.
  local legacyBtn = TabButton("Legacy Challenges", 126, 134)
  legacyBtn.label:SetTextColor(1, 0.87, 0.60)
  legacyBtn.underline:Hide()
  legacyBtn:SetScript("OnClick", function() IDLE.OpenLegacyChallenges() end)
  panel.legacyBtn = legacyBtn
  local whatsNewTab = TabButton("What's New", 266)
  local aboutTab = TabButton("About", 376)
  panel.dungeonsTab = dungeonsTab
  panel.whatsNewTab = whatsNewTab
  panel.aboutTab = aboutTab

  local function SetVis(w, on)
    if not w then return end
    if on then w:Show() else w:Hide() end
  end
  local function ShowView(which)
    local news = (which == "news")
    local aboutV = (which == "about")
    local list = not news and not aboutV
    SetVis(whatsNew, news)
    SetVis(about, aboutV)
    SetVis(panel.list, list)
    SetVis(panel.listBar, list)
    for _, fs in ipairs(panel.headers or {}) do SetVis(fs, list) end
    SetVis(panel.goldLine, list)
    for _, w in ipairs(panel.legendWidgets or {}) do SetVis(w, list) end
    SetVis(panel.hint, list)
    SetVis(panel.hint2, list)
    SetVis(panel.notifyBox, list)
    SetVis(panel.notifyLabel, list)
    SetVis(panel.minimapBox, list)
    SetVis(panel.minimapLabel, list)
    SetVis(panel.barBox, list)
    SetVis(panel.barLabel, list)
    SetVis(panel.status, list)
    SetVis(panel.nextChange, list)
    dungeonsTab.label:SetTextColor(0.70, 0.64, 0.55)
    whatsNewTab.label:SetTextColor(0.70, 0.64, 0.55)
    aboutTab.label:SetTextColor(0.70, 0.64, 0.55)
    dungeonsTab.underline:Hide()
    whatsNewTab.underline:Hide()
    aboutTab.underline:Hide()
    if news then
      whatsNewTab.label:SetTextColor(1, 0.87, 0.60)
      whatsNewTab.underline:Show()
      whatsNew.ResetScroll()
    elseif aboutV then
      aboutTab.label:SetTextColor(1, 0.87, 0.60)
      aboutTab.underline:Show()
      about.ResetScroll()
    else
      dungeonsTab.label:SetTextColor(1, 0.87, 0.60)
      dungeonsTab.underline:Show()
    end
    if which == "news" and whatsNew.scrollFrame then whatsNew.scrollFrame:SetVerticalScroll(0) end
    if which == "about" and about.scrollFrame then about.scrollFrame:SetVerticalScroll(0) end
    panel.view = which
  end
  panel.ShowView = ShowView
  dungeonsTab:SetScript("OnClick", function() ShowView("dungeons") end)
  whatsNewTab:SetScript("OnClick", function() ShowView("news") end)
  aboutTab:SetScript("OnClick", function() ShowView("about") end)
  ShowView("dungeons")

  -- 1.3.0 resize handles (Thaxtin, 2026-12-23): grip strips on BOTH
  -- edges. Bottom drag keeps the top edge fixed; top drag keeps the
  -- bottom edge fixed - so a bottom-Titan player grows the panel UP
  -- away from his bar and a top-Titan player grows it DOWN. Growth
  -- clamps so the moving edge stops PANEL_EDGE_MARGIN short of the
  -- screen edge: neither edge can slide under a Titan bar. Height
  -- saves to the store; position does not (it never has - the panel
  -- opens CENTER every login, at the saved height).
  local resizeDrag = nil
  local function EdgeNum(v)
    if type(v) == "number" and not IsSecret(v) then return v end
    return nil
  end
  local function CursorY()
    if type(GetCursorPosition) ~= "function" then return nil end
    local _, y = GetCursorPosition()
    if type(y) ~= "number" or IsSecret(y) then return nil end
    local scale = UIParent and UIParent.GetEffectiveScale
      and UIParent:GetEffectiveScale()
    if type(scale) ~= "number" or IsSecret(scale) or scale <= 0 then
      scale = 1
    end
    return y / scale
  end
  local function ApplyPanelHeight(h)
    h = ClampPanelHeight(h)
    panel:SetSize(PANEL_W, h)
    local vr = RowsForHeight(h)
    if vr ~= visibleRows then
      visibleRows = vr
      -- Reclamp the offset against the new row count and refresh:
      -- growing can strand the offset past the new max, shrinking
      -- can hide rows the offset assumed visible.
      SetScrollOffset(scrollOffset)
    end
    if panel.whatsNew then panel.whatsNew.SyncBar() end
    if panel.about then panel.about.SyncBar() end
    return h
  end
  local function BeginResize(edge)
    local cy = CursorY()
    if not cy then return end
    local left = EdgeNum(panel:GetLeft())
    local fixed = (edge == "bottom") and EdgeNum(panel:GetTop())
      or EdgeNum(panel:GetBottom())
    -- Re-anchor on the fixed edge so only the dragged edge moves.
    -- (WoW coordinates run bottom-up: GetTop/GetBottom are heights
    -- above the screen's bottom edge.)
    if left and fixed then
      panel:ClearAllPoints()
      if edge == "bottom" then
        panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, fixed)
      else
        panel:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left, fixed)
      end
    end
    local screenH = EdgeNum(UIParent and UIParent:GetHeight())
    local maxH = PANEL_MAX_H
    if screenH and fixed then
      if edge == "bottom" then
        maxH = math.min(maxH, fixed - PANEL_EDGE_MARGIN)
      else
        maxH = math.min(maxH, (screenH - PANEL_EDGE_MARGIN) - fixed)
      end
    end
    resizeDrag = { edge = edge, startY = cy,
      startH = panel:GetHeight(),
      maxH = math.max(PANEL_MIN_H, maxH) }
  end
  local function UpdateResize()
    if not resizeDrag then return end
    local cy = CursorY()
    if not cy then return end
    local dy = cy - resizeDrag.startY
    local h = (resizeDrag.edge == "bottom")
      and (resizeDrag.startH - dy) or (resizeDrag.startH + dy)
    ApplyPanelHeight(math.min(resizeDrag.maxH, h))
  end
  local function EndResize()
    if not resizeDrag then return end
    resizeDrag = nil
    if type(IdealDungeonLevelExplorerDB) ~= "table" then
      IdealDungeonLevelExplorerDB = {}
    end
    IdealDungeonLevelExplorerDB.panelHeight = panel:GetHeight()
  end
  local function ResizeHandle(edge)
    local grip = CreateFrame("Button", nil, panel)
    grip:SetHeight(10)
    if edge == "bottom" then
      grip:SetPoint("BOTTOMLEFT", 0, 0)
      grip:SetPoint("BOTTOMRIGHT", 0, 0)
    else
      grip:SetPoint("TOPLEFT", 0, 0)
      -- Inset on the right: the strip must never cover the close
      -- button (TOPRIGHT -6,-6, 24 wide).
      grip:SetPoint("TOPRIGHT", -36, 0)
    end
    local lvl = EdgeNum(panel:GetFrameLevel())
    if lvl then grip:SetFrameLevel(lvl + 5) end
    for i = -1, 1 do
      local d = HouseDiamond(grip, 5)
      d:SetPoint("CENTER", i * 10, 0)
    end
    grip:EnableMouse(true)
    grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart", function() BeginResize(edge) end)
    grip:SetScript("OnDragStop", function() EndResize() end)
    grip:SetScript("OnUpdate", function()
      if resizeDrag and resizeDrag.edge == edge then UpdateResize() end
    end)
    grip:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      GameTooltip:SetText("Drag to resize the panel", 1, 0.87, 0.60)
      GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return grip
  end
  panel.resizeTop = ResizeHandle("top")
  panel.resizeBottom = ResizeHandle("bottom")

  panel:SetScript("OnShow", function()
    -- Text pages reset to the top whenever the panel re-shows
    -- (family standard; HQ gate bounce 2026-12-21).
    if panel.whatsNew and panel.whatsNew.scrollFrame then panel.whatsNew.scrollFrame:SetVerticalScroll(0) end
    if panel.about and panel.about.scrollFrame then panel.about.scrollFrame:SetVerticalScroll(0) end
    if panel.notifyBox then
      panel.notifyBox:SetChecked(not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.notify == false))
    end
    if panel.minimapBox then
      panel.minimapBox:SetChecked(not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.showMinimap == false))
    end
    if panel.barBox then
      panel.barBox:SetChecked(not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.showBar == false))
      if panel.snapBox then panel.snapBox:SetChecked(not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.barSnapTick == false)) end
      if panel.lockBox then panel.lockBox:SetChecked(type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.barLocked == true) end
    end
    RefreshRows()
    if PlaySound then pcall(PlaySound, 856) end  -- quest-log page turn
  end)
  panel:Hide()
end

local function TogglePanel()
  if not panel then CreatePanel() end
  if panel:IsShown() then panel:Hide() else panel:Show() end
end

-- Minimap button (hand-rolled, no LibDBIcon dependency).
-- Created at PLAYER_LOGIN, NOT at file scope: DungeonManager's 0.9.0.4
-- changelog documents file-scope creation failing with minimap skins
-- (e.g. EllesmereUI) hiding the button and collectors such as
-- MinimapButtonButton not picking it up (vetting finding X4). The guard
-- keeps creation exactly-once even if the login flow is re-entered.
IDLE.TogglePanel = TogglePanel

-- Legacy Challenges hand-off (1.2.0, scope item 24, Thaxtin's
-- suggestion): the game's Legacy Challenges window opens through
-- the global ToggleLegacySystemUI - the same call the micro
-- menu's own Legacy button makes (desk-proven in ElvUI's Forever
-- build). Guarded type-check + pcall, in the Dungeon Journal
-- hand-off's shape, so a miss can never error the panel.
local ForceDungeonsCategory
local function OpenLegacyChallenges()
  local f = ToggleLegacySystemUI
  if type(f) == "function" then pcall(f) end
  -- The window is ONE frame with three pages (Lab deep read,
  -- 2026-12-20, from the live frame's own fields): 1 Legacy
  -- Rewards, 2 Legacy Challenges, 3 Legacy Trees - and it
  -- remembers its page, so the plain toggle lands wherever it
  -- was left. Land on Challenges every time, by the frame's own
  -- purpose-built method where it exists, else its page setter.
  local frame = _G["LegacySystemFrame"]
  if frame then
    if type(frame.ShowChallenges) == "function" then
      pcall(frame.ShowChallenges, frame)
    elseif type(frame.SelectPage) == "function" then
      pcall(frame.SelectPage, frame, 2)
    end
  end
  -- Category force (Thaxtin's call, 2026-12-20; proven live by
  -- the Lab's fenced validation, FINDINGS-2026-12-20-jason-1435):
  -- the window holds no category state an addon can set, but the
  -- category buttons name themselves, and driving the Dungeons
  -- button's own OnClick selects its category (content flipped
  -- Warlock -> Spelunker, held at the half-second read). One
  -- retry covers the first-open case, where the page tree may
  -- still be building in the toggle's own tick. Anything
  -- missing - no page, no button, no script - quietly does
  -- nothing; the window still opens on Challenges either way.
  ForceDungeonsCategory(frame, false)
end

local function ButtonText(btn)
  if type(btn.GetText) ~= "function" then return nil end
  local ok, t = pcall(btn.GetText, btn)
  if ok and type(t) == "string" and not (issecretvalue and issecretvalue(t)) then
    return t
  end
  return nil
end

local function ChildrenOf(frame)
  if type(frame.GetChildren) ~= "function" then return {} end
  local ok, res = pcall(function() return { frame:GetChildren() } end)
  if ok and type(res) == "table" then return res end
  return {}
end

local function FindCategoryButton(frame, depth)
  if not frame or depth > 6 then return nil end
  for _, kid in ipairs(ChildrenOf(frame)) do
    if type(kid) == "table" then
      if type(kid.GetObjectType) == "function" then
        local okT, ot = pcall(kid.GetObjectType, kid)
        if okT and ot == "Button" and ButtonText(kid) == "Dungeons" then
          return kid
        end
      end
      local found = FindCategoryButton(kid, depth + 1)
      if found then return found end
    end
  end
  return nil
end

ForceDungeonsCategory = function(frame, isRetry)
  if not frame then return end
  if type(frame.IsShown) == "function" then
    local ok, shown = pcall(frame.IsShown, frame)
    if ok and not shown then return end
  end
  local page = frame.ChallengesPage
  local btn = page and FindCategoryButton(page, 0) or nil
  if btn and type(btn.GetScript) == "function" then
    local okS, handler = pcall(btn.GetScript, btn, "OnClick")
    if okS and type(handler) == "function" then
      pcall(handler, btn, "LeftButton")
      return
    end
  end
  if not isRetry and C_Timer and type(C_Timer.After) == "function" then
    pcall(C_Timer.After, 0.5, function()
      ForceDungeonsCategory(_G["LegacySystemFrame"], true)
    end)
  end
end
IDLE.OpenLegacyChallenges = OpenLegacyChallenges

-- ===== Titan Panel plugin =====
-- The Titan-facing code lives in Titan.lua (family rule,
-- 2026-12-15: Titan/LDB code in its own file, same folder, listed
-- in the .toc - NOT load-on-demand). It pulls the core
-- computations below through the shared IDLE table and publishes
-- its refresh/create hooks back the same way. When Titan is
-- absent it registers nothing and no code path runs.

local function WindowEntries()
  local lvl = DisplayLevel()
  local ready = {}
  for _, e in ipairs(DATA) do
    local rangeMax = tonumber(string.match(e[2], "(%d+)$"))
    if not IsDone(e) and lvl >= CompleteOf(e) and not (rangeMax and lvl > rangeMax) then
      ready[#ready + 1] = e[1]
    end
  end
  return ready, lvl
end

NextOpenings = function(lvl)
  local best, names, seen = nil, {}, {}
  for _, e in ipairs(DATA) do
    if not IsDone(e) then
      for _, L in ipairs({ PickupOf(e), CompleteOf(e) }) do
        if L and L > lvl then
          if not best or L < best then
            best, names, seen = L, { e[1] }, { [e[1]] = true }
          elseif L == best and not seen[e[1]] then
            names[#names + 1] = e[1]; seen[e[1]] = true
          end
        end
      end
    end
  end
  return best, names
end
IDLE.WindowEntries = WindowEntries
IDLE.NextOpenings = NextOpenings

-- The button tooltips' information block (SOP S19, 2026-12-21): the
-- SAME lines on the minimap button and the Titan button - level,
-- what is in the one-run window now, what opens next. Built once,
-- here, so the two faces can never drift apart.
-- Tooltip colours ride inside the shared lines themselves
-- (Thaxtin, 2026-12-24: the colour scheme must be identical on
-- bar, minimap and Titan). Titan renders plain tooltip text in
-- its own gold, so per-surface AddLine colours could never match
-- it; embedded codes render the same everywhere. Cream info,
-- grey click lines, gold header (SetText / Titan's title).
local TIP_INFO = "|cffebe6d6"
local TIP_CLICK = "|cffb3b3b3"
local function TooltipInfoLines()
  local ready, lvl = WindowEntries()
  local lines = { TIP_INFO .. string.format("Level %d", lvl) .. "|r" }
  if #ready > 0 then
    lines[#lines + 1] = TIP_INFO .. "In the one-run window now:|r"
    for _, n in ipairs(ready) do lines[#lines + 1] = TIP_INFO .. "  " .. n .. "|r" end
  else
    lines[#lines + 1] = TIP_INFO .. "Nothing in the one-run window right now.|r"
  end
  local best, names = NextOpenings(lvl)
  if best then
    lines[#lines + 1] = TIP_INFO .. string.format("Next openings at level %d:", best) .. "|r"
    for _, n in ipairs(names) do lines[#lines + 1] = TIP_INFO .. "  " .. n .. "|r" end
  end
  return lines
end
IDLE.TipClick = TIP_CLICK
IDLE.TooltipInfoLines = TooltipInfoLines


-- The Options menu entries every button surface shares (SOP S17
-- mirror standard): Open Panel, the Notify tick, the Show bar tick.
-- Defined with the bar below; forward-declared here so the minimap
-- menu (built inside CreateMinimapButton) and the bar menu add the
-- exact same entries from one builder. The minimap hide stays out
-- of every menu (family ruling, 2026-12-19) - the panel tick is its
-- only hide. The bar tick rides the menus because the bar is a
-- readout face like Titan's, and IGOLD's bar hides/unhides from its
-- button surfaces (Thaxtin, 2026-12-23).
local AddOptionsEntries

local btn

-- Menu timeout copied IDATA Broker.lua WatchMenu
-- (IGROW correct base): stays while mouse over menu
-- or anchor, no timeout/fade, closes mouse gone both.
local menuWatcher, menuAnchor = nil, nil
local function WatchMenu(anchor)
  menuAnchor = anchor
  if not menuWatcher then
    menuWatcher = CreateFrame("Frame")
    local acc = 0
    menuWatcher:SetScript("OnUpdate", function(self, elapsed)
      acc = acc + (elapsed or 0)
      if acc < 0.1 then return end
      acc = 0
      local list = _G.DropDownList1
      if not list or not list.IsShown or not list:IsShown() then
        self:Hide(); return
      end
      local function over(f)
        if not f or type(f.IsMouseOver) ~= "function" then return nil end
        local ok, v = pcall(f.IsMouseOver, f)
        if ok and type(v) == "boolean" then return v end
        return nil
      end
      if over(list) == false and over(menuAnchor) == false then
        self:Hide()
        if type(_G.CloseDropDownMenus) == "function" then
          pcall(_G.CloseDropDownMenus)
        end
      elseif list.SetAlpha then
        list:SetAlpha(1)
      end
    end)
  end
  menuWatcher:Show()
end
local function CreateMinimapButton()
  if btn then return end
  btn = CreateFrame("Button", "IdealDungeonLevelMinimapButton", Minimap)
  btn:SetSize(32, 32)
  btn:SetFrameStrata("MEDIUM")
  btn:SetFrameLevel(8)
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:RegisterForDrag("LeftButton")

  local icon = btn:CreateTexture(nil, "ARTWORK")
  icon:SetSize(23, 23)
  icon:SetPoint("CENTER", 0, 0)
  icon:SetTexture("Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealEye")

  local border = btn:CreateTexture(nil, "OVERLAY")
  border:SetSize(54, 54)
  border:SetPoint("TOPLEFT", 0, 0)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local function PlaceButton()
    local angle = IdealDungeonLevelExplorerDB.angle
    if type(angle) ~= "number" then angle = 205 end
    local rad = math.rad(angle)
    -- 1.1.6 fix: the radius was a fixed 80, tuned for the classic
    -- 160px minimap. Forever's minimap is wider, so the button landed
    -- fully INSIDE the minimap circle (Jason's first in-game test).
    -- Derive the radius from the actual minimap width so the button's
    -- centre sits ON the outer ring, straddling it like a standard
    -- minimap button, at any minimap size.
    local radius = (Minimap:GetWidth() or 0) / 2
    if radius <= 0 then radius = 80 end
    local x = math.cos(rad) * radius
    local y = math.sin(rad) * radius
    btn:SetPoint("CENTER", Minimap, "CENTER", x, y)
  end

  -- Drag guard (SOP section 15, IRS's dragMoved shape): a drag
  -- that actually moved the button is not a click - the release
  -- must not toggle the panel the player was only repositioning
  -- the button around (IGUI's catch, 2026-12-19).
  btn:SetScript("OnDragStart", function(self)
    self.dragging = true
    self.dragMoved = false
    local sa = IdealDungeonLevelExplorerDB and IdealDungeonLevelExplorerDB.angle
    self.dragStartAngle = (type(sa) == "number") and sa or nil
  end)
  btn:SetScript("OnDragStop", function(self) self.dragging = false end)
  btn:SetScript("OnUpdate", function(self)
    if not self.dragging then return end
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.angle = math.deg((math.atan2 or math.atan)(cy - my, cx - mx))
    if self.dragStartAngle and math.abs(IdealDungeonLevelExplorerDB.angle - self.dragStartAngle) > 1 then
      self.dragMoved = true
    end
    PlaceButton()
  end)
  -- The minimap right-click menu (one-click rule / SOP section
  -- 17, on IMOB's shipped UIDropDownMenu construction): the shared
  -- entries from AddOptionsEntries - Open Panel, Notify, Show bar.
  -- No minimap Hide entry (family ruling, 2026-12-19): the panel's
  -- "Show minimap button" tick is the minimap button's only hide.
  -- The one notify write every surface shares (SOP S17 mirror
  -- standard, 2026-12-20): the panel tick, the minimap menu and
  -- the Titan menu all land here, so each writes exactly what
  -- the others write - the flip from the store value, the panel
  -- tick synced, the same chat line.
  local function FlipNotify()
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.notify = (IdealDungeonLevelExplorerDB.notify == false)
    if panel and panel.notifyBox then panel.notifyBox:SetChecked(IdealDungeonLevelExplorerDB.notify) end
  end
  IDLE.FlipNotify = FlipNotify

  local minimapMenu
  local function ToggleMinimapMenu()
    if not minimapMenu then
      minimapMenu = CreateFrame("Frame", "IdealDungeonLevelExplorerMinimapMenu", UIParent, "UIDropDownMenuTemplate")
      UIDropDownMenu_Initialize(minimapMenu, function()
        if AddOptionsEntries then AddOptionsEntries() end
      end)
    end
    ToggleDropDownMenu(1, nil, minimapMenu, btn, 0, 0); WatchMenu(btn)
  end
  btn:SetScript("OnClick", function(self, button)
    if self.dragMoved then self.dragMoved = false; return end
    if button == "RightButton" then ToggleMinimapMenu()
    else TogglePanel() end
  end)
  btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    local ver = AddonVersion()
    GameTooltip:SetText(ver ~= "" and ("IDLE " .. ver) or "IDLE", 1, 0.82, 0)
    for _, ln in ipairs(TooltipInfoLines()) do
      GameTooltip:AddLine(ln, 1, 1, 1, true)
    end
    GameTooltip:AddLine(" ", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Left click: toggle panel|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Drag left end: move strip|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Drag a bar away: break loose|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Right click: Options|r", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

  PlaceButton()
  if type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.showMinimap == false then
    btn:Hide()
  end
end

-- ===== Standalone bar (1.3.0, Thaxtin, 2026-12-23) =====
-- IDLE's own readout bar, set up like IGOLD's: on screen by
-- default, never hides itself (Titan present or not - a player may
-- run Titan and still want IDLE on its own bar), shift-left-click
-- drags it with the position saved, and every surface carries the
-- same click map and tooltip as the minimap and Titan buttons
-- (SOP S17/S19). Hide/unhide: /idle bar, the panel's Show bar
-- tick, or the Show bar tick in either Options menu - one write,
-- FlipBarShow, exactly as FlipNotify is the one notify write.
-- Created at PLAYER_LOGIN, not file scope (the X4 lesson).
local barFrame

local function BarShown()
  return not (type(IdealDungeonLevelExplorerDB) == "table"
    and IdealDungeonLevelExplorerDB.showBar == false)
end

local function ApplyBarVisibility()
  if not barFrame then return end
  if BarShown() then barFrame:Show() else barFrame:Hide() end
end

local function FlipBarShow()
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  IdealDungeonLevelExplorerDB.showBar = (IdealDungeonLevelExplorerDB.showBar == false)
  ApplyBarVisibility()
  -- Bar never strands: showing a bar anchored offscreen
  -- or to a hidden peer reseats it top-centre.
  if IdealDungeonLevelExplorerDB.showBar and barFrame then
    local l, t
    if barFrame.GetLeft then
      local ok1, v1 = pcall(barFrame.GetLeft, barFrame)
      local ok2, v2 = pcall(barFrame.GetTop, barFrame)
      if ok1 and ok2 then l, t = v1, v2 end
    end
    local w = UIParent and UIParent.GetWidth and UIParent:GetWidth() or 0
    local h = UIParent and UIParent.GetHeight and UIParent:GetHeight() or 0
    if not l or not t or l < -50 or t < 0 or (w > 0 and l > w)
        or (h > 0 and t > h + 50) then
      barFrame.stripAnchor, barFrame.stripSide = nil, nil
      IdealDungeonLevelExplorerDB.barSnap = nil
      IdealDungeonLevelExplorerDB.barLoose = true
      barFrame:ClearAllPoints()
      barFrame:SetPoint("TOP", UIParent, "TOP", 0, -28)
      barFrame:Show()
    end
  end
  if panel and panel.barBox then panel.barBox:SetChecked(IdealDungeonLevelExplorerDB.showBar) end
end
IDLE.FlipBarShow = FlipBarShow

-- The shared Options entries (forward-declared above the minimap
-- button): the minimap menu and the bar menu both build from here,
-- so the two menus can never drift. Checked state reads the store
-- at menu-open time (the initialize function runs per open).

AddOptionsEntries = function()
  local info = UIDropDownMenu_CreateInfo()
  info.text = "|cffebe6d6Notify on level-up|r"
  info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.notify == false)
  info.func = function() if IDLE.FlipNotify then IDLE.FlipNotify() end end
  UIDropDownMenu_AddButton(info)
  info = UIDropDownMenu_CreateInfo()
  info.text = "|cffebe6d6Show bar|r"
  info.checked = BarShown()
  info.func = function() FlipBarShow() end
  UIDropDownMenu_AddButton(info)
  info = UIDropDownMenu_CreateInfo()
  info.text = "|cffebe6d6Snap to other Ideal bars|r"
  info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.barSnapTick == false)
  info.func = function()
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    IdealDungeonLevelExplorerDB.barSnapTick = IdealDungeonLevelExplorerDB.barSnapTick == false
  end
  UIDropDownMenu_AddButton(info)
  -- Standard display block, copied IMOB Bar.lua
  -- AddBarDisplayEntries: separator, Show Icon, Show
  -- Label Text, Show Colored Text, Hide.
  info = UIDropDownMenu_CreateInfo()
  info.text = ""
  info.disabled = true
  info.notCheckable = true
  UIDropDownMenu_AddButton(info)
  local function dtick(label, key, defaultOn)
    info = UIDropDownMenu_CreateInfo()
    info.text = "|cffebe6d6" .. label .. "|r"
    if defaultOn == false then
      info.checked = type(IdealDungeonLevelExplorerDB) == "table"
        and IdealDungeonLevelExplorerDB[key] == true
    else
      info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB[key] == false)
    end
    info.func = function()
      if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
      if defaultOn == false then
        IdealDungeonLevelExplorerDB[key] =
          IdealDungeonLevelExplorerDB[key] ~= true
      else
        IdealDungeonLevelExplorerDB[key] =
          IdealDungeonLevelExplorerDB[key] == false
      end
      if IDLE.RefreshBar then IDLE.RefreshBar() end
    end
    UIDropDownMenu_AddButton(info)
  end
  dtick("Lock bar", "barLocked", false)
  dtick("Show Icon", "barShowIcon")
  dtick("Show Label Text", "barShowLabel")
  dtick("Show Colored Text", "barShowColored")
  info = UIDropDownMenu_CreateInfo()
  info.text = "|cffebe6d6Hide|r"
  info.notCheckable = true
  info.func = function() FlipBarShow() end
  UIDropDownMenu_AddButton(info)
end

local function UpdateBarText()
  if not barFrame or not barFrame.readout then return end
  local ready = WindowEntries()
  local db = IdealDungeonLevelExplorerDB
  local showIcon = not (type(db) == "table" and db.barShowIcon == false)
  local showLabel = not (type(db) == "table" and db.barShowLabel == false)
  if barFrame.icon then
    if showIcon then barFrame.icon:Show() else barFrame.icon:Hide() end
  end
  if barFrame.readout.SetTextColor then
    if type(db) == "table" and db.barShowColored == false then
      barFrame.readout:SetTextColor(0.92, 0.90, 0.84)
    else
      barFrame.readout:SetTextColor(1, 0.82, 0)
    end
  end
  barFrame.readout:SetText(showLabel
    and string.format("IDLE: %d ready", #ready)
    or string.format("%d ready", #ready))
  -- Width follows the text (the count's digit width changes), with
  -- room for the eye and padding; never narrower than the house
  -- button feel.
  -- Width copied IDATA Logic.lua BarWidth verbatim.
  local function BarWidth(textWidth, showIcon)
    if type(textWidth) ~= "number" or textWidth ~= textWidth
      or textWidth <= 0 then
      return showIcon == false and 80 or 110
    end
    if showIcon == false then
      return math.max(60, math.ceil(textWidth) + 14)
    end
    return math.max(110, math.ceil(textWidth) + 35)
  end
  local ok, sw = pcall(function() return barFrame.readout:GetStringWidth() end)
  local w = BarWidth(ok and sw or nil, showIcon)
  if math.abs((barFrame:GetWidth() or 0) - w) > 0.5 then
    barFrame:SetWidth(w)
  end
end
IDLE.RefreshBar = UpdateBarText


local function PlaceBar()
  if not barFrame then return end
  local db = IdealDungeonLevelExplorerDB
  barFrame:ClearAllPoints()
  -- Stale follower-anchor placement (LEFT/RIGHT x=0 with
  -- a saved snap) is not a placement; ignore it.
  if type(db) == "table"
      and (db.barPoint == "LEFT" or db.barPoint == "RIGHT")
      and db.barX == 0 then
    db.barPoint, db.barRelPoint, db.barX, db.barY = nil, nil, nil, nil
  end
  if type(db) == "table" and type(db.barPoint) == "string"
      and type(db.barRelPoint) == "string"
      and type(db.barX) == "number" and type(db.barY) == "number" then
    barFrame:SetPoint(db.barPoint, UIParent, db.barRelPoint, db.barX, db.barY)
  else
    -- Default: top centre, below where a Titan top bar sits, so the
    -- bar is visible on first load with or without Titan.
    barFrame:SetPoint("TOP", UIParent, "TOP", 0, -28)
  end
end

local barMenu
local function ToggleBarMenu()
  if not barMenu then
    barMenu = CreateFrame("Frame", "IdealDungeonLevelExplorerBarMenu", UIParent, "UIDropDownMenuTemplate")
    UIDropDownMenu_Initialize(barMenu, function()
      if AddOptionsEntries then AddOptionsEntries() end
    end)
  end
  ToggleDropDownMenu(1, nil, barMenu, barFrame, 0, 0); WatchMenu(barFrame)
end


-- Bar snap strip (SOP §28). Copied: IDATA Logic.lua SnapSide/
-- BestSnap scoring (edge within 24, alignment within 48,
-- nearest side wins), restricted LEFT/RIGHT, flush seam.
-- Shared registry: every Ideal bar signs its frame in; subset
-- installs work alone, no host addon.
local function BarRegistry()
  local reg = _G.IdealBarStrip or _G.IdealBarRegistry
  if type(reg) ~= "table" then reg = {} end
  _G.IdealBarStrip = reg
  _G.IdealBarRegistry = reg
  -- Copied verbatim IDATA Bar.lua Registry stale-claim
  -- fix: one entry per id, newest wins.
  for i = #reg, 1, -1 do
    if type(reg[i]) ~= "table" or not reg[i].frame then
      table.remove(reg, i)
    elseif type(reg[i].id) ~= "string" or reg[i].id == "" then
      local nm = reg[i].name or reg[i].key
        or (reg[i].frame.GetName and reg[i].frame:GetName())
      reg[i].id = (type(nm) == "string" and nm ~= ""
        and nm) or ("BAR" .. i)
    end
  end
  local seenId = {}
  for i = #reg, 1, -1 do
    if seenId[reg[i].id] then
      table.remove(reg, i)
    else
      seenId[reg[i].id] = true
    end
  end
  return reg
end
local function BarRect(f)
  if not f.GetRect then return nil end
  local ok, l, b, w, h = pcall(f.GetRect, f)
  if not ok or type(l) ~= "number" or type(b) ~= "number" or type(w) ~= "number" or type(h) ~= "number" then return nil end
  return { l, l + w, b, b + h }
end
-- Copied: IDATA Logic.lua bar snap constants verbatim.
local BAR_SNAP_EDGE = 24
local BAR_SNAP_ALIGN = 48
local BAR_BREAK_DIST = 40
local BAR_REJOIN_DIST = 24
local BAR_BASE_LEVEL = 10
local BAR_DRAG_RAISE = 100
-- Copied verbatim: IDATA Logic.lua BarDragDecision
-- (seat/hysteresis) and BarStripDropSeat (drop-seat).
local function BarDragDecision(distance, broke, inStrip, isHead)
  if not inStrip then return "loose" end
  if isHead then return "strip" end
  if type(distance) ~= "number" or distance ~= distance then
    return broke and "break" or "strip"
  end
  if broke then
    return distance <= BAR_REJOIN_DIST and "rejoin" or "break"
  end
  if distance <= BAR_BREAK_DIST then return "strip" end
  return "break"
end
local function BarStripDropSeat(rect, others)
  if type(rect) ~= "table" then return nil end
  for i = 1, 4 do
    if type(rect[i]) ~= "number" then return nil end
  end
  local cx = (rect[1] + rect[2]) / 2
  local cy = (rect[3] + rect[4]) / 2
  local bestId, bestSide, bestDist = nil, nil, nil
  for _, other in ipairs(others or {}) do
    local o = other.rect
    if type(o) == "table" and type(o[1]) == "number" then
      local crossV = math.min(math.abs(rect[3] - o[3]),
        math.abs(rect[4] - o[4]))
      local nearX = rect[1] <= o[2] + BAR_SNAP_EDGE
        and rect[2] >= o[1] - BAR_SNAP_EDGE
      if crossV <= BAR_SNAP_ALIGN and nearX then
        local midY = (o[3] + o[4]) / 2
        local ld = (cx - o[1]) ^ 2 + (cy - midY) ^ 2
        local rd = (cx - o[2]) ^ 2 + (cy - midY) ^ 2
        local side, dist = "LEFT", ld
        if rd < ld then side, dist = "RIGHT", rd end
        if bestDist == nil or dist < bestDist then
          bestId, bestSide, bestDist = other.id, side, dist
        end
      end
    end
  end
  return bestId, bestSide
end
IDLE.BarDragDecision = BarDragDecision
IDLE.BarStripDropSeat = BarStripDropSeat
IDLE.BAR_SNAP_EDGE, IDLE.BAR_SNAP_ALIGN, IDLE.BAR_BREAK_DIST =
  BAR_SNAP_EDGE, BAR_SNAP_ALIGN, BAR_BREAK_DIST
-- Owner layout writer copied IDATA Bar.lua LayoutStrip
-- shape: head keeps spot, visible followers anchor
-- LEFT to previous visible RIGHT flush, hidden close gap.
local function LayoutStrip()
  local reg = BarRegistry()
  local prev = nil
  for _, e in ipairs(reg) do
    local shown = true
    if type(e.shown) == "function" then
      local ok, v = pcall(e.shown)
      if ok and v == false then shown = false end
    elseif e.frame and e.frame.IsShown and not e.frame:IsShown() then
      shown = false
    end
    if shown and e.frame then
      if prev and e.frame ~= barFrame then
        -- Only reseat pieces already in chain.
        if e.frame.stripAnchor then
          e.frame:ClearAllPoints()
          pcall(e.frame.SetPoint, e.frame, "LEFT", prev.frame, "RIGHT", 0, 0)
        end
      end
      prev = e
    end
  end
end
local function SnapSideLR(rect, other)
  local crossV = math.min(math.abs(rect[3] - other[3]),
    math.abs(rect[4] - other[4]))
  local candidates = {
    { side = "RIGHT", edge = math.abs(rect[1] - other[2]) },
    { side = "LEFT", edge = math.abs(rect[2] - other[1]) },
  }
  local best, bestScore = nil, nil
  for _, c in ipairs(candidates) do
    if c.edge <= BAR_SNAP_EDGE and crossV <= BAR_SNAP_ALIGN then
      local score = c.edge + crossV
      if bestScore == nil or score < bestScore then
        best, bestScore = c.side, score
      end
    end
  end
  return best
end
local function SnapTickOn()
  return not (type(IdealDungeonLevelExplorerDB) == "table"
    and IdealDungeonLevelExplorerDB.barSnapTick == false)
end
local function StripOthers(self)
  if not SnapTickOn() then return {} end
  local out = {}
  for _, e in ipairs(BarRegistry()) do
    if e.frame ~= self and e.frame:IsShown() then
      local r = BarRect(e.frame)
      if r then out[#out + 1] = { entry = e, rect = r } end
    end
  end
  return out
end
local function AnchorToStrip(self, entry, side)
  -- Elected-owner cycle guard (live 2026-12-30 vs IMOB):
  -- walk anchor chain via stripAnchor AND GetPoint
  -- relatives; refuse any anchor depending on us.
  local walk, guard = entry, 0
  while walk and walk.frame and guard < 32 do
    if walk.frame == self then return false end
    local nxt = walk.frame.stripAnchor
    -- IGROW exception shape: stripAnchor may be the
    -- frame itself, not an entry table.
    if nxt and not nxt.frame and nxt.GetPoint then
      nxt = { frame = nxt, id = nxt.id }
    end
    if not nxt and walk.frame.GetPoint then
      local ok, _, rel = pcall(walk.frame.GetPoint, walk.frame, 1)
      if ok and rel and rel ~= UIParent then
        nxt = { frame = rel }
      end
    end
    walk = nxt
    guard = guard + 1
  end
  self:ClearAllPoints()
  local ok
  if side == "RIGHT" then
    ok = pcall(self.SetPoint, self, "LEFT", entry.frame, "RIGHT", 0, 0)
  else
    ok = pcall(self.SetPoint, self, "RIGHT", entry.frame, "LEFT", 0, 0)
  end
  if not ok then return false end
  self.stripAnchor, self.stripSide = entry, side
  if type(IdealDungeonLevelExplorerDB) == "table" then
    IdealDungeonLevelExplorerDB.barLoose = nil
  end
  -- Middle insert: former follower of our anchor
  -- re-anchors to us, strip shifts right flush.
  if side == "RIGHT" then
    for _, e in ipairs(BarRegistry()) do
      if e.frame and e.frame ~= self and e.frame ~= entry.frame
          and e.frame.stripAnchor
          and (e.frame.stripAnchor == entry
            or e.frame.stripAnchor.frame == entry.frame) then
        e.frame:ClearAllPoints()
        pcall(e.frame.SetPoint, e.frame, "LEFT", self, "RIGHT", 0, 0)
        e.frame.stripAnchor = { id = "IDLE", frame = self }
        e.frame.stripSide = "RIGHT"
      end
    end
  end
  -- Layering (SOP §28): follower one level above its anchor,
  -- head lowest, strip order rises left to right.
  if self.SetFrameLevel then
    self:SetFrameLevel(BAR_BASE_LEVEL + 50)
  end
  if self.SetFrameStrata then self:SetFrameStrata("HIGH") end
end
local function SaveBarPos(self)
  local point, rel, relPoint, x, y = self:GetPoint(1)
  if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
  -- Placement remembers reload: only a UIParent-relative
  -- point is a placement; a strip follower saves its seat.
  if not (type(self.stripAnchor) == "table" and type(self.stripAnchor.id) == "string")
      and type(point) == "string" and type(x) == "number"
      and not IsSecret(x) and not IsSecret(y) then
    IdealDungeonLevelExplorerDB.barPoint = point
    IdealDungeonLevelExplorerDB.barRelPoint = relPoint
    IdealDungeonLevelExplorerDB.barX = x
    IdealDungeonLevelExplorerDB.barY = y
  end
  if type(self.stripAnchor) == "table" and type(self.stripAnchor.id) == "string" then
    IdealDungeonLevelExplorerDB.barSnap = self.stripAnchor.id .. ":" .. self.stripSide
  else
    IdealDungeonLevelExplorerDB.barSnap = nil
  end
end
IDLE.BarSnapSideLR = SnapSideLR

local function CreateBar()
  if barFrame then return end
  barFrame = CreateFrame("Button", "IdealDungeonLevelBar", UIParent, "BackdropTemplate")
  barFrame:SetSize(140, 24)
  barFrame:SetFrameStrata("HIGH")
  barFrame:SetClampedToScreen(true)
  barFrame:SetMovable(true)
  barFrame:EnableMouse(true)
  barFrame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  barFrame:RegisterForDrag("LeftButton")
  HouseBackdrop(barFrame, 0.23, 0.06, 0.05, HOUSE_EDGE)

  local icon = barFrame:CreateTexture(nil, "ARTWORK")
  icon:SetSize(16, 16)
  icon:SetPoint("LEFT", 6, 0)
  icon:SetTexture("Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealEye")

  local readout = barFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  readout:SetPoint("LEFT", icon, "RIGHT", 5, 0)
  readout:SetJustifyH("LEFT")
  readout:SetTextColor(0.92, 0.90, 0.84)
  barFrame.readout = readout
  barFrame.icon = icon

  local hi = barFrame:CreateTexture()
  hi:SetAllPoints(barFrame)
  hi:SetColorTexture(1, 0.85, 0.4, 0.16)
  barFrame:SetHighlightTexture(hi)
  local pu = barFrame:CreateTexture()
  pu:SetAllPoints(barFrame)
  pu:SetColorTexture(0, 0, 0, 0.28)
  barFrame:SetPushedTexture(pu)

  -- Shift-left-click drags (IGOLD's shape); a plain left click is
  -- the panel toggle, so dragging must ask for the shift. The drag
  -- guard mirrors the minimap button's: a drag that moved is not
  -- a click.
  -- Any-piece drag, copied IDATA Bar.lua DragStart/
  -- DragUpdate/DragStop shape: plain grab carries strip
  -- whole via cursor-delta PlaceAt(head); Alt+drag
  -- detach/rearrange. StartMoving on an anchored piece
  -- tore the strip live — never again.
  local function PlaceAt(f, left, top)
    local scale = f:GetScale() or 1
    if scale <= 0 then scale = 1 end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT",
      left / scale, top / scale)
  end
  local dragState = nil
  barFrame:SetScript("OnDragStart", function(self)
    if InCombatLockdown and InCombatLockdown() then return end
    if type(IdealDungeonLevelExplorerDB) == "table"
      and IdealDungeonLevelExplorerDB.barLocked == true then return end
    local root, guard = self, 0
    while type(root.stripAnchor) == "table"
        and type(root.stripAnchor.id) == "string"
        and root.stripAnchor.frame and guard < 32 do
      root = root.stripAnchor.frame
      guard = guard + 1
    end
    local cx, cy = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale() or 1
    dragState = {
      cx = cx / scale, cy = cy / scale,
      root = root, rootLeft = root:GetLeft(),
      rootTop = root:GetTop(),
      left = self:GetLeft(), top = self:GetTop(),
      detach = false, broke = false,
      inStrip = root ~= self,
      moved = false,
    }
    self.dragging = true
    self.dragMoved = false
    if self.SetFrameLevel then
      self:SetFrameLevel(BAR_BASE_LEVEL + BAR_DRAG_RAISE)
    end
  end)
  barFrame:SetScript("OnUpdate", function(self)
    if not dragState or not self.dragging then return end
    local cx, cy = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale() or 1
    local dx = cx / scale - dragState.cx
    local dy = cy / scale - dragState.cy
    if math.abs(dx) > 2 or math.abs(dy) > 2 then
      dragState.moved = true
      self.dragMoved = true
    end
    -- Plain drag (Thaxtin): under break distance strip
    -- moves as one; past it piece breaks/rearranges.
    local dist = math.sqrt(dx * dx + dy * dy)
    local decision = BarDragDecision(dist, dragState.broke,
      dragState.inStrip, false)
    if decision == "break" and not dragState.broke then
      dragState.broke = true
      -- PinStaleChainHeads shape copied IDATA Bar.lua:
      -- pin remaining strip head at its seat so the
      -- broken piece separates cleanly.
      if dragState.root and dragState.rootLeft then
        PlaceAt(dragState.root, dragState.rootLeft, dragState.rootTop)
      end
      -- Snatch out both sides: follower anchored to us
      -- re-anchors to our old anchor, gap closes.
      local oldAnchor = self.stripAnchor
      if oldAnchor and oldAnchor.frame then
        for _, e in ipairs(BarRegistry()) do
          if e.frame and e.frame ~= self
              and e.frame.stripAnchor
              and (e.frame.stripAnchor.frame == self
                or e.frame.stripAnchor == self) then
            e.frame:ClearAllPoints()
            pcall(e.frame.SetPoint, e.frame, "LEFT",
              oldAnchor.frame, "RIGHT", 0, 0)
            e.frame.stripAnchor = oldAnchor
            e.frame.stripSide = "RIGHT"
          end
        end
      end
      self.stripAnchor, self.stripSide = nil, nil
    end
    if decision == "rejoin" then dragState.broke = false end
    if dragState.broke then
      if dragState.left then
        PlaceAt(self, dragState.left + dx, dragState.top + dy)
      end
    elseif dragState.rootLeft then
      PlaceAt(dragState.root,
        dragState.rootLeft + dx, dragState.rootTop + dy)
    end
  end)
  barFrame:SetScript("OnDragStop", function(self)
    if not self.dragging then return end
    self.dragging = false
    local was = dragState
    dragState = nil
    if was and was.inStrip and not was.broke and was.root
        and was.root ~= self then
      -- Rejoined under rejoin distance: reseat flush.
      for _, e in ipairs(BarRegistry()) do
        if e.frame == was.root then AnchorToStrip(self, e, "RIGHT") end
      end
    elseif was and (was.broke or not was.inStrip) then
      -- Drop seat copied IDATA: BarStripDropSeat picks
      -- nearest seat incl middle insert.
      local rect = BarRect(self)
      local bestEntry, bestSide = nil, nil
      if rect then
        local others = {}
        for _, o in ipairs(StripOthers(self)) do
          others[#others + 1] = { id = o.entry.id, rect = o.rect, entry = o.entry }
        end
        local tid, tside = BarStripDropSeat(rect, others)
        if tid then
          for _, o in ipairs(others) do
            if o.id == tid then bestEntry, bestSide = o.entry, tside end
          end
        end
      end
      if bestEntry then
        AnchorToStrip(self, bestEntry, bestSide)
      else
        self.stripAnchor, self.stripSide = nil, nil
        if type(IdealDungeonLevelExplorerDB) == "table" then
          IdealDungeonLevelExplorerDB.barLoose = true
        end
      end
    end
    -- Only own frame saves; peer root placement is
    -- that addon's store, never ours.
    SaveBarPos(self)
  end)

  barFrame:SetScript("OnClick", function(self, button)
    if self.dragMoved then self.dragMoved = false; return end
    if button == "RightButton" then GameTooltip:Hide(); ToggleBarMenu()
    else TogglePanel() end
  end)
  barFrame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
    local ver = AddonVersion()
    GameTooltip:SetText(ver ~= "" and ("IDLE " .. ver) or "IDLE", 1, 0.82, 0)
    for _, ln in ipairs(TooltipInfoLines()) do
      GameTooltip:AddLine(ln, 1, 1, 1, true)
    end
    GameTooltip:AddLine(" ", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Left click: toggle panel|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Drag left end: move strip|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Drag a bar away: break loose|r", 1, 1, 1, true)
    GameTooltip:AddLine(TIP_CLICK .. "Right click: Options|r", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  barFrame:SetScript("OnLeave", function() GameTooltip:Hide() end)

  PlaceBar()
  UpdateBarText()
  ApplyBarVisibility()
  -- Sign into the shared strip; pre-snap onto the end when
  -- other bars already stand and we have no saved snap.
  local reg = BarRegistry()
  -- Entry shape copied from IDATA Bar.lua registry protocol:
  -- id/frame/shown/snap/save/setScale; chain links only in
  -- frame.stripAnchor/stripSide, never prev/next on entry.
  for i = #reg, 1, -1 do
    if reg[i].id == "IDLE" then table.remove(reg, i) end
  end
  reg[#reg + 1] = {
    id = "IDLE", frame = barFrame,
    shown = function() return BarShown() end,
    snap = function() return SnapTickOn() end,
    save = function() SaveBarPos(barFrame) end,
    setScale = function(_, scale) barFrame:SetScale(scale) end,
    -- Elected owner (copied IDATA Bar.lua): first registry
    -- entry owns layout; layout callback for delegation.
    layout = function() LayoutStrip() end,
  }
  local db = IdealDungeonLevelExplorerDB
  local snapped = false
  if type(db) == "table" and type(db.barSnap) == "string" then
    local aid, aside = db.barSnap:match("^(.+):(%a+)$")
    for _, e in ipairs(reg) do
      if e.id == aid and e.frame ~= barFrame then
        AnchorToStrip(barFrame, e, aside); snapped = true
      end
    end
  end
  -- Reload keeps placement: pre-snap only first run
  -- (no saved snap AND no saved placement).
  if not snapped and type(db) == "table"
      and type(db.barSnap) == "string" and SnapTickOn() then
    -- Reconnect watcher: saved snap peer may load after
    -- us; seat when it registers (IDATA watcher shape).
    local aid, aside = db.barSnap:match("^(.+):(%a+)$")
    local watch = CreateFrame("Frame")
    local elapsed = 0
    watch:SetScript("OnUpdate", function(self, dt)
      elapsed = elapsed + (dt or 0)
      if elapsed < 0.25 then return end
      elapsed = 0
      for _, e in ipairs(BarRegistry()) do
        if e.id == aid and e.frame ~= barFrame then
          -- Clear stale cycle claim before seating.
          if e.frame.stripAnchor
              and e.frame.stripAnchor.frame == barFrame then
            e.frame.stripAnchor, e.frame.stripSide = nil, nil
          end
          AnchorToStrip(barFrame, e, aside)
          self:SetScript("OnUpdate", nil)
          return
        end
      end
    end)
  end
  if not snapped and #reg > 1 and BarShown() and SnapTickOn()
      and not (type(db) == "table" and db.barLoose == true) then
    AnchorToStrip(barFrame, reg[#reg - 1], "RIGHT")
    SaveBarPos(barFrame)
  end
end
IDLE.CreateBar = CreateBar

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("PLAYER_LEVEL_UP")
loader:SetScript("OnEvent", function(self, event, arg1)
  if event == "PLAYER_LOGIN" then
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    MigrateCharKey()
    AnnounceUpdate()
    if IdealDungeonLevelExplorerDB.notify == nil then IdealDungeonLevelExplorerDB.notify = true end
    CreateMinimapButton()
    CreateBar()
    -- SOP §27 test-build marker, copied shape from IDATA Core.lua.
    if TEST_BUILD and DEFAULT_CHAT_FRAME then
      DEFAULT_CHAT_FRAME:AddMessage(
        "|cffffd200TEST BUILD RUNNING: IDLE " .. AddonVersion() .. "|r")
    end
    if IDLE.CreateTitanButton then IDLE.CreateTitanButton() end
  elseif event == "PLAYER_LEVEL_UP" then
    if type(arg1) == "number" and not IsSecret(arg1) then
      carriedLevel = arg1
      if UnitLevel then
        local ul = UnitLevel("player")
        if type(ul) == "number" and not IsSecret(ul) and ul ~= arg1 then
          LogAnomaly("stale-level-read: UnitLevel=" .. ul .. " carried=" .. arg1)
        end
      end
    end
    CheckLevelNotifications(carriedLevel)
    RefreshReadouts()
    if panel and panel:IsShown() then RefreshRows() end
  end
end)

-- Slash command (1.5.2): /idle is the SOLE registered command --
-- the addon's acronym, spelled as the acronym is spelled, per
-- Jason's house rule for every Ideal addon. One command only:
-- earlier extra aliases were removed entirely at his ruling
-- (2026-12-03) so there is exactly one name and no confusion.
SLASH_IDEALDUNGEONLEVEL1 = "/idle"
SlashCmdList["IDEALDUNGEONLEVEL"] = function(msg)
  msg = string.lower(tostring(msg or ""))
  if string.find(msg, "about", 1, true) then
    if not panel then CreatePanel() end
    panel.ShowView("about")
    panel:Show()
  elseif string.find(msg, "news", 1, true) then
    if not panel then CreatePanel() end
    panel.ShowView("news")
    panel:Show()
  elseif string.find(msg, "test", 1, true) then
    TestNotifications()
  elseif string.find(msg, "bar", 1, true) then
    FlipBarShow()
  elseif string.find(msg, "notify", 1, true) then
    if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
    if string.find(msg, "off", 1, true) then
      IdealDungeonLevelExplorerDB.notify = false
    elseif string.find(msg, "on", 1, true) then
      IdealDungeonLevelExplorerDB.notify = true
    else
      IdealDungeonLevelExplorerDB.notify = IdealDungeonLevelExplorerDB.notify == false
    end
    NotifyChat("|cff33ff99IDLE:|r level notifications " .. (IdealDungeonLevelExplorerDB.notify and "ON" or "OFF"))
  else
    TogglePanel()
  end
end
