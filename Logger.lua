-- Utils/Logger.lua
local Logger = { Entries = {}, Max = 200 }
local Events
function Logger.Init(events) Events = events end
function Logger.Log(level, msg)
	local e = { t = os.date("%H:%M:%S"), level = level, msg = tostring(msg) }
	table.insert(Logger.Entries, e)
	if #Logger.Entries > Logger.Max then table.remove(Logger.Entries, 1) end
	if Events then Events.Get("Log"):Fire(e) end
	print(("[BALL KUN][%s] %s"):format(level, e.msg))
end
function Logger.Info(m) Logger.Log("info", m) end
function Logger.Warn(m) Logger.Log("warn", m) end
function Logger.Error(m) Logger.Log("error", m) end
return Logger
