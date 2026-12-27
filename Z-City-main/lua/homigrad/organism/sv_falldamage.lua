-- Урон от падения: единая формула и единая точка применения.
--
-- Почему отдельный модуль. Раньше урон считался в lua/homigrad/fake/sv_input.lua
-- как (speed - 350) / 4 и уходил одним DamageInfo(DMG_FALL) в ply:TakeDamageInfo.
-- По дороге он терялся дважды:
--   1) hg.organism.DamageTypeAffliction для DMG_FALL обнуляет dmgBlood/dmgHurt/
--      instaPain, то есть боли, крови и шока от падения не было вообще — только
--      "input_list.llegup(..., dmg, ...)" и случайный перелом;
--   2) если игрок уже лежит в fake-рэгдолле (а падение на живот всегда в нём),
--      OnPlayerHitGround по игроку не приходит: падает рэгдолл, а не игрок.
--      Урон не начислялся совсем.
--
-- Здесь урон считается из энергии удара (детерминированно, без рандома) и
-- применяется к живому организму напрямую: боль, шок, кровь, внутреннее
-- кровотечение, обездвиживание, переломы по ориентации тела. HP-урон по-прежнему
-- идёт через DamageInfo(DMG_FALL), чтобы работали смерть и всё, что висит на
-- EntityTakeDamage.

---------------------------------------------------------------------------
-- Числа: что реально означает порог в юнитах/с
--
-- 1 юнит Hammer = 1 дюйм = 0.0254 м, sv_gravity 600 юнитов/с^2 = 15.2 м/с^2
-- (в 1.55 раза больше земного). Скорость удара при падении с высоты h:
--   v = sqrt(2 * 600 * (h / 0.0254)) = 217.4 * sqrt(h)
--
--   h, м    1.4   3.0   5.0   7.0  10.0  12.0  15.0  20.0
--   v, u/s  257   376   486   575   687   753   842   972
--
-- 1.4 м — это обычный прыжок в Source (55 юнитов). То есть порог «как в жизни»
-- (перелом лодыжки от удара ~6.5 м/с) пришёлся бы ровно на каждый прыжок:
--   * переломы с 1.4 м, смерть с 8 м;
--   * с учётом sv_gravity 600 падение с 10 м в игре = падение с 15.5 м в жизни.
-- Поэтому «реализм» здесь — конвенция уровня, а не физика планеты: порог урона
-- 687 (10 м) даёт привычные три этажа, а остальное добирается коэффициентом.
--
-- Пресеты (см. hg_falldamage_preset):
--   arcade      800 / 780  coef 6.0e-4   — мягко, падения почти не наказывают
--   zcity       687 / 660  coef 8.0e-4   — базовый (по умолчанию)
--   cinematic   620 / 560  coef 1.2e-3   — второй этаж калечит
--   hardcore    560 / 470  coef 2.0e-3   — 6.7 м урон, 4.7 м вывихи
--   custom      значения конварок, пресет ничего не перезаписывает
--
-- Урон по высоте для zcity: 10 м -> 0 hp, 12 м -> 38 hp, 15 м -> 95 hp, 20 м -> 189 hp.
-- Для hardcore: 7 м -> 17 hp, 10 м -> 159 hp, 12 м -> 253 hp, 15 м -> 395 hp.
--
-- Поверхность (hg_falldamage_surface): бетон/плитка x1.25, металл x1.15, дерево x0.9,
-- земля/трава x0.7, песок x0.65, снег x0.5, грязь x0.45. Множитель бьёт только урон,
-- порог в юнитах/с остаётся общим.
--
-- Ушиб (hg_falldamage_bruise): с 400 юнитов/с (3.4 м) падение даёт боль без HP-урона.
---------------------------------------------------------------------------

if not SERVER then return end

hg.FallDamage = hg.FallDamage or {}

local cvOn = CreateConVar("hg_falldamage", 1, FCVAR_ARCHIVE, "Включить урон от падения (формула энергии удара)")
local cvTrace = CreateConVar("hg_falldamage_trace", 0, FCVAR_ARCHIVE, "Писать в консоль сервера, какой урон нанесло падение и почему")
local cvMinSpeed = CreateConVar("hg_falldamage_speed", 687, FCVAR_ARCHIVE, "Скорость удара (юниты/с), ниже которой падение не считается ударом (687 = 10 м)")
local cvScale = CreateConVar("hg_falldamage_scale", 1, FCVAR_ARCHIVE, "Множитель урона от падения")
-- Травма конечностей считается отдельно от HP-урона и начинается чуть раньше
-- урона: 660 юнитов/с ≈ 9.2 м свободного падения (h = v^2 / 2g, g = 600).
-- Всё, что ниже — прыжки, машины, лестницы, крыши одноэтажек — вывиха не даёт.
local cvInjurySpeed = CreateConVar("hg_fall_injury_speed", 660, FCVAR_ARCHIVE, "Скорость удара (юниты/с), начиная с которой падение даёт вывих конечности (660 = 9.2 м)")
local cvInjuryChance = CreateConVar("hg_fall_injury_chance", 100, FCVAR_ARCHIVE, "Шанс вывиха конечности при падении (%)")
local cvInjuryCD = CreateConVar("hg_fall_injury_cooldown", 2, FCVAR_ARCHIVE, "Секунд между вывихами от падения у одного игрока")
-- Noclip: игрок не падает, но при выходе набранная скорость вниз остаётся.
local cvNoClipEnable = CreateConVar("hg_fall_noclip", 1, FCVAR_ARCHIVE, "Не считать падение в noclip (урон и вывихи)")
local cvNoClipGrace = CreateConVar("hg_fall_noclip_grace", 1.5, FCVAR_ARCHIVE, "Секунд после выхода из noclip, когда падение игнорируется")

-- Ушиб: удар ниже порога HP-урона, но выше спрыгивания, даёт боль без потери HP.
-- Ставит падения между "ничего" и "перелом" в осмысленную шкалу.
local cvBruise = CreateConVar("hg_falldamage_bruise", 1, FCVAR_ARCHIVE, "Считать ушиб (боль без HP-урона) при слабых падениях")
local cvBruiseSpeed = CreateConVar("hg_falldamage_bruise_speed", 400, FCVAR_ARCHIVE, "Скорость удара (юниты/с), с которой падение начинает давать боль (400 = 3.4 м)")

-- Материал поверхности: один и тот же удар по бетону и по земле — разные травмы.
local cvSurface = CreateConVar("hg_falldamage_surface", 1, FCVAR_ARCHIVE, "Учитывать жёсткость поверхности под игроком (бетон/металл жёстче земли)")

-- Пресеты. Значения применяются к конваркам порогов/коэффициента при загрузке и при смене
-- пресета в рантайме. "custom" ничего не трогает: крутим конварки руками.
local PRESETS = {
	arcade = {
		name = "arcade",
		desc = "мягко: падения почти не наказывают",
		dmg = 800, inj = 780, chance = 60, coef = 6.0e-4,
	},
	zcity = {
		name = "zcity",
		desc = "базовый для Z-City: до 10 м без урона, дальше квадратично",
		dmg = 687, inj = 660, chance = 100, coef = 8.0e-4,
	},
	cinematic = {
		name = "cinematic",
		desc = "как в кино: второй этаж уже калечит, третий убивает",
		dmg = 620, inj = 560, chance = 70, coef = 1.2e-3,
	},
	hardcore = {
		name = "hardcore",
		desc = "почти реализм: 6.7 м — урон, 4.7 м — вывихи",
		dmg = 560, inj = 470, chance = 90, coef = 2.0e-3,
	},
	custom = {
		name = "custom",
		desc = "значения из конварок, ничего не перезаписывается",
	},
}

local cvPreset = CreateConVar("hg_falldamage_preset", "zcity", FCVAR_ARCHIVE, "Пресет: arcade | zcity | cinematic | hardcore | custom")

local GRAVITY = 600        -- units/s^2, гравитация Source
local UNIT_TO_METER = 0.0254 -- 1 юнит Hammer = 1 дюйм
-- Калибровка урона вынесена в конварку: раньше коэффициент был зашит в файл и подобран
-- под старый порог 350. Теперь летальность можно крутить, не трогая пороги.
local cvCoef = CreateConVar("hg_falldamage_coef", 8.0e-4, FCVAR_ARCHIVE, "Калибровка: D = E * coef, где E — кинетическая энергия удара на единицу массы")

---------------------------------------------------------------------------
-- Миграция порогов.
--
-- FCVAR_ARCHIVE хранит значение конварки в cfg, поэтому дефолт из CreateConVar
-- к уже сохранённому числу не применяется: обновление файла не меняет порог.
-- Именно так падение с 5 м продолжало бить после правки — в cfg лежало 350.
-- Поэтому: если в конварке одно из значений прошлых версий — переписываем на
-- текущий дефолт и пишем об этом в консоль сервера.
---------------------------------------------------------------------------
local function MigrateThreshold(cv, default, legacy)
	local value = cv:GetFloat()
	if math.abs(value - default) < 0.5 then return end
	for _, old in ipairs(legacy) do
		if math.abs(value - old) < 0.5 then
			cv:SetFloat(default)
			MsgN(string.format("[zc-fall] %s: %d -> %d (в cfg лежало значение прошлой версии)",
				cv:GetName(), old, default))
			return
		end
	end
end

MigrateThreshold(cvMinSpeed, 687, {150, 275, 350, 486, 510})
MigrateThreshold(cvInjurySpeed, 660, {150, 275, 350, 486})

---------------------------------------------------------------------------
-- Пресеты.
--
-- Порядок важен: сначала миграция старых архивных значений (иначе в cfg остаётся 350),
-- потом пресет — иначе пресет перезапишется миграцией.
---------------------------------------------------------------------------
local function ApplyPreset(name)
	name = string.lower(tostring(name or ""))
	local p = PRESETS[name]
	if not p then
		MsgN("[zc-fall] неизвестный пресет: " .. name .. " (arcade | zcity | cinematic | hardcore | custom)")
		return false
	end
	if name == "custom" then
		MsgN("[zc-fall] пресет custom: используются значения конварок")
		return true
	end

	cvMinSpeed:SetFloat(p.dmg)
	cvInjurySpeed:SetFloat(p.inj)
	cvInjuryChance:SetFloat(p.chance)
	cvCoef:SetFloat(p.coef)
	MsgN(string.format("[zc-fall] пресет %s: %s", p.name, p.desc))
	return true
end

hg.FallDamage.Presets = PRESETS
hg.FallDamage.ApplyPreset = ApplyPreset

local function UnitsToMeters(v)
	return v * v / (2 * GRAVITY) * UNIT_TO_METER
end

-- Печатаем реальные пороги при загрузке: так сразу видно, что применилось,
-- а не приходится угадывать по логам падений.
ApplyPreset(cvPreset:GetString())

cvars.AddChangeCallback("hg_falldamage_preset", function(_, _, new)
	ApplyPreset(new)
	MsgN(string.format("[zc-fall] порог урона %d (%.1f м), порог вывиха %d (%.1f м), coef %.1e",
		cvMinSpeed:GetFloat(), UnitsToMeters(cvMinSpeed:GetFloat()),
		cvInjurySpeed:GetFloat(), UnitsToMeters(cvInjurySpeed:GetFloat()),
		cvCoef:GetFloat()))
end, "zc-falldamage-preset")

MsgN(string.format("[zc-fall] порог урона %d (%.1f м), порог вывиха %d (%.1f м)",
	cvMinSpeed:GetFloat(), UnitsToMeters(cvMinSpeed:GetFloat()),
	cvInjurySpeed:GetFloat(), UnitsToMeters(cvInjurySpeed:GetFloat())))

local BELLY_BONE = "ValveBiped.Bip01_Spine1"
local FOOT_BONES = {"ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Toe0", "ValveBiped.Bip01_R_Toe0"}

function hg.FallDamage.Enabled()
	return cvOn:GetBool()
end

local function Trace(msg)
	if cvTrace:GetBool() then MsgN("[zc-fall] " .. msg) end
end

-- Ключи таблицы — только те MAT_*, которые реально есть в этой сборке: _G[name] может быть nil.
local SURFACE_MUL = {}
local function AddSurface(global, mul)
	local id = _G[global]
	if id then SURFACE_MUL[id] = mul end
end
AddSurface("MAT_CONCRETE", 1.25)
AddSurface("MAT_TILE", 1.25)
AddSurface("MAT_METAL", 1.15)
AddSurface("MAT_GRATE", 1.20)
AddSurface("MAT_VENT", 1.10)
AddSurface("MAT_GLASS", 1.05)
AddSurface("MAT_WOOD", 0.90)
AddSurface("MAT_FLESH", 0.80)
AddSurface("MAT_DIRT", 0.70)
AddSurface("MAT_GRASS", 0.70)
AddSurface("MAT_SAND", 0.65)
AddSurface("MAT_SLOSH", 0.45)
AddSurface("MAT_SNOW", 0.50)

-- Опорная поверхность: сначала сущность под ногами, если её нет — короткий трейс вниз.
local function SurfaceMul(ply)
	if not cvSurface:GetBool() then return 1, "off" end

	local ground = ply
	if IsValid(ply.FakeRagdoll) then ground = ply.FakeRagdoll end

	local ent = ground.GetGroundEntity and ground:GetGroundEntity() or NULL
	local mul = IsValid(ent) and SURFACE_MUL[ent:GetMaterialType()] or nil
	if mul then return mul, "entity" end

	local tr = util.TraceLine({
		start = ground:WorldSpaceCenter(),
		endpos = ground:WorldSpaceCenter() - vector_up * 48,
		filter = ground,
		mask = MASK_SOLID_BRUSHONLY
	})
	mul = tr.Hit and SURFACE_MUL[tr.MatType] or nil
	if mul then return mul, "trace" end
	return 1, "default"
end

-- Настоящий noclip. В fake-состоянии hg.SetFreemove сам ставит игроку
-- MOVETYPE_NOCLIP (fake/sv_tier_0.lua), поэтому одного MoveType мало:
-- у лежащего в рэгдолле игрока FakeRagdoll валиден, у ноуклипера — нет.
function hg.FallDamage.InNoClip(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply:GetMoveType() ~= MOVETYPE_NOCLIP then return false end
	if ply:InVehicle() then return false end
	if IsValid(ply.FakeRagdoll) then return false end
	if ply.GetNWEntity and IsValid(ply:GetNWEntity("FakeRagdoll", NULL)) then return false end
	return true
end

-- Формула.
--   E = (v^2 - v0^2) / 2   — кинетическая энергия удара на единицу массы
--   D = E * 8.0e-4         — урон в единицах здоровья
--   h = v^2 / 2g           — фактическая высота падения (НЕ избыток энергии)
--
-- Полезно помнить соответствие: 350 ≈ 2.6 м, 486 ≈ 5.0 м, 510 ≈ 5.5 м,
-- 575 ≈ 7 м, 660 ≈ 9.2 м, 687 ≈ 10 м, 842 ≈ 15 м, 972 ≈ 20 м.
--
-- Урон от фактической высоты (порог 687 юнитов/с = 10 м):
--   10 м -> 0 hp     10.5 м -> 9 hp    11 м -> 19 hp    12 м -> 38 hp
--   13 м -> 58 hp    15 м -> 95 hp     17 м -> 132 hp   20 м -> 189 hp
-- Кривая квадратичная, поэтому удвоение скорости падения даёт вчетверо больше урона.
function hg.FallDamage.Impact(speed)
	local v0 = cvMinSpeed:GetFloat()
	if not speed or speed <= v0 then return 0, 0 end
	local energy = (speed * speed - v0 * v0) * 0.5
	local damage = energy * cvCoef:GetFloat() * cvScale:GetFloat()
	-- Высота — полная, от начала падения, а не избыток над порогом: иначе в логе
	-- падение с 5 м печаталось как 2.5 м, и порог выглядел вдвое ниже реального.
	local height = speed * speed / (2 * GRAVITY) * UNIT_TO_METER
	return damage, height
end

-- Обратная задача: по урону восстановить скорость удара. Нужна там, где снаружи
-- известен только DamageInfo(DMG_FALL) (см. sv_torsohalve.lua), чтобы порог
-- разрыва торса остался в одних единицах со всем остальным.
function hg.FallDamage.SpeedFromDamage(damage)
	if not damage or damage <= 0 then return cvMinSpeed:GetFloat() end
	local v0 = cvMinSpeed:GetFloat()
	local energy = damage / math.max(cvCoef:GetFloat() * cvScale:GetFloat(), 1e-9)
	return math.sqrt(v0 * v0 + energy * 2)
end

-- Живой организм: в состоянии fake игрок пустой, всё в организме рэгдолла.
local function LiveOrganism(ply)
	local rag = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or nil
	if not rag then
		local netRag = ply.GetNWEntity and ply:GetNWEntity("FakeRagdoll", NULL)
		if IsValid(netRag) then rag = netRag end
	end
	if rag and rag.organism then return rag.organism, rag end
	if ply.organism then return ply.organism, (rag or ply) end
end

local function BoneSample(ent, name)
	if not IsValid(ent) then return end
	local bone = ent:LookupBone(name)
	if not bone then return end
	local matrix = ent:GetBoneMatrix(bone)
	if not matrix then return end
	return matrix:GetTranslation(), matrix:GetAngles()
end

-- Куда пришёлся удар. Возвращает "belly", "feet", "back" или "flat".
local function ImpactPart(body)
	local bellyPos, bellyAng = BoneSample(body, BELLY_BONE)
	if not bellyPos then return "flat", 0 end

	local forward = bellyAng:Forward()
	local footLow = false
	for _, name in ipairs(FOOT_BONES) do
		local foot = BoneSample(body, name)
		if foot and foot.z < bellyPos.z - 8 then footLow = true break end
	end

	if forward.z > 0.30 then return footLow and "feet" or "back", forward.z end
	if forward.z <= -0.30 and not footLow then return "belly", forward.z end
	if footLow then return "feet", forward.z end
	return "flat", forward.z
end

local function BreakBone(org, key, painadd)
	if (org[key] or 0) >= 1 then return false end
	org[key] = 1
	org.painadd = math.min((org.painadd or 0) + painadd, 150)
	org.just_damaged_bone = CurTime()
	local owner = org.owner
	if IsValid(owner) then
		owner:EmitSound("bones/bone" .. math.random(8) .. ".mp3", 75, 100, 1, CHAN_AUTO)
	end
	return true
end

local function ApplyOrganismDamage(ply, body, org, damage, part)
	if not org then return end

	local pain = math.min(damage * 0.9, 140)
	org.painadd = math.min((org.painadd or 0) + pain, 150)
	org.avgpain = math.min((org.avgpain or 0) + pain * 0.35, 150)
	org.shock = math.min((org.shock or 0) + damage * 0.22, 60)
	org.internalBleed = math.min((org.internalBleed or 0) + damage * 0.35, 40)
	org.blood = math.max((org.blood or 5000) - damage * 2.0, 0)
	org.immobilization = math.min((org.immobilization or 0) + damage * 1.2, 100)
	org.consciousness = math.max((org.consciousness or 1) - damage * 0.004, 0)

	if ply.AddNaturalAdrenaline then
		ply:AddNaturalAdrenaline(math.min(1 + damage * 0.04, 4))
	end

	local broke = false
	if part == "belly" then
		-- живот: внутренние органы, позвоночник, таз; ноги целы
		org.stomach = math.min((org.stomach or 0) + damage * 0.004, 1)
		org.intestines = math.min((org.intestines or 0) + damage * 0.005, 1)
		org.liver = math.min((org.liver or 0) + damage * 0.002, 1)
		org.spine1 = math.min((org.spine1 or 0) + damage * 0.004, 1)
		org.pelvis = math.min((org.pelvis or 0) + damage * 0.005, 1)
	elseif part == "feet" then
		-- удар в стопы: переломы ног от 8 м и выше
		if damage >= 35 then
			broke = BreakBone(org, "lleg", 55) or broke
			if damage >= 60 then broke = BreakBone(org, "rleg", 55) or broke end
			org.immobilization = math.min((org.immobilization or 0) + 40, 100)
		end
		org.pelvis = math.min((org.pelvis or 0) + damage * 0.006, 1)
	elseif part == "back" then
		org.spine2 = math.min((org.spine2 or 0) + damage * 0.005, 1)
		org.chest = math.min((org.chest or 0) + damage * 0.004, 1)
		if damage >= 70 then org.skull = math.min((org.skull or 0) + damage * 0.002, 1) end
	else
		-- упал плашмя/боком: рёбра и таз
		org.chest = math.min((org.chest or 0) + damage * 0.005, 1)
		org.spine1 = math.min((org.spine1 or 0) + damage * 0.003, 1)
	end

	if hg.LightStunPlayer and damage >= 8 then
		hg.LightStunPlayer(ply, math.Clamp(1 + damage * 0.02, 1, 4))
	end

	-- ссадины на месте удара, чтобы падение было видно и по крови
	if hg.organism and hg.organism.AddWoundManual and damage >= 20 then
		local bone = part == "belly" and BELLY_BONE or "ValveBiped.Bip01_Pelvis"
		for i = 1, math.min(math.floor(damage / 30) + 1, 3) do
			hg.organism.AddWoundManual(ply, math.min(damage * 1.5, 120), VectorRand(-2.5, 2.5), AngleRand(-12, 12), bone, CurTime())
		end
	end

	Trace(string.format("org part=%s pain=+%.0f shock=+%.0f blood=-%.0f bone=%s",
		part, pain, damage * 0.22, damage * 2.0, tostring(broke)))
end

---------------------------------------------------------------------------
-- Вывих конечности от падения.
--
-- Считается отдельно от HP-урона и НЕ через hg.organism.input_list. Причина:
-- набор аргументов sv_bone.lua зависит от сборки z-city, и в 4-й позиции
-- ожидается DamageInfo, а в чужой сборке туда приходит число — отсюда
-- "sv_bone.lua:76: attempt to index local 'dmgInfo' (a number value)".
-- Поэтому кость правится здесь напрямую по тем же правилам, что в sv_bone.lua:
--   * накопленное значение >= 0.7  — вывих (org[key.."dislocation"] = true);
--   * накопленное значение >= 1    — перелом (org[key] = 1);
--   * после травмы накопленное значение, как и в sv_bone, делится пополам.
---------------------------------------------------------------------------
local DISLOCATE_AT = 0.7
local LIMB_LEG_MIN, LIMB_LEG_MAX = 0.71, 0.92
local LIMB_ARM_MIN, LIMB_ARM_MAX = 0.68, 0.96
local LIMB_RAMP = 150 -- юнитов/с от порога до максимальной травмы

local function FallLimbInjury(org, key, amount)
	if not org or org[key .. "amputated"] then return false end
	if (org[key] or 0) >= 1 then return false end

	local total = math.min((org[key] or 0) + amount, 1)
	if total < DISLOCATE_AT then
		org[key] = total
		return false
	end

	local fracture = total >= 1
	local owner = org.owner

	if fracture then
		org[key] = 1
		org.painadd = math.min((org.painadd or 0) + 55, 150)
		org.immobilization = math.min((org.immobilization or 0) + 25, 100)
	else
		org[key] = math.min(total * 0.5, 0.95)
		if not org[key .. "dislocation"] then
			org[key .. "dislocation"] = true
			org.painadd = math.min((org.painadd or 0) + 35, 150)
			org.immobilization = math.min((org.immobilization or 0) + 15, 100)
		end
	end

	org.fearadd = (org.fearadd or 0) + 0.5
	org.just_damaged_bone = CurTime()

	if IsValid(owner) then
		if owner.AddNaturalAdrenaline then owner:AddNaturalAdrenaline(fracture and 1 or 0.5) end
		owner:EmitSound("bones/bone" .. math.random(8) .. ".mp3", 75, 100, 1, CHAN_AUTO)
		timer.Simple(0, function()
			if IsValid(owner) and hg.LightStunPlayer then hg.LightStunPlayer(owner, 2) end
		end)
	end

	return true
end

local function ApplyLimbInjury(ply, org, speed, part)
	if not org or not IsValid(ply) then return end
	if not IsValid(org.owner) then return end

	local now = CurTime()
	if ply.__hgFallInjuryAt and now - ply.__hgFallInjuryAt < cvInjuryCD:GetFloat() then return end
	if math.random(100) > cvInjuryChance:GetFloat() then return end

	local injurySpeed = cvInjurySpeed:GetFloat()
	if not speed or speed < injurySpeed then return end

	-- 0 на пороге, 1 через LIMB_RAMP юнитов/с: слабый вывих -> почти перелом
	local t = math.Clamp((speed - injurySpeed) / LIMB_RAMP, 0, 1)
	local legDmg = LIMB_LEG_MIN + (LIMB_LEG_MAX - LIMB_LEG_MIN) * t
	local armDmg = LIMB_ARM_MIN + (LIMB_ARM_MAX - LIMB_ARM_MIN) * t
	local left = math.random(2) == 1

	local hurt
	if part == "feet" then
		-- приземление на ноги: на границе порога подворачивается одна нога,
		-- обе — только с середины шкалы (t >= 0.5, это ~6.7 м)
		hurt = FallLimbInjury(org, "lleg", legDmg)
		if t >= 0.5 then hurt = FallLimbInjury(org, "rleg", legDmg) or hurt end
	elseif part == "belly" then
		-- удар животом: одна нога; таз и внутренние органы считает ApplyOrganismDamage
		hurt = FallLimbInjury(org, left and "lleg" or "rleg", legDmg)
	elseif math.random(3) == 1 then
		hurt = FallLimbInjury(org, left and "larm" or "rarm", armDmg)
	else
		hurt = FallLimbInjury(org, left and "lleg" or "rleg", legDmg)
	end

	if not hurt then return end

	ply.__hgFallInjuryAt = now
	Trace(string.format("limb part=%s speed=%.0f leg=%.2f arm=%.2f", tostring(part), speed, legDmg, armDmg))
end

-- speed — скорость удара вниз в юнитах/с (не скорость до удара).
-- from — откуда пришёл вызов, только для лога.
function hg.FallDamage.Apply(ply, speed, from)
	if not cvOn:GetBool() then return 0 end
	if not IsValid(ply) or not ply:IsPlayer() then return 0 end
	if not ply:Alive() then return 0 end
	if ply.HasGodMode and ply:HasGodMode() then return 0 end

	-- одинаковый удар приходит и из OnPlayerHitGround, и из Think-фолбэка
	-- fake/sv_input.lua с разницей в один тик — второй вызов глушим
	local now = CurTime()
	if ply.__hgFallApplyAt and now - ply.__hgFallApplyAt < 0.2 then return 0 end

	-- Noclip: пока игрок в нём, падение не считается; после выхода даём паузу,
	-- иначе набранная в ноуклипе скорость срабатывает как падение с высоты.
	if cvNoClipEnable:GetBool() then
		if hg.FallDamage.InNoClip(ply) then
			ply.__hgNoClipAt = now
			Trace("skip in noclip")
			return 0
		end
		local ncAt = ply.__hgNoClipAt
		if ncAt and now - ncAt < cvNoClipGrace:GetFloat() then
			Trace(string.format("skip after noclip (%.1f s ago)", now - ncAt))
			return 0
		end
	end

	local damage, height = hg.FallDamage.Impact(speed)
	local org, body = LiveOrganism(ply)

	-- Жёсткость поверхности множит только урон: порог (в юнитах/с) остаётся общим,
	-- иначе на бетоне он бы «съезжал» и админам пришлось бы держать две таблицы.
	local surfaceMul, surfaceSrc = 1, "off"
	if damage > 0 then
		surfaceMul, surfaceSrc = SurfaceMul(ply)
		damage = damage * surfaceMul
	end

	if damage < 1 then
		-- Ушиб: боль без HP-урона. Стоит до проверки вывиха, чтобы слабое падение
		-- всё равно ощущалось, но не блокировало верхнюю ветку.
		if org and not org.godmode and cvBruise:GetBool() and speed and speed >= cvBruiseSpeed:GetFloat() then
			local from = cvBruiseSpeed:GetFloat()
			local to = math.max(cvMinSpeed:GetFloat(), from + 1)
			local t = math.Clamp((speed - from) / (to - from), 0, 1)
			local pain = 8 + 22 * t
			org.painadd = math.min((org.painadd or 0) + pain, 150)
			org.avgpain = math.min((org.avgpain or 0) + pain * 0.3, 150)
			Trace(string.format("bruise speed=%.0f pain=%.1f", speed, pain))
		end

		-- ниже порога HP-урона, но выше порога травмы: только вывих
		if org and not org.godmode and speed and speed >= cvInjurySpeed:GetFloat() then
			body = body or ply
			ply.__hgFallApplyAt = now
			local part = ImpactPart(body)
			ApplyLimbInjury(ply, org, speed, part)
			return 0
		end
		Trace(string.format("skip from=%s speed=%.0f (ниже порога или урон < 1)", tostring(from), speed or -1))
		return 0
	end

	if org and org.godmode then return 0 end
	body = body or ply

	local part = ImpactPart(body)
	ply.__hgFallApplyAt = now

	-- HP-урон: тот же путь, что и раньше, чтобы работали смерть и всё, что висит
	-- на EntityTakeDamage. __hgFallSpeed нужен sv_torsohalve, чтобы порог разрыва
	-- торса считался от настоящей скорости удара, а не от восстановленной.
	local dmgInfo = DamageInfo()
	dmgInfo:SetDamage(damage)
	dmgInfo:SetDamageType(DMG_FALL)
	dmgInfo:SetAttacker(game.GetWorld())
	dmgInfo:SetInflictor(game.GetWorld())
	dmgInfo:SetDamagePosition(body:WorldSpaceCenter())
	ply.__hgFallSpeed = speed
	ply:TakeDamageInfo(dmgInfo)
	if ply.__hgFallSpeed == speed then ply.__hgFallSpeed = nil end

	ApplyOrganismDamage(ply, body, org, damage, part)
	ApplyLimbInjury(ply, org, speed, part)

	Trace(string.format("hit from=%s speed=%.0f height=%.1fm dmg=%.1f part=%s surface=x%.2f (%s)",
		tostring(from), speed, height, damage, part, surfaceMul, surfaceSrc))

	-- Разрыв торса при ударе животом. Решение и порог живут в sv_torsohalve.lua
	-- (там же ориентация тела и hg_torso_fall_speed), здесь только вызов: пусть
	-- оно само откажется, если удар пришёлся не на живот. Часть тела выше —
	-- только для урона организму, у неё другие допуски.
	if hg.FallSplit then
		hg.FallSplit(ply, body, speed)
	end

	return damage
end

---------------------------------------------------------------------------
-- Детект приземления рэгдолла.
-- Игрок в состоянии fake не двигается сам — падает FakeRagdoll, и
-- OnPlayerHitGround не вызывается. Ловим пик скорости вниз у позвоночника и
-- момент, когда тело остановилось или коснулось земли.
---------------------------------------------------------------------------

local fallTrack = setmetatable({}, {__mode = "k"})

local function BodyVelocity(ent)
	local bone = ent:LookupBone(BELLY_BONE)
	local id = bone and ent:TranslateBoneToPhysBone(bone)
	local phys = id and id >= 0 and ent:GetPhysicsObjectNum(id) or nil
	if not IsValid(phys) then phys = ent:GetPhysicsObject() end
	if not IsValid(phys) then return nil end
	return phys:GetVelocity()
end

local function TouchingGround(ent, pos)
	if not pos then return false end
	local tr = util.TraceHull({
		start = pos,
		endpos = pos - vector_up * 16,
		mins = Vector(-5, -5, -5),
		maxs = Vector(5, 5, 5),
		filter = ent,
		mask = MASK_SOLID
	})
	return tr.Hit
end

hook.Add("Think", "zc-falldamage-track", function()
	if not cvOn:GetBool() then return end
	local now = CurTime()
	local minSpeed = math.min(cvMinSpeed:GetFloat(), cvInjurySpeed:GetFloat(), cvBruiseSpeed:GetFloat())

	for _, ply in ipairs(player.GetAll()) do
		if cvNoClipEnable:GetBool() and hg.FallDamage.InNoClip(ply) then
			ply.__hgNoClipAt = now
			fallTrack[ply] = nil
			continue
		end

		local rag = IsValid(ply.FakeRagdoll) and ply.FakeRagdoll or nil
		local st = fallTrack[ply]

		if not IsValid(rag) or not rag:IsRagdoll() or not ply:Alive() then
			if st then fallTrack[ply] = nil end
			continue
		end

		st = st or {peak = 0, peakAt = 0, lastHit = 0}
		fallTrack[ply] = st

		local vel = BodyVelocity(rag)
		if not vel then continue end
		local down = -vel.z

		if down > st.peak then
			st.peak = down
			st.peakAt = now
		end

		if st.peak < minSpeed then
			-- держим пик только пока падение свежее, иначе он останется висеть
			-- от случайного толчка и рванёт тело через полминуты
			if st.peak > 0 and now - st.peakAt > 3 then st.peak = 0 end
			continue
		end

		local pos = BoneSample(rag, BELLY_BONE)
		local stopped = down < st.peak * 0.40 and vel:Length() < 150
		local grounded = TouchingGround(rag, pos)

		if (stopped or grounded) and now - st.lastHit > 0.6 then
			local peak = st.peak
			st.peak = 0
			st.lastHit = now
			hg.FallDamage.Apply(ply, peak, "ragdoll")
		end
	end
end)

hook.Add("PlayerDisconnected", "zc-falldamage-track", function(ply)
	fallTrack[ply] = nil
end)

---------------------------------------------------------------------------
-- Мелкие падения. fallStun в fake/sv_input.lua выбрасывает удар со speed <= 350
-- целиком, поэтому вывих с любой высоты ловится здесь. Для ударных падений
-- второй вызов глушится в Apply по __hgFallApplyAt.
---------------------------------------------------------------------------
hook.Add("OnPlayerHitGround", "zc-falldamage-hitground", function(ply, inWater, onFloater, speed)
	if not cvOn:GetBool() then return end
	if inWater or onFloater then return end
	if not IsValid(ply) or not ply:IsPlayer() then return end
	if not speed or speed < math.min(cvInjurySpeed:GetFloat(), cvBruiseSpeed:GetFloat()) then return end
	hg.FallDamage.Apply(ply, speed, "hitground-small")
end)

---------------------------------------------------------------------------
-- Отладка: нанести себе урон от падения с заданной скоростью, не падая.
---------------------------------------------------------------------------
-- hg_falldamage_test <speed> [игрок] — нанести удар без падения, скорость в юнитах/с.
-- 500 — как спрыгнуть с 5 м, 800 — с 13 м, 1000 — с 22 м, 1400 — с 40 м.
-- hg_falldamage_from_meters <метры> — выставить пороги урона/вывиха по высоте в метрах.
-- Удобнее, чем считать v = sqrt(2 * g * h) вручную: 10 -> 687, 8 -> 615, 15 -> 842.
concommand.Add("hg_falldamage_from_meters", function(ply, cmd, args)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local m = tonumber(args[1])
	if not m or m <= 0 then
		MsgN("[zc-fall] использование: hg_falldamage_from_meters <метры> [метры_для_вывиха]")
		return
	end
	local inj = tonumber(args[2]) or (m * 0.92)
	local function SpeedFromMeters(h)
		return math.sqrt(2 * GRAVITY * (h / UNIT_TO_METER))
	end
	cvMinSpeed:SetFloat(math.Round(SpeedFromMeters(m)))
	cvInjurySpeed:SetFloat(math.Round(SpeedFromMeters(inj)))
	cvPreset:SetString("custom")
	MsgN(string.format("[zc-fall] урон с %.1f м = %d юнитов/с, вывих с %.1f м = %d юнитов/с",
		m, cvMinSpeed:GetFloat(), inj, cvInjurySpeed:GetFloat()))
end)

-- hg_falldamage_presets — таблица пресетов и того, что они дают по высоте.
concommand.Add("hg_falldamage_presets", function(ply, cmd, args)
	local text = {"[zc-fall] пресеты (порог урона / вывиха в метрах и в юнитах/с):"}
	for _, key in ipairs({"arcade", "zcity", "cinematic", "hardcore", "custom"}) do
		local p = PRESETS[key]
		if p.dmg then
			table.insert(text, string.format("  %-10s урон %4d (%.1f м), вывих %4d (%.1f м), coef %.1e, шанс %d%% — %s",
				key, p.dmg, UnitsToMeters(p.dmg), p.inj, UnitsToMeters(p.inj), p.coef, p.chance, p.desc))
		else
			table.insert(text, string.format("  %-10s %s", key, p.desc))
		end
	end
	for _, line in ipairs(text) do
		if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, line) else MsgN(line) end
	end
end)

concommand.Add("hg_falldamage_test", function(ply, cmd, args)
	local speed = tonumber(args[1]) or 800
	local target = IsValid(ply) and ply or NULL
	if IsValid(Player(tonumber(args[2]) or -1)) then target = Player(tonumber(args[2])) end

	if not IsValid(target) then
		MsgN(string.format("[zc-fall] speed=%.0f -> damage=%.1f", speed, hg.FallDamage.Impact(speed)))
		return
	end
	if IsValid(ply) and not ply:IsAdmin() then return end

	local applied = hg.FallDamage.Apply(target, speed, "command")
	local text = string.format("[zc-fall] speed=%.0f -> damage=%.1f", speed, applied)
	if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, text) else MsgN(text) end
end)
