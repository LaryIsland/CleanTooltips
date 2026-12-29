local _, ns = ...

-- The tooltip's look: class-coloured player names, border colours, the health bar's
-- texture, the font and the background. Only post-hooks, TooltipDataProcessor callbacks and colour/texture calls on
-- the tooltip's own pieces; nothing Blizzard's is replaced.
--   ns.Style.Watch(tooltip)   styles a tooltip the hooks below wouldn't otherwise reach (CT's previews)
--   ns.Style.WatchBackground(tooltip)   only the background, for a raw preview (the Clean-up page's Game tooltip)
--   ns.Style.GameBackground(), SetFill(tooltip, r, g, b, a | nil), IsFilled(tooltip)   the background as drawn
--   ns.Style.SetBorder(tooltip, color), GetBorder(nineSlice), IsBorderGrey(nineSlice)
--   ns.Style.CopyBorder(nineSlice, color | nil, grey)   a border as another was drawn, on a tooltip nothing watches
--   ns.Style.WatchHealthBar(bar), MediaNames(mediaType)

ns.Style = {}
local Style = ns.Style

local LSM = LibStub("LibSharedMedia-3.0", true)
local LineType = Enum.TooltipDataLineType
local TooltipType = Enum.TooltipDataType
local COMMON = Enum.ItemQuality and Enum.ItemQuality.Common or 1

local unitOf = setmetatable({}, { __mode = "k" })  -- [tooltip] = the unit it's about (UnitOn)
local border = setmetatable({}, { __mode = "k" })  -- [tooltip] = the border colour CT wants, while it wants one
local tinted = setmetatable({}, { __mode = "k" })  -- [tooltip] = true while its border is a colour of CT's
local shaded = setmetatable({}, { __mode = "k" })  -- [tooltip] = true while CT has changed its background
local backgroundOnly = setmetatable({}, { __mode = "k" }) -- [tooltip] = true: a raw preview that takes the background
local seen = setmetatable({}, { __mode = "k" })    -- every tooltip styled so far, for applying a changed option
local defaultBorder = setmetatable({}, { __mode = "k" }) -- [NineSlice] = { r, g, b, a } before CT changed it
local lastBorder = setmetatable({}, { __mode = "k" })    -- [NineSlice] = the border colour CT last gave it
local drawnBorder = setmetatable({}, { __mode = "k" })   -- [NineSlice] = { r, g, b, a } as anyone last set it
local boosts = setmetatable({}, { __mode = "k" })        -- [NineSlice] = { [piece name] = texture } (SetBoost)
local nameLine = setmetatable({}, { __mode = "k" })  -- [tooltip] = the font string of the name CT has coloured
local nameColor = setmetatable({}, { __mode = "k" }) -- [tooltip] = that name's colour
local nameHooked = setmetatable({}, { __mode = "k" }) -- [font string] = true once its colour is watched
local applying = false                               -- CT's own colour calls, which the colour hooks let through

-- Colours --------------------------------------------------------------------------------------------------------------

local function ClassColor(unit)
	if not ns.True(UnitIsPlayer(unit)) then return nil end
	local _, class = UnitClass(unit)
	class = ns.Readable(class)
	if class == nil then return nil end
	return (C_ClassColor and C_ClassColor.GetClassColor(class)) or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[class])
end

-- For a class the game hides, as it does enemies' in battlegrounds. Its colour is hidden too, so it can only be drawn.
local function HiddenClassColor(unit)
	local _, class = UnitClass(unit)
	if not ns.IsSecret(class) then return nil end
	return C_ClassColor.GetClassColor(class)
end

-- Blizzard draws a player's name red when each of you can attack the other (GameTooltip_UnitColor). nil: unknown.
local function IsHostilePlayer(unit)
	local theyCan, youCan = UnitCanAttack(unit, "player"), UnitCanAttack("player", unit)
	if ns.IsSecret(theyCan) or ns.IsSecret(youCan) then return nil end -- before either is compared
	return theyCan == true and youCan == true
end

local function ReactionColor(unit)
	local reaction = ns.Readable(UnitReaction(unit, "player"))
	if reaction == nil then return nil end
	return FACTION_BAR_COLORS and FACTION_BAR_COLORS[reaction]
end

local function QualityColor(data)
	local item = ns.Readable(data.hyperlink) or ns.Readable(data.id)
	if item == nil then return nil end
	local quality = C_Item.GetItemQualityByID(item)
	-- Common items keep the plain border: a white one would say nothing. Junk is grey, like its name.
	if type(quality) ~= "number" or quality == COMMON then return nil end
	return ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
end

-- The unit a tooltip is about: the one it was asked for, as a unit frame's name line can say "mouseover" before that's
-- valid. In dungeons a creature's token is secret on its name line; under the mouse it's "mouseover".
local function UnitOn(tooltip, lineData)
	local info = tooltip:GetProcessingTooltipInfo()
	local asked = info.getterName == "GetUnit" and info.getterArgs and ns.Readable(info.getterArgs[1])
	if asked then return asked end
	if not ns.IsSecret(lineData.unitToken) then return lineData.unitToken end
	return info.getterName == "GetWorldCursor" and "mouseover" or nil
end

-- Player names ---------------------------------------------------------------------------------------------------------
-- Blizzard's own pre-call has coloured the name by reaction (players white); a player's becomes their class colour.
-- Addons that colour names after CT (Leatrix Plus) are overruled only on the names CT's options colour.

local function ApplyName(tooltip)
	local color = nameColor[tooltip]
	applying = true
	nameLine[tooltip]:SetTextColor(color.r, color.g, color.b)
	applying = false
end

local function HoldName(tooltip, line, color)
	Style.Watch(tooltip)
	nameLine[tooltip], nameColor[tooltip] = line, color
	ApplyName(tooltip)
	if nameHooked[line] then return end
	nameHooked[line] = true
	hooksecurefunc(line, "SetTextColor", function()
		if not applying and nameLine[tooltip] == line then ApplyName(tooltip) end
	end)
end

TooltipDataProcessor.AddLinePostCall(LineType.UnitName, function(tooltip, lineData)
	local unit = UnitOn(tooltip, lineData)
	if unit == nil then return end
	unitOf[tooltip] = unit
	if not (ns.Active(tooltip) and ns.profile.classNames) then return end
	local color = ClassColor(unit)
	if not color then return end
	if ns.profile.hostileRed and IsHostilePlayer(unit) ~= false then color = lineData.leftColor end -- the game's own
	local index = ns.Readable(lineData.lineIndex)
	local line = index and ns.Line(tooltip, index)
	if line and color then HoldName(tooltip, line, color) end
end)

-- Borders and background ----------------------------------------------------------------------------------------------
-- SharedTooltip_SetBackdropStyle puts the game's colours back whenever a tooltip is shown or hidden, and other
-- addons may set them too, so CT's colours are put back after each (as TipTac does).

-- Forever's tooltip border art is gold (its bright edges about 0.97, 0.86, 0.69), and a border colour multiplies it,
-- so a quality colour comes out darker and duller than the item's name. While CT colours a border, its pieces are desaturated to grey and the colour is lifted by the art's brightness (0.87, capped at 1),
-- so the border matches the name; the game's own border gets its gold art back.
local BORDER_PIECES = { "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner", "TopEdge",
	"BottomEdge", "LeftEdge", "RightEdge" }
local BORDER_ART_BRIGHTNESS = 0.87
-- How bright SetBoost makes a hidden colour, 1 being the colour itself. It isn't capped as lifting is: at 0.95 the nine
-- classes average the brightness lifting gives them.
local HIDDEN_BRIGHTNESS = 0.95

-- Grey (desaturated) border art, or the game's gold; and whether a border has it grey now.
local function SetBorderGrey(nineSlice, grey)
	for _, name in ipairs(BORDER_PIECES) do
		local piece = rawget(nineSlice, name)
		if piece and piece.SetDesaturated then piece:SetDesaturated(grey == true) end
	end
end

function Style.IsBorderGrey(nineSlice)
	local piece = rawget(nineSlice, "TopEdge")
	return piece ~= nil and piece.IsDesaturated ~= nil and piece:IsDesaturated() == true
end

local function Lifted(part)
	if ns.IsSecret(part) then return part end
	return math.min(1, part / BORDER_ART_BRIGHTNESS)
end

-- Brightens a border in a hidden colour, which can't be lifted, by drawing its art over itself again. Only on grey art:
-- on the game's gold, the colour isn't CT's.
local function SetBoost(nineSlice, r, g, b)
	local on = ns.IsSecret(r) and Style.IsBorderGrey(nineSlice)
	local boost = boosts[nineSlice]
	if not boost then
		if not on then return end
		boost = {}
		boosts[nineSlice] = boost
	end
	for _, name in ipairs(BORDER_PIECES) do
		local piece, copy = rawget(nineSlice, name), boost[name]
		local atlas = on and piece and piece:IsShown() and piece:GetAtlas()
		if atlas then
			if not copy then
				local layer, subLevel = piece:GetDrawLayer()
				copy = nineSlice:CreateTexture(nil, layer, nil, subLevel + 1)
				copy:SetAllPoints(piece)
				copy:SetBlendMode("ADD")
				boost[name] = copy
			end
			copy:SetHorizTile(piece:GetHorizTile())
			copy:SetVertTile(piece:GetVertTile())
			copy:SetAtlas(atlas)
			copy:SetDesaturated(true)
			copy:SetVertexColor(r, g, b, HIDDEN_BRIGHTNESS / BORDER_ART_BRIGHTNESS - 1)
			copy:Show()
		elseif copy then
			copy:Hide()
		end
	end
end

function Style.CopyBorder(nineSlice, color, grey)
	local r, g, b, a = 1, 1, 1, 1
	if color then r, g, b, a = color[1], color[2], color[3], color[4] end
	SetBorderGrey(nineSlice, grey)
	nineSlice:SetBorderColor(r, g, b, a)
	SetBoost(nineSlice, r, g, b)
end

local function SetBorder(nineSlice, r, g, b, a, ours)
	SetBorderGrey(nineSlice, ours)
	if ours then r, g, b = Lifted(r), Lifted(g), Lifted(b) end
	applying = true
	nineSlice:SetBorderColor(r, g, b, a)
	applying = false
end

-- The colour is the one CT last gave this border. After a hidden one (boosts) every colour reads back hidden, for good,
-- so any hidden colour is taken for CT's.
local function IsLastBorder(nineSlice, r, g, b)
	if ns.IsSecret(r) then return boosts[nineSlice] ~= nil end
	local last = lastBorder[nineSlice]
	g, b = ns.Readable(g), ns.Readable(b)
	if not (last and r and g and b) or ns.IsSecret(last.r) then return false end
	return math.abs(r - Lifted(last.r)) < 0.01 and math.abs(g - Lifted(last.g)) < 0.01
		and math.abs(b - Lifted(last.b)) < 0.01
end

-- A border's colour as last set, readable where GetBorderColor no longer is.
function Style.GetBorder(nineSlice)
	local drawn = drawnBorder[nineSlice]
	if drawn then return drawn[1], drawn[2], drawn[3], drawn[4] end
	return nineSlice:GetBorderColor()
end

local function ApplyBorder(tooltip)
	local nineSlice = tooltip.NineSlice
	if not nineSlice or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
	local color = border[tooltip]
	if color then
		if not defaultBorder[nineSlice] then defaultBorder[nineSlice] = { nineSlice:GetBorderColor() } end
		SetBorder(nineSlice, color.r, color.g, color.b, 1, true)
		lastBorder[nineSlice] = color
		tinted[tooltip] = true
	elseif tinted[tooltip] then
		local original = defaultBorder[nineSlice] or {}
		SetBorder(nineSlice, original[1] or 1, original[2] or 1, original[3] or 1, original[4] or 1)
		tinted[tooltip] = nil
	end
end

-- Forever's tooltip background art (Tooltip-NineSlice-Center, 1.60.1) is one flat grey, 141/142/141 at alpha 195 of
-- 255, and the centre colour multiplies it: the game's background is TOOLTIP_DEFAULT_BACKGROUND_COLOR times that grey,
-- 76% opaque, and a colour set the same way could never be brighter than the grey or more opaque than 76% (user,
-- 19 Nov). So CT draws a chosen colour as its own flat fill exactly over the background piece, which it makes
-- invisible (region alpha 0, leaving its colour alone), and the colour shows exactly as picked, fully opaque at 100%.
-- The centre colour is still set to the chosen one, so GetCenterColor reports it (the Sources page's copy, the
-- previews' backing).
local GAME_BACKGROUND_ART = { 141 / 255, 142 / 255, 141 / 255, 195 / 255 }

-- The game's own background as it shows: colour and opacity, for the swatch's starting point.
function Style.GameBackground()
	local r, g, b = TOOLTIP_DEFAULT_BACKGROUND_COLOR:GetRGB()
	local art = GAME_BACKGROUND_ART
	return r * art[1], g * art[2], b * art[3], art[4]
end

-- CT's flat fill over a tooltip's background piece in this colour (r, g, b, a), or the game's piece back (nil).
function Style.SetFill(tooltip, r, g, b, a)
	local nineSlice = tooltip.NineSlice
	local center = nineSlice and rawget(nineSlice, "Center")
	if not center then return end
	local fill = rawget(tooltip, "ctFill")
	if r == nil then
		if fill then fill:Hide() end
		center:SetAlpha(1)
		return
	end
	if not fill then
		-- The piece's own layer, and always above the previews' backing (BACKGROUND -8, Preview.lua).
		local layer, subLevel = center:GetDrawLayer()
		fill = nineSlice:CreateTexture(nil, layer or "BACKGROUND", nil, math.max(subLevel or 0, -7))
		tooltip.ctFill = fill
	end
	fill:ClearAllPoints()
	fill:SetAllPoints(center)
	fill:SetColorTexture(r, g, b, a or 1)
	fill:SetShown(center:IsShown())
	center:SetAlpha(0)
end

function Style.IsFilled(tooltip)
	local fill = rawget(tooltip, "ctFill")
	return fill ~= nil and fill:IsShown() == true
end

local function ApplyBackground(tooltip)
	local nineSlice = tooltip.NineSlice
	if not nineSlice or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
	if ns.raw[tooltip] and not backgroundOnly[tooltip] then return end
	local color = ns.profile and ns.profile.background
	applying = true
	if type(color) == "table" then
		local r, g, b, a = color.r or 0, color.g or 0, color.b or 0, color.a or 1
		nineSlice:SetCenterColor(r, g, b, a)
		Style.SetFill(tooltip, r, g, b, a)
		shaded[tooltip] = true
	elseif shaded[tooltip] then
		local r, g, b = TOOLTIP_DEFAULT_BACKGROUND_COLOR:GetRGB()
		nineSlice:SetCenterColor(r, g, b, 1)
		Style.SetFill(tooltip, nil)
		shaded[tooltip] = nil
	end
	applying = false
end

local function Forget(tooltip)
	unitOf[tooltip], nameLine[tooltip], nameColor[tooltip] = nil, nil, nil
	if border[tooltip] then
		border[tooltip] = nil
		ApplyBorder(tooltip)
	end
end

function Style.Watch(tooltip)
	if seen[tooltip] or not tooltip.NineSlice then return end
	seen[tooltip] = true
	local nineSlice = tooltip.NineSlice
	hooksecurefunc(nineSlice, "SetBorderColor", function(_, r, g, b, a)
		local drawn = drawnBorder[nineSlice] or {}
		drawn[1], drawn[2], drawn[3], drawn[4] = r, g, b, a
		drawnBorder[nineSlice] = drawn
		SetBoost(nineSlice, r, g, b)
		if applying then return end
		-- An addon that puts back the border it found (Leatrix Plus) may have found CT's.
		if IsLastBorder(nineSlice, r, g, b) then tinted[tooltip] = true end
		ApplyBorder(tooltip)
	end)
	hooksecurefunc(nineSlice, "SetCenterColor", function()
		if not applying and ns.profile and ns.profile.background then ApplyBackground(tooltip) end
	end)
	tooltip:HookScript("OnHide", Forget)
	tooltip:HookScript("OnTooltipCleared", Forget)
	ApplyBackground(tooltip)
end

-- The background colour on a raw preview, so the Clean-up page's two tooltips differ only in their lines. Its border
-- stays the game's: CT's data callbacks skip raw tooltips, so no border colour is ever set for it.
function Style.WatchBackground(tooltip)
	backgroundOnly[tooltip] = true
	Style.Watch(tooltip)
end

-- A border colour for a tooltip the data pipeline doesn't build (the Look page's sample names); nil for the game's.
function Style.SetBorder(tooltip, color)
	Style.Watch(tooltip)
	border[tooltip] = color
	ApplyBorder(tooltip)
end

local function BorderColor(tooltip, profile)
	local data = tooltip.GetPrimaryTooltipData and tooltip:GetPrimaryTooltipData()
	local dataType = data and ns.Readable(data.type)
	if dataType == nil then return nil end
	if dataType == TooltipType.Unit then
		local unit = unitOf[tooltip]
		if not unit then return nil end
		if ns.True(UnitIsPlayer(unit)) then
			return profile.borderClass and (ClassColor(unit) or HiddenClassColor(unit)) or nil
		end
		return profile.borderReaction and ReactionColor(unit) or nil
	elseif dataType == TooltipType.Item then
		return profile.borderQuality and QualityColor(data) or nil
	end
end

TooltipDataProcessor.AddTooltipPostCall(TooltipDataProcessor.AllTypes, function(tooltip)
	if not ns.Active(tooltip) then return end
	Style.Watch(tooltip)
	local profile = ns.profile
	local color
	if profile.borderClass or profile.borderReaction or profile.borderQuality then
		color = BorderColor(tooltip, profile)
	end
	border[tooltip] = color
	ApplyBorder(tooltip)
end)

hooksecurefunc("SharedTooltip_SetBackdropStyle", function(tooltip)
	if not ns.Active(tooltip) then return end
	Style.Watch(tooltip)
	ApplyBorder(tooltip)
	ApplyBackground(tooltip)
end)

-- Health bar -----------------------------------------------------------------------------------------------------------
-- SetStatusBarTexture once, then the texture itself for later changes: setting the bar's texture again makes it
-- flicker. The bar's colour stays Blizzard's.

local bars = {}            -- every health bar styled: GameTooltip's and the previews'
local barOriginal = {}     -- [bar] = its texture before CT changed it
local barSet = {}          -- [bar] = true once CT has set its texture

local function Fetch(mediaType, name)
	return name and LSM and LSM:Fetch(mediaType, name, true) or nil
end

local function ApplyHealthBar(bar)
	local path = Fetch("statusbar", ns.profile and ns.profile.healthBar)
	if not path and not barSet[bar] then return end
	local texture = bar:GetStatusBarTexture()
	if barOriginal[bar] == nil then
		barOriginal[bar] = texture and texture:GetTexture() or "Interface\\TargetingFrame\\UI-TargetingFrame-BarFill"
	end
	path = path or barOriginal[bar]
	if barSet[bar] and texture then
		texture:SetTexture(path)
	else
		bar:SetStatusBarTexture(path)
		barSet[bar] = true
	end
end

function Style.WatchHealthBar(bar)
	if not bar then return end
	for _, known in ipairs(bars) do
		if known == bar then return end
	end
	bars[#bars + 1] = bar
	if ns.profile then ApplyHealthBar(bar) end
end

-- Font -----------------------------------------------------------------------------------------------------------------
-- The three font objects every tooltip line inherits. Each keeps its own size and outline.

local FONT_OBJECTS = { "GameTooltipHeaderText", "GameTooltipText", "GameTooltipTextSmall" }
local originalFonts = {}
local fontChanged = false

local function ApplyFont()
	local path = Fetch("font", ns.profile and ns.profile.font)
	if not path and not fontChanged then return end
	for _, name in ipairs(FONT_OBJECTS) do
		local fontObject = _G[name]
		if fontObject then
			if not originalFonts[name] then originalFonts[name] = { fontObject:GetFont() } end
			local original = originalFonts[name]
			fontObject:SetFont(path or original[1], original[2], original[3])
		end
	end
	fontChanged = path ~= nil
end

-- Applying -------------------------------------------------------------------------------------------------------------

local function ApplyBackgrounds()
	for tooltip in pairs(seen) do ApplyBackground(tooltip) end
end

local function ApplyHealthBars()
	for _, bar in ipairs(bars) do ApplyHealthBar(bar) end
end

local REBUILD = { classNames = true, hostileRed = true, borderClass = true, borderReaction = true, borderQuality = true }

ns.Listen("DB_READY", function()
	for _, name in ipairs(ns.TOOLTIPS) do
		if _G[name] then Style.Watch(_G[name]) end
	end
	Style.WatchHealthBar(GameTooltipStatusBar or (GameTooltip and GameTooltip.StatusBar))
	ApplyFont()
	ApplyHealthBars()
	ApplyBackgrounds()
	-- Fonts and textures other addons register later are picked up when they arrive.
	if LSM then
		LSM.RegisterCallback(Style, "LibSharedMedia_Registered", function(_, mediaType, key)
			local profile = ns.profile
			if mediaType == "font" and key == profile.font then ApplyFont() end
			if mediaType == "statusbar" and key == profile.healthBar then ApplyHealthBars() end
		end)
	end
end)

ns.Listen("SETTINGS_CHANGED", function(what)
	if what == nil or what == "font" then ApplyFont() end
	if what == nil or what == "healthBar" then ApplyHealthBars() end
	if what == nil or what == "background" then ApplyBackgrounds() end
	if what == nil or REBUILD[what] then ns.RefreshShownTooltips() end
end)

-- For the options' dropdowns: the names LibSharedMedia knows of a type, sorted.
function Style.MediaNames(mediaType)
	return LSM and LSM:List(mediaType) or {}
end
