## [1.22.4] - 2026-12-27

### Fixed
- **Chat error at login** The Great Vault feature no longer tries to listen for an event the game does not have.
- **Loot alerts from chat** Drops seen only in the loot chat are noticed again. The game changed how item links are written in patch 11.1.5 and the addon had stopped recognising them.
- **Hidden loot messages** Loot chat the game hides from addons in raids and keys is skipped instead of causing an error.
- **Raid bonus roll reminder** Now appears after a boss dies when you have an item from it marked for a bonus roll. It compared two different sets of boss numbers, so it never showed.
- **Dungeon bonus roll reminder** Works for dungeons whose Adventure Guide name differs from the name of the place itself.
- **Bonus roll settings** Turning off the bonus roll reminders, their sound or the odds now stays off. They switched themselves back on at every login, so turn them off once more if you did not want them.
- **Remove button on loot alerts** Now also works when the item dropped at a difficulty you were not tracking it at.
- **"Any spec" label** Wishlist items every one of your specs can use are marked "Any spec" again instead of listing the specs.
- **Warbound drops** No longer raise a loot alert on game clients in languages other than English.
- **Summary in combat** With hiding in combat switched on, the summary now goes as soon as a fight starts.
- **Tier token odds** A window you opened yourself stays open when somebody joins the raid.
- **Boss order** Raid bosses the Adventure Guide does not list keep a steady order instead of moving around.
- **Hidden wishlist window** No longer redraws itself in the background while closed.
- **Whispering from the dungeon reminder** The Whisper button now reaches group members from other realms, instead of failing or reaching someone with the same name on yours.
- **Blizzard's old functions** No longer relies on game functions Blizzard has retired, so whisper and party buttons, spec reminders and bonus roll odds work for players who have the old-addon fallbacks switched off, and will keep working when Blizzard removes them.

## [1.22.3] - 2026-12-02

### Improved
- **Patch 12.1.7** Updated for the new game patch, so the addon loads without being flagged out of date.

## [1.22.2] - 2026-11-01

### Improved
- **Smoother looting** Picking up loot no longer reads every bag slot in full to look for wishlist items, so busy dungeon and raid looting stays smooth.
- **Item tooltips** Hovering an item that is not on your wishlist no longer costs the addon anything beyond a quick check.

## [1.22.1] - 2026-10-26

### Added
- **Wago Addons** Lucky's Loot Wishlist is now published on Wago Addons too, so you can install and update it with the Wago app.

## [1.22.0] - 2026-10-25

### Improved
- **Prevent accidental bonus rolls** An unwanted Bonus Roll popup can now be hidden instead of passed. Chat leaves a link that brings the roll back until its timer runs out, so a setting you have not got right yet can no longer cost you a roll. Characters set to pass now hide instead. (Thanks for the suggestion knuppan)

## [1.21.7] - 2026-10-14

### Fixed
- Opening the wishlist no longer throws a stream of errors on patch 12.x, and item rows show their quality color again.

## [1.21.6] - 2026-10-13

### Improved
- **Patch 12.1.5** Updated for the new game patch, so the addon loads without being flagged out of date.

## [1.21.5] - 2026-10-08

### Added
- **Show the Upcoming loot window** A setting under Spec reminders that stops the Upcoming loot window opening when you enter a raid or dungeon, or after a raid boss kill. (Thanks for the suggestion Bearicaide)

### Fixed
- The NEW badges and What's New page in the settings panel no longer flag settings from many versions ago.

## [1.21.4] - 2026-10-07

### Added
- **More from Lucky Phil** The row at the bottom of the What's New page now includes Lucky's Actionbars and Lucky's Loadouts, with a CurseForge link for each.

## [1.21.3] - 2026-10-05

### Fixed
- Fixed an error with the settings panel.
- `/wishlist remove` finds the items on your wishlist again.

## [1.21.2] - 2026-09-24

### Fixed
- Clicking the minimap button after closing the wishlist window with Escape now opens it on the first click.

## [1.21.1] - 2026-09-22

### Fixed
- Looting or moving items in your bags no longer causes a brief stutter when your wishlist is long.

## [1.21.0] - 2026-09-18

### Added
- **Bonus roll marker** Items you have marked for a bonus roll carry a dice icon in the Upcoming loot window, so the odds on each boss line read against the drops you actually mean to spend a charge on.
- **Won from a bonus roll** An item a bonus roll has already handed you says so under its name in the Loot Browser, because a second roll on the same boss will never give it to you again.
- **Roll History** The dice icon on the Loot Browser turns it into a record of the bonus rolls you made before installing. Tick anything a roll already gave you and count the charges you spent, and the odds read right from your first run.
- **Folding headings in the Loot Browser** Click a raid, dungeon, boss or slot heading to fold its loot away, the same as the wishlist window. A folded heading stays folded next time you open the browser, and a search or slot filter shows every match regardless.

### Fixed
- Picking All for a class in the Loot Browser's Class and Spec filter no longer lists armour and weapons that class cannot use. (Thanks for the report Tuulani)
- The Upcoming loot window no longer counts an expired raid lockout as this week's kills, so zoning in offers the first boss rather than the last one you had left.
