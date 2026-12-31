-- Ideal Dungeon Level Explorer — Titan Panel plugin (optional).
-- This file is IDLE's whole Titan surface, in its own file inside
-- the same addon folder (family rule, 2026-12-15: Titan/LDB code
-- lives in its own file, listed in the .toc — it is NOT a
-- load-on-demand companion addon; the addon still shows as one
-- line in the AddOns list). Self-guarded: when Titan Panel is
-- absent this file registers nothing and no code path runs, and
-- every Titan-facing call is pcall-guarded, so a Titan problem
-- can never break IDLE. It reads no game state of its own — the
-- text, tooltip and clicks pull from the core functions the main
-- file publishes on the shared IDLE table, and it publishes its
-- refresh/create hooks back the same way.
--
-- Modelled on Titan's own built-in plugins (TitanGold / TitanBag,
-- Titan Panel Development Team): a Combo-template button whose
-- registry hands Titan function references for the button text
-- and the tooltip; Titan's own handlers own the tooltip display,
-- the right-click menu and bar placement; our OnClick only adds
-- "left-click toggles the panel".

local _, IDLE = ...
IDLE = IDLE or {}

local TITAN_ID = "IdealDungeonLevel"
local titanButton = nil

local function TitanButtonText()
  local ready = IDLE.WindowEntries()
  return "IDLE: ", string.format("%d ready", #ready)
end

local function TitanTooltipText()
  -- No name line here: Titan renders registry.tooltipTitle as the
  -- tooltip's first line itself (TitanTooltip.lua), so a name line
  -- in this text printed it twice (Thaxtin's catch, 2026-12-19).
  -- The information block is the main file's shared builder
  -- (SOP S19: the same information on both buttons, built once).
  local lines = {}
  if IDLE.TooltipInfoLines then
    for _, ln in ipairs(IDLE.TooltipInfoLines()) do lines[#lines + 1] = ln end
  end
  lines[#lines + 1] = " "
  local click = IDLE.TipClick or "|cffb3b3b3"
  lines[#lines + 1] = click .. "Left click: toggle panel|r"
  lines[#lines + 1] = click .. "Right click: Options|r"
  return table.concat(lines, "\n")
end

-- Right-click menu (family brief, HQ 2026-12-19): Titan 9.3.7's menu
-- build looks for registry.menuTextFunction; without one the menu
-- silently never opens. Build with Titan's own helper kit, in order:
-- title (the registry menuText), the open-panel command (the same
-- toggle the left-click calls), then Titan's own AddControlVars for
-- the standard block beneath (separator, the Show toggles, the
-- right-side toggle, Hide) — with a prepare function present Titan
-- calls only the prepare, so the standard options render only when
-- the prepare delegates for them (the extras-with-the-base floor).
local function PrepareTitanMenu()
  local title = "Ideal Dungeon Level Explorer"
  if titanButton and titanButton.registry and titanButton.registry.menuText then
    title = titanButton.registry.menuText
  end
  if type(TitanPanelRightClickMenu_AddTitle) == "function" then
    pcall(TitanPanelRightClickMenu_AddTitle, title)
  end
  -- SOP S17 mirror standard (2026-12-20): the panel's frequent
  -- tick rides beside the open entry here too, through Titan's
  -- own raw-button route (its AddToggleVar only toggles Titan
  -- plugin vars, not the addon's store). The write is the shared
  -- IDLE.FlipNotify - the same flip, panel-tick sync and chat
  -- line the panel tick and the minimap menu write. The minimap
  -- hide never enters a menu; it stays the panel tick alone.
  if type(TitanPanelRightClickMenu_AddButton) == "function" then
    local info = {}
    info.text = "|cffebe6d6Notify on level-up|r"
    info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.notify == false)
    info.func = function() if IDLE.FlipNotify then IDLE.FlipNotify() end end
    pcall(TitanPanelRightClickMenu_AddButton, info)
  end
  -- 1.3.0: the Show bar tick mirrors here too (SOP S17) - the bar
  -- is a readout face like this button, and its hide/unhide rides
  -- every button surface. Same store, same flip (IDLE.FlipBarShow).
  if type(TitanPanelRightClickMenu_AddButton) == "function" then
    local info = {}
    info.text = "|cffebe6d6Show bar|r"
    info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.showBar == false)
    info.func = function() if IDLE.FlipBarShow then IDLE.FlipBarShow() end end
    pcall(TitanPanelRightClickMenu_AddButton, info)
  end
  -- SOP §28: Snap tick mirrors on Titan too; bar menu =
  -- Titan menu entries + Show bar + Snap.
  if type(TitanPanelRightClickMenu_AddButton) == "function" then
    local info = {}
    info.text = "|cffebe6d6Snap to other Ideal bars|r"
    info.checked = not (type(IdealDungeonLevelExplorerDB) == "table" and IdealDungeonLevelExplorerDB.barSnapTick == false)
    info.func = function()
      if type(IdealDungeonLevelExplorerDB) ~= "table" then IdealDungeonLevelExplorerDB = {} end
      IdealDungeonLevelExplorerDB.barSnapTick = IdealDungeonLevelExplorerDB.barSnapTick == false
    end
    pcall(TitanPanelRightClickMenu_AddButton, info)
  end
  if type(TitanPanelRightClickMenu_AddControlVars) == "function" then
    pcall(TitanPanelRightClickMenu_AddControlVars, TITAN_ID)
  end
end

-- Family category (rule filed 2026-12-19, live-proven on IGOLD
-- 0.3.8): every Ideal Titan plugin lives under the custom "Ideal"
-- heading in Titan's plugin menu. Two INDEPENDENT guarded inserts,
-- each insert-only-if-absent, never coupled to one guard (the
-- 0.3.2 pilot failure): the category global, and the display list
-- where it actually lives - a field of Titan's AceLocale table,
-- reached through LibStub, not a bare global.
local function EnsureIdealCategory()
  -- Titan's bar menu pairs its two category lists BY INDEX
  -- (Titan.lua's GeneratorFunction): the locale list supplies
  -- the row label at each index, the category global supplies
  -- the filing key at the same index, and a plugin is filed
  -- where its stored category equals that key. Appending
  -- "Ideal" to both lists only works while the lists stay
  -- aligned - Thaxtin's 2026-12-19 live shot showed IDLE filed
  -- under "Information" with an "Ideal" row present, so on the
  -- live client they do not. This version guarantees the
  -- pairing itself: "Ideal" sits at the SAME index in both
  -- lists, wherever that index has to be.
  local menu
  pcall(function()
    if type(LibStub) ~= "function" and type(LibStub) ~= "table" then return end
    local ace = LibStub("AceLocale-3.0", true)
    if not ace or type(ace.GetLocale) ~= "function" then return end
    local L = ace:GetLocale(_G.TITAN_ID or "Titan", true)
    if type(L) ~= "table" then return end
    if type(L["TITAN_PANEL_MENU_CATEGORIES"]) == "table" then
      menu = L["TITAN_PANEL_MENU_CATEGORIES"]
    end
  end)
  if not menu then return end
  local idx
  for i, c in ipairs(menu) do
    if c == "Ideal" then idx = i break end
  end
  if not idx then
    tinsert(menu, "Ideal")
    idx = #menu
  end
  pcall(function()
    local cats = TITAN_PANEL_BUTTONS_PLUGIN_CATEGORY
    if type(cats) ~= "table" then return end
    if cats[idx] == "Ideal" then return end
    for i = #cats, 1, -1 do
      if cats[i] == "Ideal" then tremove(cats, i) end
    end
    -- Removing an earlier entry shifts the label's index down.
    if cats[idx] ~= "Ideal" and idx > 1 and cats[idx - 1] == "Ideal" then return end
    for j = #cats + 1, idx - 1 do
      cats[j] = menu[j]
    end
    tinsert(cats, idx, "Ideal")
  end)
end
IDLE.EnsureIdealCategory = EnsureIdealCategory

-- Stored-category assurance: Titan files a plugin by the
-- category in its stored plugin record (TitanUtils writes the
-- registry's category there at registration). If anything on
-- the live client left IDLE's record carrying another category,
-- correct the record itself - the family's proven shape for
-- Titan's stored fields (the menuText post-registration write).
-- Runs at every world entry; idempotent and near-free.
local function AssureStoredCategory()
  EnsureIdealCategory()
  pcall(function()
    local info = Titan_G and Titan_G.plugins and Titan_G.plugins.info
    local rec = info and info[TITAN_ID]
    if type(rec) == "table" and rec.category ~= "Ideal" then
      rec.category = "Ideal"
    end
  end)
end
IDLE.AssureStoredCategory = AssureStoredCategory
local categoryGuard = CreateFrame("Frame")
categoryGuard:RegisterEvent("PLAYER_ENTERING_WORLD")
categoryGuard:SetScript("OnEvent", AssureStoredCategory)

function IDLE.RefreshTitan()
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
    local ver = IDLE.AddonVersion()
    -- Icon: our own IdealEye.tga, not the game's LFG-Eye. The
    -- game texture renders on the minimap button but Titan shows
    -- its dotted placeholder for it (Jason's 1.3.0 live test) -
    -- a purpose-drawn file in the addon folder is the known-good
    -- path, same lesson as the seal.
    EnsureIdealCategory()
    btn.registry = {
      id = TITAN_ID,
      category = "Ideal",
      version = ver or "",
      menuText = "Ideal Dungeon Level Explorer",
      menuTextFunction = PrepareTitanMenu,
      tooltipTitle = "|cffffd100IDLE " .. (ver or "") .. "|r",  -- gold header, same as bar/minimap (Thaxtin catch 2026-12-24)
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
      IDLE.RefreshTitan()
    end)
    btn:SetScript("OnClick", function(self, button)
      if button == "LeftButton" and IDLE.TogglePanel then IDLE.TogglePanel() end
      if type(TitanPanelButton_OnClick) == "function" then
        pcall(TitanPanelButton_OnClick, self, button)
      end
    end)
    titanButton = btn
  end)
  if not ok then titanButton = nil end
end
IDLE.CreateTitanButton = CreateTitanButton
