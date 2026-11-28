-- UI/Theme.lua : สีธีม + ระบบ Bind สีหลัก (เปลี่ยนธีมได้ทันที)
local Theme = {
	Accent = Color3.fromRGB(57, 255, 20),
	Colors = {
		Bg = Color3.fromRGB(4, 8, 4),
		Panel = Color3.fromRGB(10, 18, 10),
		Panel2 = Color3.fromRGB(16, 28, 16),
		Line = Color3.fromRGB(40, 70, 40),
		Text = Color3.fromRGB(240, 255, 240),
		Sub = Color3.fromRGB(150, 175, 150),
		Off = Color3.fromRGB(45, 55, 45),
		Ok = Color3.fromRGB(57, 255, 20),
		Warn = Color3.fromRGB(255, 200, 40),
		Err = Color3.fromRGB(255, 70, 70),
		OnAccent = Color3.fromRGB(0, 0, 0),
	},
	_bind = {},
	_listen = {},
}

function Theme.Bind(inst, prop)
	inst[prop] = Theme.Accent
	table.insert(Theme._bind, { inst, prop })
end

-- fn คืน false เมื่อไม่ต้องการฟังต่อ
function Theme.Listen(fn) table.insert(Theme._listen, fn) end

function Theme.SetAccent(color)
	Theme.Accent = color
	for i = #Theme._bind, 1, -1 do
		local b = Theme._bind[i]
		if b[1].Parent == nil then table.remove(Theme._bind, i)
		else pcall(function() b[1][b[2]] = color end) end
	end
	for i = #Theme._listen, 1, -1 do
		local ok, keep = pcall(Theme._listen[i], color)
		if not ok or keep == false then table.remove(Theme._listen, i) end
	end
end
return Theme
