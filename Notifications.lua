-- Utils/Notifications.lua : Toast แจ้งเตือนมุมขวาบน
local N = {}
local C, Theme, State, holder, Logger
local kinds

function N.Init(ctx)
	C, Theme, State, Logger = ctx.C, ctx.Theme, ctx.State, ctx.Logger
	kinds = { info = Theme.Accent, success = Theme.Colors.Ok, warn = Theme.Colors.Warn, error = Theme.Colors.Err }
	holder = C.New("Frame", {
		Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(270, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 50,
	}, ctx.gui)
	C.List(holder, 6)
end

-- eventKey (ถ้ามี) จะถูกกรองตามหน้า "การแจ้งเตือน"
function N.Send(kind, text, eventKey)
	if eventKey and State.Get("notify")[eventKey] == false then return end
	Logger.Log(kind == "error" and "error" or "info", text)
	if not holder then return end
	local children = holder:GetChildren()
	local count = 0
	for _, c in ipairs(children) do if c:IsA("Frame") then count += 1 end end
	if count >= 4 then for _, c in ipairs(children) do if c:IsA("Frame") then c:Destroy(); break end end end

	local wrap = C.New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), ClipsDescendants = true, ZIndex = 50 }, holder)
	local toast = C.New("Frame", { Position = UDim2.new(1, 20, 0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Theme.Colors.Panel, BackgroundTransparency = 0.1, ZIndex = 50 }, wrap)
	C.Round(toast, 8); C.Stroke(toast, false, 1, 0.3)
	local bar = C.New("Frame", { Size = UDim2.new(0, 4, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = kinds[kind] or Theme.Accent, ZIndex = 51 }, toast)
	C.Round(bar, 2)
	C.Label(toast, text, 13, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -26, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 51 })
	C.Tween(toast, { Position = UDim2.new(0, 0, 0, 0) }, 0.25)

	if State.Get("sound") then
		local id = C.Asset("Assets/notify.mp3") -- ใส่ไฟล์เสียงเองได้ ถ้าไม่มีไฟล์จะไม่เล่นเสียง
		if id then
			local s = Instance.new("Sound"); s.SoundId = id; s.Volume = 0.5; s.Parent = holder
			s:Play(); task.delay(3, function() s:Destroy() end)
		end
	end
	task.delay(4, function()
		if wrap.Parent then
			C.Tween(toast, { Position = UDim2.new(1, 20, 0, 0) }, 0.25)
			task.wait(0.3)
			wrap:Destroy()
		end
	end)
end
return N
