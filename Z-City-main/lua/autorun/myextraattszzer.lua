-- МОИ ДОПОЛНИТЕЛЬНЫЕ ОБВЕСЫ ДЛЯ ZCITY
-- Файл: addons/my_attachments/lua/autorun/sh_my_attachments.lua

-- Проверяем, существует ли основная таблица
if not hg then hg = {} end
if not hg.attachments then hg.attachments = {} end

-- #####################################################################
-- ####################   ТВОИ НОВЫЕ ОБВЕСЫ   #########################
-- #####################################################################

-- Добавляем в существующие категории (или создаем, если их нет)
hg.attachments.sight = hg.attachments.sight or {}
hg.attachments.barrel = hg.attachments.barrel or {}
hg.attachments.underbarrel = hg.attachments.underbarrel or {}
hg.attachments.grip = hg.attachments.grip or {}
hg.attachments.mount = hg.attachments.mount or {}
hg.attachments.magwell = hg.attachments.magwell or {}

-- ===================== НОВЫЙ ПРИЦЕЛ =====================

hg.attachments.sight["sightmgl"] = {
		"sight",
		"models/weapons/arc9/darsu_eft/mods/sight_m2a1.mdl",
		Angle(0, 0, -90),
		offset = Vector(-0.5, -0.0, 0),
		offsetView = Vector(-2.0, 0, 0),
		{},
		mountType = "picatinny",
		holotex = "models/weapons/arc9_eft_shared/atts/optic/transparent_glass",

		holo = Material("entities/m2a1/scope_all_milkor_m2a1_reflex_sight_mark.png"),
		holo_size = CLIENT and ScreenScale(0.5) or 1, --size of the holo
		holo_lum = 5,
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(0, 0, 0),
		PhysAng = Angle(0, 90, 0),
		valid = true,
	}

	hg.attachments.sight["ironsightm60"] = {
		"sight",
		"models/weapons/arc9/darsu_eft/mods/sight_front_m60_usord_m60e4.mdl",
		Angle(0, 0, -90),
		offset = Vector(8, 0, 0),
		offsetView = Vector(-3.4, -0.01, 0),
		{},
		mountType = "sightbarrel",
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 90, 0),
		valid = true,
	}

	hg.attachments.sight["optictranq"] = {
		"sight",
		"models/weapons/arc9/darsu_eft/mods/scope_fullfield_tac30.mdl",
		Angle(0, 0, -90),
		offset = Vector(2, 1.5, -0.025),
		offsetView = Vector(0, 0, 12),
		{},
		mountType = "tranqmount",
		scopemat = Material("decals/scope.png"),
		mat = Material("effects/arc9/rt"),
		perekrestie = Material("vgui/arc9_eft_shared/reticles/scope_30mm_burris_fullfield_tac30_1_4x24_marks.png"),
		localScopePos = Vector(2, 0, 0),
		scope_blackout = 2000,
		rot = 0,
		FOVMin = 6,
		FOVMax = 28,
		FOVScoped = 40,
		blackoutsize = 4000,
		sizeperekrestie = 2200,
		perekrestieSize = true,
		mount = "models/weapons/arc9_eft_shared/atts/mounts/mount_dovetail_sag_bit_bracket.mdl",
		mountVec = Vector(-2.5, 0.8, -1.5),
		mountAng = Angle(15, 90, 0),
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 90, 0),

		drawFunction = function(self,model) -- in swep:drawattachment
		end,

		sightFunction = function(self)
			self:DoRT()
		end,

		transformFunction = function(self,model,vecadd,ang) -- in transformfunction
		end,
		valid = true,
	}

		hg.attachments.sight["opticstg44"] = {
		"sight",
		"models/weapons/arc9/darsu_eft/mods/scope_eotech_vudu.mdl",
		Angle(0, 0, -90),
		{},
		offset = Vector(2.5, 0.2, 0),
		offsetView = Vector(0, 0, 14),
		mountType = "stg44mount",
		isNVG = true,
		scopemat = Material("decals/scope.png"),
		mat = Material("effects/arc9/rt"),
		perekrestie = Material("vgui/arc9_eft_shared/reticles/scope_25_4mm_vomz_pilad_4x32m_mark.png"),
		localScopePos = Vector(-0, 0, 0),
		scope_blackout = 1200,
		rot = 0,
		FOVMin = 8,
		FOVMax = 8,
		FOVScoped = 40,
		blackoutsize = 3500,
		sizeperekrestie = 5000,
		perekrestieSize = false,

		mount = "models/weapons/arc9_eft_shared/atts/mounts/mount_dovetail_sag_bit_bracket.mdl",
		mountVec = Vector(-4.5, -0.7, -1.65),
		mountAng = Angle(15, -90, 0),

		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 90, 0),

		drawFunction = function(self,model) -- in swep:drawattachment
		end,

		viewFunction = function(self,model,pos)
			do return pos end

			if self:KeyDown(IN_ATTACK2) then
				if (IsValid(self:GetOwner().FakeRagdoll) and self:KeyDown(IN_JUMP)) or (!IsValid(self:GetOwner().FakeRagdoll) and self:KeyDown(IN_USE)) then
					if not self.keypr then
						self.viewmode1 = not self.viewmode1
						self.keypr = true
						self:EmitSound("universal/uni_lean_"..(self.viewmode1 and "in" or "out").."_0"..math.random(4)..".wav",35,math.random(95,105))
					end
				else
					self.keypr = false
				end
			end

			local ang = model:GetAngles()

			if self.viewmode1 then
				self.upview = Lerp(FrameTime()*7, self.upview or 0, -0.97)
			else
				self.upview = Lerp(FrameTime()*4, self.upview or 0, 0)
			end

			pos = pos + ang:Up() * self.upview

			return pos
		end,

		sightFunction = function(self)
			self:DoRT()
		end,
	SightDrawFunc = function(self)
		if NVGScope and NVGScope.Draw then
			NVGScope.Draw(self)
		end
	end,

		transformFunction = function(self,model,vecadd,ang) -- in transformfunction
		end,
		valid = true,
	}
	hg.attachments.grip["gripbipod"] = {
		"grip",
		"models/weapons/arc9/darsu_eft/mods/bipod_atlas_v8.mdl",
		Angle(180, 180, 90),
		{},
		offset = Vector(-17.5, -2.8, 0),
		holdtype = "ar2",
		mountType = "bipod",
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(180, 180, 90),
		LHandPos = Vector(-2,0.5,-1.5),
		LHandAng = Angle(-0,10,-30),
		valid = false,
		ShouldtUseLHand = false,
		hold = "",
	}
	


	-- ===================== НОВЫЙ ГЛУШИТЕЛЬ =====================

	hg.attachments.barrel["supressorsako"] = {
		"barrel", 
		"models/weapons/arc9/darsu_eft/mods/silencer_trg_pgm_sako_86x70.mdl", 
		Angle(0, 0, 0), 
		{}, 
		modelscale = 1, 
		offset = Vector(-1.5,0.1,0),
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 0, 0),
		valid = true,
	}

	hg.attachments.barrel["supressorbadger"] = {
		"barrel", 
		"models/uc/att/supp_qhalfnelson.mdl", 
		Angle(0, 0, 0), 
		{}, 
		modelscale = 1, 
		offset = Vector(-1.5,0.1,0),
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 0, 0),
		valid = true,
	}

	hg.attachments.magwell["magpapsh"] = {
		"magwell",
		"models/weapons/upgrades/w_magazine_m45_8.mdl",
		Angle(180, 180, 90),
		{},
		offsetPos = Vector(0, 0, 0),
		capacity = 71,
		PhysModel = "models/hunter/plates/plate025.mdl",
		PhysPos = Vector(1, 0, 0),
		PhysAng = Angle(0, 0, 0),
		ammotype = "7.62x25 mm",
	}



hg.attachmentslaunguage = hg.attachmentslaunguage or {}
hg.attachmentsIcons = hg.attachmentsIcons or {}

-- Добавляем названия (то, что будет отображаться в инвентаре)
hg.attachmentslaunguage["sightmgl"] = "M2A1 Reflex Sight"
hg.attachmentslaunguage["ironsightm60"] = "M60 Foreiron"
hg.attachmentslaunguage["optictranq"] = "Tranquilizer Sight"
hg.attachmentslaunguage["opticstg44"] = "StG 44 Sight"
hg.attachmentslaunguage["supressorsako"] = "PGM Precision .338 LM"
hg.attachmentslaunguage["supressorbadger"] = "Honey Badger Supressor"
hg.attachmentslaunguage["gripbipod"] = "BT10 V8 Atlas Bipod"
hg.attachmentslaunguage["magpapsh"] = "PPSH Drum Mag"

-- Добавляем иконки (если есть файлы иконок)
-- hg.attachmentsIcons["ironsight5"] = "vgui/my_attachments/scar_iron"
hg.attachmentsIcons["sightmgl"] = "entities/m2a1/m2a.png"
hg.attachmentsIcons["optictranq"] = "entities/eft_attachments/scopes/30mmtac30.png"
hg.attachmentsIcons["opticstg44"] = "entities/eft_attachments/scopes/30mmtac30.png"
hg.attachmentsIcons["supressorsako"] = "entities/sako_trg_pgm_precision_338_lm_sound_suppressor.png"
hg.attachmentsIcons["supressorbadger"] = "entities/sako_trg_pgm_precision_338_lm_sound_suppressor.png"
hg.attachmentsIcons["gripbipod"] = "entities/eft_attachments/tactical/bipod.png"
hg.attachmentsIcons["magpapsh"] = "entities/eft_attachments/mags/eft_mag_drum545.png"

-- #####################################################################
-- ###############   ДОБАВЛЯЕМ В VALIDATTACHMENTS   ####################
-- #####################################################################

-- Это нужно, чтобы обвес точно появился в инвентаре
hg.validattachments = hg.validattachments or {}
hg.validattachments.sight = hg.validattachments.sight or {}
hg.validattachments.sight["sightmgl"] = hg.attachments.sight["sightmgl"]
hg.validattachments.sight["ironsightm60"] = hg.attachments.sight["ironsightm60"]
hg.validattachments.sight["optictranq"] = hg.attachments.sight["optictranq"]
hg.validattachments.barrel["supressorsako"] = hg.attachments.barrel["supressorsako"]
hg.validattachments.barrel["supressorbadger"] = hg.attachments.barrel["supressorbadger"]
hg.validattachments.grip["gripbipod"] = hg.attachments.grip["gripbipod"]
--hg.validattachments.magwell["magpapsh"] = hg.attachments.magwell["magpapsh"]

