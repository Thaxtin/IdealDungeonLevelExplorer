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
-- (IdealDungeonLevelDB), the Titan registry id and the frame names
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
-- IdealDungeonLevelDB.showMinimap; /idle is the way back in when
-- the button is hidden. The tick box lives on the Dungeons view
-- only, like the Notify box.
-- the family section already stacks and pushes the rest down -
-- the master's flow build note is met by construction.

local ADDON = "IdealDungeonLevelExplorer"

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

-- (1.5.0) Faction accessors. The player's faction is read live from
-- the client every time - there is deliberately NO setting for it
-- (Jason: a button would be clunky; the addon just knows). Anything
-- that is not "Horde" reads as Alliance, which also keeps headless
-- stubs and odd clients safe.
local function PlayerFaction()
  if UnitFactionGroup and UnitFactionGroup("player") == "Horde" then
    return "Horde"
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
if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end

local ROW_H   = 16
local VISIBLE = 22
local COL = { name = 10, range = 248, pickup = 328, complete = 438 }
local panel, rows = nil, {}
local scrollOffset = 0

-- Completed marks are per character: DB.doneByChar[charKey][dungeon].
local function CharKey()
  local name = UnitName("player") or "Unknown"
  local realm = (GetRealmName and GetRealmName()) or ""
  return realm ~= "" and (name .. "-" .. realm) or name
end

local function IsDone(entry)
  if type(IdealDungeonLevelDB) ~= "table" then return false end
  local byChar = IdealDungeonLevelDB.doneByChar
  if type(byChar) ~= "table" then return false end
  local mine = byChar[CharKey()]
  return type(mine) == "table" and mine[entry[1]] == true
end

local RefreshTitan = function() end

local function ToggleDone(entry)
  if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
  if type(IdealDungeonLevelDB.doneByChar) ~= "table" then IdealDungeonLevelDB.doneByChar = {} end
  local key = CharKey()
  if type(IdealDungeonLevelDB.doneByChar[key]) ~= "table" then IdealDungeonLevelDB.doneByChar[key] = {} end
  local mine = IdealDungeonLevelDB.doneByChar[key]
  mine[entry[1]] = not mine[entry[1]] or nil
  RefreshTitan()
  return mine[entry[1]] == true
end

local function RowColor(entry)
  if IsDone(entry) then
    return 0.30, 0.55, 0.95        -- blue: completed (marked done)
  end
  local lvl = UnitLevel("player") or 1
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

local function RefreshRows()
  if not panel then return end
  if panel.status then
    local lvl = UnitLevel("player") or 1
    local ready = 0
    for _, e in ipairs(DATA) do
      local rangeMax = tonumber(string.match(e[2], "(%d+)$"))
      if not IsDone(e) and lvl >= CompleteOf(e) and not (rangeMax and lvl > rangeMax) then ready = ready + 1 end
    end
    panel.status:SetText(string.format("At level %d, %d dungeon%s in the one-run window right now", lvl, ready, ready == 1 and " is" or "s are"))
  end
  local offset = scrollOffset
  for i = 1, VISIBLE do
    local row = rows[i]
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
      row.name:SetText(IsDone(entry) and (entry[1] .. " - Done") or entry[1])
      row.name:SetTextColor(0.95, 0.93, 0.88)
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

-- 1.2.2 notifications: when you ding the exact level a dungeon's
-- pickup-all or complete-all opens up, say so once - in chat (so it
-- can be scrolled back to) and as a brief centre-screen line.
-- Toggle: the panel checkbox, or /idle notify. Default ON; the choice
-- is saved in IdealDungeonLevelDB.notify.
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
  if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
  if IdealDungeonLevelDB.notify == false then return end
  local lvl = newLevel or UnitLevel("player") or 0
  IdealDungeonLevelDB.lastAnnouncedLevel = lvl
  local pickup, ideal = OpeningsAt(lvl)
  if #pickup > 0 then
    local names = table.concat(pickup, ", ")
    NotifyChat("|cff33ff99IDLE:|r You can now pick up ALL quests for: " .. names)
    NotifyCenter("IDLE: all quests now available for " .. names)
  end
  if #ideal > 0 then
    local names = table.concat(ideal, ", ")
    NotifyChat("|cff33ff99IDLE:|r Ideal level - one run, every quest: " .. names)
    NotifyCenter("IDLE: ideal level for " .. names)
  end
  if #pickup > 0 or #ideal > 0 then NotifySound() end
end

-- Login catch-up (1.2.13): if a level was dinged but its announcement
-- was never recorded (missed, or the addon was updated in between),
-- say it once in chat at login instead of losing it forever.
local function CatchUpNotifications()
  if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
  if IdealDungeonLevelDB.notify == false then return end
  local lvl = UnitLevel("player") or 0
  if IdealDungeonLevelDB.lastAnnouncedLevel == lvl then return end
  local pickup, ideal = OpeningsAt(lvl)
  if #pickup == 0 and #ideal == 0 then return end
  IdealDungeonLevelDB.lastAnnouncedLevel = lvl
  if #pickup > 0 then
    NotifyChat("|cff33ff99IDLE:|r At level " .. lvl .. " you can pick up ALL quests for: " .. table.concat(pickup, ", "))
  end
  if #ideal > 0 then
    NotifyChat("|cff33ff99IDLE:|r At level " .. lvl .. " you are at the ideal level for: " .. table.concat(ideal, ", "))
  end
end

-- 1.6.0: What's New entries (house rule 17) - newest first, capped
-- at what fits the panel page. The current version's words match
-- the README changelog entry for that version: same words, so the
-- two never drift.
local WHATS_NEW = {
  { "1.6.7", "New icon: the crimson pupil. The minimap button and the Titan readout now wear IDLE's own crimson-and-gold pupil, drawn for the addon - the borrowed green eye and the old gold eye are retired." },
  { "1.6.6", "Fixed: the Show minimap button label and the level line at the bottom of the panel no longer run over each other." },
  { "1.6.5", "New tick box in the panel: Show minimap button. Untick it to hide the eye button on your minimap - /idle opens the panel either way." },
  { "1.6.4", "About tab: the help line now points to this addon's own CurseForge comments, where support actually happens." },
}

-- 1.6.0: one chat line on the first login after an update, once per
-- revision, account-wide (house rule 17). Fresh installs stay
-- silent: a brand-new settings table has no keys at all, while an
-- upgrader's table always carries something (angle, Done marks,
-- lastAnnouncedLevel). Runs FIRST in the login handler, before any
-- default-setting writes would make a fresh table look populated.
local function AnnounceUpdate()
  if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
  local version = nil
  local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if getMeta then
    local ok, v = pcall(getMeta, ADDON, "Version")
    if ok and type(v) == "string" and v ~= "" then version = v end
  end
  if not version then return end
  if IdealDungeonLevelDB.lastSeenVersion == version then return end
  local fresh = true
  for _ in pairs(IdealDungeonLevelDB) do fresh = false break end
  IdealDungeonLevelDB.lastSeenVersion = version
  if fresh then return end
  NotifyChat("|cff33ff99IDLE:|r Ideal Dungeon Level Explorer updated to v" .. version .. " - see the What's New tab in the panel (/idle) for what changed.")
end

-- Diagnostic for /idle test: explains, for the CURRENT level, exactly
-- what the notification check sees - toggle state, openings, and any
-- openings silenced because the dungeon is marked Done.
local function TestNotifications()
  if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
  local lvl = UnitLevel("player") or 0
  NotifyChat("|cff33ff99IDLE test:|r level " .. lvl .. " - notifications are " .. (IdealDungeonLevelDB.notify == false and "OFF" or "ON"))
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
        NotifyChat("|cff33ff99IDLE test:|r " .. e[1] .. " - " .. kind .. " at this level (this is what a ding announces)")
      end
    end
  end
  if not any then
    NotifyChat("|cff33ff99IDLE test:|r no dungeon opens at level " .. lvl .. " - a ding here announces nothing")
  end
  if IdealDungeonLevelDB.notify == false then return end
  local pickup, ideal = OpeningsAt(lvl)
  if #ideal > 0 then
    NotifyCenter("IDLE: ideal level for " .. table.concat(ideal, ", "))
    NotifySound()
    NotifyChat("|cff33ff99IDLE test:|r preview shown above - that banner and sound are what a ding announcement looks like")
  elseif #pickup > 0 then
    NotifyCenter("IDLE: all quests now available for " .. table.concat(pickup, ", "))
    NotifySound()
    NotifyChat("|cff33ff99IDLE test:|r preview shown above - that banner and sound are what a ding announcement looks like")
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
  local maxOffset = math.max(0, #DATA - VISIBLE)
  scrollOffset = math.min(maxOffset, math.max(0, value))
  RefreshRows()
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
  panel:SetSize(560, 532)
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
  sub:SetText("WoW Forever - one run, every quest  |  Alliance & Horde levels verified Dec 3, 2026")
  sub:SetTextColor(1, 0.87, 0.60)

  local legendWidgets = {}
  local legend = {
    { 0.85, 0.25, 0.22, "Not ready" },
    { 0.95, 0.65, 0.15, "Can pick up all quests" },
    { 0.25, 0.80, 0.35, "Ideal Dungeon Level" },
    { 0.45, 0.45, 0.45, "Outleveled" },
    { 0.30, 0.55, 0.95, "Completed" },
  }
  local lx = 22
  for _, item in ipairs(legend) do
    local edge = panel:CreateTexture(nil, "ARTWORK")
    edge:SetSize(12, 12)
    edge:SetPoint("TOPLEFT", lx - 1, -69)
    edge:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2], HOUSE_EDGE[3], 0.55)
    local sw = panel:CreateTexture(nil, "ARTWORK")
    sw:SetSize(10, 10)
    sw:SetPoint("TOPLEFT", lx, -70)
    sw:SetColorTexture(item[1], item[2], item[3], 1)
    local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("LEFT", sw, "RIGHT", 4, 0)
    fs:SetText(item[4])
    fs:SetTextColor(0.85, 0.85, 0.85)
    legendWidgets[#legendWidgets + 1] = edge
    legendWidgets[#legendWidgets + 1] = sw
    legendWidgets[#legendWidgets + 1] = fs
    lx = lx + 14 + fs:GetStringWidth() + 11
  end
  panel.legendWidgets = legendWidgets

  local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hint:SetPoint("TOP", 55, -88)
  hint:SetJustifyH("CENTER")
  hint:SetText("Click a row: Dungeon Journal  |  Shift+click: mark Done")
  hint:SetTextColor(0.95, 0.85, 0.55)
  panel.hint = hint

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
    fs:SetPoint("TOPLEFT", x + 22, -112)
    fs:SetJustifyH(justify or "LEFT")
    fs:SetText(text)
    fs:SetTextColor(1, 0.82, 0)
    panel.headers[#panel.headers + 1] = fs
    return fs
  end
  Header("Dungeon", COL.name)
  Header("Range", COL.range)
  Header("Pick up ALL", COL.pickup)
  Header("Complete ALL", COL.complete)

  local line = panel:CreateTexture(nil, "ARTWORK")
  line:SetPoint("TOPLEFT", 26, -126)
  line:SetPoint("TOPRIGHT", -26, -126)
  line:SetHeight(1)
  line:SetColorTexture(1, 0.82, 0, 0.5)
  panel.goldLine = line

  -- Hand-rolled scrolling (the DungeonManager pattern): fixed row frames,
  -- an offset integer, and the mouse wheel — no scroll template.
  local list = CreateFrame("Frame", nil, panel)
  list:SetPoint("TOPLEFT", 24, -130)
  list:SetPoint("BOTTOMRIGHT", -24, 66)
  list:EnableMouse(true)
  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(self, delta)
    SetScrollOffset(scrollOffset - delta * 3)
  end)
  panel.list = list

  for i = 1, VISIBLE do
    local row = CreateFrame("Frame", nil, list)
    row:SetSize(512, ROW_H)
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
    if i < VISIBLE then
      local sep = row:CreateTexture(nil, "ARTWORK")
      sep:SetPoint("BOTTOMLEFT", 2, 0)
      sep:SetPoint("BOTTOMRIGHT", -2, 0)
      sep:SetHeight(1)
      sep:SetColorTexture(HOUSE_EDGE[1], HOUSE_EDGE[2], HOUSE_EDGE[3], 0.12)
    end
    row.name     = Cell(COL.name, 235)
    row.range    = Cell(COL.range, 65)
    row.pickup   = Cell(COL.pickup, 105)
    row.complete = Cell(COL.complete, 60)
    rows[i] = row
  end

  local notifyBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  notifyBox:SetSize(22, 22)
  notifyBox:SetPoint("TOPLEFT", 22, -82)
  notifyBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
    IdealDungeonLevelDB.notify = self:GetChecked() and true or false
    NotifyChat("|cff33ff99IDLE:|r level notifications " .. (IdealDungeonLevelDB.notify and "ON" or "OFF"))
  end)
  local notifyLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  notifyLabel:SetPoint("LEFT", notifyBox, "RIGHT", 2, 0)
  notifyLabel:SetText("Notify on level-up")
  notifyLabel:SetTextColor(0.85, 0.85, 0.85)
  panel.notifyLabel = notifyLabel
  panel.notifyBox = notifyBox

  -- 1.6.5: Show-minimap-button tick box (house rule: every Ideal
  -- minimap button can be hidden from the options; /idle is the
  -- way back in). Bottom-left of the panel, on the status line's
  -- level - the controls line under the legend is full.
  local minimapBox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  minimapBox:SetSize(22, 22)
  minimapBox:SetPoint("BOTTOMLEFT", 20, 24)
  minimapBox:SetScript("OnClick", function(self)
    if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
    IdealDungeonLevelDB.showMinimap = self:GetChecked() and true or false
    local b = _G["IdealDungeonLevelMinimapButton"]
    if b then
      if IdealDungeonLevelDB.showMinimap then b:Show() else b:Hide() end
    end
    NotifyChat("|cff33ff99IDLE:|r minimap button " .. (IdealDungeonLevelDB.showMinimap and "ON" or "OFF"))
  end)
  local minimapLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  minimapLabel:SetPoint("LEFT", minimapBox, "RIGHT", 2, 0)
  minimapLabel:SetText("Show minimap button")
  minimapLabel:SetTextColor(0.85, 0.85, 0.85)
  panel.minimapLabel = minimapLabel
  panel.minimapBox = minimapBox

  local status = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  status:SetPoint("BOTTOMLEFT", 170, 30)
  status:SetJustifyH("LEFT")
  status:SetTextColor(0.95, 0.80, 0.45)
  panel.status = status

  local foot = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  foot:SetPoint("BOTTOM", 0, 12)
  foot:SetText("An Ideal addon by Thaxtin  |  Also: Ideal Reminder System (/irs) - buffs, food & emergency potions")
  foot:SetTextColor(0.62, 0.53, 0.36)

  -- 1.6.0: What's New tab (house rule 17). Two house tabs hang
  -- below the panel's bottom edge, character-sheet style, and swap
  -- the list area between the dungeon rows and the What's New page.
  local whatsNew = CreateFrame("Frame", nil, panel)
  whatsNew:SetPoint("TOPLEFT", 24, -130)
  whatsNew:SetPoint("BOTTOMRIGHT", -24, 66)
  local wnText = whatsNew:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  wnText:SetPoint("TOPLEFT", 2, -2)
  wnText:SetWidth(505)
  wnText:SetJustifyH("LEFT")
  wnText:SetTextColor(0.92, 0.90, 0.84)
  do
    local parts = {}
    for _, e in ipairs(WHATS_NEW) do
      parts[#parts + 1] = "|cffffd200" .. e[1] .. "|r  " .. e[2]
    end
    wnText:SetText(table.concat(parts, "\n\n"))
  end
  whatsNew:Hide()
  panel.whatsNew = whatsNew

  -- 1.6.1: About tab - the same static page Ideal Reminder System
  -- carries (author, what it is, license, the other Ideal addon,
  -- how-to notes). The heading reads the version live, so the
  -- page can never drift from the build it ships in.
  local about = CreateFrame("Frame", nil, panel)
  about:SetPoint("TOPLEFT", 24, -130)
  about:SetPoint("BOTTOMRIGHT", -24, 66)
  local abText = about:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  abText:SetPoint("TOPLEFT", 2, -2)
  abText:SetWidth(505)
  abText:SetJustifyH("LEFT")
  abText:SetTextColor(0.92, 0.90, 0.84)
  do
    local v = ""
    local gm = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if gm then
      local ok, r = pcall(gm, ADDON, "Version")
      if ok and type(r) == "string" and r ~= "" then v = " " .. r end
    end
    abText:SetText(
      "|cffffd200Ideal Dungeon Level Explorer" .. v .. "|r\n" ..
      "Author: Thaxtin\n\n" ..
      "For every WoW Forever dungeon, the level you can pick up all of its quests, and the ideal level you can finish them all. The addon reads your character's faction and shows your side's numbers automatically — no button, no setting.\n\n" ..
      "MIT License — Copyright (c) 2026 Thaxtin\n\n" ..
      "Questions or bugs: leave a comment on this addon's CurseForge page.\n\n" ..
      "|cffffd200Other Ideal addons:|r\n" ..
      "Ideal Reminder System (IRS) — Lightweight buff, weapon-enchant and item reminders for WoW Forever. Auto class presets, party Soulstone tracking, and click-to-add custom reminders — no IDs to type.\n\n" ..
      "|cffffd200Notes:|r\n" ..
      "Open the panel with /idle, the minimap eye button, or the Titan Panel readout. Click a dungeon to open it in the Dungeon Journal, if you have it. Shift+click a dungeon to mark it Done — Done dungeons stop raising level-up notices. Untick 'Notify on level-up' on the Dungeons tab to silence the notices.\n\n" ..
      "What changed in each build: see the What's New tab.")
  end
  about:Hide()
  panel.about = about

  local function TabButton(text, x)
    local b = CreateFrame("Button", nil, panel, "BackdropTemplate")
    b:SetSize(118, 22)
    b:SetPoint("BOTTOMLEFT", x, -19)
    HouseBackdrop(b, 0.10, 0.10, 0.11, HOUSE_EDGE)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetAllPoints(b)
    fs:SetText(text)
    fs:SetTextColor(0.75, 0.72, 0.62)
    b:SetFontString(fs)
    b.label = fs
    return b
  end
  local dungeonsTab = TabButton("Dungeons", 30)
  local whatsNewTab = TabButton("What's New", 152)
  local aboutTab = TabButton("About", 274)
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
    for _, fs in ipairs(panel.headers or {}) do SetVis(fs, list) end
    SetVis(panel.goldLine, list)
    for _, w in ipairs(panel.legendWidgets or {}) do SetVis(w, list) end
    SetVis(panel.hint, list)
    SetVis(panel.notifyBox, list)
    SetVis(panel.notifyLabel, list)
    SetVis(panel.minimapBox, list)
    SetVis(panel.minimapLabel, list)
    SetVis(panel.status, list)
    dungeonsTab.label:SetTextColor(0.75, 0.72, 0.62)
    whatsNewTab.label:SetTextColor(0.75, 0.72, 0.62)
    aboutTab.label:SetTextColor(0.75, 0.72, 0.62)
    if news then
      whatsNewTab.label:SetTextColor(1, 0.87, 0.60)
    elseif aboutV then
      aboutTab.label:SetTextColor(1, 0.87, 0.60)
    else
      dungeonsTab.label:SetTextColor(1, 0.87, 0.60)
    end
    panel.view = which
  end
  panel.ShowView = ShowView
  dungeonsTab:SetScript("OnClick", function() ShowView("dungeons") end)
  whatsNewTab:SetScript("OnClick", function() ShowView("news") end)
  aboutTab:SetScript("OnClick", function() ShowView("about") end)
  ShowView("dungeons")

  panel:SetScript("OnShow", function()
    if panel.notifyBox then
      panel.notifyBox:SetChecked(not (type(IdealDungeonLevelDB) == "table" and IdealDungeonLevelDB.notify == false))
    end
    if panel.minimapBox then
      panel.minimapBox:SetChecked(not (type(IdealDungeonLevelDB) == "table" and IdealDungeonLevelDB.showMinimap == false))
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
-- ===== Titan Panel plugin (1.3.0, optional) =====
-- IDLE registers as a Titan Panel plugin when Titan is present and
-- is completely untouched when it is not. Modelled on Titan's own
-- built-in plugins (TitanGold / TitanBag, Titan Panel Development
-- Team): a Combo-template button whose registry hands Titan
-- function references for the button text and the tooltip; Titan's
-- own handlers own the tooltip display, the right-click menu and
-- bar placement; our OnClick only adds "left-click toggles the
-- panel". Everything Titan-facing is pcall-guarded - a Titan
-- problem can never break IDLE, and 1.2.16 remains in the addons
-- folder if the experiment is scrapped.
local TITAN_ID = "IdealDungeonLevel"
local titanButton = nil

local function WindowEntries()
  local lvl = UnitLevel("player") or 1
  local ready = {}
  for _, e in ipairs(DATA) do
    local rangeMax = tonumber(string.match(e[2], "(%d+)$"))
    if not IsDone(e) and lvl >= CompleteOf(e) and not (rangeMax and lvl > rangeMax) then
      ready[#ready + 1] = e[1]
    end
  end
  return ready, lvl
end

local function NextOpenings(lvl)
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

local function TitanButtonText()
  local ready = WindowEntries()
  return "IDLE: ", string.format("%d ready", #ready)
end

local function TitanTooltipText()
  local ready, lvl = WindowEntries()
  local lines = { string.format("Level %d", lvl) }
  if #ready > 0 then
    lines[#lines + 1] = "In the one-run window now:"
    for _, n in ipairs(ready) do lines[#lines + 1] = "  " .. n end
  else
    lines[#lines + 1] = "Nothing in the one-run window right now."
  end
  local best, names = NextOpenings(lvl)
  if best then
    lines[#lines + 1] = string.format("Next openings at level %d:", best)
    for _, n in ipairs(names) do lines[#lines + 1] = "  " .. n end
  end
  lines[#lines + 1] = " "
  lines[#lines + 1] = "Click: open the IDLE panel"
  return table.concat(lines, "\n")
end

RefreshTitan = function()
  if titanButton and type(TitanPanelButton_UpdateButton) == "function" then
    pcall(TitanPanelButton_UpdateButton, TITAN_ID)
  end
end

local function CreateTitanButton()
  if titanButton then return end
  if type(TitanPanelButton_UpdateButton) ~= "function" then return end
  local ok = pcall(function()
    local f = CreateFrame("Frame", nil, UIParent)
    local btn = CreateFrame("Button", "TitanPanel" .. TITAN_ID .. "Button", f, "TitanPanelComboTemplate")
    btn:SetFrameStrata("FULLSCREEN")
    local ver = nil
    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if getMeta then
      local ok2, v = pcall(getMeta, ADDON, "Version")
      if ok2 and type(v) == "string" and v ~= "" then ver = v end
    end
    -- Icon: our own IdealEye.tga, not the game's LFG-Eye. The
    -- game texture renders on the minimap button but Titan shows
    -- its dotted placeholder for it (Jason's 1.3.0 live test) -
    -- a purpose-drawn file in the addon folder is the known-good
    -- path, same lesson as the seal.
    btn.registry = {
      id = TITAN_ID,
      category = "Information",
      version = ver or "",
      menuText = "Ideal Dungeon Level",
      tooltipTitle = "Ideal Dungeon Level Explorer",
      tooltipTextFunction = TitanTooltipText,
      buttonTextFunction = TitanButtonText,
      icon = "Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealEye",
      iconWidth = 16,
      notes = "One-run dungeon quest levels for WoW Forever. Click opens the panel.",
      controlVariables = {
        ShowIcon = true, ShowLabelText = true,
        ShowColoredText = false, DisplayOnRightSide = true,
      },
      savedVariables = {
        ShowIcon = 1, ShowLabelText = 1, DisplayOnRightSide = false,
      },
    }
    btn:SetScript("OnShow", function(self)
      if type(TitanPanelButton_OnShow) == "function" then
        pcall(TitanPanelButton_OnShow, self)
      end
      RefreshTitan()
    end)
    btn:SetScript("OnClick", function(self, button)
      if button == "LeftButton" then TogglePanel() end
      if type(TitanPanelButton_OnClick) == "function" then
        pcall(TitanPanelButton_OnClick, self, button)
      end
    end)
    titanButton = btn
  end)
  if not ok then titanButton = nil end
end

local btn

local function CreateMinimapButton()
  if btn then return end
  btn = CreateFrame("Button", "IdealDungeonLevelMinimapButton", Minimap)
  btn:SetSize(32, 32)
  btn:SetFrameStrata("MEDIUM")
  btn:SetFrameLevel(8)
  btn:RegisterForClicks("LeftButtonUp")
  btn:RegisterForDrag("LeftButton")

  local icon = btn:CreateTexture(nil, "BACKGROUND")
  icon:SetSize(20, 20)
  icon:SetPoint("CENTER", 0, 0)
  icon:SetTexture("Interface\\AddOns\\IdealDungeonLevelExplorer\\IdealEye")

  local border = btn:CreateTexture(nil, "OVERLAY")
  border:SetSize(54, 54)
  border:SetPoint("TOPLEFT", 0, 0)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local function PlaceButton()
    local angle = IdealDungeonLevelDB.angle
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

  btn:SetScript("OnDragStart", function(self) self.dragging = true end)
  btn:SetScript("OnDragStop", function(self) self.dragging = false end)
  btn:SetScript("OnUpdate", function(self)
    if not self.dragging then return end
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
    IdealDungeonLevelDB.angle = math.deg((math.atan2 or math.atan)(cy - my, cx - mx))
    PlaceButton()
  end)
  btn:SetScript("OnClick", TogglePanel)
  btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Ideal Dungeon Level Explorer", 1, 0.82, 0)
    GameTooltip:AddLine("When to run each dungeon with every quest - and finish them all.", 1, 1, 1, true)
    GameTooltip:AddLine("Click to open. Drag to move the button.", 0.7, 0.7, 0.7, true)
    GameTooltip:AddLine("In the panel: click a dungeon to open it in Dungeon Journal; Shift+click marks it Done.", 0.7, 0.7, 0.7, true)
    GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

  PlaceButton()
  if type(IdealDungeonLevelDB) == "table" and IdealDungeonLevelDB.showMinimap == false then
    btn:Hide()
  end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("PLAYER_LEVEL_UP")
loader:SetScript("OnEvent", function(self, event, arg1)
  if event == "PLAYER_LOGIN" then
    if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
    AnnounceUpdate()
    if IdealDungeonLevelDB.notify == nil then IdealDungeonLevelDB.notify = true end
    CreateMinimapButton()
    CreateTitanButton()
    CatchUpNotifications()
  elseif event == "PLAYER_LEVEL_UP" then
    CheckLevelNotifications(arg1)
    RefreshTitan()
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
  elseif string.find(msg, "notify", 1, true) then
    if type(IdealDungeonLevelDB) ~= "table" then IdealDungeonLevelDB = {} end
    if string.find(msg, "off", 1, true) then
      IdealDungeonLevelDB.notify = false
    elseif string.find(msg, "on", 1, true) then
      IdealDungeonLevelDB.notify = true
    else
      IdealDungeonLevelDB.notify = IdealDungeonLevelDB.notify == false
    end
    NotifyChat("|cff33ff99IDLE:|r level notifications " .. (IdealDungeonLevelDB.notify and "ON" or "OFF"))
  else
    TogglePanel()
  end
end
