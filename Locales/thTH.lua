local ADDON_NAME, ns = ...

-- ==========================================
-- ไทย (thTH)
-- ==========================================
local locale = GetLocale()
if locale ~= "thTH" then return end
local L = ns.L

L["EXTRA_ACTION_BUTTON"] = "ปุ่มการกระทำพิเศษ"
L["ALT_POWER_BAR"] = "แถบพลังทางเลือก"
L["HELP_HEADER"] = "คำสั่งที่ใช้ได้:"
L["HELP_EAB"] = "แสดง/ซ่อนกรอบย้ายปุ่มการกระทำพิเศษ"
L["HELP_EAP"] = "แสดง/ซ่อนกรอบย้ายแถบพลังทางเลือก"
L["HELP_SCALE"] = "เปลี่ยนขนาด (0.5 ถึง 3)"
L["HELP_RESET"] = "ตำแหน่งและขนาดเริ่มต้น"
L["IN_COMBAT"] = "ไม่สามารถสลับระหว่างการต่อสู้ได้"
