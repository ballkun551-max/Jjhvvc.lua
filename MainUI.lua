-- UI/MainUI.lua : หน้าต่างหลัก (ลาก/ย่อ/ขยาย/ปรับขนาด/ซ่อน/Compact)
local UIS = game:GetService("UserInputService")
local M = {}

function M.Build(ctx)
	local C, T, S, Cfg, gui = ctx.C, ctx.Theme, ctx.State, ctx.Config, ctx.gui
	local Col = T.Colors
	local TITLE = 40
	local minimized, maximized, hidden = false, false, false

	local root = C.New("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Col.Bg, ClipsDescendants = true, Position = UDim2.fromScale(S.Get("winX"), S.Get("winY")), Size = UDim2.fromOffset(580, 340) }, gui)
	C.Round(root, 12); C.Stroke(root, true, 1.5, 0.1)
	local scale = C.New("UIScale", { Scale = S.Get("uiScale") }, root)

	local bgImg = C.Asset(Cfg.Assets.Background)
	if bgImg then C.New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = bgImg, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.1, ZIndex = 0 }, root) end
	C.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, ZIndex = 0 }, root)

	-- Title bar
	local bar = C.New("Frame", { Size = UDim2.new(1, 0, 0, TITLE), BackgroundColor3 = Col.Panel, BackgroundTransparency = 0.15, Active = true }, root)
	local logo = C.New("TextLabel", { Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(26, 26), Text = "BK", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Col.OnAccent }, bar)
	T.Bind(logo, "BackgroundColor3"); C.Round(logo, 6)
	local ttl = C.Label(bar, Cfg.Short, 15, { Position = UDim2.fromOffset(42, 3), Size = UDim2.new(1, -160, 0, 18), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBlack })
	T.Bind(ttl, "TextColor3")
	C.Label(bar, "AI AUTO HUB V7", 10, { Position = UDim2.fromOffset(42, 21), Size = UDim2.new(1, -160, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub })

	local function tbtn(txt, x)
		local b = C.New("TextButton", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Col.Text, BackgroundColor3 = Col.Panel2, AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(34, 28) }, bar)
		C.Round(b, 6); return b
	end
	local bHide, bMax, bMin = tbtn("×", -6), tbtn("□", -44), tbtn("–", -82)

	-- Body
	local body = C.New("Frame", { Position = UDim2.fromOffset(0, TITLE), Size = UDim2.new(1, 0, 1, -TITLE), BackgroundTransparency = 1 }, root)
	local side = C.New("ScrollingFrame", { Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, body)
	C.List(side, 4)
	local content = C.New("Frame", { BackgroundTransparency = 1, ClipsDescendants = true }, body)

	local pages, navBtns, current = {}, {}, nil
	local function isCompact()
		return S.Get("compact") or (root.Size.X.Offset < 470)
	end
	local function layout()
		local sbW = isCompact() and 46 or 150
		side.Size = UDim2.new(0, sbW, 1, -12)
		content.Position = UDim2.fromOffset(sbW + 12, 6)
		content.Size = UDim2.new(1, -(sbW + 18), 1, -12)
		for _, n in pairs(navBtns) do n.label.Visible = not isCompact() end
	end

	local function refreshNav()
		for id, n in pairs(navBtns) do
			local sel = id == current
			n.btn.BackgroundColor3 = sel and T.Accent or Col.Panel
			n.btn.BackgroundTransparency = sel and 0.78 or 0.3
			n.stroke.Transparency = sel and 0 or 0.8
		end
	end

	-- สร้างหน้า (lazy)
	local function buildFeature(pg, item)
		local id = item.id
		local card = C.Card(pg)
		local top = C.Row(card, 58)
		C.Label(top, item.name, 17, { Size = UDim2.new(1, -64, 0, 22), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBold })
		C.Label(top, item.desc, 11, { Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, -64, 0, 32), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub })
		local st = C.Row(card, 20)
		local dot = C.New("Frame", { Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Col.Sub }, st); C.Round(dot, 5)
		local stL = C.Label(st, "", 12, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0), AutomaticSize = Enum.AutomaticSize.None })
		local tog
		local kindColor = { ok = Col.Ok, info = Col.Sub, none = Col.Warn, error = Col.Err }
		local function refresh()
			local txt, kind = S.Status(id)
			stL.Text = "สถานะ: " .. txt; dot.BackgroundColor3 = kindColor[kind] or Col.Sub
			tog.Set(S.IsEnabled(id))
			tog.Button.BackgroundTransparency = S.IsReady(id) and 0 or 0.5
		end
		tog = C.Toggle(top, S.IsEnabled(id), function(v, o)
			local ok, err = S.SetEnabled(id, v)
			if ok then ctx.Notify("success", item.name .. (v and " เปิดแล้ว" or " ปิดแล้ว"))
			else ctx.Notify("warn", item.name .. ": " .. (err or "เปิดไม่ได้")) end
			refresh()
		end)
		tog.Button.AnchorPoint = Vector2.new(1, 0); tog.Button.Position = UDim2.new(1, 0, 0, 4)
		refresh()
		ctx.Maid:Add(ctx.Events.Get("ModuleChanged"):Connect(function() if pg.Parent then refresh() end end))
		ctx.Maid:Add(ctx.Events.Get("Feature"):Connect(function() if pg.Parent then refresh() end end))
		task.spawn(function() -- อัปเดตสถานะสด (ถ้าโมดูลมี GetStatus)
			while pg.Parent and ctx.Alive do task.wait(1); if pg.Visible then refresh() end end
		end)

		if item.settings or item.preset then
			local cfgc = C.Card(pg)
			C.Label(cfgc, "ตั้งค่าเพิ่มเติม", 14, { Font = Enum.Font.GothamBold })
			if item.preset then
				local r = C.Row(cfgc, 40)
				C.New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, r)
				local pb = {}
				local function mark() for k, b in pairs(pb) do b.UIStroke.Thickness = (S.Get("perfPreset") == k) and 3 or 1 end end
				for _, k in ipairs({ "LOW", "BALANCED", "HIGH" }) do
					local b = C.Button(r, k, function() S.Set("perfPreset", k); mark() end, { Size = UDim2.new(1 / 3, -4, 1, 0) })
					pb[k] = b
				end
				mark()
			end
			for _, s in ipairs(item.settings or {}) do
				C.Slider(cfgc, s[1], s[3], s[4], s[5], S.Get(s[2]), function(v) S.Set(s[2], v) end)
			end
		end
	end

	local function getPage(item)
		if pages[item.id] then return pages[item.id] end
		local pg = C.New("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, BorderSizePixel = 0 }, content)
		T.Bind(pg, "ScrollBarImageColor3")
		C.List(pg, 8); C.New("UIPadding", { PaddingRight = UDim.new(0, 6) }, pg)
		local ok, err = pcall(function()
			if item.id == "home" then ctx.Dashboard.Build(pg, ctx)
			elseif item.id == "settings" then ctx.SettingsUI.Build(pg, ctx)
			elseif item.id == "notify" then ctx.SettingsUI.BuildNotify(pg, ctx)
			else buildFeature(pg, item) end
		end)
		if not ok then
			ctx.Logger.Error("สร้างหน้า " .. item.id .. " ไม่สำเร็จ: " .. tostring(err))
			C.Label(pg, "หน้านี้โหลดไม่สำเร็จ ดูบันทึกการทำงาน", 14, { TextColor3 = Col.Err })
		end
		pages[item.id] = pg
		return pg
	end

	local function show(item)
		current = item.id
		for id, pg in pairs(pages) do pg.Visible = (id == item.id) end
		getPage(item).Visible = true
		refreshNav()
	end

	for idx, item in ipairs(Cfg.Menu) do
		local b = C.New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Col.Panel, BackgroundTransparency = 0.3, LayoutOrder = idx }, side)
		C.Round(b, 8)
		local stroke = C.New("UIStroke", { Thickness = 1, Transparency = 0.8 }, b); T.Bind(stroke, "Color")
		local chip = C.New("TextLabel", { Position = UDim2.fromOffset(4, 6), Size = UDim2.fromOffset(34, 28), Text = item.glyph, Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Col.OnAccent }, b)
		T.Bind(chip, "BackgroundColor3"); C.Round(chip, 6)
		local lbl = C.Label(b, item.name, 13, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -48, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd })
		b.Activated:Connect(function() show(item) end)
		navBtns[item.id] = { btn = b, label = lbl, stroke = stroke }
	end
	T.Listen(function() if root.Parent == nil then return false end; refreshNav() end)

	-- ขนาด/ตำแหน่ง
	local resize = C.New("TextButton", { Text = "◢", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Col.Sub, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(26, 26), ZIndex = 10 }, root)
	local function apply()
		local sc, vw, vh = scale.Scale, gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		local maxW, maxH = vw / sc - 16, vh / sc - 16
		local w, h
		if maximized then w, h = maxW, maxH; root.Position = UDim2.fromScale(0.5, 0.5)
		else
			w = math.clamp(S.Get("winW"), math.min(380, maxW), maxW)
			h = math.clamp(S.Get("winH"), math.min(240, maxH), maxH)
		end
		if minimized then h = TITLE end
		root.Size = UDim2.fromOffset(w, h)
		body.Visible = not minimized
		resize.Visible = not minimized and not maximized
		layout()
	end

	local c0, w0, h0
	C.Drag(bar, function() c0 = root.AbsolutePosition + root.AbsoluteSize / 2 end, function(dx, dy)
		if maximized then return end
		local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		root.Position = UDim2.fromScale(math.clamp((c0.X + dx) / vw, 0.05, 0.95), math.clamp((c0.Y + dy) / vh, 0.05, 0.95))
	end, function(moved)
		if moved and not maximized then
			local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
			local c = root.AbsolutePosition + root.AbsoluteSize / 2
			S.Set("winX", c.X / vw); S.Set("winY", c.Y / vh)
		end
	end)
	C.Drag(resize, function() w0, h0 = root.Size.X.Offset, root.Size.Y.Offset; c0 = root.AbsolutePosition + root.AbsoluteSize / 2 end, function(dx, dy)
		local sc, vw, vh = scale.Scale, gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		local nw = math.clamp(w0 + dx / sc, 380, vw / sc - 16)
		local nh = math.clamp(h0 + dy / sc, 240, vh / sc - 16)
		root.Size = UDim2.fromOffset(nw, nh)
		root.Position = UDim2.fromScale((c0.X + (nw - w0) * sc / 2) / vw, (c0.Y + (nh - h0) * sc / 2) / vh)
		layout()
	end, function(moved)
		if moved then
			S.Set("winW", root.Size.X.Offset); S.Set("winH", root.Size.Y.Offset)
			local vw, vh = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
			local c = root.AbsolutePosition + root.AbsoluteSize / 2
			S.Set("winX", c.X / vw); S.Set("winY", c.Y / vh)
		end
	end)

	-- ซ่อน/แสดง + ปุ่มลอย (มือถือ)
	local float = C.New("TextButton", { Text = "BK", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = Col.OnAccent, Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 14, 0.4, 0), Visible = false, ZIndex = 60, AutoButtonColor = false }, gui)
	T.Bind(float, "BackgroundColor3"); C.Round(float, 24); C.Stroke(float, false, 2, 0)
	local function setHidden(h)
		hidden = h; root.Visible = not h; float.Visible = h
	end
	bHide.Activated:Connect(function() setHidden(true) end)
	local fs
	C.Drag(float, function() fs = float.AbsolutePosition end, function(dx, dy)
		float.Position = UDim2.fromOffset(fs.X + dx, fs.Y + dy)
	end, function() end)
	float.Activated:Connect(function()
		-- ถ้าเพิ่งลากให้ไม่เปิด: เทียบตำแหน่งเริ่มต้น
		if fs and (float.AbsolutePosition - fs).Magnitude > 6 then fs = nil; return end
		setHidden(false)
	end)
	bMin.Activated:Connect(function() minimized = not minimized; if minimized then maximized = false end; apply() end)
	bMax.Activated:Connect(function() maximized = not maximized; if maximized then minimized = false end; apply() end)
	ctx.Maid:Add(UIS.InputBegan:Connect(function(i, gp)
		if gp or i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if i.KeyCode.Name == S.Get("hotkey") then setHidden(not hidden) end
	end))
	ctx.Maid:Add(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(apply))

	-- ตอบสนองต่อการตั้งค่า
	local function applyAccent()
		for _, a in ipairs(Cfg.Accents) do if a.id == S.Get("accent") then T.SetAccent(a.color) end end
	end
	ctx.Maid:Add(ctx.Events.Get("Setting"):Connect(function(key)
		if key == "accent" or key == "*" then applyAccent() end
		if key == "uiScale" or key == "*" then scale.Scale = S.Get("uiScale"); apply() end
		if key == "compact" or key == "*" then layout() end
		if key == "*" then
			root.Position = UDim2.fromScale(S.Get("winX"), S.Get("winY")); apply()
		end
	end))

	applyAccent(); apply(); show(Cfg.Menu[1])
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then ctx.Notify("info", "แตะปุ่ม × เพื่อซ่อน แล้วแตะปุ่ม BK เพื่อเปิดใหม่") end
	return { Root = root, Float = float }
end
return M
