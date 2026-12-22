-- Checks the one path every "whisper" and "party" button sends through, using
-- the chat functions the live client has rather than the old ChatEdit_* names.
-- luacheck: ignore 121

LootWishlist = {}
LE_PARTY_CATEGORY_INSTANCE = 2

local sent, shown = {}, false
local box = {
    IsShown = function() return shown end,
    Hide = function() shown = false end,
    SetText = function(self, text) self.text = text end,
    SendText = function(self) sent[#sent + 1] = self.text end,
}
ChatFrameUtil = {
    ChooseBoxForSend = function() return box end,
    ActivateChat = function() shown = true end,
}
local instanceGroup, raid, group = false, false, false
function IsInGroup(category)
    if category == LE_PARTY_CATEGORY_INSTANCE then return instanceGroup end
    return group
end
function IsInRaid() return raid end

dofile("../LuckyUtils/LuckyStrings.lua")
dofile("src/LootWishlist_Strings.lua")
dofile("src/LootWishlist_Alerts.lua")
local Alerts = LootWishlist.Alerts

local passed = 0
local function check(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
    end
    passed = passed + 1
end

Alerts.SendChatLine("/w Someone hello")
check(sent[1], "/w Someone hello", "the line is sent as typed")
check(box.text, "", "the box is emptied afterwards")
check(shown, false, "a box that was closed is closed again")

shown = true
Alerts.SendChatLine("/s hi")
check(shown, true, "a box the player had open stays open")

group = true
Alerts.SendGroupMessage("hi")
check(sent[3], "/p hi", "party")
raid = true
Alerts.SendGroupMessage("hi")
check(sent[4], "/raid hi", "raid")
instanceGroup = true
Alerts.SendGroupMessage("hi")
check(sent[5], "/i hi", "instance group wins")

box = nil
Alerts.SendChatLine("/s nobody listens")
check(#sent, 5, "no box to send from is not an error")

print(string.format("ChatLineTest: %d checks passed", passed))
