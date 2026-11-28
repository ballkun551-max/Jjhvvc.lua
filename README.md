# BALL KUN MAHANAKHON AI AUTO HUB V7 — Phase 1 + 2
ติดตั้ง: คัดลอกโฟลเดอร์ BALL_KUN_V7 ทั้งโฟลเดอร์ไปไว้ใน workspace ของตัวรัน (ต้องมี Assets/ ด้วย)
รัน: loadstring(readfile("BALL_KUN_V7/Main.lua"))()
สัญญาของโมดูล (Phase 3+): ไฟล์ Modules/X.lua คืน function(ctx) แล้วเรียก
  ctx.State.RegisterModule("farm", { Start=fn, Stop=fn, GetStatus=function() return "ข้อความ","ok" end })
ยังไม่ได้ทดสอบใน Roblox จริง
