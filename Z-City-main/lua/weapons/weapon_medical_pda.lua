-- 医疗诊断PDA武器 (多语言版 - 使用 hg_iem_language)
-- 控制台: hg_iem_language cn / hg_iem_language en
-- 默认语言: 英文

if SERVER then AddCSLuaFile() end

-- 客户端创建语言ConVar (带userinfo标记, 服务器可读取) - 与其他医疗物品统一
if CLIENT then
	CreateClientConVar("hg_iem_language", "auto", true, true, "Язык отображения медицинских предметов (en/cn)")
end

SWEP.Base = "weapon_tpik1_base"
SWEP.PrintName = "Медицинский диагностический планшет"  -- 会被语言系统覆盖
SWEP.Instructions = [[ЛКМ — самодиагностика
ПКМ — диагностика цели
R — переключить режим
В консоли:
hg_iem_language en — английский
hg_iem_language cn — китайский]]
SWEP.Category = "IEM: медицина — приборы"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Slot = 5

if CLIENT then
	SWEP.WepSelectIcon = Material("vgui/wep_jack_hmcd_phone")
	SWEP.IconOverride = "vgui/wep_jack_hmcd_phone.png"
	SWEP.BounceWeaponIcon = false
end

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"

SWEP.WorldModel = "models/nirrti/tablet/tablet_sfm.mdl"
SWEP.ViewModel = ""
SWEP.HoldType = "normal"

SWEP.setrhik = true
SWEP.setlhik = true

SWEP.LHPos = Vector(0, -6.6, 0)
SWEP.LHAng = Angle(0, 0, 180)
SWEP.RHPosOffset = Vector(0, 0, -7.6)
SWEP.RHAngOffset = Angle(0, 15, -90)
SWEP.LHPosOffset = Vector(0, 0, -0.4)
SWEP.LHAngOffset = Angle(5, 0, 15)
SWEP.handPos = Vector(0, 0, 0)
SWEP.handAng = Angle(0, 0, 0)
SWEP.UsePistolHold = false
SWEP.offsetVec = Vector(5, -7, -1)
SWEP.offsetAng = Angle(0, 90, 195)
SWEP.HeadPosOffset = Vector(15, 1.7, -5)
SWEP.HeadAngOffset = Angle(-90, 0, -90)
SWEP.BaseBone = "ValveBiped.Bip01_Head1"
SWEP.HoldLH = "normal"
SWEP.HoldRH = "normal"
SWEP.HoldClampMax = 35
SWEP.HoldClampMin = 35
SWEP.Skin = 1

SWEP.DiagnosisRange = 80
SWEP.DiagnosisCooldown = 2
SWEP.AbnormalOnlyMode = false

-- ==================== 多语言系统 ====================

SWEP.Languages = {
	["cn"] = {
		PRINT_NAME = "医疗诊断平板",
		INSTRUCTIONS = [[ЛКМ — самообследование\nПКМ — обследование цели\nR — сменить режим\nВ консоли:\nhg_iem_language en — английский\nhg_iem_language cn — китайский]],
		ERROR_INVALID_PATIENT = "错误: 无效的患者。",
		ERROR_NO_BIO_DATA = "错误: 未找到生物数据。",
		MODE_FULL = "=== 完整诊断 ===",
		MODE_ABNORMAL = "=== 仅异常 ===",
		STATUS_ALIVE = "存活",
		STATUS_DECEASED = "死亡",
		STATUS_CONSCIOUS = "清醒",
		STATUS_UNCONSCIOUS = "昏迷",
		STATUS_PREFIX = "状态",
		BLOOD_TYPE_PREFIX = "血型",
		NO_ABNORMAL = "未检测到异常。",
		ASSESSMENT = "--- 评估 ---",
		CRITICAL_PREFIX = "危急",
		STATUS_SERIOUS = "状况: 严重但稳定",
		STATUS_STABLE = "状况: 稳定",
		END_DIAGNOSIS = "=== 诊断结束 ===",
		BLOOD_VOLUME = "血容量",
		BLOOD_NORMAL = "正常",
		BLOOD_MODERATE = "中度失血",
		BLOOD_SEVERE = "严重出血",
		BLOOD_CRITICAL = "危急 - 濒临致命",
		EXTERNAL_BLEEDING = "外出血",
		BLEED_PROFUSE = "大量",
		BLEED_MODERATE = "中度",
		BLEED_SLIGHT = "轻微",
		INTERNAL_BLEEDING = "内出血",
	WOUND_SIZE = "伤口大小",
	WOUND_SIZE_NONE = "无",
	WOUND_SIZE_SLIGHT = "轻微",
	WOUND_SIZE_MODERATE = "中度",
	WOUND_SIZE_SEVERE = "严重",
	HEMOTHORAX = "胸腔积血（血胸）",
	HEMOTHORAX_NONE = "无",
	HEMOTHORAX_MILD = "轻度",
	HEMOTHORAX_MODERATE = "中度",
	HEMOTHORAX_SEVERE = "重度",
		INTERNAL_CRITICAL = "危急",
		PULSE = "脉搏",
		PULSE_NORMAL = "正常",
		PULSE_LOW = "偏低",
		PULSE_BARELY = "几乎摸不到",
		PULSE_ELEVATED = "偏高",
		PULSE_TACHY = "心动过速",
		HEART_RATE = "心率",
		HEART_NORMAL = "正常",
		HEART_ARREST = "心脏: 心脏骤停",
		HEART_FIBRILLATION = "心室颤动风险",
		-- REMORSE-ISM Extra
		-- 心脏子系统
		FIBRILLATION             = "心室纤颤",
		FIBRILLATION_ACTIVE      = "发作中 - 需要立即除颤",
		ARRHYTHMIA               = "心律失常",
		ARRHYTHMIA_SEVERE        = "严重心律失常",
		BLOOD_PRESSURE           = "血压",
		BP_HYPERTENSION          = "高血压",
		BP_HYPOTENSION           = "低血压",
		BP_CRITICAL_LOW          = "危急 - 濒临休克",
		BP_CRITICAL_HIGH         = "危急 - 高血压危象",
		CARDIAC_OUTPUT           = "心输出量",
		CARDIAC_OUTPUT_LOW       = "偏低 - 灌注不足",
		CARDIAC_OUTPUT_CRITICAL  = "危急 - 泵衰竭",
		MYOCARDIAL_O2            = "心肌氧合",
		MYOCARDIAL_O2_LOW        = "心肌缺氧",
		MYOCARDIAL_O2_CRITICAL   = "危急 - 心肌缺血",
		HEART_STRAIN             = "心脏劳损",
		HEART_STRAIN_SEVERE      = "严重劳损",
		-- 大脑子系统
		BRAIN_FRONTAL           = "额叶",
		BRAIN_PARIETAL          = "顶叶",
		BRAIN_TEMPORAL          = "颞叶",
		BRAIN_OCCIPITAL         = "枕叶",
		BRAIN_LOBE_MILD         = "轻度损伤",
		BRAIN_LOBE_MODERATE     = "中度损伤",
		BRAIN_LOBE_SEVERE       = "重度损伤",
		BRAIN_LOBE_CRITICAL     = "危急",
		BRAIN_FRONTAL_DESC      = "损伤 - 认知/决策受损",
		BRAIN_PARIETAL_DESC     = "损伤 - 感觉/空间定向受损",
		BRAIN_TEMPORAL_DESC     = "损伤 - 记忆/听觉受损，抽搐风险",
		BRAIN_OCCIPITAL_DESC    = "损伤 - 视觉处理受损",
		BRAIN_CEREBELLUM        = "小脑",
		BRAIN_STEM              = "脑干",
		BRAIN_CEREBELLUM_DESC   = "损伤 - 协调/平衡受损",
		BRAIN_STEM_DESC         = "损伤 - 呼吸与心率受损",
		BRAIN_HEMORRHAGE        = "脑出血",
		BRAIN_HEMORRHAGE_ACTIVE = "活动中 - 颅内压持续升高",
		BRAIN_HEMORRHAGE_MILD   = "轻微出血",
		BRAIN_HEMORRHAGE_SEVERE = "严重出血",
		BRAIN_BLEED_RATE        = "出血速度",
		BRAIN_BLEED_RATE_HIGH   = "快速",
		BRAIN_BLEED_RATE_SLOW   = "缓慢",
		-- 心理状态
		PANIC_ATTACK             = "恐慌发作",
		PANIC_ATTACK_ACTIVE      = "发作中",
		PANIC_ATTACK_LEVEL       = "恐慌累积",
		DEPRESSION               = "抑郁",
		DEPRESSION_MILD          = "轻度",
		DEPRESSION_MODERATE      = "中度 - 有自伤风险",
		DEPRESSION_SEVERE        = "重度 - 有自伤风险",
		DEPRESSION_CRITICAL      = "危急 - 有自伤风险",
		SEIZURE                  = "癫痫",
		SEIZURE_ACTIVE           = "发作中",
		SEIZURE_IMMINENT         = "濒临发作",
		-- 通用
		STATUS_NORMAL            = "正常",
		-- 危急
		CRIT_FIBRILLATION        = "心室纤颤",
		CRIT_SEVERE_HYPOTENSION  = "重度低血压",
		CRIT_MYOCARDIAL_ISCHEMIA = "心肌缺血",
		CRIT_SEIZURE             = "癫痫发作",
		--
		BLOOD_OXYGEN = "血氧",
		O2_NORMAL = "正常",
		O2_MILD = "轻度缺氧",
		O2_MODERATE = "中度缺氧",
		O2_SEVERE = "严重缺氧",
		O2_CRITICAL = "危急 - 即将缺氧",
		TEMPERATURE = "体温",
		TEMP_NORMAL = "正常",
		TEMP_LOW = "体温偏低",
		TEMP_FEVER = "发烧",
		TEMP_HYPER = "高热",
		TEMP_HYPER_CRIT = "危急 - 严重高热",
		TEMP_HYPO = "低体温",
		TEMP_HYPO_CRIT = "危急 - 严重低体温",
		PAIN_LEVEL = "疼痛等级",
		PAIN_MODERATE = "中度",
		PAIN_SEVERE = "严重",
		PAIN_CRITICAL = "危急",
		SHOCK_INDEX = "休克指数",
		SHOCK_WARNING = "警告",
		SHOCK_CRITICAL = "危急",
		IMMOBILIZATION = "失能",
		BRAIN_DAMAGE = "脑损伤",
		BRAIN_MODERATE = "中度创伤",
		BRAIN_SEVERE = "严重创伤",
		BRAIN_DEATH = "危急 - 即将脑死亡",
		SKULL_FRACTURE = "颅骨骨折",
		CONSCIOUSNESS = "意识水平",
		DISORIENTATION = "定向障碍",
		LUMBAR_SPINE = "腰椎",
		THORACIC_SPINE = "胸椎",
		CERVICAL_SPINE = "颈椎",
		SPINE_FRACTURED = "骨折 - 截瘫风险",
		SPINE_FRACTURED_SIMPLE = "骨折",
		SPINE_PARAPLEGIA = "骨折 - 四肢瘫痪风险",
		SPINE_DAMAGED = "受损",
		CHEST_TRAUMA = "胸部创伤",
		PELVIS_DAMAGE = "骨盆损伤",
		HEART_DAMAGE = "心脏损伤",
		LEFT_LUNG = "左肺",
		RIGHT_LUNG = "右肺",
		LUNG_DAMAGED = "受损",
		LUNG_PUNCTURED = "穿孔",
		PNEUMOTHORAX = "气胸",
		TRACHEA_DAMAGE = "气管损伤",
		LUNG_FUNCTION_FAILED = "肺功能: 衰竭 - 呼吸停止",
		LIVER_DAMAGE = "肝脏损伤",
		STOMACH_DAMAGE = "胃部损伤",
		INTESTINAL_DAMAGE = "肠道损伤",
		LEFT_LEG = "左腿",
		RIGHT_LEG = "右腿",
		LEFT_ARM = "左臂",
		RIGHT_ARM = "右臂",
		LIMB_FRACTURED = "骨折",
		LIMB_DISLOCATED = "脱臼",
		LIMB_AMPUTATED = "截肢",
		ARTERY_SEVERED = "动脉断裂",
		JAW_DAMAGE = "下颌损伤",
		JAW_DISLOCATED = "下颌脱臼",
		AORTA_SEVERED = "主动脉: 断裂 - 致命",
		SPINAL_ARTERY_SEVERED = "脊柱动脉: 断裂",
		WOUNDS = "伤口",
		BULLET_WOUNDS = "处枪伤",
		STAB_WOUNDS = "处刺伤",
		SLASH_WOUNDS = "处割伤",
		BRUISES = "处淤青",
		BURNS = "处烧伤",
		BLAST_TRAUMAS = "处爆炸伤",
		ADRENALINE = "肾上腺素",
		ADRENALINE_ELEVATED = "升高",
		ANALGESIA = "镇痛",
		ANALGESIA_ACTIVE = "生效中",
		PAINKILLERS = "止痛药",
		PAINKILLERS_ACTIVE = "生效中",
		TRANQUILIZER = "镇静剂",
		CO_POISONING = "一氧化碳中毒",
		PATHOWOGEN = "兽化感染",
		PATHOWOGEN_POSITIVE = "阳性",
		ASSIMILATION = "同化",
		BERSERK_STATE = "狂暴状态",
		NORADRENALINE = "去甲肾上腺素",
		SUPERFIGHTER = "超级战士",
		SUPERFIGHTER_ACTIVE = "激活",
		CRIT_BLOOD_LOSS = "严重失血",
		CRIT_CARDIAC_ARREST = "心脏骤停",
		CRIT_BRAIN_DEATH = "即将脑死亡",
		CRIT_RESPIRATORY_FAILURE = "呼吸衰竭",
		CRIT_AORTIC_RUPTURE = "主动脉破裂",
		CRIT_DECAPITATION = "斩首",
		CRIT_RESPIRATORY_ARREST = "呼吸停止",
		HUD_DIAGNOSE = "[右键] 诊断",
		HUD_SELF_DIAGNOSE = "[左键] 自我诊断",
		HUD_TOGGLE_MODE = "[R] 切换模式",
		HUD_MODE_FULL = "完整",
		HUD_MODE_ABNORMAL = "仅异常",
		HUD_UNKNOWN = "未知",
		MODE_SWITCH_PREFIX = "[医疗PDA] 模式: ",
	},
	["en"] = {
		PRINT_NAME = "Медицинский диагностический планшет",
		INSTRUCTIONS = [[ЛКМ — самодиагностика
ПКМ — диагностика цели
R — переключить режим
В консоли:
hg_iem_language en — английский
hg_iem_language cn — китайский]],
		ERROR_INVALID_PATIENT = "Ошибка: неверный пациент.",
		ERROR_NO_BIO_DATA = "Ошибка: биологические данные не найдены.",
		MODE_FULL = "=== ПОЛНАЯ ДИАГНОСТИКА ===",
		MODE_ABNORMAL = "=== ТОЛЬКО ОТКЛОНЕНИЯ ===",
		STATUS_ALIVE = "Жив",
		STATUS_DECEASED = "Мёртв",
		STATUS_CONSCIOUS = "В сознании",
		STATUS_UNCONSCIOUS = "Без сознания",
		STATUS_PREFIX = "Состояние",
		BLOOD_TYPE_PREFIX = "Группа крови",
		NO_ABNORMAL = "Аномалий не обнаружено.",
		ASSESSMENT = "--- ОЦЕНКА ---",
		CRITICAL_PREFIX = "КРИТИЧНО",
		STATUS_SERIOUS = "Состояние: тяжёлое, но стабильное",
		STATUS_STABLE = "Состояние: стабильное",
		END_DIAGNOSIS = "=== КОНЕЦ ДИАГНОСТИКИ ===",
		BLOOD_VOLUME = "Объём крови",
		BLOOD_NORMAL = "Норма",
		BLOOD_MODERATE = "Умеренная кровопотеря",
		BLOOD_SEVERE = "Тяжёлое кровотечение",
		BLOOD_CRITICAL = "КРИТИЧЕСКИ — почти смертельно",
		EXTERNAL_BLEEDING = "Наружное кровотечение",
		BLEED_PROFUSE = "Сильное",
		BLEED_MODERATE = "Умеренное",
		BLEED_SLIGHT = "Слабое",
		INTERNAL_BLEEDING = "Внутреннее кровотечение",
	WOUND_SIZE = "Размер раны",
	WOUND_SIZE_NONE = "Нет",
	WOUND_SIZE_SLIGHT = "Слабый",
	WOUND_SIZE_MODERATE = "Умеренный",
	WOUND_SIZE_SEVERE = "Тяжёлый",
	HEMOTHORAX = "Гемоторакс",
	HEMOTHORAX_NONE = "Нет",
	HEMOTHORAX_MILD = "Лёгкий",
	HEMOTHORAX_MODERATE = "Умеренный",
	HEMOTHORAX_SEVERE = "Тяжёлый",
		INTERNAL_CRITICAL = "КРИТИЧНО",
		PULSE = "Пульс",
		PULSE_NORMAL = "Норма",
		PULSE_LOW = "Низкий",
		PULSE_BARELY = "Едва прощупывается",
		PULSE_ELEVATED = "Повышен",
		PULSE_TACHY = "Тахикардия",
		HEART_RATE = "Частота сердечных сокращений",
		HEART_NORMAL = "Норма",
		HEART_ARREST = "Сердце: ОСТАНОВКА СЕРДЦА",
		HEART_FIBRILLATION = "Риск фибрилляции желудочков",
		-- REMORSE-ISM Extra
		-- Cardiac subsystem
		FIBRILLATION             = "Фибрилляция желудочков",
		FIBRILLATION_ACTIVE      = "АКТИВНА - требуется дефибрилляция",
		ARRHYTHMIA               = "Аритмия",
		ARRHYTHMIA_SEVERE        = "Тяжёлая аритмия",
		BLOOD_PRESSURE           = "Артериальное давление",
		BP_HYPERTENSION          = "Гипертензия",
		BP_HYPOTENSION           = "Гипотензия",
		BP_CRITICAL_LOW          = "КРИТИЧНО - предшоковое состояние",
		BP_CRITICAL_HIGH         = "КРИТИЧНО - гипертонический криз",
		CARDIAC_OUTPUT           = "Сердечный выброс",
		CARDIAC_OUTPUT_LOW       = "Снижен - недостаточное кровоснабжение",
		CARDIAC_OUTPUT_CRITICAL  = "КРИТИЧНО - отказ насоса",
		MYOCARDIAL_O2            = "Кислород в миокарде",
		MYOCARDIAL_O2_LOW        = "Гипоксия миокарда",
		MYOCARDIAL_O2_CRITICAL   = "КРИТИЧНО - ишемия",
		HEART_STRAIN             = "Нагрузка на сердце",
		HEART_STRAIN_SEVERE      = "Тяжёлая нагрузка",
		-- Brain subsystem
		BRAIN_FRONTAL           = "Лобная доля",
		BRAIN_PARIETAL          = "Теменная доля",
		BRAIN_TEMPORAL          = "Височная доля",
		BRAIN_OCCIPITAL         = "Затылочная доля",
		BRAIN_LOBE_MILD         = "лёгкое повреждение",
		BRAIN_LOBE_MODERATE     = "умеренное повреждение",
		BRAIN_LOBE_SEVERE       = "тяжёлое повреждение",
		BRAIN_LOBE_CRITICAL     = "КРИТИЧНО",
		BRAIN_FRONTAL_DESC      = "повреждение - нарушены мышление и принятие решений",
		BRAIN_PARIETAL_DESC     = "повреждение - нарушены ощущения и пространственная ориентация",
		BRAIN_TEMPORAL_DESC     = "повреждение - нарушены память и слух, риск судорог",
		BRAIN_OCCIPITAL_DESC    = "повреждение - нарушена обработка зрительной информации",
		BRAIN_CEREBELLUM        = "Мозжечок",
		BRAIN_STEM              = "Ствол мозга",
		BRAIN_CEREBELLUM_DESC   = "повреждение - нарушена координация и равновесие",
		BRAIN_STEM_DESC         = "повреждение - нарушены дыхание и сердечный ритм",
		BRAIN_HEMORRHAGE        = "Кровоизлияние в мозг",
		BRAIN_HEMORRHAGE_ACTIVE = "АКТИВНО - внутричерепное давление растёт",
		BRAIN_HEMORRHAGE_MILD   = "небольшое кровотечение",
		BRAIN_HEMORRHAGE_SEVERE = "сильное кровотечение",
		BRAIN_BLEED_RATE        = "Скорость кровотечения",
		BRAIN_BLEED_RATE_HIGH   = "быстрая",
		BRAIN_BLEED_RATE_SLOW   = "медленная",
		-- Mental state
		PANIC_ATTACK             = "Паническая атака",
		PANIC_ATTACK_ACTIVE      = "АКТИВНА",
		PANIC_ATTACK_LEVEL       = "Нарастание паники",
		DEPRESSION               = "Депрессия",
		DEPRESSION_MILD          = "Лёгкая",
		DEPRESSION_MODERATE      = "Умеренная - риск самоповреждения",
		DEPRESSION_SEVERE        = "Тяжёлая - риск самоповреждения",
		DEPRESSION_CRITICAL      = "КРИТИЧНО - риск самоповреждения",
		SEIZURE                  = "Судороги",
		SEIZURE_ACTIVE           = "АКТИВНЫ",
		SEIZURE_IMMINENT         = "Неизбежны",
		-- Common
		STATUS_NORMAL            = "Норма",
		-- Critical
		CRIT_FIBRILLATION        = "ФИБРИЛЛЯЦИЯ ЖЕЛУДОЧКОВ",
		CRIT_SEVERE_HYPOTENSION  = "ТЯЖЁЛАЯ ГИПОТЕНЗИЯ",
		CRIT_MYOCARDIAL_ISCHEMIA = "ИШЕМИЯ МИОКАРДА",
		CRIT_SEIZURE             = "СУДОРОГИ",
		--
		BLOOD_OXYGEN = "Кислород в крови",
		O2_NORMAL = "Норма",
		O2_MILD = "Лёгкая гипоксия",
		O2_MODERATE = "Умеренная гипоксия",
		O2_SEVERE = "Тяжёлая гипоксия",
		O2_CRITICAL = "КРИТИЧЕСКИ — гипоксия неминуема",
		TEMPERATURE = "Температура",
		TEMP_NORMAL = "Норма",
		TEMP_LOW = "Пониженная температура",
		TEMP_FEVER = "Лихорадка",
		TEMP_HYPER = "Гипертермия",
		TEMP_HYPER_CRIT = "КРИТИЧНО - гипертермия",
		TEMP_HYPO = "Гипотермия",
		TEMP_HYPO_CRIT = "КРИТИЧНО - тяжёлая гипотермия",
		PAIN_LEVEL = "Уровень боли",
		PAIN_MODERATE = "Умеренная",
		PAIN_SEVERE = "Сильная",
		PAIN_CRITICAL = "КРИТИЧНО",
		SHOCK_INDEX = "Индекс шока",
		SHOCK_WARNING = "Предупреждение",
		SHOCK_CRITICAL = "КРИТИЧНО",
		IMMOBILIZATION = "Иммобилизация",
		BRAIN_DAMAGE = "Повреждение мозга",
		BRAIN_MODERATE = "Умеренная травма",
		BRAIN_SEVERE = "Тяжёлая травма",
		BRAIN_DEATH = "КРИТИЧНО - смерть мозга неизбежна",
		SKULL_FRACTURE = "Перелом черепа",
		CONSCIOUSNESS = "Сознание",
		DISORIENTATION = "Дезориентация",
		LUMBAR_SPINE = "Поясничный отдел позвоночника",
		THORACIC_SPINE = "Грудной отдел позвоночника",
		CERVICAL_SPINE = "Шейный отдел позвоночника",
		SPINE_FRACTURED = "ПЕРЕЛОМ - риск параплегии",
		SPINE_FRACTURED_SIMPLE = "ПЕРЕЛОМ",
		SPINE_PARAPLEGIA = "ПЕРЕЛОМ - риск тетраплегии",
		SPINE_DAMAGED = "повреждён",
		CHEST_TRAUMA = "Травма грудной клетки",
		PELVIS_DAMAGE = "Повреждение таза",
		HEART_DAMAGE = "Повреждение сердца",
		LEFT_LUNG = "Левое лёгкое",
		RIGHT_LUNG = "Правое лёгкое",
		LUNG_DAMAGED = "повреждено",
		LUNG_PUNCTURED = "ПРОНИКАЮЩЕЕ РАНЕНИЕ",
		PNEUMOTHORAX = "Пневмоторакс",
		TRACHEA_DAMAGE = "Повреждение трахеи",
		LUNG_FUNCTION_FAILED = "Функция лёгких: ОТКАЗ - остановка дыхания",
		LIVER_DAMAGE = "Повреждение печени",
		STOMACH_DAMAGE = "Повреждение желудка",
		INTESTINAL_DAMAGE = "Повреждение кишечника",
		LEFT_LEG = "Левая нога",
		RIGHT_LEG = "Правая нога",
		LEFT_ARM = "Левая рука",
		RIGHT_ARM = "Правая рука",
		LIMB_FRACTURED = "ПЕРЕЛОМ",
		LIMB_DISLOCATED = "ВЫВИХ",
		LIMB_AMPUTATED = "АМПУТАЦИЯ",
		ARTERY_SEVERED = "ПЕРЕРЕЗАНА",
		JAW_DAMAGE = "Повреждение челюсти",
		JAW_DISLOCATED = "Челюсть: ВЫВИХ",
		AORTA_SEVERED = "Аорта: ПЕРЕРЕЗАНА - СМЕРТЕЛЬНО",
		SPINAL_ARTERY_SEVERED = "Спинальная артерия: ПЕРЕРЕЗАНА",
		WOUNDS = "Раны",
		BULLET_WOUNDS = " огнестрельное(ые) ранение(я)",
		STAB_WOUNDS = " колотое(ые) ранение(я)",
		SLASH_WOUNDS = " резаное(ые) ранение(я)",
		BRUISES = " ушиб(ы)",
		BURNS = " ожог(и)",
		BLAST_TRAUMAS = " взрывная травма(ы)",
		ADRENALINE = "Адреналин",
		ADRENALINE_ELEVATED = "Повышен",
		ANALGESIA = "Обезболивание",
		ANALGESIA_ACTIVE = "Активно",
		PAINKILLERS = "Обезболивающее",
		PAINKILLERS_ACTIVE = "Активно",
		TRANQUILIZER = "Транквилизатор",
		CO_POISONING = "Отравление угарным газом",
		PATHOWOGEN = "Патогенная инфекция",
		PATHOWOGEN_POSITIVE = "ПОЛОЖИТЕЛЬНО",
		ASSIMILATION = "Ассимиляция",
		BERSERK_STATE = "Состояние берсерка",
		NORADRENALINE = "Норадреналин",
		SUPERFIGHTER = "Суперборец",
		SUPERFIGHTER_ACTIVE = "АКТИВЕН",
		CRIT_BLOOD_LOSS = "КРИТИЧЕСКАЯ ПОТЕРЯ КРОВИ",
		CRIT_CARDIAC_ARREST = "ОСТАНОВКА СЕРДЦА",
		CRIT_BRAIN_DEATH = "СМЕРТЬ МОЗГА НЕИЗБЕЖНА",
		CRIT_RESPIRATORY_FAILURE = "ДЫХАТЕЛЬНАЯ НЕДОСТАТОЧНОСТЬ",
		CRIT_AORTIC_RUPTURE = "РАЗРЫВ АОРТЫ",
		CRIT_DECAPITATION = "ОБЕЗГЛАВЛИВАНИЕ",
		CRIT_RESPIRATORY_ARREST = "ОСТАНОВКА ДЫХАНИЯ",
		HUD_DIAGNOSE = "[ПКМ] Диагностика",
		HUD_SELF_DIAGNOSE = "[ЛКМ] Самодиагностика",
		HUD_TOGGLE_MODE = "[R] Сменить режим",
		HUD_MODE_FULL = "Полный",
		HUD_MODE_ABNORMAL = "Только отклонения",
		HUD_UNKNOWN = "Неизвестно",
		MODE_SWITCH_PREFIX = "[Медицинский планшет] Режим: ",
	}
}

-- 获取指定玩家的当前语言 (与其他武器统一)
function SWEP:GetLang(ply)
	local lang = "en"
	if CLIENT then
		lang = GetConVarString("hg_iem_language") or "en"
	elseif IsValid(ply) then
		lang = ply:GetInfo("hg_iem_language") or "en"
	end
	if lang == "zh" or lang == "cn" or lang == "chinese" or lang == "中文" then
		return "cn"
	end
	return "en"
end

-- 翻译函数
function SWEP:Tr(ply, key)
	local lang = self:GetLang(ply)
	local dict = self.Languages[lang] or self.Languages["en"]
	return dict[key] or key
end

-- 动态更新武器名称和说明（与其他武器一致）
function SWEP:UpdateLang(ply)
	if not IsValid(ply) then return end
	local lang = self:GetLang(ply)
	if self.CurrentLang == lang then return end
	self.CurrentLang = lang

	local L = function(key) return self:Tr(ply, key) end
	self.PrintName = L("PRINT_NAME")
	self.Instructions = L("INSTRUCTIONS")
end

-- 从 weapon_hands_sh.lua 复制的视线追踪函数
local function WhomILookinAt(ply, cone, dist)
	local CreatureTr, ObjTr, OtherTr
	for i = 1, 150 * cone do
		local Tr = hg.eyeTrace(ply, dist)
		if Tr.Hit and not Tr.HitSky and Tr.Entity then
			local Ent, Class = Tr.Entity, Tr.Entity:GetClass()
			if Ent:IsPlayer() or Ent:IsNPC() then
				CreatureTr = Tr
			elseif (Class == "prop_physics") or (Class == "prop_physics_multiplayer") or (Class == "prop_ragdoll") then
				ObjTr = Tr
			else
				OtherTr = Tr
			end
		end
	end

	if CreatureTr then return CreatureTr.Entity, CreatureTr.HitPos, CreatureTr.HitNormal, CreatureTr.PhysicsBone, CreatureTr end
	if ObjTr then return ObjTr.Entity, ObjTr.HitPos, ObjTr.HitNormal, ObjTr.PhysicsBone, ObjTr end
	if OtherTr then return OtherTr.Entity, OtherTr.HitPos, OtherTr.HitNormal, OtherTr.PhysicsBone, OtherTr end

	return
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetNextPrimaryFire(CurTime())
	self:SetNextSecondaryFire(CurTime())
	self.CurrentLang = ""
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
end

function SWEP:Think()
	local owner = self:GetOwner()
	if IsValid(owner) and (self.NextLangCheck or 0) < CurTime() then
		self.NextLangCheck = CurTime() + 0.5
		self:UpdateLang(owner)
	end
end

function SWEP:Deploy()
	self:SetNextPrimaryFire(CurTime())
	self:SetNextSecondaryFire(CurTime())
	local owner = self:GetOwner()
	if IsValid(owner) then
		self:UpdateLang(owner)
	end
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or owner:InVehicle() then return end
	if not IsFirstTimePredicted() then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	self:SetNextPrimaryFire(CurTime() + self.DiagnosisCooldown)

	if SERVER then
		self:DiagnosePlayer(owner, owner)
	end

	if CLIENT then
		surface.PlaySound("garrysmod/content_downloaded.wav")
	end
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or owner:InVehicle() then return end
	if not IsFirstTimePredicted() then return end
	if self:GetNextSecondaryFire() > CurTime() then return end

	local Ent, HitPos, HitNormal, PhysBone, Tr = WhomILookinAt(owner, 0.3, self.DiagnosisRange)

	if not IsValid(Ent) then return end

	local target = Ent
	if Ent:IsRagdoll() then
		local ragOwner = hg.RagdollOwner and hg.RagdollOwner(Ent) or nil
		if IsValid(ragOwner) then
			target = ragOwner
		end
	end

	if not target:IsPlayer() and not target:IsNPC() and not (target.organism and target.organism.fakePlayer) then
		if CLIENT then
			surface.PlaySound("buttons/button10.wav")
		end
		return
	end

	self:SetNextSecondaryFire(CurTime() + self.DiagnosisCooldown)

	if SERVER then
		self:DiagnosePlayer(owner, target)
	end

	if CLIENT then
		surface.PlaySound("garrysmod/content_downloaded.wav")
	end
end

function SWEP:Reload()
	if not IsFirstTimePredicted() then return end
	if self:GetNextPrimaryFire() > CurTime() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self.AbnormalOnlyMode = not self.AbnormalOnlyMode
	self:SetNextPrimaryFire(CurTime() + 1)

	if SERVER then
		local modeName = self.AbnormalOnlyMode and self:Tr(owner, "MODE_ABNORMAL") or self:Tr(owner, "MODE_FULL")
		owner:ChatPrint(self:Tr(owner, "MODE_SWITCH_PREFIX") .. modeName)
	end

	if CLIENT then
		surface.PlaySound(self.AbnormalOnlyMode and "buttons/button14.wav" or "buttons/button15.wav")
	end

	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetNextSecondaryFire(CurTime() + 1)
end

-- ==================== 核心诊断逻辑 (多语言版) ====================

function SWEP:DiagnosePlayer(doctor, patient)
	local abnormalOnly = self.AbnormalOnlyMode
	local L = function(key) return self:Tr(doctor, key) end

	if not IsValid(patient) then
		doctor:ChatPrint(L("ERROR_INVALID_PATIENT"))
		return
	end

	local org = patient.organism
	if not org then
		doctor:ChatPrint(L("ERROR_NO_BIO_DATA"))
		return
	end

	local modeLabel = abnormalOnly and L("MODE_ABNORMAL") or L("MODE_FULL")
	doctor:ChatPrint(modeLabel)

	local abnormalities = {}
	local hasAnyAbnormal = false

	local function addAbnormal(text)
		table.insert(abnormalities, text)
		hasAnyAbnormal = true
	end

	-- 生命体征概览
	if not abnormalOnly then
		local alive = org.alive and L("STATUS_ALIVE") or L("STATUS_DECEASED")
		local otrub = org.otrub and L("STATUS_UNCONSCIOUS") or L("STATUS_CONSCIOUS")
		doctor:ChatPrint(L("STATUS_PREFIX") .. ": " .. alive .. " | " .. otrub)
	end

	-- 血液系统
	if org.blood then
		if org.blood < 4500 then
			local bloodStatus = L("BLOOD_NORMAL")
			if org.blood < 2000 then
				bloodStatus = L("BLOOD_CRITICAL")
			elseif org.blood < 3000 then
				bloodStatus = L("BLOOD_SEVERE")
			else
				bloodStatus = L("BLOOD_MODERATE")
			end
			addAbnormal(L("BLOOD_VOLUME") .. ": " .. math.Round(org.blood) .. "/5000 ml (" .. bloodStatus .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("BLOOD_VOLUME") .. ": " .. math.Round(org.blood) .. "/5000 ml (" .. L("BLOOD_NORMAL") .. ")")
		end
	end

	if org.bleed and org.bleed > 0.1 then
		local bleedLevel = org.bleed > 10 and L("BLEED_PROFUSE") or org.bleed > 5 and L("BLEED_MODERATE") or L("BLEED_SLIGHT")
		addAbnormal(L("EXTERNAL_BLEEDING") .. ": " .. bleedLevel .. " (" .. math.Round(org.bleed, 1) .. ")")
	end

	if org.internalBleed and org.internalBleed > 0.5 then
		addAbnormal(L("INTERNAL_BLEEDING") .. ": " .. math.Round(org.internalBleed, 1) .. " - " .. L("INTERNAL_CRITICAL"))
	end

	local woundSize = 0
	for _, wound in ipairs(org.wounds or {}) do
		woundSize = woundSize + (tonumber(wound[1]) or 0)
	end

	if woundSize > 0 then
		local woundSizeLevel = woundSize > 30 and L("WOUND_SIZE_SEVERE")
			or woundSize > 10 and L("WOUND_SIZE_MODERATE")
			or L("WOUND_SIZE_SLIGHT")
		addAbnormal(L("WOUND_SIZE") .. ": " .. string.format("%.1f", woundSize) .. " (" .. woundSizeLevel .. ")")
	elseif not abnormalOnly then
		doctor:ChatPrint(L("WOUND_SIZE") .. ": 0.0 (" .. L("WOUND_SIZE_NONE") .. ")")
	end

	local wantToVomit = tonumber(org.wantToVomit) or 0
	if wantToVomit > 0 then
		local hemothoraxLevel = wantToVomit > 0.9 and L("HEMOTHORAX_SEVERE")
			or wantToVomit > 0.5 and L("HEMOTHORAX_MODERATE")
			or L("HEMOTHORAX_MILD")
		addAbnormal(L("HEMOTHORAX") .. ": " .. string.format("%.2f", wantToVomit) .. " (" .. hemothoraxLevel .. ")")
	elseif not abnormalOnly then
		doctor:ChatPrint(L("HEMOTHORAX") .. ": 0.00 (" .. L("HEMOTHORAX_NONE") .. ")")
	end

	-- 脉搏与心脏
	if org.pulse then
		if org.pulse < 50 or org.pulse > 90 then
			local pulseStatus = L("PULSE_NORMAL")
			if org.pulse < 20 then
				pulseStatus = L("PULSE_BARELY")
			elseif org.pulse < 50 then
				pulseStatus = L("PULSE_LOW")
			elseif org.pulse > 150 then
				pulseStatus = L("PULSE_TACHY")
			else
				pulseStatus = L("PULSE_ELEVATED")
			end
			addAbnormal(L("PULSE") .. ": " .. math.Round(org.pulse) .. " bpm (" .. pulseStatus .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("PULSE") .. ": " .. math.Round(org.pulse) .. " bpm (" .. L("PULSE_NORMAL") .. ")")
		end
	end

	-- === 心脏子系统扩展（MOD 版新增）===

	-- 心室纤颤
	if org.fibrillation then
		addAbnormal(L("FIBRILLATION") .. ": " .. L("FIBRILLATION_ACTIVE"))
	end

	-- 心律失常
	if org.arrhythmia and org.arrhythmia > 0.15 then
		local arrLevel = org.arrhythmia > 0.65 and L("ARRHYTHMIA_SEVERE")
			or (math.Round(org.arrhythmia * 100, 1) .. "%")
		addAbnormal(L("ARRHYTHMIA") .. ": " .. arrLevel)
	end

	-- 血压
	if org.bloodPressure then
		local bp = org.bloodPressure
		local bpStr
		if org.systolic and org.diastolic then
			bpStr = math.Round(org.systolic) .. "/" .. math.Round(org.diastolic) .. " mmHg"
		else
			bpStr = math.Round(bp) .. " mmHg"
		end

		if bp < 55 then
			addAbnormal(L("BLOOD_PRESSURE") .. ": " .. bpStr .. " (" .. L("BP_HYPOTENSION") .. " - " .. L("BP_CRITICAL_LOW") .. ")")
		elseif bp < 75 then
			addAbnormal(L("BLOOD_PRESSURE") .. ": " .. bpStr .. " (" .. L("BP_HYPOTENSION") .. ")")
		elseif bp > 150 then
			addAbnormal(L("BLOOD_PRESSURE") .. ": " .. bpStr .. " (" .. L("BP_HYPERTENSION") .. " - " .. L("BP_CRITICAL_HIGH") .. ")")
		elseif bp > 115 then
			addAbnormal(L("BLOOD_PRESSURE") .. ": " .. bpStr .. " (" .. L("BP_HYPERTENSION") .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("BLOOD_PRESSURE") .. ": " .. bpStr .. " (" .. L("STATUS_NORMAL") .. ")")
		end
	end

	-- 心输出量
	if org.cardiacOutput then
		local co = org.cardiacOutput
		if co < 0.35 then
			addAbnormal(L("CARDIAC_OUTPUT") .. ": " .. math.Round(co, 2) .. " (" .. L("CARDIAC_OUTPUT_CRITICAL") .. ")")
		elseif co < 0.65 then
			addAbnormal(L("CARDIAC_OUTPUT") .. ": " .. math.Round(co, 2) .. " (" .. L("CARDIAC_OUTPUT_LOW") .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("CARDIAC_OUTPUT") .. ": " .. math.Round(co, 2) .. " (" .. L("STATUS_NORMAL") .. ")")
		end
	end

	-- 心肌氧合
	if org.myocardialOxygen and org.myocardialOxygen < 0.65 then
		local myoLevel = org.myocardialOxygen < 0.35 and L("MYOCARDIAL_O2_CRITICAL") or L("MYOCARDIAL_O2_LOW")
		addAbnormal(L("MYOCARDIAL_O2") .. ": " .. math.Round(org.myocardialOxygen * 100) .. "% (" .. myoLevel .. ")")
	end

	-- 心脏劳损
	if org.heartStrain and org.heartStrain > 0.2 then
		local strainLevel = org.heartStrain > 0.6 and L("HEART_STRAIN_SEVERE") or (math.Round(org.heartStrain * 100) .. "%")
		addAbnormal(L("HEART_STRAIN") .. ": " .. strainLevel)
	end

	if org.heartbeat then
		if org.heartstop then
			addAbnormal(L("HEART_ARREST"))
		elseif org.heartbeat > 200 then
			addAbnormal(L("HEART_RATE") .. ": " .. math.Round(org.heartbeat) .. " bpm (" .. L("HEART_FIBRILLATION") .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("HEART_RATE") .. ": " .. math.Round(org.heartbeat) .. " bpm (" .. L("HEART_NORMAL") .. ")")
		end
	end

	-- 血氧
	if org.o2 and org.o2[1] then
		local o2 = org.o2[1]
		if o2 < 25 then
			local o2Status = L("O2_NORMAL")
			if o2 < 5 then
				o2Status = L("O2_CRITICAL")
			elseif o2 < 12 then
				o2Status = L("O2_SEVERE")
			elseif o2 < 20 then
				o2Status = L("O2_MODERATE")
			else
				o2Status = L("O2_MILD")
			end
			addAbnormal(L("BLOOD_OXYGEN") .. ": " .. math.Round(o2, 1) .. "/30 (" .. o2Status .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("BLOOD_OXYGEN") .. ": " .. math.Round(o2, 1) .. "/30 (" .. L("O2_NORMAL") .. ")")
		end
	end

	-- 体温
	if org.temperature then
		if org.temperature < 35 or org.temperature > 38 then
			local tempStatus = L("TEMP_NORMAL")
			if org.temperature < 28 then
				tempStatus = L("TEMP_HYPO_CRIT")
			elseif org.temperature < 32 then
				tempStatus = L("TEMP_HYPO")
			elseif org.temperature > 42 then
				tempStatus = L("TEMP_HYPER_CRIT")
			elseif org.temperature > 40 then
				tempStatus = L("TEMP_HYPER")
			elseif org.temperature > 38 then
				tempStatus = L("TEMP_FEVER")
			else
				tempStatus = L("TEMP_LOW")
			end
			addAbnormal(L("TEMPERATURE") .. ": " .. math.Round(org.temperature, 1) .. " C (" .. tempStatus .. ")")
		elseif not abnormalOnly then
			doctor:ChatPrint(L("TEMPERATURE") .. ": " .. math.Round(org.temperature, 1) .. " C (" .. L("TEMP_NORMAL") .. ")")
		end
	end

	-- 疼痛与休克
	if org.pain and org.pain > 20 then
		local painLevel = org.pain > 80 and " - " .. L("PAIN_CRITICAL") or org.pain > 50 and " - " .. L("PAIN_SEVERE") or " - " .. L("PAIN_MODERATE")
		addAbnormal(L("PAIN_LEVEL") .. ": " .. math.Round(org.pain) .. painLevel)
	end

	if org.shock and org.shock > 10 then
		local shockLevel = org.shock > 50 and " - " .. L("SHOCK_CRITICAL") or " - " .. L("SHOCK_WARNING")
		addAbnormal(L("SHOCK_INDEX") .. ": " .. math.Round(org.shock, 1) .. shockLevel)
	end

	if org.immobilization and org.immobilization > 0 then
		addAbnormal(L("IMMOBILIZATION") .. ": " .. math.Round(org.immobilization, 1) .. "%")
	end

	-- 大脑损伤
	if org.brain and org.brain > 0 then
		local brainStatus = org.brain > 0.6 and L("BRAIN_DEATH") or org.brain > 0.4 and L("BRAIN_SEVERE") or L("BRAIN_MODERATE")
		addAbnormal(L("BRAIN_DAMAGE") .. ": " .. math.Round(org.brain * 100, 1) .. "% (" .. brainStatus .. ")")
	end

	local function lobeLevel(amount)
		if amount >= 0.6 then return L("BRAIN_LOBE_CRITICAL")
		elseif amount >= 0.4 then return L("BRAIN_LOBE_SEVERE")
		elseif amount >= 0.2 then return L("BRAIN_LOBE_MODERATE")
		else return L("BRAIN_LOBE_MILD")
		end
	end

	local function addLobe(nameKey, valueKey, descKey, amount)
		if not amount or amount <= 0.02 then return end
		local pct = math.Round(amount * 100, 1)
		local level = lobeLevel(amount)
		local desc = L(descKey)
		addAbnormal(L(nameKey) .. ": " .. pct .. "% (" .. level .. " - " .. desc .. ")")
	end

	addLobe("BRAIN_FRONTAL",   nil, "BRAIN_FRONTAL_DESC",   org.brainFrontal)
	addLobe("BRAIN_PARIETAL",  nil, "BRAIN_PARIETAL_DESC",  org.brainParietal)
	addLobe("BRAIN_TEMPORAL",  nil, "BRAIN_TEMPORAL_DESC",  org.brainTemporal)
	addLobe("BRAIN_OCCIPITAL", nil, "BRAIN_OCCIPITAL_DESC", org.brainOccipital)
	addLobe("BRAIN_CEREBELLUM", nil, "BRAIN_CEREBELLUM_DESC", org.brainCerebellum)
	addLobe("BRAIN_STEM", nil, "BRAIN_STEM_DESC", org.brainStem)

	-- 脑出血
	if org.brainHemorrhage and org.brainHemorrhage > 0.02 then
		local pct = math.Round(org.brainHemorrhage * 100, 1)
		local hLevel
		if org.brainHemorrhage > 0.6 then
			hLevel = L("BRAIN_HEMORRHAGE_SEVERE")
		else
			hLevel = L("BRAIN_HEMORRHAGE_MILD")
		end

		local bleedRate = org.brainBleedRate or 0
		local rateTxt = ""
		if bleedRate > 0.004 then
			rateTxt = " | " .. L("BRAIN_BLEED_RATE") .. ": "
				.. L("BRAIN_BLEED_RATE_HIGH") .. " (" .. string.format("%.4f", bleedRate) .. ")"
		elseif bleedRate > 0 then
			rateTxt = " | " .. L("BRAIN_BLEED_RATE") .. ": "
				.. L("BRAIN_BLEED_RATE_SLOW") .. " (" .. string.format("%.4f", bleedRate) .. ")"
		end

		local activeNote = org.brainHemorrhage > 0.3 and " - " .. L("BRAIN_HEMORRHAGE_ACTIVE") or ""

		addAbnormal(L("BRAIN_HEMORRHAGE") .. ": " .. pct .. "% (" .. hLevel .. activeNote .. ")" .. rateTxt)
	end

	if org.skull and org.skull > 0 then
		addAbnormal(L("SKULL_FRACTURE") .. ": " .. math.Round(org.skull * 100, 1) .. "%")
	end

	if org.consciousness and org.consciousness < 1 then
		addAbnormal(L("CONSCIOUSNESS") .. ": " .. math.Round(org.consciousness * 100, 1) .. "%")
	end

	if org.disorientation and org.disorientation > 0.5 then
		addAbnormal(L("DISORIENTATION") .. ": " .. math.Round(org.disorientation, 1))
	end

	-- 脊柱损伤
	if org.spine1 and org.spine1 >= 0.8 then
		addAbnormal(L("LUMBAR_SPINE") .. ": " .. L("SPINE_FRACTURED"))
	elseif org.spine1 and org.spine1 > 0.1 then
		addAbnormal(L("LUMBAR_SPINE") .. ": " .. math.Round(org.spine1 * 100, 1) .. "% " .. L("SPINE_DAMAGED"))
	end

	if org.spine2 and org.spine2 >= 0.8 then
		addAbnormal(L("THORACIC_SPINE") .. ": " .. L("SPINE_FRACTURED_SIMPLE"))
	elseif org.spine2 and org.spine2 > 0.1 then
		addAbnormal(L("THORACIC_SPINE") .. ": " .. math.Round(org.spine2 * 100, 1) .. "% " .. L("SPINE_DAMAGED"))
	end

	if org.spine3 and org.spine3 >= 0.8 then
		addAbnormal(L("CERVICAL_SPINE") .. ": " .. L("SPINE_PARAPLEGIA"))
	elseif org.spine3 and org.spine3 > 0.1 then
		addAbnormal(L("CERVICAL_SPINE") .. ": " .. math.Round(org.spine3 * 100, 1) .. "% " .. L("SPINE_DAMAGED"))
	end

	-- 胸腔与内脏
	if org.chest and org.chest > 0 then
		addAbnormal(L("CHEST_TRAUMA") .. ": " .. math.Round(org.chest * 100, 1) .. "%")
	end

	if org.pelvis and org.pelvis > 0 then
		addAbnormal(L("PELVIS_DAMAGE") .. ": " .. math.Round(org.pelvis * 100, 1) .. "%")
	end

	if org.heart and org.heart > 0 then
		addAbnormal(L("HEART_DAMAGE") .. ": " .. math.Round(org.heart * 100, 1) .. "%")
	end

	-- 肺部
	if org.lungsL and org.lungsL[1] and org.lungsL[1] > 0 then
		addAbnormal(L("LEFT_LUNG") .. ": " .. math.Round(org.lungsL[1] * 100, 1) .. "% " .. L("LUNG_DAMAGED"))
	end

	if org.lungsR and org.lungsR[1] and org.lungsR[1] > 0 then
		addAbnormal(L("RIGHT_LUNG") .. ": " .. math.Round(org.lungsR[1] * 100, 1) .. "% " .. L("LUNG_DAMAGED"))
	end

	if org.lungsL and org.lungsL[2] and org.lungsL[2] >= 1 then
		addAbnormal(L("LEFT_LUNG") .. ": " .. L("LUNG_PUNCTURED"))
	end

	if org.lungsR and org.lungsR[2] and org.lungsR[2] >= 1 then
		addAbnormal(L("RIGHT_LUNG") .. ": " .. L("LUNG_PUNCTURED"))
	end

	if org.pneumothorax and org.pneumothorax > 0 then
		addAbnormal(L("PNEUMOTHORAX") .. ": " .. math.Round(org.pneumothorax * 100, 1) .. "%")
	end

	if org.trachea and org.trachea > 0 then
		addAbnormal(L("TRACHEA_DAMAGE") .. ": " .. math.Round(org.trachea * 100, 1) .. "%")
	end

	if org.lungsfunction ~= nil and not org.lungsfunction then
		addAbnormal(L("LUNG_FUNCTION_FAILED"))
	end

	-- 消化系统
	if org.liver and org.liver > 0.1 then
		addAbnormal(L("LIVER_DAMAGE") .. ": " .. math.Round(org.liver * 100, 1) .. "%")
	end

	if org.stomach and org.stomach > 0.1 then
		addAbnormal(L("STOMACH_DAMAGE") .. ": " .. math.Round(org.stomach * 100, 1) .. "%")
	end

	if org.intestines and org.intestines > 0.1 then
		addAbnormal(L("INTESTINAL_DAMAGE") .. ": " .. math.Round(org.intestines * 100, 1) .. "%")
	end

	-- 四肢损伤
	if org.lleg and org.lleg > 0 then
		local legStatus = org.lleg >= 1 and L("LIMB_FRACTURED") or math.Round(org.lleg * 100, 1) .. "% " .. L("SPINE_DAMAGED")
		addAbnormal(L("LEFT_LEG") .. ": " .. legStatus)
	end
	if org.llegdislocation then addAbnormal(L("LEFT_LEG") .. ": " .. L("LIMB_DISLOCATED")) end
	if org.llegamputated then addAbnormal(L("LEFT_LEG") .. ": " .. L("LIMB_AMPUTATED")) end
	if org.llegartery and org.llegartery >= 1 then addAbnormal(L("LEFT_LEG") .. " " .. L("ARTERY_SEVERED")) end

	if org.rleg and org.rleg > 0 then
		local legStatus = org.rleg >= 1 and L("LIMB_FRACTURED") or math.Round(org.rleg * 100, 1) .. "% " .. L("SPINE_DAMAGED")
		addAbnormal(L("RIGHT_LEG") .. ": " .. legStatus)
	end
	if org.rlegdislocation then addAbnormal(L("RIGHT_LEG") .. ": " .. L("LIMB_DISLOCATED")) end
	if org.rlegamputated then addAbnormal(L("RIGHT_LEG") .. ": " .. L("LIMB_AMPUTATED")) end
	if org.rlegartery and org.rlegartery >= 1 then addAbnormal(L("RIGHT_LEG") .. " " .. L("ARTERY_SEVERED")) end

	if org.larm and org.larm > 0 then
		local armStatus = org.larm >= 1 and L("LIMB_FRACTURED") or math.Round(org.larm * 100, 1) .. "% " .. L("SPINE_DAMAGED")
		addAbnormal(L("LEFT_ARM") .. ": " .. armStatus)
	end
	if org.larmdislocation then addAbnormal(L("LEFT_ARM") .. ": " .. L("LIMB_DISLOCATED")) end
	if org.larmamputated then addAbnormal(L("LEFT_ARM") .. ": " .. L("LIMB_AMPUTATED")) end
	if org.larmartery and org.larmartery >= 1 then addAbnormal(L("LEFT_ARM") .. " " .. L("ARTERY_SEVERED")) end

	if org.rarm and org.rarm > 0 then
		local armStatus = org.rarm >= 1 and L("LIMB_FRACTURED") or math.Round(org.rarm * 100, 1) .. "% " .. L("SPINE_DAMAGED")
		addAbnormal(L("RIGHT_ARM") .. ": " .. armStatus)
	end
	if org.rarmdislocation then addAbnormal(L("RIGHT_ARM") .. ": " .. L("LIMB_DISLOCATED")) end
	if org.rarmamputated then addAbnormal(L("RIGHT_ARM") .. ": " .. L("LIMB_AMPUTATED")) end
	if org.rarmartery and org.rarmartery >= 1 then addAbnormal(L("RIGHT_ARM") .. " " .. L("ARTERY_SEVERED")) end

	-- 下颌
	if org.jaw and org.jaw > 0 then
		addAbnormal(L("JAW_DAMAGE") .. ": " .. math.Round(org.jaw * 100, 1) .. "%")
	end
	if org.jawdislocation then
		addAbnormal(L("JAW_DISLOCATED"))
	end

	-- 动脉损伤
	if org.arteria and org.arteria >= 1 then
		addAbnormal(L("AORTA_SEVERED"))
	end
	if org.spineartery and org.spineartery >= 1 then
		addAbnormal(L("SPINAL_ARTERY_SEVERED"))
	end

	-- 伤口统计
	local wounds = {}
	if org.bulletwounds and org.bulletwounds > 0 then
		table.insert(wounds, org.bulletwounds .. L("BULLET_WOUNDS"))
	end
	if org.stabwounds and org.stabwounds > 0 then
		table.insert(wounds, org.stabwounds .. L("STAB_WOUNDS"))
	end
	if org.slashwounds and org.slashwounds > 0 then
		table.insert(wounds, org.slashwounds .. L("SLASH_WOUNDS"))
	end
	if org.bruises and org.bruises > 0 then
		table.insert(wounds, org.bruises .. L("BRUISES"))
	end
	if org.burns and org.burns > 0 then
		table.insert(wounds, org.burns .. L("BURNS"))
	end
	if org.explosionwounds and org.explosionwounds > 0 then
		table.insert(wounds, org.explosionwounds .. L("BLAST_TRAUMAS"))
	end

	if #wounds > 0 then
		addAbnormal(L("WOUNDS") .. ": " .. table.concat(wounds, ", "))
	end

	-- 化学/药物状态
	if org.adrenaline and org.adrenaline > 0 then
		addAbnormal(L("ADRENALINE") .. ": " .. L("ADRENALINE_ELEVATED") .. " (" .. math.Round(org.adrenaline, 1) .. ")")
	end
	if org.analgesia and org.analgesia > 0 then
		addAbnormal(L("ANALGESIA") .. ": " .. L("ANALGESIA_ACTIVE") .. " (" .. math.Round(org.analgesia, 1) .. ")")
	end
	if org.painkiller and org.painkiller > 0 then
		addAbnormal(L("PAINKILLERS") .. ": " .. L("PAINKILLERS_ACTIVE") .. " (" .. math.Round(org.painkiller, 1) .. ")")
	end
	if org.tranquilizer and org.tranquilizer > 0 then
		addAbnormal(L("TRANQUILIZER") .. ": " .. math.Round(org.tranquilizer, 1))
	end
	if org.CO and org.CO > 5 then
		addAbnormal(L("CO_POISONING") .. ": " .. math.Round(org.CO, 1) .. " ppm")
	end

	-- === 心理状态（MOD 版新增）===

	-- 恐慌发作
	if org.panicattack and org.panicattack > 0.15 then
		local panicText
		if org.panicattackActive then
			panicText = L("PANIC_ATTACK_ACTIVE") .. " (" .. math.Round(org.panicattack * 100) .. "%)"
		elseif org.panicattack > 0.45 then
			panicText = L("PANIC_ATTACK_LEVEL") .. ": " .. math.Round(org.panicattack * 100) .. "%"
		else
			panicText = math.Round(org.panicattack * 100) .. "%"
		end
		addAbnormal(L("PANIC_ATTACK") .. ": " .. panicText)
	end

	-- 抑郁
	if org.depression and org.depression > 0.15 then
		local depLevel
		if org.depression > 0.65 then
			depLevel = L("DEPRESSION_CRITICAL")
		elseif org.depression > 0.5 then
			depLevel = L("DEPRESSION_SEVERE")
		elseif org.depression > 0.35 then
			depLevel = L("DEPRESSION_MODERATE")
		else
			depLevel = L("DEPRESSION_MILD")
		end
		addAbnormal(L("DEPRESSION") .. ": " .. math.Round(org.depression * 100) .. "% (" .. depLevel .. ")")
	end

	-- 抽搐
	if org.seizureActive then
		addAbnormal(L("SEIZURE") .. ": " .. L("SEIZURE_ACTIVE"))
	elseif org.seizure and org.seizure > 0.3 then
		local szLevel = org.seizure > 0.85 and L("SEIZURE_IMMINENT") or (math.Round(org.seizure * 100) .. "%")
		addAbnormal(L("SEIZURE") .. ": " .. szLevel)
	end

	-- 特殊状态
	if org.furryinfected then
		addAbnormal(L("PATHOWOGEN") .. ": " .. L("PATHOWOGEN_POSITIVE"))
	end
	if org.assimilated and org.assimilated > 0 then
		addAbnormal(L("ASSIMILATION") .. ": " .. math.Round(org.assimilated * 100, 1) .. "%")
	end
	if org.berserk and org.berserk > 0 then
		addAbnormal(L("BERSERK_STATE") .. ": " .. math.Round(org.berserk, 1))
	end
	if org.noradrenaline and org.noradrenaline > 0 then
		addAbnormal(L("NORADRENALINE") .. ": " .. math.Round(org.noradrenaline, 1))
	end
	if org.superfighter then
		addAbnormal(L("SUPERFIGHTER") .. ": " .. L("SUPERFIGHTER_ACTIVE"))
	end

	-- 血液类型
	if org.bloodtype and not abnormalOnly then
		doctor:ChatPrint(L("BLOOD_TYPE_PREFIX") .. ": " .. string.upper(org.bloodtype))
	end

	-- 输出所有异常
	if abnormalOnly then
		if hasAnyAbnormal then
			for _, text in ipairs(abnormalities) do
				doctor:ChatPrint(text)
			end
		else
			doctor:ChatPrint(L("NO_ABNORMAL"))
		end
	else
		for _, text in ipairs(abnormalities) do
			doctor:ChatPrint(text)
		end
	end

	-- 总结评估
	doctor:ChatPrint(L("ASSESSMENT"))

	local criticalIssues = {}

	if org.blood and org.blood < 2500 then
		table.insert(criticalIssues, L("CRIT_BLOOD_LOSS"))
	end
	if org.wantToVomit and org.wantToVomit > 0.9 then
		table.insert(criticalIssues, L("HEMOTHORAX"))
	end
	if org.heartstop then
		table.insert(criticalIssues, L("CRIT_CARDIAC_ARREST"))
	end
	if org.fibrillation then
		table.insert(criticalIssues, L("CRIT_FIBRILLATION"))
	end
	if org.bloodPressure and org.bloodPressure < 55 then
		table.insert(criticalIssues, L("CRIT_SEVERE_HYPOTENSION"))
	end
	if org.myocardialOxygen and org.myocardialOxygen < 0.35 then
		table.insert(criticalIssues, L("CRIT_MYOCARDIAL_ISCHEMIA"))
	end
	if org.seizureActive then
		table.insert(criticalIssues, L("CRIT_SEIZURE"))
	end
	if org.brain and org.brain >= 0.6 then
		table.insert(criticalIssues, L("CRIT_BRAIN_DEATH"))
	end
	if org.brainHemorrhage and org.brainHemorrhage >= 0.5 then
		table.insert(criticalIssues, L("BRAIN_HEMORRHAGE"))
	end
	if org.o2 and org.o2[1] and org.o2[1] < 5 then
		table.insert(criticalIssues, L("CRIT_RESPIRATORY_FAILURE"))
	end
	if org.arteria and org.arteria >= 1 then
		table.insert(criticalIssues, L("CRIT_AORTIC_RUPTURE"))
	end
	if org.headamputated then
		table.insert(criticalIssues, L("CRIT_DECAPITATION"))
	end
	if org.lungsfunction == false then
		table.insert(criticalIssues, L("CRIT_RESPIRATORY_ARREST"))
	end

	if #criticalIssues > 0 then
		doctor:ChatPrint(L("CRITICAL_PREFIX") .. ": " .. table.concat(criticalIssues, " | "))
	else
		local hasIssues = false
		if (org.bleed and org.bleed > 1) or (org.internalBleed and org.internalBleed > 1) then
			hasIssues = true
		end
		if org.pain and org.pain > 50 then
			hasIssues = true
		end
		if org.shock and org.shock > 30 then
			hasIssues = true
		end

		if hasIssues then
			doctor:ChatPrint(L("STATUS_SERIOUS"))
		else
			doctor:ChatPrint(L("STATUS_STABLE"))
		end
	end

	doctor:ChatPrint(L("END_DIAGNOSIS"))
end

if CLIENT then
	SWEP.PrintName = "Медицинский планшет"
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
	SWEP.ViewModelFOV = 45
	SWEP.BounceWeaponIcon = false

	function SWEP:DrawHUD()
		local owner = LocalPlayer()
		if GetViewEntity() ~= owner then return end
		if owner:InVehicle() then return end

		local Tr = hg.eyeTrace(owner, self.DiagnosisRange)
		if not Tr then return end

		local Size = math.max(math.min(1 - (Tr and Tr.Fraction or 0), 1), 0.1)
		local x, y = Tr.HitPos:ToScreen().x, Tr.HitPos:ToScreen().y

		local ent = Tr.Entity
		local canDiagnose = IsValid(ent) and (ent:IsPlayer() or ent:IsNPC() or (ent:IsRagdoll() and hg.RagdollOwner and IsValid(hg.RagdollOwner(ent))))

		local L = function(key) return self:Tr(owner, key) end

		if canDiagnose then
			local colWhite = Color(50, 200, 100, 255 * Size)
			surface.SetDrawColor(colWhite)
			surface.DrawRect(x - 25 * 0.1, y - 2.5, 50 * 0.1, 5)
			surface.DrawRect(x - 2.5, y - 25 * 0.1, 5, 50 * 0.1)

			local targetName = ent.GetPlayerName and ent:GetPlayerName() or ent:GetClass()
			draw.SimpleText(L("HUD_DIAGNOSE") .. " " .. targetName, "HomigradFontSmall", x, y + 20, colWhite, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		else
			local colGray = Color(200, 200, 200, 100 * Size)
			surface.SetDrawColor(colGray)
			surface.DrawRect(x - 2.5, y - 2.5, 5, 5)
		end

		local modeText = self.AbnormalOnlyMode and L("HUD_MODE_ABNORMAL") or L("HUD_MODE_FULL")
		draw.SimpleText(L("HUD_SELF_DIAGNOSE") .. "  |  " .. L("HUD_TOGGLE_MODE") .. ": " .. modeText, 
			"HomigradFontSmall", ScrW() / 2, ScrH() - 50, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

function SWEP:Holster()
	return true
end

function SWEP:OnRemove()
end