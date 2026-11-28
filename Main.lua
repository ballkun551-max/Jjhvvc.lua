-- BALL KUN MAHANAKHON AI AUTO HUB V7 | Main.lua
-- วางโฟลเดอร์ BALL_KUN_V7 ไว้ใน workspace ของตัวรัน แล้วรัน:
--   loadstring(readfile("BALL_KUN_V7/Main.lua"))()
-- (หรือตั้ง getgenv().BALLKUN_BASE_URL = "https://.../BALL_KUN_V7/" เพื่อโหลดผ่านเน็ต)

local ROOT = "BALL_KUN_V7"
local Players = game:GetService("Players")
local env = (getgenv and getgenv()) or _G

if env.BALLKUN_V7 and env.BALLKUN_V7.Unload then pcall(env.BALLKUN_V7.Unload) end

local cache = {}
local DEFAULT_BASE = "https://raw.githubusercontent.com/ballkun551-max/Hhhvvccc.lua/main/"
local function fetch(url)
	local ok, res = pcall(game.HttpGet, game, url)
	if ok and type(res) == "string" and #res > 20 and not res:match("^404") then return res end
	return nil
end
-- หาไฟล์: ในเครื่องก่อน -> GitHub แบบมีโฟลเดอร์ -> GitHub แบบไฟล์รวมที่ราก (ชื่อไฟล์อย่างเดียว)
local function source(path)
	if type(isfile) == "function" and isfile(ROOT .. "/" .. path) then return readfile(ROOT .. "/" .. path) end
	local base = env.BALLKUN_BASE_URL or DEFAULT_BASE
	return fetch(base .. path) or fetch(base .. path:match("[^/]+$"))
end
local function Import(path, optional)
	if cache[path] ~= nil then return cache[path] end
	local src = source(path)
	if not src then
		if optional then return nil end
		error("ไม่พบไฟล์ " .. path)
	end
	local fn, err = loadstring(src, "=" .. path)
	if not fn then error(path .. ": " .. tostring(err)) end
	cache[path] = fn()
	return cache[path]
end

-- ฐานราก
local Config = Import("Data/Config.lua")
local Events = Import("Core/EventManager.lua")
local Logger = Import("Utils/Logger.lua"); Logger.Init(Events)
local State = Import("Core/StateManager.lua")
local Maid = Import("Utils/Cleanup.lua").new()
local Theme = Import("UI/Theme.lua")
local C = Import("UI/Components.lua")

-- ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "BALLKUN_V7"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.DisplayOrder = 999
do
	local parent
	if type(gethui) == "function" then pcall(function() parent = gethui() end) end
	if not parent then pcall(function() local t = Instance.new("Folder"); t.Parent = game:GetService("CoreGui"); t:Destroy(); parent = game:GetService("CoreGui") end) end
	gui.Parent = parent or Players.LocalPlayer:WaitForChild("PlayerGui")
end

State.Init(Config, Events, Logger)
C.Init(Theme, Maid, State, Config)

local ctx = { gui = gui, C = C, Theme = Theme, State = State, Events = Events, Config = Config, Maid = Maid, Logger = Logger, Alive = true, Import = Import }

local Notifications = Import("Utils/Notifications.lua")
Notifications.Init(ctx)
ctx.Notify = Notifications.Send
ctx.Dashboard = Import("UI/Dashboard.lua")
ctx.SettingsUI = Import("UI/Settings.lua")
local MainUI = Import("UI/MainUI.lua")
local Loading = Import("UI/Loading.lua")

function ctx.Unload()
	ctx.Alive = false
	for id, on in pairs(State.Settings.features) do
		if on and State.Modules[id] and State.Modules[id].Stop then pcall(State.Modules[id].Stop) end
	end
	State.Save()
	Maid:Clean()
	gui:Destroy()
	env.BALLKUN_V7 = nil
end
env.BALLKUN_V7 = { Unload = ctx.Unload, Ctx = ctx }

-- โหลดจริงทีละขั้น (เปอร์เซ็นต์ = ขั้นที่เสร็จจริง)
-- ดาวน์โหลดภาพจาก GitHub ลงเครื่องครั้งแรก
do
	local base = env.BALLKUN_BASE_URL or DEFAULT_BASE
	if type(writefile) == "function" and type(isfile) == "function" then
		if type(makefolder) == "function" and type(isfolder) == "function" then
			if not isfolder(ROOT) then pcall(makefolder, ROOT) end
			if not isfolder(ROOT .. "/Assets") then pcall(makefolder, ROOT .. "/Assets") end
		end
		for _, p in pairs(Config.Assets) do
			local full = ROOT .. "/" .. p
			if not isfile(full) then
				local data = fetch(base .. p) or fetch(base .. p:match("[^/]+$"))
				if data and #data > 1000 then pcall(writefile, full, data) else Logger.Warn("ดาวน์โหลดภาพไม่สำเร็จ: " .. p) end
			end
		end
	end
end

local ld = Loading.Build(ctx)
local modulesFound = 0
local steps = {
	{ "กำลังตรวจสอบระบบ...", function()
		local caps = { writefile = type(writefile) == "function", getcustomasset = type(getcustomasset) == "function", gethui = type(gethui) == "function" }
		Logger.Info(("ความสามารถตัวรัน: writefile=%s getcustomasset=%s gethui=%s"):format(tostring(caps.writefile), tostring(caps.getcustomasset), tostring(caps.gethui)))
		if not caps.writefile then Logger.Warn("บันทึกการตั้งค่าไม่ได้ (ไม่มี writefile)") end
		if not caps.getcustomasset then Logger.Warn("แสดงภาพพื้นหลังไม่ได้ (ไม่มี getcustomasset)") end
	end },
	{ "กำลังโหลดการตั้งค่า...", function() end }, -- State.Init ทำไปแล้วก่อนแสดงหน้าโหลด
	{ "กำลังเตรียมทรัพยากร...", function()
		for name, path in pairs(Config.Assets) do
			if not C.Asset(path) then Logger.Warn("ไม่พบ/โหลดภาพไม่ได้: " .. name) end
		end
	end },
	{ "กำลังโหลดโมดูล...", function()
		for _, name in ipairs({ "AutoFarm", "Vehicle", "Performance", "MapCleaner", "Piston", "Navigation" }) do
			local ok, m = pcall(Import, "Modules/" .. name .. ".lua", true)
			if ok and type(m) == "function" then pcall(m, ctx); modulesFound += 1
			elseif not ok then Logger.Error("โหลดโมดูล " .. name .. " ไม่สำเร็จ: " .. tostring(m)) end
		end
		Logger.Info(("พบโมดูลที่ติดตั้ง %d ตัว"):format(modulesFound))
	end },
	{ "กำลังเตรียม AI Engine...", function()
		local ok, m = pcall(Import, "Core/AIEngine.lua", true)
		if ok and type(m) == "function" then pcall(m, ctx) else Logger.Warn("AI Engine ยังไม่ได้ติดตั้ง (Phase 3)") end
	end },
	{ "กำลังโหลด UI...", function() ctx.UI = MainUI.Build(ctx) end },
}
for i, s in ipairs(steps) do
	ld.Set((i - 1) / #steps, s[1])
	local ok, err = pcall(s[2])
	if not ok then Logger.Error(s[1] .. " ล้มเหลว: " .. tostring(err)) end
	task.wait(0.15)
end
ld.Set(1, "พร้อมใช้งาน")
task.wait(0.4)
ld.Close()
ctx.Notify("success", Config.Short .. " พร้อมใช้งาน")
