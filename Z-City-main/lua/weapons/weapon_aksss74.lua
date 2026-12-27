SWEP.Base = "weapon_ak74"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.PrintName = "AKS-74"
SWEP.Author = "Izhevsk Machine-Building Plant"
SWEP.Instructions = "Вариант АК-74 — автоматическая винтовка калибра 5.45×39 мм.\n\nСкорострельность 700 выстрелов в минуту."
SWEP.Category = "Оружие — штурмовые винтовки"
SWEP.Slot = 2
SWEP.SlotPos = 10
SWEP.FakeBodyGroups = "00900030302"
SWEP.Spray = {}
for i = 1, 30 do
	SWEP.Spray[i] = Angle(-0.01 - math.cos(i) * 0.02, math.cos(i * i) * 0.02, 0) * 2
end

SWEP.WepSelectIcon2 = Material("entities/tfa_ins2_ak74_r.png")
SWEP.WepSelectIcon2box = true
SWEP.IconOverride = "entities/tfa_ins2_ak74_r.png"
SWEP.Ergonomics = 1.05