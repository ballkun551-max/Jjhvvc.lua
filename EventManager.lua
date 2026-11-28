-- Core/EventManager.lua : Signal + ตัวจัดการ Event กลาง
local Event = {}
Event.__index = Event
function Event.new() return setmetatable({ _h = {} }, Event) end
function Event:Connect(fn)
	local h = { fn = fn }
	table.insert(self._h, h)
	return { Disconnect = function() h.dead = true end }
end
function Event:Fire(...)
	for i = #self._h, 1, -1 do
		local h = self._h[i]
		if h.dead then table.remove(self._h, i) else task.spawn(h.fn, ...) end
	end
end
local Manager = { _named = {} }
function Manager.Get(name)
	Manager._named[name] = Manager._named[name] or Event.new()
	return Manager._named[name]
end
Manager.New = Event.new
return Manager
