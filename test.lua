-- Run from LibDanpielUI with lua5.1 test.lua
dofile("../dLootTable/tests/mock.lua")
Mock.locale = "ruRU"
local combat = false
function InCombatLockdown() return combat end
date = os.date
C_AddOns.GetAddOnMetadata = function() return "1" end
function UnitOnTaxi() return true end
function GetBuildInfo() return "test", 1 end
C_Timer.NewTicker = function() return {} end
-- (the stand-in's frames have no scale of their own)
local create = CreateFrame
function CreateFrame(...)
	local frame, scale = create(...), 1
	function frame:SetScale(v) scale = v end
	function frame:GetScale() return scale end
	return frame
end
local leave = CreateFrame("Button", nil, UIParent)
MainMenuBarVehicleLeaveButton = leave
local alpha, mouse = 1, true
function leave:GetAlpha() return alpha end
function leave:SetAlpha(v) alpha = v end
function leave:IsMouseEnabled() return mouse end
function leave:EnableMouse(v) mouse = v end
local bar = CreateFrame("Frame", nil, UIParent)
bar.exit = CreateFrame("Button", nil, bar)
EllesmereUI = { _unlockRegisteredElements = { EUI_FlightTimer = { getFrame = function() return bar end } } }
local ns = {}
local function load(path, addon, env)
	assert(loadfile(path))(addon, env)
end
load("LibDanpielUI.lua", "dHideTaxiLeave", ns)
local UI = ns.DanpielUI
local original = CreateFrame
local events
function CreateFrame(...)
	events = original(...)
	return events
end
load("../dHideTaxiLeave/dHideTaxiLeave.lua", "dHideTaxiLeave", ns)
CreateFrame = original
Mock.Run(events, "OnEvent", "ADDON_LOADED", "dHideTaxiLeave")
Mock.Run(events, "OnEvent", "PLAYER_ENTERING_WORLD")
assert(alpha == 0 and not mouse)
SlashCmdList.DHIDETAXILEAVE("")
assert(UI.frame:IsShown() and UI.active == "dHideTaxiLeave", "/dhtl opens the shared window at its page")
local row = UI.frame.hosts.dHideTaxiLeave.rows[1]
row:Click()
assert(alpha == 1 and mouse and dHideTaxiLeaveDB.disabled)
row:Click()
assert(alpha == 0 and not mouse)
bar.exit:Hide()
Mock.Run(events, "OnEvent", "PLAYER_CONTROL_GAINED")
assert(alpha == 1 and mouse)
local de = { db = { modifier = "ALT", confirm = true } }
load("LibDanpielUI.lua", "dDisenchant", de)
load("../dDisenchant/Locales.lua", "dDisenchant", de)
load("../dDisenchant/Options.lua", "dDisenchant", de)
SlashCmdList.DDISENCHANT()
local rows = UI.frame.hosts.dDisenchant.rows
rows[1]:Click()
rows[2]:Click()
assert(de.db.modifier == "CTRL" and not de.db.confirm)
-- a text box row: a click elsewhere saves, Escape takes back
local typed = "one"
local field = UI:Edit(UIParent, "Words", function() return typed end, function(v) typed = v end)
assert(field.box:GetText() == "one")
field.box:SetText("two")
Mock.Run(field.box, "OnEditFocusLost")
assert(typed == "two")
field.box:SetText("three")
Mock.Run(field.box, "OnEscapePressed")
assert(field.box:GetText() == "two")
-- the languages: one left out falls back to English
assert(UI.Text("en", "ru", "de", "fr") == "ru" and UI.Text("en") == "en")
-- the window's place: the newest of the addons' copies, kept at logout
local function saves(db)
	LibDanpielUIDB = db
	Mock.Run(UI.events, "OnEvent", "ADDON_LOADED", "any")
end
saves({ at = 20, x = 100, y = 700 })
saves({ at = 10, x = 5, y = 5 })
saves(nil)
saves({ at = "x", x = "broken" })
Mock.Run(UI.events, "OnEvent", "PLAYER_LOGOUT")
assert(LibDanpielUIDB.x == 100 and LibDanpielUIDB.y == 700, "the latest place wins")
function UI.frame:GetLeft() return 40 end
function UI.frame:GetTop() return 650 end
Mock.Run(UI.frame, "OnDragStop")
saves({ at = 20, x = 100, y = 700 })
Mock.Run(UI.events, "OnEvent", "PLAYER_LOGOUT")
assert(LibDanpielUIDB.x == 40 and LibDanpielUIDB.y == 650, "dragging it counts from then on")
local before = UI.frame
UI.frame = nil
UI:Menu("dDisenchant")
local point, _, _, px, py = UI.frame:GetPoint()
assert(UI.frame ~= before and point == "TOPLEFT" and px == 40 and py == 650, "a new window opens there")
-- the window's size and scale stay as they are from page to page; a page too large for it is scaled down
local W, H, S = UI.frame:GetWidth(), UI.frame:GetHeight(), UI.frame:GetScale()
UI:Register("small", "Small", function() end, { width = 300, height = 100 })
UI:Register("huge", "Huge", function() end, { width = 1320, height = 900 })
for _, name in ipairs({ "dHideTaxiLeave", "small", "huge", "dDisenchant" }) do
	UI:Menu(name)
	assert(UI.active == name and UI.frame.hosts[name]:IsShown())
	assert(UI.frame:GetWidth() == W and UI.frame:GetHeight() == H and UI.frame:GetScale() == S, name .. ": the window's size changed")
end
local hosts = UI.frame.hosts
assert(hosts.dDisenchant:GetWidth() == 660 and hosts.dDisenchant:GetHeight() == 600, "a page without a size fills the room")
assert(hosts.small:GetWidth() == 300 and hosts.small:GetScale() == 1, "a page's own size")
assert(hosts.huge:GetScale() == .5, "a page too large scaled down")
combat = true
Mock.Run(UI.frame, "OnEvent", "PLAYER_REGEN_DISABLED")
UI:Menu()
assert(not UI.frame:IsShown())
assert(#Mock.errors == 0, Mock.errors[1])
print("Shared menu, taxi, disenchant and combat: ok")

-- The fonts on an English client: a family with a file per alphabet, as the game's own texts have, so a name in
-- Russian is in a file that has its letters.
do
	local CYR, OWN, clock = "Fonts\\FRIZQT___CYR.TTF", "own.ttf", 100
	local missing = { [OWN] = true }
	Mock.locale, STANDARD_TEXT_FONT, EllesmereUI = "enUS", "Fonts\\FRIZQT__.TTF", nil
	LibDanpielUI_1, LibForeverUI_1 = nil, nil
	GetTime = function() return clock end
	local function object(file, size, flags)
		local o = { file = file, size = size, flags = flags }
		function o:SetFont(f, s, fl)
			if missing[f] then return false end
			self.file, self.size, self.flags = f, s, fl
			return true
		end
		function o:SetTextColor(...) self.color = { ... } end
		return o
	end
	function CreateFontFamily(name, members)
		assert(not _G[name], "a name of its own")
		local family = object(members[1].file, members[1].height, members[1].flags)
		family.members = {}
		for _, m in ipairs(members) do
			assert(m.file and not missing[m.file] and m.height and m.flags, "a member with a file the game has")
			family.members[m.alphabet] = object(m.file, m.height, m.flags)
		end
		function family:GetFontObjectForAlphabet(alphabet) return self.members[alphabet] end
		_G[name] = family
		return family
	end
	-- (a text that keeps to a file of its own after SetFont, as the game's do)
	local function text()
		local fs = { color = { 1, .8, 0, 1 }, justify = "RIGHT", shadow = { 1, -1 } }
		function fs:SetFont(f) if missing[f] then return false end self.pinned = f return true end
		function fs:SetFontObject(o) self.object, self.color, self.justify, self.shadow = o, { 1, 1, 1, 1 }, "CENTER", { 0, 0 } end
		function fs:GetFontObject() return self.object end
		function fs:GetTextColor() return unpack(self.color) end
		function fs:SetTextColor(...) self.color = { ... } end
		function fs:GetJustifyH() return self.justify end
		function fs:SetJustifyH(j) self.justify = j end
		function fs:GetShadowOffset() return unpack(self.shadow) end
		function fs:SetShadowOffset(...) self.shadow = { ... } end
		return fs
	end
	function UIParent:CreateFontString() return text() end
	local en = {}
	load("LibDanpielUI.lua", "any", en)
	local ui = en.DanpielUI
	assert(ui ~= UI, "a library of its own for this client")
	local fs = text()
	assert(ui:Font(fs, 14) and not fs.pinned)
	local m = fs.object.members
	assert(m.roman.file == STANDARD_TEXT_FONT and m.russian.file == CYR and m.russian.size == 14, "Russian letters have their file")
	assert(fs.color[2] == .8 and fs.justify == "RIGHT" and fs.shadow[1] == 1, "the text's colour, side and shadow stay")
	local again = text()
	ui:Font(again, 14)
	assert(again.object == fs.object, "one family for a font and size")
	-- a file of the addon's own the game has not read yet: the game's letters meanwhile, that file in place once it loads
	local late = text()
	ui:Font(late, 12, "", OWN, true)
	m = late.object.members
	assert(m.roman.file == STANDARD_TEXT_FONT and m.russian.file == CYR and not ui:FontLoads(OWN))
	missing[OWN] = nil
	assert(not ui:FontLoads(OWN), "not asked again at once")
	clock = clock + 2
	assert(ui:FontLoads(OWN) and m.roman.file == OWN and m.russian.file == OWN and m.korean.file ~= OWN)
	-- a file not known to have Cyrillic leaves it to the game's
	local latin = text()
	ui:Font(latin, 12, "", "latin.ttf")
	assert(latin.object.members.roman.file == "latin.ttf" and latin.object.members.russian.file == CYR)
	-- a button's label: a font object of its own, its colour on every alphabet
	local label = ui:FontObject(12, 1, 1, 1, .3)
	assert(label ~= ui:FontObject(12, 1, 1, 1, .7) and label.members.russian.file == CYR)
	assert(label.color[4] == .3 and label.members.russian.color[4] == .3)
	-- a client without families: a file for everything, the game's where the asked one does not load
	CreateFontFamily = nil
	local plain = text()
	missing["gone.ttf"] = true
	assert(ui:Font(plain, 12, "", "gone.ttf") and plain.pinned == STANDARD_TEXT_FONT)
	print("Fonts: every alphabet on an English client: ok")
end
