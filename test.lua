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
