-- Core/StateManager.lua : ตั้งค่า + สถานะฟีเจอร์ + บันทึกอัตโนมัติ
local HttpService = game:GetService("HttpService")
local S = { Settings = {}, Modules = {} }
local Config, Events, Logger
local saveQueued = false

local function deepCopy(t)
	if type(t) ~= "table" then return t end
	local c = {}
	for k, v in pairs(t) do c[k] = deepCopy(v) end
	return c
end
local function merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" and type(dst[k]) == "table" then merge(dst[k], v) else dst[k] = v end
	end
end
local function canFS()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

function S.Init(config, events, logger)
	Config, Events, Logger = config, events, logger
	S.Settings = deepCopy(Config.Defaults)
	if canFS() and isfile(Config.SaveFile) then
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(Config.SaveFile)) end)
		if ok and type(data) == "table" then merge(S.Settings, data); Logger.Info("โหลดการตั้งค่าที่บันทึกไว้แล้ว")
		else Logger.Warn("ไฟล์ตั้งค่าเสียหาย ใช้ค่าเริ่มต้นแทน") end
	end
end

function S.Save()
	if not canFS() then return false end
	if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(Config.Root) then pcall(makefolder, Config.Root) end
	local ok, err = pcall(function() writefile(Config.SaveFile, HttpService:JSONEncode(S.Settings)) end)
	if not ok then Logger.Error("บันทึกไม่สำเร็จ: " .. tostring(err)) end
	return ok
end

local function queueSave()
	if not S.Settings.autoSave or saveQueued then return end
	saveQueued = true
	task.delay(1, function() saveQueued = false; S.Save() end)
end

function S.Get(key) return S.Settings[key] end
function S.Set(key, value)
	if S.Settings[key] == value then return end
	S.Settings[key] = value
	Events.Get("Setting"):Fire(key, value)
	queueSave()
end
function S.Reset()
	S.Settings = deepCopy(Config.Defaults)
	Events.Get("Setting"):Fire("*", nil)
	S.Save()
end

-- โมดูลลงทะเบียนตัวเอง: handlers = { Start=fn, Stop=fn, GetStatus=fn }
function S.RegisterModule(id, handlers) S.Modules[id] = handlers; Events.Get("ModuleChanged"):Fire(id) end
function S.IsReady(id) return S.Modules[id] ~= nil end
function S.IsEnabled(id) return S.Settings.features[id] == true end
function S.SetEnabled(id, on)
	local m = S.Modules[id]
	if not m then return false, "โมดูลนี้ยังไม่ได้ติดตั้ง" end
	local ok, err = pcall(on and m.Start or m.Stop)
	if not ok then Logger.Error(id .. ": " .. tostring(err)); return false, tostring(err) end
	S.Settings.features[id] = on
	Events.Get("Feature"):Fire(id, on)
	queueSave()
	return true
end
function S.Status(id)
	local m = S.Modules[id]
	if not m then return "ยังไม่ติดตั้งโมดูล", "none" end
	if m.GetStatus then local ok, txt, kind = pcall(m.GetStatus); if ok then return txt, kind or "info" end end
	return S.IsEnabled(id) and "กำลังทำงาน" or "พร้อมใช้งาน", S.IsEnabled(id) and "ok" or "info"
end
return S
