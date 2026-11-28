-- BALL KUN MAHANAKHON AI AUTO HUB V7 | Data/Config.lua
return {
	Name = "BALL KUN MAHANAKHON AI AUTO HUB V7",
	Short = "BALL KUN VV1",
	Version = "7.0.0-phase2",
	Author = "BALL KUN",
	Slogan = "PLAY SMARTER • FARM FASTER • BE STRONGER",
	Root = "BALL_KUN_V7",
	SaveFile = "BALL_KUN_V7/settings.json",

	-- IMAGE 1 = Loading, IMAGE 2 = Cover, IMAGE 3 = Background (ห้ามสลับ)
	Assets = {
		Loading = "Assets/loading.png", -- 1672x941 (16:9)
		Cover = "Assets/cover.jpg",
		Background = "Assets/background.png", -- ครึ่งขวาของภาพที่ 3 (ตัดไว้แล้ว)
	},

	Accents = {
		{ id = "green", name = "เขียวนีออน", color = Color3.fromRGB(57, 255, 20) },
		{ id = "cyan", name = "ฟ้าไซเบอร์", color = Color3.fromRGB(0, 229, 255) },
		{ id = "purple", name = "ม่วงนีออน", color = Color3.fromRGB(190, 90, 255) },
		{ id = "red", name = "แดงเลือด", color = Color3.fromRGB(255, 60, 70) },
	},

	Menu = {
		{ id = "home", kind = "page", glyph = "H", name = "หน้าหลัก", desc = "ภาพรวมระบบและสถิติจริงของเครื่อง" },
		{ id = "ai", kind = "feature", glyph = "AI", name = "ศูนย์ควบคุม AI", desc = "วิเคราะห์ผู้เล่น รถ งาน และเลือกแผนงานที่คุ้มที่สุด", settings = { { "ความถี่วิเคราะห์ (วินาที)", "aiInterval", 1, 30, 1 } } },
		{ id = "farm", kind = "feature", glyph = "F", name = "ฟาร์มอัตโนมัติ", desc = "ผู้ช่วยงานต่าง ๆ เฉพาะระบบที่เกมอนุญาต", settings = { { "หน่วงระหว่างงาน (วินาที)", "farmDelay", 0, 10, 1 } } },
		{ id = "vehicle", kind = "feature", glyph = "C", name = "ระบบรถ", desc = "เติมน้ำมัน ซ่อม ตรวจสอบรถจากข้อมูลจริง", settings = { { "เติมน้ำมันเมื่อต่ำกว่า (%)", "fuelThreshold", 5, 80, 5 }, { "ซ่อมเมื่อต่ำกว่า (%)", "repairThreshold", 5, 80, 5 } } },
		{ id = "navigation", kind = "feature", glyph = "N", name = "ระบบนำทาง", desc = "คำนวณเส้นทางและตรวจจับการติดขัด", settings = { { "เวลาตรวจว่าติด (วินาที)", "stuckSeconds", 2, 30, 1 } } },
		{ id = "performance", kind = "feature", glyph = "FPS", name = "เพิ่มประสิทธิภาพ FPS", desc = "ลดกราฟิกฝั่งเครื่องเรา ไม่แตะฟิสิกส์หรือ Collision", preset = true },
		{ id = "mapcleaner", kind = "feature", glyph = "M", name = "ลบสิ่งรกสายตา", desc = "ซ่อนวัตถุฝั่ง Client เท่านั้น และคืนค่าได้" },
		{ id = "piston", kind = "feature", glyph = "P", name = "ระบบลูกสูบ", desc = "ตรวจร้านลูกสูบ ราคา และแจ้งเตือนสินค้าใหม่", settings = { { "งบประมาณสูงสุด (k)", "pistonBudget", 0, 1000, 10 } } },
		{ id = "notify", kind = "page", glyph = "!", name = "การแจ้งเตือน", desc = "เลือกเหตุการณ์ที่ต้องการให้แจ้ง" },
		{ id = "settings", kind = "page", glyph = "S", name = "ตั้งค่า", desc = "ธีม ขนาด ปุ่มลัด และการบันทึก" },
	},

	NotifyEvents = {
		{ "jobDone", "งานสำเร็จ" }, { "fuelLow", "รถน้ำมันใกล้หมด" }, { "needRepair", "รถต้องซ่อม" },
		{ "newItem", "พบสินค้าใหม่" }, { "error", "ระบบผิดพลาด" }, { "aiPlan", "AI เปลี่ยนแผน" }, { "stopped", "ระบบหยุดทำงาน" },
	},

	Defaults = {
		accent = "green", uiScale = 1, animations = true, sound = true, compact = false,
		hotkey = "RightShift", language = "th", autoSave = true,
		winX = 0.5, winY = 0.5, winW = 580, winH = 340,
		aiInterval = 5, farmDelay = 1, fuelThreshold = 25, repairThreshold = 30,
		stuckSeconds = 6, pistonBudget = 100, perfPreset = "BALANCED",
		notify = { jobDone = true, fuelLow = true, needRepair = true, newItem = true, error = true, aiPlan = true, stopped = true },
		features = {},
	},
}
