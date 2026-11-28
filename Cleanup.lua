-- Utils/Cleanup.lua : Maid ป้องกัน Memory Leak
local Cleanup = {}
Cleanup.__index = Cleanup
function Cleanup.new() return setmetatable({ _t = {} }, Cleanup) end
function Cleanup:Add(x) table.insert(self._t, x); return x end
function Cleanup:Clean()
	for i = #self._t, 1, -1 do
		local x = self._t[i]
		pcall(function()
			local ty = typeof(x)
			if ty == "RBXScriptConnection" then x:Disconnect()
			elseif ty == "Instance" then x:Destroy()
			elseif ty == "function" then x()
			elseif ty == "table" and x.Disconnect then x:Disconnect()
			elseif ty == "table" and x.Destroy then x:Destroy() end
		end)
		self._t[i] = nil
	end
end
return Cleanup
