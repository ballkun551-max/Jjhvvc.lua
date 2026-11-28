-- UI/Settings.lua : หน้าตั้งค่า + หน้าการแจ้งเตือน
local UIS = game:GetService("UserInputService")
local P = {}

function P.Build(page, ctx)
	local C, T, S, Cfg = ctx.C, ctx.Theme, ctx.State, ctx.Config
	local Col = T.Colors

	-- ธีม
	local theme = C.Card(page)
	C.Label(theme, "สีธีม", 14, { Font = Enum.Font.GothamBold })
	local row = C.Row(theme, 40)
	C.New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local btns = {}
	local function mark()
		for id, b in pairs(btns) do b.UIStroke.Thickness = (S.Get("accent") == id) and 3 or 1 end
	end
	for _, a in ipairs(Cfg.Accents) do
		local b = C.New("TextButton", { Text = a.name, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Col.OnAccent, BackgroundColor3 = a.color, AutoButtonColor = false, Size = UDim2.new(1 / #Cfg.Accents, -5, 1, 0) }, row)
		C.Round(b, 8)
		local st = C.New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1 }, b)
		b.Activated:Connect(function() S.Set("accent", a.id); mark() end)
		btns[a.id] = b
	end
	mark()

	-- ขนาด + โหมด
	local ui = C.Card(page)
	C.Label(ui, "หน้าตา", 14, { Font = Enum.Font.GothamBold })
	C.Slider(ui, "ขนาด UI", 0.7, 1.4, 0.05, S.Get("uiScale"), function(v) S.Set("uiScale", v) end, function(v) return ("%d%%"):format(v * 100 + 0.5) end)
	C.ToggleRow(ui, "โหมดกะทัดรัด", "เมนูซ้ายเหลือเฉพาะไอคอน", "compact")
	C.ToggleRow(ui, "แอนิเมชัน", nil, "animations")
	C.ToggleRow(ui, "เสียงแจ้งเตือน", "ต้องวางไฟล์ Assets/notify.mp3 ไว้เอง", "sound")
	C.ToggleRow(ui, "บันทึกอัตโนมัติ", nil, "autoSave")

	-- ปุ่มลัด
	local hk = C.Card(page)
	C.Label(hk, "ปุ่มลัด (PC) สำหรับซ่อน/แสดงหน้าต่าง", 14, { Font = Enum.Font.GothamBold })
	local hkBtn
	hkBtn = C.Button(hk, S.Get("hotkey"), function()
		hkBtn.Text = "กดปุ่มที่ต้องการ... (Esc = ยกเลิก)"
		local c; c = UIS.InputBegan:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
			c:Disconnect()
			if i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= Enum.KeyCode.Unknown then S.Set("hotkey", i.KeyCode.Name) end
			hkBtn.Text = S.Get("hotkey")
		end)
	end)
	C.Label(hk, "ภาษา: ไทย (เวอร์ชันนี้รองรับภาษาไทยภาษาเดียว) • บนมือถือใช้ปุ่มลอย BK แทนปุ่มลัด", 11, { TextColor3 = Col.Sub })

	-- ระบบ
	local sys = C.Card(page)
	C.Label(sys, "ระบบ", 14, { Font = Enum.Font.GothamBold })
	C.Button(sys, "บันทึกตอนนี้", function()
		if S.Save() then ctx.Notify("success", "บันทึกการตั้งค่าแล้ว") else ctx.Notify("warn", "ตัวรันนี้ไม่รองรับการบันทึกไฟล์") end
	end)
	local armed = false
	C.Button(sys, "รีเซ็ตการตั้งค่าทั้งหมด (กดสองครั้ง)", function(b)
		if not armed then
			armed = true; b.Text = "กดอีกครั้งเพื่อยืนยันรีเซ็ต"
			task.delay(3, function() armed = false; if b.Parent then b.Text = "รีเซ็ตการตั้งค่าทั้งหมด (กดสองครั้ง)" end end)
		else
			armed = false; S.Reset(); ctx.Notify("success", "รีเซ็ตเรียบร้อย")
			b.Text = "รีเซ็ตการตั้งค่าทั้งหมด (กดสองครั้ง)"
		end
	end, { danger = true })
	C.Button(sys, "ปิดสคริปต์และคืนค่าทั้งหมด (Unload)", function() ctx.Unload() end, { danger = true })
end

function P.BuildNotify(page, ctx)
	local C, S, Cfg = ctx.C, ctx.State, ctx.Config
	local card = C.Card(page)
	C.Label(card, "เลือกเหตุการณ์ที่ต้องการให้แจ้งเตือน", 14, { Font = Enum.Font.GothamBold })
	for _, e in ipairs(Cfg.NotifyEvents) do
		local key, name = e[1], e[2]
		local r = C.Row(card, 36)
		C.Label(r, name, 14, { Size = UDim2.new(1, -64, 1, 0), AutomaticSize = Enum.AutomaticSize.None, TextYAlignment = Enum.TextYAlignment.Center })
		local t = C.Toggle(r, S.Get("notify")[key] ~= false, function(v, o)
			local n = S.Get("notify"); n[key] = v
			S.Settings.notify = n; ctx.Events.Get("Setting"):Fire("notify", n); S.Save()
			o.Set(v)
		end)
		t.Button.AnchorPoint = Vector2.new(1, 0.5); t.Button.Position = UDim2.new(1, 0, 0.5, 0)
	end
	C.Button(card, "ทดสอบการแจ้งเตือน", function() ctx.Notify("info", "ทดสอบ: ระบบแจ้งเตือนทำงานปกติ") end, { primary = true })
end
return P
