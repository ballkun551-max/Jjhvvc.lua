-- UI/Dashboard.lua : หน้าหลัก แสดงข้อมูลจริงจากเครื่อง/เกมเท่านั้น
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Players = game:GetService("Players")
local D = {}

function D.Build(page, ctx)
	local C, T, S, Cfg = ctx.C, ctx.Theme, ctx.State, ctx.Config
	local Col = T.Colors

	-- แบนเนอร์
	local banner = C.Card(page)
	local top = C.Row(banner, 76)
	local cover = C.Asset(Cfg.Assets.Cover)
	local textX = 0
	if cover then
		local im = C.New("ImageLabel", { Size = UDim2.fromOffset(70, 75), BackgroundTransparency = 1, Image = cover, ScaleType = Enum.ScaleType.Crop }, top)
		C.Round(im, 8); textX = 80
	end
	local n = C.Label(top, Cfg.Short, 22, { Position = UDim2.fromOffset(textX, 0), Size = UDim2.new(1, -textX, 0, 28), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBlack })
	T.Bind(n, "TextColor3")
	C.Label(top, "MAHANAKHON AI AUTO HUB V7  •  v" .. Cfg.Version, 11, { Position = UDim2.fromOffset(textX, 28), Size = UDim2.new(1, -textX, 0, 16), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub })
	C.Label(top, Cfg.Slogan, 11, { Position = UDim2.fromOffset(textX, 48), Size = UDim2.new(1, -textX, 0, 26), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBold })

	-- สถิติ
	local grid = C.New("Frame", { BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0) }, page)
	C.New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, 62), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local function stat(title)
		local f = C.New("Frame", { BackgroundColor3 = Col.Panel, BackgroundTransparency = 0.2 }, grid)
		C.Round(f, 8); C.Stroke(f, false, 1, 0.3)
		C.Label(f, title, 11, { Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 14), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub })
		local v = C.Label(f, "-", 20, { Position = UDim2.fromOffset(8, 22), Size = UDim2.new(1, -16, 0, 24), AutomaticSize = Enum.AutomaticSize.None, Font = Enum.Font.GothamBold })
		T.Bind(v, "TextColor3")
		C.Label(f, "จริง", 9, { Position = UDim2.fromOffset(8, 46), Size = UDim2.new(1, -16, 0, 12), AutomaticSize = Enum.AutomaticSize.None, TextColor3 = Col.Sub })
		return v
	end
	local vFps, vPing, vMem = stat("FPS"), stat("Ping (ms)"), stat("หน่วยความจำ (MB)")
	local vPl, vUp, vMod = stat("ผู้เล่นในเซิร์ฟ"), stat("เวลาที่เปิดใช้"), stat("โมดูลพร้อมใช้งาน")

	-- AI + คำอธิบายประเภทข้อมูล
	local ai = C.Card(page)
	C.Label(ai, "ศูนย์ AI", 14, { Font = Enum.Font.GothamBold })
	local aiStatus = C.Label(ai, "", 12, { TextColor3 = Col.Sub })
	C.Label(ai, "ประเภทข้อมูล: จริง = อ่านตรงจากเครื่อง/เกม  •  ประมาณการ = AI คำนวณเอง  •  ตรวจสอบไม่ได้ = ไม่มีข้อมูลรองรับ", 11, { TextColor3 = Col.Sub })

	-- Log
	local logCard = C.Card(page)
	C.Label(logCard, "บันทึกการทำงานล่าสุด", 14, { Font = Enum.Font.GothamBold })
	local logL = C.Label(logCard, "", 11, { TextColor3 = Col.Sub, Font = Enum.Font.Code })

	local features = {}
	for _, m in ipairs(Cfg.Menu) do if m.kind == "feature" then table.insert(features, m.id) end end

	local function refreshLog()
		local L, lines = ctx.Logger.Entries, {}
		for i = math.max(1, #L - 7), #L do lines[#lines + 1] = ("%s  %s"):format(L[i].t, L[i].msg) end
		logL.Text = #lines > 0 and table.concat(lines, "\n") or "ยังไม่มีบันทึก"
	end
	local function refreshAI()
		aiStatus.Text = S.IsReady("ai") and "AI Engine ติดตั้งแล้ว — ดูรายละเอียดที่เมนู ศูนย์ควบคุม AI" or "AI Engine ยังไม่ได้ติดตั้ง (สร้างใน Phase 3) — ตอนนี้ยังไม่มีการวิเคราะห์ใด ๆ"
	end
	refreshLog(); refreshAI()
	ctx.Maid:Add(ctx.Events.Get("Log"):Connect(function() if page.Parent then refreshLog() end end))
	ctx.Maid:Add(ctx.Events.Get("ModuleChanged"):Connect(refreshAI))

	-- FPS = เฉลี่ยจากเฟรมจริง
	local acc, frames, t0 = 0, 0, os.clock()
	ctx.Maid:Add(RunService.Heartbeat:Connect(function(dt)
		acc += dt; frames += 1
		if acc >= 0.5 then
			vFps.Text = tostring(math.floor(frames / acc + 0.5))
			acc, frames = 0, 0
			local okP, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
			vPing.Text = okP and tostring(math.floor(ping + 0.5)) or "N/A"
			local okM, mem = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
			vMem.Text = okM and tostring(math.floor(mem + 0.5)) or "N/A"
			vPl.Text = tostring(#Players:GetPlayers())
			local s = math.floor(os.clock() - t0)
			vUp.Text = ("%02d:%02d:%02d"):format(s // 3600, (s % 3600) // 60, s % 60)
			local n = 0
			for _, id in ipairs(features) do if S.IsReady(id) then n += 1 end end
			vMod.Text = ("%d / %d"):format(n, #features)
		end
	end))
end
return D
