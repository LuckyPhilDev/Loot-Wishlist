-- luacheck: ignore 121

LootWishlist = {}
LuckyUI = { C = {}, WC = {}, DOT = "\194\183" }
LuckyLog = { New = function() return function() end end }

-- Fake links encode their ilvl as "item:<id>:<ilvl>[:bonus...]"
C_Item = {
    GetDetailedItemLevelInfo = function(link)
        return tonumber(link:match("^item:%d+:(%d+)"))
    end,
}

-- The real track model, so the gate and the wishlist agree on what a track is
dofile("../LuckyUtils/LuckyStrings.lua")
dofile("src/LootWishlist_Strings.lua")
dofile("src/LootWishlist_Constants.lua")
dofile("src/LootWishlist_UI.lua")
dofile("src/LootWishlist_Alerts.lua")

local meets = LootWishlist.Alerts.DropMeetsWishlistTrack
local passed = 0

local function check(actual, expected, label)
    if actual ~= expected then
        error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
    end
    passed = passed + 1
end

local tracked
function LootWishlist.GetTracked() return tracked end

-- Tracked at Myth only: a Champion-track copy offers no removal
tracked = { ["100@16"] = { id = 100, link = "item:100:318" } }
check(meets(100, "item:100:292"), false, "lower track drop")
check(meets(100, "item:100:318"), true, "matching track drop")
check(meets(100, "item:100:330"), true, "higher track drop")

-- Tracked at Champion and Myth: a Champion copy satisfies the Champion entry
tracked = {
    ["100@14"] = { id = 100, link = "item:100:292" },
    ["100@16"] = { id = 100, link = "item:100:318" },
}
check(meets(100, "item:100:292"), true, "drop meets lowest of two entries")

-- Unknowable ilvls stay highlight-only: actions need a confirmed track match
tracked = { ["100@16"] = { id = 100, link = "item:100:318" } }
check(meets(100, "item:100"), false, "malformed drop link parses to no ilvl")
check(meets(100, nil), false, "no drop link")
tracked = { ["100@16"] = { id = 100 } }
check(meets(100, "item:100:292"), false, "entry without link")
tracked = {}
check(meets(100, "item:100:292"), false, "item not in tracked table")

-- A test drop uses the tracked entry's own link, so it clears its own gate
local entryLink = LootWishlist.Alerts.TrackedEntryLink

tracked = {
    ["100@14"] = { id = 100, link = "item:100:292" },
    ["100@16"] = { id = 100, link = "item:100:318" },
}
check(entryLink(100), "item:100:318", "highest tracked copy wins")
check(meets(100, entryLink(100)), true, "test drop clears the track gate")
check(entryLink(999), nil, "untracked item has no entry link")
tracked = { ["100@16"] = { id = 100 } }
check(entryLink(100), nil, "entry without a link")

-- A simulated item level stands in for the dropped copy's own
tracked = { ["100@16"] = { id = 100, link = "item:100:318" } }
check(meets(100, "item:100:292", 330), true, "simulated level clears the gate")
check(meets(100, "item:100:318", 200), false, "simulated level below the track")

-- The vault and bonus rolls hand out ranks well up a track: an entry recorded
-- from a Myth 9/6 copy must still accept the Myth 1/6 the boss drops
tracked = { ["200@16"] = { id = 200, isRaid = true, difficultyID = 16, link = "item:200:344" } }
check(meets(200, "item:200:318"), true, "boss Myth copy clears a vault-recorded entry")
check(meets(200, "item:200:344"), true, "the vault copy itself still clears it")
check(meets(200, "item:200:305"), false, "a Hero copy is still withheld")

-- A lower-track drop says so, rather than highlighting the item and going quiet
local shortfall = LootWishlist.Alerts.TrackShortfallText
local C = LootWishlist.Const

tracked = { ["200@16"] = { id = 200, isRaid = true, difficultyID = 16, link = "item:200:344" } }
check(shortfall(200, "item:200:305"), C.ALERT_TEXT_LOWER_TRACK:format("Myth"), "lower track names the track you want")
check(shortfall(200, "item:200:318"), nil, "a drop that clears the gate says nothing")
check(shortfall(200, "item:200:305", 344), nil, "a simulated level that clears it says nothing")

tracked = { ["200@16"] = { id = 200, link = "item:200:344" } }
check(shortfall(200, "item:200:305"), C.ALERT_TEXT_LOWER_TRACK_UNNAMED, "entry with no difficulty leaves the track unnamed")

-- A raid difficulty names a track on its own, so a linkless entry still explains
tracked = { ["200@16"] = { id = 200, isRaid = true, difficultyID = 16 } }
check(shortfall(200, "item:200:305"), C.ALERT_TEXT_LOWER_TRACK:format("Myth"), "raid entry needs no link to name its track")
check(meets(200, "item:200:318"), true, "and it clears the gate with no link recorded")

tracked = { ["200"] = { id = 200 } }
check(shortfall(200, "item:200:305"), nil, "an entry with nothing to compare explains nothing")

-- The vault star reads the same gate, wanting the track rather than a sentence
local short = LootWishlist.Alerts.TrackShortfall

tracked = { ["200@16"] = { id = 200, isRaid = true, difficultyID = 16, link = "item:200:344" } }
local isShort, key = short(200, "item:200:305")
check(isShort, true, "a Hero reward falls short of a Myth wish")
check(key, "Myth", "and names the track the wish is at")
check(short(200, "item:200:318"), false, "a Myth reward falls short of nothing")
check(short(200, nil), false, "a reward with no link is no shortfall")

-- A Great Vault reward is not cached when it is first drawn, so its item level
-- reads as nil. The track bonus in the link answers anyway, and answers on
-- rank 1, so a Hero copy upgraded past Myth rank 1 is still the lower track.
-- Fake links put the item level first and the bonus IDs after it; 0 stands in
-- for an item level the client cannot yet supply.
local HERO, MYTH = ":12841", ":12849"

tracked = { ["200@16"] = { id = 200, isRaid = true, difficultyID = 16, link = "item:200:344" } }
isShort, key = short(200, "item:200:0" .. HERO)
check(isShort, true, "an uncached Hero reward still reads as the lower track")
check(key, "Myth", "and still names the track the wish is at")
check(short(200, "item:200:0" .. MYTH), false, "an uncached Myth reward clears the wish")
check(short(200, "item:200:320" .. HERO), true, "a Hero copy above Myth rank 1 is still Hero")
check(meets(200, "item:200:320" .. HERO), false, "and it clears no Myth entry")
check(meets(200, "item:200:0" .. MYTH), true, "while an uncached Myth reward does")

-- Tracks with no season item level keep comparing against the recorded copy
tracked = { ["200@14"] = { id = 200, isRaid = true, difficultyID = 14, link = "item:200:292" } }
check(meets(200, "item:200:292"), true, "Champion entry meets its recorded level")
check(meets(200, "item:200:278"), false, "below a Champion entry's recorded level")

-- Track words come from the Loot Browser's picker, so no second vocabulary
local resolve = LootWishlist.Alerts.ResolveSimulatedIlvl
check(resolve("myth"), 318, "track word, any case")
check(resolve("305"), 305, "bare item level")
check(resolve("Veteran"), nil, "track carrying no season item level")
check(resolve("Teammate"), nil, "a looter name is not a track")

-- Only a real track argument is taken off the end of a test command
local strip = LootWishlist.Alerts.StripTrackArg
local rest, ilvl = strip("100 myth")
check(rest .. "/" .. tostring(ilvl), "100/318", "track stripped off the item")
rest, ilvl = strip("100 Teammate")
check(rest .. "/" .. tostring(ilvl), "100 Teammate/nil", "looter name left alone")
rest, ilvl = strip("|Hitem:100|h[Big Sword]|h")
check(rest .. "/" .. tostring(ilvl), "|Hitem:100|h[Big Sword]|h/nil", "link with spaces left alone")

-- Remove on the alert: the difficulty the drop came from, or what the drop covers
-- when that difficulty was never tracked, so the button always does something
function LootWishlist.RemoveTrackedItem(keyOrID, difficultyID)
    local removed = false
    for key, entry in pairs(tracked) do
        if key == keyOrID or (entry.id == keyOrID and entry.difficultyID == difficultyID) then
            tracked[key], removed = nil, true
        end
    end
    return removed
end
local removeLooted = LootWishlist.Alerts.RemoveLooted

tracked = {
    ["100@14"] = { id = 100, difficultyID = 14, link = "item:100:292" },
    ["100@16"] = { id = 100, difficultyID = 16, link = "item:100:318" },
}
removeLooted(100, "item:100:305", 15)
check(tracked["100@14"], nil, "the entry the drop covers goes")
check(tracked["100@16"] ~= nil, true, "the higher track is still wanted")
removeLooted(100, "item:100:318", 16)
check(next(tracked), nil, "a matching difficulty goes as before")

-- Warbound drops are recognised by the client's own words, whatever its language
ITEM_ACCOUNTBOUND = "Li\195\169 au bataillon"
ITEM_ACCOUNTBOUND_UNTIL_EQUIP = "Li\195\169 au bataillon jusqu'\195\160 ce qu'il soit \195\169quip\195\169"
local tooltipLine
C_TooltipInfo = { GetHyperlink = function() return { lines = { { leftText = "Trinket" }, { leftText = tooltipLine } } } end }
tooltipLine = ITEM_ACCOUNTBOUND_UNTIL_EQUIP
check(LootWishlist.Alerts.IsWarbound("item:100:318"), true, "a warbound drop on a French client")
tooltipLine = "Li\195\169 quand ramass\195\169"
check(LootWishlist.Alerts.IsWarbound("item:100:318"), false, "an ordinary drop on a French client")

print(string.format("AlertTrackTest: %d checks passed", passed))
