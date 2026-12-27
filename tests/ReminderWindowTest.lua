-- luacheck: ignore 111 112 113 121 122
-- Opens the reminder window on a stand-in client: once with only group members
-- to help, once with upcoming loot as well, and presses its buttons.
-- Run from the addon root: lua tests/ReminderWindowTest.lua

local Region = {}
-- Anything not modelled does nothing, so the test only fails on the addon.
Region.__index = function(_, key)
  if Region[key] then return Region[key] end
  return type(key) == "string" and key:match("^[A-Z]") and function() end or nil
end
function Region:Show() self.shown = true end
function Region:Hide() self.shown = false end
function Region:SetShown(shown) self.shown = shown end
function Region:IsShown() return self.shown end
function Region:SetText(text) self.text = text end
function Region:SetPoint(...) self.point = { ... } end
function Region:SetHeight(height) self.height = height end
function Region:GetWidth() return 560 end
function Region:GetStringHeight() return 30 end
function Region:SetScript(script, handler) self.scripts[script] = handler end
local function newRegion() return setmetatable({ shown = true, scripts = {} }, Region) end
function Region:CreateFontString() return newRegion() end
function Region:CreateTexture() return newRegion() end

local window, onEvent
function CreateFrame(_, name)
  local frame = newRegion()
  if name == "LootWishlistDungeonReminder" then window = frame end
  if not name then
    frame.SetScript = function(self, script, handler)
      self.scripts[script] = handler
      if script == "OnEvent" then onEvent = handler end
    end
  end
  return frame
end

local buttons = {}
LuckyUI = {
  C = setmetatable({}, { __index = function() return { 1, 1, 1 } end }), WC = {},
  CreateButton = function(_, text)
    buttons[text] = newRegion()
    return buttons[text]
  end,
  EnableAutoHide = function() end,
}
LuckyIcon = function(name) return name end
UIParent, GameTooltip = newRegion(), newRegion()
unpack = table.unpack
wipe = function(t) for key in pairs(t) do t[key] = nil end end
C_Timer = { After = function() end }

-- In a dungeon with a mage from another realm and a druid from this one.
local MAGE, DRUID = 62, 102
IsInInstance = function() return true, "party" end
GetInstanceInfo = function() return "The Deadmines", "party", 23, nil, nil, nil, nil, 36 end
C_Map = { GetBestMapForUnit = function() return 291 end }
EJ_GetInstanceForMap = function() return 63 end
EJ_SelectInstance = function() end
EJ_GetInstanceInfo = function() return "The Deadmines", nil, nil, "art" end
EJ_GetEncounterInfoByIndex = function(index) if index == 1 then return "Glubtok", nil, 89 end end
IsInRaid = function() return false end
IsInGroup = function() return true end
GetNumGroupMembers = function() return 3 end
UnitIsPlayer = function() return true end
UnitIsUnit = function() return false end
UnitName = function(unit)
  if unit == "party1" then return "Anna", "Silvermoon" end
  return "Zed", nil
end
UnitClass = function(unit) return nil, unit == "party1" and "MAGE" or "DRUID" end
C_SpecializationInfo = {
  GetSpecialization = function() return 1 end,
  GetSpecializationInfo = function() return DRUID, "Balance", nil, "icon" end,
}
GetNumSpecializations = function() return 1 end
GetSpecializationInfoByID = function(id)
  if id == MAGE then return id, "Arcane", nil, nil, nil, "MAGE" end
  return id, "Balance", nil, nil, nil, "DRUID"
end

dofile("../LuckyUtils/LuckyStrings.lua")
LootWishlist = {}
dofile("src/LootWishlist_Strings.lua")
dofile("src/LootWishlist_Constants.lua")
dofile("src/LootWishlist_ReminderPlanner.lua")
local sent
LootWishlist.Alerts = {
  SendChatLine = function(line) sent = line end,
  SendGroupMessage = function(message) sent = "group: " .. message end,
}
dofile("src/LootWishlist_Reminders.lua")
local Reminders, Planner = LootWishlist.Reminders, LootWishlist.ReminderPlanner

LootWishlist.GetTracked = function()
  return { { id = 1, name = "Staff", boss = "Glubtok", dungeon = "The Deadmines", instanceID = 63,
             encounterID = 89, specs = { MAGE } } }
end
-- What a boss row says is the planner's own business and tested there.
local rows = {}
Planner.BuildBossRows = function() return rows end

Reminders:Init({})
onEvent(nil, "PLAYER_ENTERING_WORLD")
assert(window and window.shown, "someone who could use your wishlist brings the window up")
local whisper, party, dismiss = buttons.Whisper, buttons.Party, buttons.Dismiss
assert(whisper.shown and party.shown, "with a way to ask them")
assert(whisper.point[4] == -120 and party.point[4] == 0 and dismiss.point[4] == 120, "side by side")
assert(window.height == 80, "sized to the text")
whisper.scripts.OnClick(whisper)
assert(sent:find("^/w Anna%-Silvermoon "), "a whisper reaches another realm, got " .. sent)
assert(not sent:find("Hey Anna-", 1, true), "but greets them by name alone")
assert(not window.shown, "and the window is done")

-- Upcoming loot and nobody to help: Dismiss is on its own in the middle.
IsInGroup = function() return false end
LootWishlist.BonusRollOdds = { HasWon = function() return false end }
LootWishlist.BonusRoll = { IsFlagged = function() return false end }
rows = { { boss = "Glubtok", encounterID = 89, items = { { id = 1, needsSwitch = true } }, switchTo = "Arcane" } }
Reminders:ResetDebounce()
assert(window.shown, "upcoming loot brings the window up")
assert(not whisper.shown and not party.shown, "with nobody to ask")
assert(dismiss.point[4] == 0, "and Dismiss in the middle")

-- Both at once.
IsInGroup = function() return true end
Reminders:ResetDebounce()
assert(whisper.shown and dismiss.point[4] == 120, "help and loot share the window")
party.scripts.OnClick(party)
assert(sent:find("group: ", 1, true) == 1, "the group can be asked at once")

print("ReminderWindowTest: all checks passed")
