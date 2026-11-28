-- UI/Loading.lua : หน้าโหลด (IMAGE 1) เปอร์เซ็นต์มาจากขั้นตอนจริงเท่านั้น
local Loading = {}

function Loading.Build(ctx)
	local C, Theme, Config = ctx.C, ctx.Theme, ctx.Config
	local root = C.New("Frame", { Name = "Loading", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 100, Active = true }, ctx.gui)
	local box = C.New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100 }, root)
	C.New("UIAspectRatioConstraint", { AspectRatio = 1672 / 941, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width }, box)

	local img = C.Asset(Config.Assets.Loading)
	if img then
		C.New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = img, ScaleType = Enum.ScaleType.Stretch, ZIndex = 100 }, box)
	else
		local t = C.Label(box, "BALL KUN VV1", 40, { Size = UDim2.fromScale(1, 0.3), Position = UDim2.fromScale(0, 0.3), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBlack, ZIndex = 101 })
		Theme.Bind(t, "TextColor3")
	end

	-- แผ่นดำปิดแถบ 72% / ข้อความที่ฝังมากับภาพ แล้ววางแถบจริงทับ
	local barBack = C.New("Frame", { Position = UDim2.fromScale(0.224, 0.752), Size = UDim2.fromScale(0.552, 0.095), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 102 }, box)
	C.Round(barBack, 18); C.Stroke(barBack, true, 2, 0)
	local inner = C.New("Frame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 103 }, barBack)
	local fill = C.New("Frame", { Size = UDim2.new(0, 0, 1, 0), ZIndex = 103 }, inner)
	Theme.Bind(fill, "BackgroundColor3"); C.Round(fill, 14)
	local pct = C.Label(inner, "กำลังโหลด... 0%", 20, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, TextScaled = true, ZIndex = 105, TextColor3 = Color3.new(1, 1, 1) })
	C.New("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 8 }, pct)

	local status = C.New("Frame", { Position = UDim2.fromScale(0.25, 0.858), Size = UDim2.fromScale(0.5, 0.06), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 102 }, box)
	C.Round(status, 8)
	local st = C.Label(status, "", 16, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextScaled = true, Font = Enum.Font.GothamBold, ZIndex = 103 })
	Theme.Bind(st, "TextColor3")
	C.New("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 8 }, st)

	local self = {}
	function self.Set(p, text)
		p = math.clamp(p, 0, 1)
		C.Tween(fill, { Size = UDim2.new(p, 0, 1, 0) }, 0.25)
		pct.Text = ("กำลังโหลด... %d%%"):format(math.floor(p * 100 + 0.5))
		if text then st.Text = text end
	end
	function self.Close()
		C.Tween(root, { BackgroundTransparency = 1 }, 0.3)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("ImageLabel") then C.Tween(d, { ImageTransparency = 1 }, 0.3) end
		end
		task.delay(0.35, function() root:Destroy() end)
	end
	return self
end
return Loading
