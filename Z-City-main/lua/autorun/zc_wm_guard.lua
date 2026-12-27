-- Замена прямых вызовов self:GetWM():ManipulateBoneScale(...)
--
-- Причина: SWEP:GetWM() (lua/weapons/homigrad_base/shared.lua:2646) объявлен как
--     return IsValid(self.worldModel) and self.worldModel
-- worldModel - это ClientsideModel, на сервере он не существует, поэтому функция
-- возвращает false, и следующее за ней :ManipulateBoneScale() падает с
-- "attempt to index a boolean value" в reloadFunc (AnimCallback из PlayAnim).
-- Оборачиваем вызов: на сервере он просто ничего не делает, на клиенте работает как раньше.

hg = hg or {}

function hg.WMSetBoneScale(wep, bone, scale)
	if not wep or not bone then return false end
	if not wep.GetWM then return false end

	local wm = wep:GetWM()
	if not IsValid(wm) then return false end

	wm:ManipulateBoneScale(bone, scale)
	return true
end
