-- UI/Components.lua : ชิ้นส่วน UI ที่ใช้ซ้ำ (รองรับ Touch + Mouse)
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local C = {}
local Theme, Maid, State, Config
local Col

function C.Init(theme, maid, state, config)
	Theme, Maid, State, Config = theme, maid, state, config
	Col = theme.Colors
end

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do i[k] = v end
	if parent then i.Parent = parent end
	return i
end
C.New = new

local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end

function C.Tween(inst, props, t)
	if State and State.Get("animations") == false then
		for k, v in pairs(props) do inst[k] = v end
		return
	end
	TS:Create(inst, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

function C.Round(i, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, i) end
function C.Pad(i, p) return new("UIPadding", { PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p), PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p) }, i) end
function C.List(i, pad, dir)
	return new("UIListLayout", { Padding = UDim.new(0, pad or 6), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = dir or Enum.FillDirection.Vertical }, i)
end
function C.Stroke(i, accent, th, tr)
	local s = new("UIStroke", { Thickness = th or 1, Transparency = tr or 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, i)
	if accent then Theme.Bind(s, "Color") else s.Color = Col.Line end
	return s
end

-- ข้อความ (Gotham สำหรับอังกฤษ / ไทยใช้ฟอลแบ็กของระบบ)
function C.Label(parent, text, size, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextSize = size or 14, Font = Enum.Font.GothamMedium,
		TextColor3 = Col.Text, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
	}, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end

function C.Row(parent, h)
	return new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h or 36) }, parent)
end

function C.Card(parent)
	local f = new("Frame", { BackgroundColor3 = Col.Panel, BackgroundTransparency = 0.2, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0) }, parent)
	C.Round(f, 10); C.Stroke(f, false, 1, 0.3); C.Pad(f, 10); C.List(f, 8)
	return f
end

function C.Asset(path)
	if not (getcustomasset and isfile) then return nil end
	local full = Config.Root .. "/" .. path
	local ok, has = pcall(isfile, full)
	if not (ok and has) then return nil end
	local ok2, id = pcall(getcustomasset, full)
	return ok2 and id or nil
end

function C.Button(parent, text, cb, opts)
	opts = opts or {}
	local b = new("TextButton", {
		Text = text, Font = Enum.Font.GothamBold, TextSize = opts.size or 14, TextColor3 = Col.Text,
		BackgroundColor3 = Col.Panel2, AutoButtonColor = false, Size = opts.Size or UDim2.new(1, 0, 0, 40),
	}, parent)
	C.Round(b, 8)
	local stroke = C.Stroke(b, true, 1, 0.5)
	if opts.primary then Theme.Bind(b, "BackgroundColor3"); b.TextColor3 = Col.OnAccent end
	if opts.danger then b.BackgroundColor3 = Color3.fromRGB(70, 15, 15); stroke.Color = Col.Err end
	b.MouseEnter:Connect(function() C.Tween(stroke, { Transparency = 0 }, 0.1) end)
	b.MouseLeave:Connect(function() C.Tween(stroke, { Transparency = 0.5 }, 0.1) end)
	b.Activated:Connect(function() if cb then cb(b) end end)
	return b
end

-- Toggle: cb(newValue, obj) ต้องเรียก obj.Set(v) เองเมื่อยอมรับค่า
function C.Toggle(parent, value, cb)
	local btn = new("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(52, 28), BackgroundColor3 = Col.Off }, parent)
	C.Round(btn, 14)
	local knob = new("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1) }, btn)
	C.Round(knob, 11)
	local obj = { Value = value and true or false, Button = btn }
	local function render()
		C.Tween(btn, { BackgroundColor3 = obj.Value and Theme.Accent or Col.Off })
		C.Tween(knob, { Position = obj.Value and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3) })
	end
	function obj.Set(v) obj.Value = v and true or false; render() end
	btn.Activated:Connect(function() cb(not obj.Value, obj) end)
	Theme.Listen(function() if btn.Parent == nil then return false end; render() end)
	render()
	return obj
end

-- แถวชื่อ + คำอธิบาย + Toggle ผูกกับ State key
function C.ToggleRow(parent, title, desc, key)
	local row = C.Row(parent, desc and 48 or 36)
	C.Label(row, title, 14, { Size = UDim2.new(1, -64, 0, 20), AutomaticSize = Enum.AutomaticSize.None })
	if desc then C.Label(row, desc, 11, { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, -64, 0, 26), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub }) end
	local t = C.Toggle(row, State.Get(key), function(v, o) State.Set(key, v); o.Set(v) end)
	t.Button.AnchorPoint = Vector2.new(1, 0.5); t.Button.Position = UDim2.new(1, 0, 0.5, 0)
	return t
end

-- Slider (ลากด้วยนิ้ว/เมาส์ได้) คืน obj.Set(v)
function C.Slider(parent, title, min, max, step, value, cb, fmt)
	local h = C.Row(parent, 46)
	C.Label(h, title, 13, { Size = UDim2.new(0.7, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None })
	local val = C.Label(h, "", 13, { Size = UDim2.new(0.3, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold })
	Theme.Bind(val, "TextColor3")
	local bar = new("Frame", { Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Col.Off }, h)
	C.Round(bar, 3)
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0) }, bar); Theme.Bind(fill, "BackgroundColor3"); C.Round(fill, 3)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Color3.new(1, 1, 1), Position = UDim2.new(0, 0, 0.5, 0) }, bar)
	C.Round(knob, 9)
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 18), Size = UDim2.new(1, 0, 0, 28) }, h)
	local cur = value
	local function render(v)
		cur = v
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0); knob.Position = UDim2.new(a, 0, 0.5, 0)
		val.Text = fmt and fmt(v) or tostring(v)
	end
	local dragging, scroller, startInput = false, nil, nil
	local function fromX(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = min + a * (max - min)
		v = math.floor(v / step + 0.5) * step
		v = math.clamp(math.floor(v * 1000 + 0.5) / 1000, min, max)
		if v ~= cur then render(v); cb(v) end
	end
	hit.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		dragging, startInput = true, i
		scroller = hit:FindFirstAncestorOfClass("ScrollingFrame")
		if scroller then scroller.ScrollingEnabled = false end
		fromX(i.Position.X)
	end)
	Maid:Add(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i == startInput) then fromX(i.Position.X) end
	end))
	Maid:Add(UIS.InputEnded:Connect(function(i)
		if dragging and isPress(i) then dragging = false; if scroller then scroller.ScrollingEnabled = true end end
	end))
	render(value)
	return { Set = render }
end

-- ลากสิ่งของ: onStart(), onMove(dx,dy), onEnd(moved)
function C.Drag(handle, onStart, onMove, onEnd)
	local dragging, startPos, startInput, moved = false, nil, nil, false
	handle.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		dragging, startPos, startInput, moved = true, i.Position, i, false
		onStart()
		local c; c = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				c:Disconnect()
				if dragging then dragging = false; onEnd(moved) end
			end
		end)
	end)
	Maid:Add(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i == startInput) then
			local d = i.Position - startPos
			if math.abs(d.X) + math.abs(d.Y) > 6 then moved = true end
			if moved then onMove(d.X, d.Y) end
		end
	end))
end
return C
