local _, ns = ...

-- Every line of text players see, in one place for reviewing and translating. Code uses the names on the left
-- (L.OPT_SELL_PRICE); a name with no text here shows as itself, with an error, so a typo is easy to spot.
--
-- This is British English. It's registered as enUS because the game has no English locale but enUS (British clients
-- report enUS too) and AceLocale treats enGB as enUS. A translation goes in a file of its own, loaded after this one
-- in the TOC, that starts:
--   local L = LibStub("AceLocale-3.0"):NewLocale("CleanTooltips", "deDE")
--   if not L then return end
-- and sets the lines it translates; anything it leaves out stays in English.
--
-- Placeholders: %s is text (a name, a number copied from the game's line). Keep them, in the same order. %% is a
-- percent sign.
--
-- Names of things in the addon players see or click (options, pages, commands) go in braces, {like this}: they're
-- shown in a colour of their own.

local L = LibStub("AceLocale-3.0"):NewLocale("CleanTooltips", "enUS", true)

-- Shortened Use and Equip lines (Condense.lua). Each %s is a number copied from the game's line,
-- in the order the game's line has them. The game's own "Use:" or "Equip:" goes in front. Durations copied from the
-- game's line read "30s" for seconds (the addon turns "30 sec" into "30s"); minutes and hours stay as written.
L["SHORT_FOOD"] = "Heal +%s over %ss"
L["SHORT_DRINK"] = "Mana +%s over %ss"
L["SHORT_FOOD_DRINK"] = "Heal +%s, Mana +%s over %ss"
L["SHORT_POTION"] = "Heal +%s to %s"
L["SHORT_MANA_POTION"] = "Mana +%s to %s"
L["SHORT_BANDAGE"] = "Heal +%s over %ss"
-- Food with Well Fed: heal, seconds, then the buff's amount and stat ("3", "Stamina"), then the XP bonus.
L["SHORT_FOOD_WELL_FED_XP"] = "Heal +%s over %ss, Well Fed: +%s %s, +%s%% Kill XP" -- XP from kills only
L["SHORT_FOOD_WELL_FED"] = "Heal +%s over %ss, Well Fed: +%s %s"
-- Holiday food: the percentage of your health or mana each second, then for how many seconds.
L["SHORT_FOOD_PERCENT"] = "Heal +%s%% per second for %ss"
L["SHORT_DRINK_PERCENT"] = "Mana +%s%% per second for %ss"
L["SHORT_FOOD_DRINK_PERCENT"] = "Heal +%s%%, Mana +%s%% per second for %ss"
-- The last %s is the stats, as the game wrote them ("Stamina and Spirit"); it gives no amounts.
L["SHORT_FOOD_PERCENT_WELL_FED"] = "Heal +%s%% per second for %ss, Well Fed: %s"
L["SHORT_HEAL"] = "Heal +%s"
L["SHORT_HEAL_TARGET"] = "Heal target +%s to %s"
L["SHORT_MANA_HEAL"] = "Mana +%s to %s, Heal +%s to %s"
-- A dark rune: the mana it gives, then the life it takes.
L["SHORT_MANA_FOR_LIFE"] = "Mana +%s to %s, costs %s to %s life"
L["SHORT_ENERGY"] = "+%s Energy"
-- Mana from a proc or a chance of an effect. Potions, food and drink have "Mana +", to match their "Heal +".
L["SHORT_MANA"] = "+%s Mana"
L["SHORT_MANA_RANGE"] = "+%s to %s Mana"
L["SHORT_RAGE"] = "+%s Rage"
-- Elixirs and buff potions: amount, stat, and the duration as the game wrote it ("1 hour").
L["SHORT_BUFF"] = "+%s %s for %s"
-- A fishing lure: the skill, then the duration as the game wrote it ("10 min").
L["SHORT_LURE"] = "Lure: +%s Fishing for %s"
-- A recipe or pattern: what it teaches, as the game wrote it ("Crocolisk Gumbo").
L["SHORT_RECIPE"] = "Learn %s"
-- An enchanting formula: the item with its article ("a two-handed weapon"), then what it gains ("+5 Spirit").
L["SHORT_FORMULA"] = "Learn to enchant %s with %s"
-- Any other recipe: what it teaches with its verb, as the game wrote it ("transmute Iron into Gold").
L["SHORT_LEARN_TO"] = "Learn to %s"
-- Bombs: the damage, the school, then the radius as the game wrote it ("a 5 yard radius").
L["SHORT_BOMB"] = "%s to %s %s damage in %s"
-- The same with a stun: its seconds come before the radius.
L["SHORT_BOMB_STUN"] = "%s to %s %s damage and a %ss stun in %s"
-- Cure kits: what's cured, as the game wrote it ("poisons"), and up to which level.
L["SHORT_CURE"] = "Cure %s up to level %s"
-- Armour kits: the slots as the game wrote them, the stat's value and name, the armour, then the item level.
L["SHORT_ENCHANT"] = "Enchant %s: +%s %s, +%s Armor"
L["SHORT_ENCHANT_LEVEL"] = "Enchant %s: +%s %s, +%s Armor (ilvl %s+)"
-- Poisons: minutes, charges, chance, then the effect.
L["SHORT_POISON_DAMAGE"] = "Poison %s min, %s charges: %s%% chance of %s to %s %s damage"
L["SHORT_POISON_SLOW"] = "Poison %s min: %s%% chance to slow the target by %s%% for %ss"
L["SHORT_POISON_CAST"] = "Poison %s min, %s charges: %s%% chance to slow the target's casting by %s%% for %ss"
-- Damage over time: ... the damage, school, seconds, then how many times it stacks.
L["SHORT_POISON_DOT"] = "Poison %s min, %s charges: %s%% chance of %s %s damage over %ss, stacking up to %s times"
-- Less healing on the target: ... the amount, seconds, then how many times it stacks.
L["SHORT_POISON_HEALING"] = "Poison %s min, %s charges: %s%% chance to reduce healing on the target by %s for %ss, stacking up to %s times"
-- %s the place, as the game wrote it. The cooldown is left off.
L["SHORT_HEARTHSTONE"] = "Returns you to %s"
L["SHORT_ATTACK_POWER"] = "+%s Attack Power"
L["SHORT_RANGED_ATTACK_POWER"] = "+%s Ranged Attack Power"
-- The second %s is the creature type, as the game wrote it (Beasts, Undead).
L["SHORT_ATTACK_POWER_AGAINST"] = "+%s Attack Power vs %s"
-- Druid forms only.
L["SHORT_FERAL_ATTACK_POWER"] = "+%s Feral Attack Power"
L["SHORT_HEALING"] = "+%s Healing"
L["SHORT_HEALING_DAMAGE"] = "+%s Healing, +%s Spell Damage"
-- Spell damage and healing by one amount, damage first as the game writes it ("damage and healing ... by up to 5").
L["SHORT_DAMAGE_HEALING"] = "+%s Spell Damage, +%s Healing"
L["SHORT_SPELL_DAMAGE"] = "+%s Spell Damage"
-- The second %s is the school, as the game wrote it (Fire, Shadow).
L["SHORT_SCHOOL_DAMAGE"] = "+%s %s Damage"
-- The second %s is the creature type, as the game wrote it.
L["SHORT_SPELL_DAMAGE_AGAINST"] = "+%s Spell Damage vs %s"
L["SHORT_HIT"] = "+%s%% Hit"
L["SHORT_SPELL_HIT"] = "+%s%% Spell Hit"
-- The second %s is the school, as the game wrote it.
L["SHORT_SCHOOL_HIT"] = "+%s%% %s Hit"
L["SHORT_RANGED_HIT"] = "+%s%% Ranged Hit"
L["SHORT_CRIT"] = "+%s%% Crit"
L["SHORT_MELEE_CRIT"] = "+%s%% Melee Crit"
L["SHORT_RANGED_CRIT"] = "+%s%% Ranged Crit"
L["SHORT_SPELL_CRIT"] = "+%s%% Spell Crit"
L["SHORT_CRIT_DAMAGE"] = "+%s%% Crit Damage"
L["SHORT_SPELL_CRIT_DAMAGE"] = "+%s%% Spell Crit Damage"
L["SHORT_MP5"] = "+%s Mana per 5s"
L["SHORT_HP5"] = "+%s Health per 5s"
L["SHORT_CASTING_REGEN"] = "%s%% of Mana Regen continues while casting"
L["SHORT_DEFENSE"] = "+%s Defense" -- the game's own name for the stat
L["SHORT_DODGE"] = "+%s%% Dodge"
L["SHORT_PARRY"] = "+%s%% Parry"
L["SHORT_PARRY_DOWN"] = "-%s%% Parry"
L["SHORT_BLOCK"] = "+%s%% Block"
-- Chance to block, then the percentage more each block stops.
L["SHORT_BLOCK_AND_AMOUNT"] = "+%s%% Block, +%s%% Block Amount"
L["SHORT_BLOCK_VALUE"] = "+%s Block Value"
L["SHORT_THREAT"] = "+%s%% Threat"
L["SHORT_THREAT_DOWN"] = "-%s%% Threat"
L["SHORT_RANGED_ATTACK_SPEED"] = "+%s%% Ranged Attack Speed"
L["SHORT_MOUNT_SPEED"] = "+%s%% Mount Speed"
L["SHORT_MOVE_SPEED"] = "+%s%% Movement Speed"
L["SHORT_RUN_SPEED"] = "+%s%% Run Speed"
-- The second %s is the effect, as the game wrote it (Fear, Sleep, Disorient).
L["SHORT_EFFECT_RESIST"] = "+%s%% %s Resist"
-- Damage dealt to whoever hits you. The second %s is the school, as the game wrote it (Arcane, Physical).
L["SHORT_THORNS"] = "%s %s damage to attackers when struck"
-- A chance of an effect, written like the game's own "Chance on hit:". The chance as the game wrote it ("Chance", "5%
-- chance"), what sets it off ("melee attack"), then the effect's own short form.
L["SHORT_CHANCE_ON"] = "%s on %s: %s"
-- The same with "when" ("struck in melee", "your harmful spells land").
L["SHORT_CHANCE_WHEN"] = "%s when %s: %s"
-- The effect has no short form, so it follows as the game wrote it ("to remove a Snare effect from yourself").
L["SHORT_CHANCE_WHEN_LONG"] = "%s when %s %s"
-- A druid set's three chances: the mana, the energy, its seconds, then the rage.
L["SHORT_CHANCE_BY_FORM"] = "Chance on spellcast: +%s Mana, on melee attack: +%s Energy over %ss, when struck by a melee attack: +%s Rage"
-- Less mana for some spells: the amount, then the spells as the game wrote them ("Flame Shock and Lightning Bolt").
L["SHORT_MANA_COST"] = "-%s Mana Cost for %s"
-- The same as a percentage ("Purify and Cleanse").
L["SHORT_MANA_COST_PERCENT"] = "-%s%% Mana Cost for %s"
L["SHORT_ENERGY_COST"] = "-%s Energy Cost for %s"
L["SHORT_RAGE_COST"] = "-%s Rage Cost for %s"
-- One spell or ability, or a few: the amount with its unit ("1s", "50%"), then the name (Gouge).
L["SHORT_COOLDOWN"] = "-%s Cooldown for %s"
L["SHORT_CAST_TIME"] = "-%s Cast Time for %s"
L["SHORT_DURATION"] = "+%s Duration for %s"
L["SHORT_DURATION_DOWN"] = "-%s Duration for %s"
L["SHORT_DAMAGE_FOR"] = "+%s%% Damage for %s"
-- Being hit while casting: the chance it doesn't slow the cast, then the spell.
L["SHORT_PUSHBACK"] = "%s%% chance to avoid damage interrupting %s"
L["SHORT_PET_DAMAGE"] = "+%s%% Pet Damage"
L["SHORT_PET_ARMOR"] = "+%s%% Pet Armor"
L["SHORT_PET_CRIT"] = "+%s%% Pet Crit"
L["SHORT_PET_HEALTH"] = "+%s%% Pet Max Health"
-- Fewer of your attacks dodged or parried by the target.
L["SHORT_DODGED_PARRIED"] = "-%s%% Chance to be Dodged or Parried"
L["SHORT_REVIVE_CAST_TIME"] = "-%s%% Resurrection Cast Time"
-- Extra damage dealt on hits against one kind of creature (an effect, not a stat): amount, school, then the creature
-- type as the game wrote it (Swine).
L["SHORT_DAMAGE_AGAINST"] = "%s %s damage on hits vs %s"
-- Damage dealt to the attacker each time you block (an effect, not a stat): the range, then the school.
L["SHORT_BLOCK_DAMAGE"] = "%s to %s %s damage to attackers on block"
-- Use lines with a duration, written as the game wrote it ("15 sec").
L["SHORT_ALL_STATS_FOR"] = "+%s All Stats for %s"
L["SHORT_SPELL_HIT_FOR"] = "+%s%% Spell Hit for %s"
-- "Chance on hit:" lines. The second %s is the school, as the game wrote it (Fire, Nature).
L["SHORT_PROC_DAMAGE"] = "%s %s damage"
-- The lowest and highest damage, then the school.
L["SHORT_PROC_DAMAGE_RANGE"] = "%s to %s %s damage"
L["SHORT_PROC_DOT"] = "%s %s damage, then %s over %ss"
L["SHORT_PROC_DOT_RANGE"] = "%s to %s %s damage, then %s over %ss"
-- Damage over a time: the game's first word (Wounds), the amount, the school, then how long.
L["SHORT_PROC_DOT_OVER"] = "%s for %s %s damage over %ss"
-- The same where the game's line names no school.
L["SHORT_PROC_DOT_OVER_PLAIN"] = "%s for %s damage over %ss"
-- Damage every few seconds: the game's first word, which says what kind of debuff it is (Poisons, Diseases, Bash),
-- then the amount, school, every how many seconds, and for how long.
L["SHORT_PROC_DOT_EVERY"] = "%s for %s %s damage every %ss for %ss"
L["SHORT_PROC_PLAIN"] = "%s damage"
L["SHORT_PROC_PLAIN_RANGE"] = "%s to %s damage"
L["SHORT_PROC_DRAIN"] = "Steal %s life"
L["SHORT_PROC_DRAIN_RANGE"] = "Steal %s to %s life"
L["SHORT_TARGET_ARMOR_DOWN"] = "-%s Armor on the target"
L["SHORT_TARGET_ATTACK_POWER_DOWN"] = "-%s Attack Power on the target"
-- A weapon's damage per second, lowercase as the game writes "damage per second".
L["SHORT_DPS"] = "(%s dps)"
L["SHORT_ATTACK_SPEED"] = "+%s%% Attack Speed"
L["SHORT_ARMOR"] = "+%s Armor" -- the game's own spelling for the stat
L["SHORT_SHIELD_ARMOR"] = "+%s Armor with a Shield"
-- The second %s is the school, as the game wrote it (Fire, Shadow).
L["SHORT_RESIST"] = "+%s %s Resist"
L["SHORT_ALL_RESIST"] = "+%s All Resist"
L["SHORT_SPELL_PENETRATION"] = "+%s Spell Penetration"
L["SHORT_STEALTH"] = "+%s Stealth"
L["SHORT_STEALTH_DETECTION"] = "+%s Stealth Detection"
-- The second %s is the skill, as the game wrote it (Swords, Two-handed Axes, Fishing).
L["SHORT_SKILL"] = "+%s %s"
-- A stat line the game already writes short ("+5 Agility."), without its full stop. The second %s is the stat.
L["SHORT_STAT"] = "+%s %s"
-- An elixir: the amount, the stat, then the crit chance.
L["SHORT_STAT_CRIT"] = "+%s %s, +%s%% Crit"
L["SHORT_MAX_HEALTH"] = "+%s Max Health"
-- A scroll: a stat for whoever it's used on.
L["SHORT_TARGET_STAT"] = "+%s %s on the target"
-- Sharpening stones and weightstones.
L["SHORT_SHARP_WEAPON"] = "+%s Sharp Weapon Damage"
L["SHORT_BLUNT_WEAPON"] = "+%s Blunt Weapon Damage"

-- Remarks in brackets straight after the effect they're about, on any line ("210 Fire damage (Doubled vs Plants)").
-- The addon makes the first letter in the brackets a capital.
-- How much stronger it is, however the game puts it ("2 times as much", "twice as much", "100% increased").
L["SHORT_DOUBLED"] = "doubled"
L["SHORT_TRIPLED"] = "tripled"
L["SHORT_QUADRUPLED"] = "quadrupled"
L["SHORT_QUINTUPLED"] = "quintupled"
L["SHORT_SEXTUPLED"] = "sextupled"
L["SHORT_SEPTUPLED"] = "septupled"
L["SHORT_OCTUPLED"] = "octupled"
L["SHORT_NONUPLED"] = "nonupled"
-- A percentage with no word for it ("50% increased").
L["SHORT_MORE"] = "%s%% more"
-- What is, where a bare "doubled" could be read as something else. %s is one of those above.
L["SHORT_CHANCE_TIMES"] = "chance %s"
L["SHORT_DURATION_TIMES"] = "duration %s"
L["SHORT_DAMAGE_TIMES"] = "damage %s"
-- How much, then against whom as the game wrote it (Demons).
L["SHORT_TIMES_AGAINST"] = "(%s vs %s)"
-- How much, then where, when or if ("in Snowy areas", "at Night").
L["SHORT_TIMES"] = "(%s %s)"
-- How often it can happen ("60s"), written like the game's own cooldowns.
L["SHORT_ONCE_EVERY"] = "(%s Cooldown)"

-- Options page: Clean-up (Options.lua)
L["OPT_SELL_PRICE"] = "Hide sell price"
L["OPT_SELL_PRICE_AT_VENDOR"] = "Show it at vendors"
L["OPT_DURABILITY"] = "Hide durability on undamaged items"
L["OPT_LEVEL"] = "Hide level requirements you meet"
L["OPT_MET_REQUIREMENTS"] = "Hide other requirements you meet"
L["OPT_SOULBOUND"] = "Hide Soulbound"
L["OPT_UNIQUE"] = "Hide Unique on items you own"
L["OPT_FACTION"] = "Hide faction on unit tooltips"
L["OPT_PVP"] = "Hide PvP on unit tooltips"
L["OPT_SHORTEN_USE"] = "Shorten Use lines"
L["OPT_SHORTEN_EQUIP"] = "Shorten Equip lines"
L["OPT_HIDE_SECOND_COOLDOWN"] = "Hide 1 second cooldowns"
L["OPT_DROP_EQUIP_PREFIX"] = "Leave out \"Equip:\""
L["OPT_SHORTEN_DPS"] = "Shorten damage per second"
L["OPT_SAMPLE"] = "Sample item"
-- %d the item's ID, while the game hasn't loaded its name.
L["SAMPLE_ITEM"] = "Item %d"
-- Above the preview tooltip as the game draws it, beside Clean Tooltips' own.
L["PREVIEW_GAME"] = "Game"

-- Options page: Look
L["PAGE_LOOK"] = "Look"
L["OPT_CLASS_NAMES"] = "Class colours for player names"
L["OPT_HOSTILE_RED"] = "Keep red names for hostile players"
L["OPT_BORDERS"] = "Border colour"
L["OPT_BORDER_CLASS"] = "Players by class"
L["OPT_BORDER_REACTION"] = "NPCs by reaction"
L["OPT_BORDER_QUALITY"] = "Items by quality"
L["OPT_HEALTH_BAR"] = "Health bar texture"
L["OPT_FONT"] = "Font"
-- The first choice in the texture and font lists.
L["OPT_GAME_DEFAULT"] = "Default"
L["OPT_BACKGROUND"] = "Background"
L["OPT_BACKGROUND_TIP"] = "Colour and transparency."
L["OPT_BACKGROUND_RESET"] = "Reset"
-- The Look page's sample name lines, for what can't be previewed with a real unit.
L["SAMPLE_HOSTILE_PLAYER"] = "Hostile player"
L["SAMPLE_HOSTILE_NPC"] = "Hostile NPC"

-- Options page: Sources
L["PAGE_SOURCES"] = "Sources"
L["OPT_SHOW_SOURCES"] = "Show line sources beside tooltips"
L["OPT_SHOW_SOURCES_TIP"] = "Names the addon beside each line it added."
L["OPT_SOURCES_LIST"] = "Show"
L["SOURCES_MODE_ADDONS"] = "All addons"
L["SOURCES_MODE_LAST"] = "Current tooltip"
L["SOURCES_HIDE_ADDON"] = "Hide everything"
-- At the top of the Sources page.
L["SOURCES_ADVICE"] = "It's better to turn a tooltip line off in the addon that adds it. Use this for lines that addon has no setting for."
L["SOURCES_EMPTY"] = "No addon has added a tooltip line yet this session."
L["SOURCES_LAST_EMPTY"] = "No tooltip has been shown yet this session."
L["SOURCES_LAST_NONE"] = "No addon added a line to this tooltip."
-- A line whose text the game hid (unit tooltips in combat).
L["SOURCES_UNREADABLE"] = "(text hidden by the game)"
-- The sources column. %s the addon that changed the line's text.
L["SOURCES_EDITED"] = "%s edited"
-- A removed line, listed under the tooltip: %s the addon, %s the line.
L["SOURCES_REMOVED"] = "%s: %s"
L["BINDING_SOURCES"] = "Show tooltip line sources"


-- Options page: Profiles
L["PAGE_PROFILES"] = "Profiles"
L["PROFILE_ACTIVE"] = "Active profile"
L["PROFILE_DEFAULT"] = "Default for new characters"
L["PROFILE_NEW"] = "New Profile"
L["PROFILE_NEW_TEXT"] = "Name the new profile."
L["PROFILE_COPY"] = "Copy from"
-- %s the profile copied from, %s the current one.
L["PROFILE_COPY_CONFIRM"] = "Copy everything from %s into %s?"
L["PROFILE_CHOOSE"] = "Choose a profile"
L["PROFILE_DELETE"] = "Delete"
L["PROFILE_DELETE_CONFIRM"] = "Delete the profile %s?"
L["PROFILE_RESET"] = "Reset Profile"
L["PROFILE_RESET_CONFIRM"] = "Reset the profile %s to the default settings?"
L["PROFILE_EXISTS"] = "There's already a profile called %s."
-- Refusals, only if Blizzard's own ERR_NOT_IN_COMBAT is missing.
L["OPT_IN_COMBAT"] = "You can't do that in combat."

-- /ctt help (Commands.lua)
L["HELP_OPTIONS"] = "{/ctt} - options"
L["HELP_SOURCES"] = "{/ctt sources} - toggle line sources beside tooltips"
L["HELP_LAST"] = "{/ctt last} - the current tooltip's lines"
L["HELP_HELP"] = "{/ctt help} - this list"

ns.L = LibStub("AceLocale-3.0"):GetLocale("CleanTooltips")
