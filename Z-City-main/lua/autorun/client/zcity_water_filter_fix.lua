if not CLIENT then return end

hook.Add("Think", "ZCityWaterFilterFix", function()
	local waterLayer = hg and hg.postprocess and hg.postprocess.layers and hg.postprocess.layers.water3
	if not istable(waterLayer) then return end

	waterLayer.brightness = 0
	hook.Remove("Think", "ZCityWaterFilterFix")
end)