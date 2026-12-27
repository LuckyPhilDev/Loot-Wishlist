-- luacheck: ignore 111 121
-- The raid reminder has to match the boss that died, which the game names by a different ID than
-- the journal does, and switching reminders, their sound or the odds off has to last past a login.
-- Run from the addon root: lua tests/BonusRollReminderTest.lua

LootWishlist = {}
LootWishlistDB = {}
LootWishlistCharDB = {}
LuckyLog = { New = function() return function() end end }
SlashCmdList = {}
function debugprofilestop() return 0 end
C_Timer = { After = function(_, fn) fn() end }
C_CurrencyInfo = { GetCurrencyInfo = function() return { quantity = 5 } end }
C_ChallengeMode = {
  GetChallengeCompletionInfo = function() return { level = 12 } end,
}

-- Journal boss 2733 dies as encounter 3001. Journal boss 3001 is somebody else.
local JOURNAL = { [2733] = { "Averzian", 3001 }, [3001] = { "Somebody Else", 1500 } }
function EJ_GetEncounterInfo(id)
  local boss = JOURNAL[id]
  if boss then return boss[1], "", id, 1, "", 1307, boss[2], 2900 end
end
-- Instance map 2900 is journal instance 1307.
function GetInstanceInfo() return "Mapname", "party", 8, "Mythic Keystone", 5, 0, false, 2900 end
function LootWishlist.GetCurrentEJInstanceID() return 1307 end

local handlers = {}
function CreateFrame()
  return {
    RegisterEvent = function() end,
    SetScript = function(_, script, fn) if script == "OnEvent" then handlers[#handlers + 1] = fn end end,
  }
end

dofile("../LuckyUtils/LuckyStrings.lua")
dofile("src/LootWishlist_Strings.lua")
dofile("src/LootWishlist_Constants.lua")
dofile("src/LootWishlist_Core.lua")
dofile("src/LootWishlist_BonusRoll.lua")
local realPrint = print
local fireCore, fire = handlers[1], handlers[2]
fireCore(nil, "ADDON_LOADED", "LootWishlist")

local BR = LootWishlist.BonusRoll
local shown
function BR.ShowReminder(opts) shown = opts end

local passed, failed = 0, 0
local function check(ok, message)
  if ok then passed = passed + 1 return end
  failed = failed + 1
  realPrint("FAIL: " .. message)
end

fire(nil, "PLAYER_LOGIN")
LootWishlist.AddTrackedItemQuiet(1, "Averzian", "Raid", true, nil, 2733, 1307, 16, "Mythic")
LootWishlist.AddTrackedItemQuiet(2, "Somebody Else", "Raid", true, nil, 3001, 1307, 16, "Mythic")
LootWishlist.AddTrackedItemQuiet(3, nil, "Journal Name", false, nil, nil, 1307, 8, "Mythic+")
for id = 1, 3 do LootWishlistCharDB.bonusRollItems[id] = true end

fire(nil, "ENCOUNTER_END", 3001, "Averzian", 16, 20, 1)
check(shown and #shown.items == 1 and shown.items[1].id == 1, "the boss that died is matched, not another with its number")
check(shown and shown.subtitle:find("Averzian", 1, true), "the reminder names the boss that died")

shown = nil
fire(nil, "CHALLENGE_MODE_COMPLETED")
check(shown and #shown.items == 1 and shown.items[1].id == 3, "a dungeon the journal names differently is still matched")

for _, key in ipairs({ "enableBonusRollReminders", "bonusRollSound", "bonusRollOdds" }) do
  LootWishlistDB.settings[key] = false
  fire(nil, "PLAYER_LOGIN")
  check(LootWishlistDB.settings[key] == false, key .. " stays off after a login")
  check(LootWishlist.GetSettings()[key] == false, key .. " reads as off")
end
shown = nil
fire(nil, "ENCOUNTER_END", 3001, "Averzian", 16, 20, 1)
check(shown == nil, "no reminder once they are switched off")

realPrint(("BonusRollReminderTest: %d passed, %d failed"):format(passed, failed))
if failed > 0 then os.exit(1) end
