--[[----------------------------------------------------------------------
    Brainfuck V2 + Posture Maker  —  Combined Standalone Patch
    ------------------------------------------------------------------------
    This single file contains:
      * SERVER side: the full ragdoll posture driver (was sv_brainfuckv2.lua)
      * CLIENT side: the posture maker UI   (was cl_brainfuck_posturemaker.lua)
    ------------------------------------------------------------------------
    Install:
        lua/autorun/sh_brainfuckv2_patch.lua

    Remove / rename the originals to avoid duplicate hooks:
        sv_brainfuckv2.lua
        cl_brainfuck_posturemaker.lua

    Admin command:
        hg_posture_maker
----------------------------------------------------------------------]]

hg = hg or {}

local NET_NAME = "hg_brainfuck_posture_maker"

-- =====================================================================
--  SERVER
-- =====================================================================
if SERVER then

    util.AddNetworkString(NET_NAME)

    -- -----------------------------------------------------------------
    --  Disable the old brainfuck v1 hooks (unchanged from sv_brainfuckv2)
    -- -----------------------------------------------------------------
    local disabledHooks = {
        {"Should Fake Up", "BrainfuckFencing"},
        {"Fake",           "BrainfuckFencing"},
        {"HG_OnOtrub",     "BrainfuckFencing"},
        {"RagdollDeath",   "BrainfuckStart"},
        {"Org Clear",      "BrainfuckClear"},
        {"HomigradDamage", "DecorticateTrigger"},
        {"HomigradDamage", "BrainfuckFencing"},
        {"EntityTakeDamage", "BrainfuckRagdollDamage"},
        {"CanControlFake", "BrainfuckFencing"},
        {"Org Think",      "BrainfuckThink"},
        {"Org Clear",      "BrainfuckV2"},
        {"Should Fake Up", "BrainfuckV2"},
        {"CanControlFake", "BrainfuckV2"},
        {"Org Think",      "BrainfuckV2"},
        {"RagdollDeath",   "BrainfuckV2"}
    }

    for i = 1, #disabledHooks do
        local hookData = disabledHooks[i]
        hook.Remove(hookData[1], hookData[2])
    end

    hg.applyFencingToPlayer          = nil
    hg.applyDecorticateToPlayer      = nil
    hg.applyLazarusToPlayer          = nil
    hg.applyCushingToPlayer          = nil
    hg.applySeizurePostureToRagdoll  = nil
    hg.getRandomSpasm                = nil
    hg.applySpasm                    = nil

    -- -----------------------------------------------------------------
    --  Posture data (unchanged from sv_brainfuckv2.lua)
    -- -----------------------------------------------------------------
    hg.brainfuckv2 = {
        postures = {
            decorticate = {
                threshold = 0.12,
                priority = 1,
                variants = {
                    [1] = {
                        reference = 0,
                        male09 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, 0.000, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-8.504, -56.693, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(-22.677, -62.362, 8.504)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(53.858, -170.079, -62.362)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(161.575, 124.724, -36.850)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-68.031, -180.000, 25.512)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(-8.504, -42.520, -161.575)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 14.173, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 59.528, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 51.024, 0.000)}
                        },
                        female06 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, 0.000, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-8.504, -56.693, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(-22.677, -62.362, 8.504)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(53.858, -170.079, -62.362)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(161.575, 124.724, -36.850)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-68.031, -180.000, 25.512)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(-8.504, -42.520, -161.575)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 14.173, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 59.528, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 51.024, 0.000)}
                        }
                    },
                    [2] = {
                        reference = 0,
                        male09 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -8.504, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-25.512, -19.843, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(22.677, -19.843, 0.000)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(14.173, -104.882, -8.504)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(-172.913, 8.504, -76.535)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-14.173, -99.213, -31.181)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(11.339, -102.047, -99.213)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 11.339, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 15.000, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 15.000, 0.000)}
                        },
                        female06 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -8.504, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-25.512, -19.843, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(22.677, -19.843, 0.000)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(14.173, -104.882, -8.504)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(-172.913, 8.504, -76.535)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-14.173, -99.213, -31.181)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(11.339, -102.047, -99.213)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 11.339, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 15.000, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 15.000, 0.000)}
                        }
                    }
                },
                fix = {
                    male09 = {
                        [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -11.339, 0.000)},
                        [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(17.008, -70.866, 0.000)},
                        [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(-14.173, -42.520, 0.000)},
                        [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(-59.528, -127.559, 0.000)},
                        [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(-17.008, 180.000, -180.000)},
                        [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(99.213, 28.346, 130.394)},
                        [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(0.000, 158.740, 180.000)},
                        [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                        [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                        [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, -25.512, 0.000)},
                        [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                        [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                        [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 0.000, 0.000)},
                        [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 0.000, 0.000)}
                    },
                    female06 = {
                        [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -11.339, 0.000)},
                        [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(17.008, -70.866, 0.000)},
                        [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(-14.173, -42.520, 0.000)},
                        [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(-59.528, -127.559, 0.000)},
                        [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(-17.008, 180.000, -180.000)},
                        [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(99.213, 28.346, 130.394)},
                        [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(0.000, 158.740, 180.000)},
                        [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                        [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                        [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, -25.512, 0.000)},
                        [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                        [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                        [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(0.000, 0.000, 0.000)},
                        [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(0.000, 0.000, 0.000)}
                    }
                }
            },
            decerebrate = {
                threshold = 0.45,
                priority = 2,
                variants = {
                    [1] = {
                        reference = 0,
                        male09 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -14.173, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-25.512, -53.858, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(25.512, -36.850, 0.000)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(39.685, -45.354, 0.000)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(48.189, -19.843, 51.024)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-34.016, -28.346, 0.000)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(-25.512, -59.528, -85.039)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 17.008, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(15.000, 15.000, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(-15.000, 15.000, 0.000)}
                        },
                        female06 = {
                            [1]  = {bone = "ValveBiped.Bip01_Spine2",     ang = Angle(0.000, -14.173, 0.000)},
                            [2]  = {bone = "ValveBiped.Bip01_R_UpperArm", ang = Angle(-25.512, -31.181, 0.000)},
                            [3]  = {bone = "ValveBiped.Bip01_L_UpperArm", ang = Angle(14.173, -36.850, 0.000)},
                            [4]  = {bone = "ValveBiped.Bip01_L_Forearm",  ang = Angle(39.685, -56.693, 0.000)},
                            [5]  = {bone = "ValveBiped.Bip01_L_Hand",     ang = Angle(48.189, -17.008, 51.024)},
                            [6]  = {bone = "ValveBiped.Bip01_R_Forearm",  ang = Angle(-17.008, -48.189, 0.000)},
                            [7]  = {bone = "ValveBiped.Bip01_R_Hand",     ang = Angle(-25.512, -59.528, -85.039)},
                            [8]  = {bone = "ValveBiped.Bip01_R_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [9]  = {bone = "ValveBiped.Bip01_R_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [10] = {bone = "ValveBiped.Bip01_Head1",      ang = Angle(0.000, 17.008, 0.000)},
                            [11] = {bone = "ValveBiped.Bip01_L_Thigh",    ang = Angle(0.000, 0.000, 0.000)},
                            [12] = {bone = "ValveBiped.Bip01_L_Calf",     ang = Angle(0.000, 0.000, 0.000)},
                            [13] = {bone = "ValveBiped.Bip01_L_Foot",     ang = Angle(15.000, 15.000, 0.000)},
                            [14] = {bone = "ValveBiped.Bip01_R_Foot",     ang = Angle(-15.000, 15.000, 0.000)}
                        }
                    }
                },
                fallback = "decorticate"
            }
        },
        legVariants = {
            [1] = {
                male09 = {
                    [8]  = {bone = "ValveBiped.Bip01_R_Thigh", ang = Angle(0.000, -82.205, 0.000)},
                    [9]  = {bone = "ValveBiped.Bip01_R_Calf",  ang = Angle(-2.835, 17.008, 0.000)},
                    [11] = {bone = "ValveBiped.Bip01_L_Thigh", ang = Angle(-5.669, -82.205, -22.677)},
                    [12] = {bone = "ValveBiped.Bip01_L_Calf",  ang = Angle(0.000, 11.339, 0.000)},
                    [13] = {bone = "ValveBiped.Bip01_L_Foot",  ang = Angle(0.000, 36.850, -28.346)},
                    [14] = {bone = "ValveBiped.Bip01_R_Foot",  ang = Angle(0.000, 25.512, 0.000)}
                },
                female06 = {
                    [8]  = {bone = "ValveBiped.Bip01_R_Thigh", ang = Angle(0.000, -82.205, 0.000)},
                    [9]  = {bone = "ValveBiped.Bip01_R_Calf",  ang = Angle(-2.835, 17.008, 0.000)},
                    [11] = {bone = "ValveBiped.Bip01_L_Thigh", ang = Angle(-5.669, -82.205, -22.677)},
                    [12] = {bone = "ValveBiped.Bip01_L_Calf",  ang = Angle(0.000, 11.339, 0.000)},
                    [13] = {bone = "ValveBiped.Bip01_L_Foot",  ang = Angle(0.000, 36.850, -28.346)},
                    [14] = {bone = "ValveBiped.Bip01_R_Foot",  ang = Angle(0.000, 25.512, 0.000)}
                }
            },
            [2] = {
                male09 = {
                    [8]  = {bone = "ValveBiped.Bip01_R_Thigh", ang = Angle(-5.669, -53.858, 34.016)},
                    [9]  = {bone = "ValveBiped.Bip01_R_Calf",  ang = Angle(-5.669, 79.370, 0.000)},
                    [11] = {bone = "ValveBiped.Bip01_L_Thigh", ang = Angle(0.000, -65.197, 0.000)},
                    [12] = {bone = "ValveBiped.Bip01_L_Calf",  ang = Angle(0.000, 68.031, 0.000)},
                    [13] = {bone = "ValveBiped.Bip01_L_Foot",  ang = Angle(36.850, 116.220, 0.000)},
                    [14] = {bone = "ValveBiped.Bip01_R_Foot",  ang = Angle(0.000, 65.197, 0.000)}
                },
                female06 = {
                    [8]  = {bone = "ValveBiped.Bip01_R_Thigh", ang = Angle(-5.669, -53.858, 34.016)},
                    [9]  = {bone = "ValveBiped.Bip01_R_Calf",  ang = Angle(-5.669, 79.370, 0.000)},
                    [11] = {bone = "ValveBiped.Bip01_L_Thigh", ang = Angle(0.000, -65.197, 0.000)},
                    [12] = {bone = "ValveBiped.Bip01_L_Calf",  ang = Angle(0.000, 68.031, 0.000)},
                    [13] = {bone = "ValveBiped.Bip01_L_Foot",  ang = Angle(36.850, 116.220, 0.000)},
                    [14] = {bone = "ValveBiped.Bip01_R_Foot",  ang = Angle(0.000, 65.197, 0.000)}
                }
            }
        },
        triggers = {
            brain_damage = {
                threshold = 0.12,
                get = function(org)
                    return math.Clamp(org.brain or 0, 0, 1)
                end
            }
        }
    }

    -- -----------------------------------------------------------------
    --  Helper functions
    -- -----------------------------------------------------------------
    local function hasPosture(data)
        if not istable(data) then return false end
        if data.taser then return true end
        if istable(data.variants) then return next(data.variants) ~= nil end
        return istable(data.offsets) and next(data.offsets) ~= nil
    end

    function hg.brainfuckv2.GetPosture(name)
        local checked = {}
        local data

        while name and not checked[name] do
            checked[name] = true
            data = hg.brainfuckv2.postures[name]
            if hasPosture(data) then return data, name end
            name = data and data.fallback
        end
    end

    local function getRequestedPosture(severity)
        local selected
        local selectedData

        for name, data in pairs(hg.brainfuckv2.postures) do
            if severity >= (data.threshold or 0)
                and (not selectedData
                     or data.priority > selectedData.priority
                     or (data.priority == selectedData.priority and name < selected)) then
                selected = name
                selectedData = data
            end
        end

        return selected
    end

    local function getPostureState(org)
        local selected
        local selectedSeverity
        local selectedData

        for _, trigger in pairs(hg.brainfuckv2.triggers) do
            local severity = trigger.get(org)
            if not isnumber(severity) or severity < (trigger.threshold or 0) then continue end

            local requested = trigger.posture or getRequestedPosture(severity)
            local data, posture = hg.brainfuckv2.GetPosture(requested)
            local requestedData = requested and hg.brainfuckv2.postures[requested]
            if data and requestedData
                and (not selectedData
                     or requestedData.priority > selectedData.priority
                     or (requestedData.priority == selectedData.priority and severity > selectedSeverity)) then
                selected = posture
                selectedSeverity = severity
                selectedData = requestedData
            end
        end

        if selected == "decerebrate" then
            local latched = org.brainfuckv2Severe
            if latched ~= "decerebrate" and latched ~= "decorticate" then
                latched = math.Rand(0, 1) < 0.5 and "decorticate" or "decerebrate"
                org.brainfuckv2Severe = latched
            end
            selected = latched
        else
            org.brainfuckv2Severe = nil
        end

        if selected == nil then
            org.brainfuckv2Allowed = nil
        else
            if org.brainfuckv2Allowed == nil then
                org.brainfuckv2Allowed = math.Rand(0, 1) < (postureChance or 0.85)
            end
            if not org.brainfuckv2Allowed then
                selected = nil
                selectedSeverity = nil
            end
        end

        return selected, selectedSeverity
    end

    local function getRagdoll(owner, org)
        if IsValid(owner) and owner:IsPlayer() then
            local rag = owner.FakeRagdoll
            if IsValid(rag) then return rag end

            rag = owner:GetNWEntity("RagdollDeath")
            if IsValid(rag) then return rag end
        end

        if IsValid(owner) and owner:IsRagdoll() then return owner end
        if org and IsValid(org.owner) and org.owner:IsRagdoll() then return org.owner end
    end

    local function getOffsets(data, org)
        local variants = data.variants
        local variant = org and org.brainfuckv2Variant or 1
        if variants then return variants[variant] or variants[1] end
        return data.offsets
    end

    -- -----------------------------------------------------------------
    --  Tunables and locals (order preserved from original)
    -- -----------------------------------------------------------------
    local shadowParams     = {}
    local brainfuckv2Rev   = 10
    local poseFadeTime     = 8
    local taserPhaseTime   = 0.5
    local skipChance       = 0.25
    local flopChance       = 0.25
    local flopSpeed        = 55
    local postureChance    = 0.85
    local legChance        = 0.3
    local slowTime         = 3
    local legBones         = {[8]=true, [9]=true, [11]=true, [12]=true, [13]=true, [14]=true}
    local taserBones       = {2, 3, 4, 5, 6, 7, 8, 9, 11, 12}

    local function dbgPrint(msg)
        local dev = GetConVar("developer")
        if not dev or dev:GetInt() < 1 then return end
        if not ConVarExists("hg_developer") then return end
        local hgdev = GetConVar("hg_developer")
        if hgdev and hgdev:GetBool() then print(msg) end
    end

    local function printPose(rag, posture, phase, fade, mul)
        if (rag.brainfuckv2NextPrint or 0) > CurTime() then return end
        rag.brainfuckv2NextPrint = CurTime() + 2
        dbgPrint("[BrainfuckV2] apply " .. tostring(posture) .. " " .. phase
            .. " fade " .. math.Round(fade * 100) .. " mul " .. math.Round(mul))
    end

    local function driveBone(rag, phys, physBone, targetAng, mul, damp, brake, ss)
        local pos = vector_origin
        local maxspeed = 0
        local maxspeeddamp = 0
        if brake then
            pos = phys:GetPos()
            maxspeed = brake[1]
            maxspeeddamp = brake[2]
        end
        if hg.ShadowControl then
            hg.ShadowControl(rag, physBone, ss, targetAng, mul, damp, pos, maxspeed, maxspeeddamp)
            return
        end
        shadowParams.secondstoarrive    = ss
        shadowParams.angle              = targetAng
        shadowParams.maxangular         = mul * (rag.power or 1)
        shadowParams.maxangulardamp     = damp
        shadowParams.pos                = pos
        shadowParams.maxspeed           = maxspeed
        shadowParams.maxspeeddamp       = maxspeeddamp
        shadowParams.dampfactor         = 0.9
        phys:Wake()
        phys:ComputeShadowControl(shadowParams)
    end

    local function driveTaser(rag, skip, legs, referenceAng, mul, damp, brake, ss)
        local spine = rag:GetPhysicsObjectNum(hg.realPhysNum and hg.realPhysNum(rag, 1) or 1)
        if not IsValid(spine) then return end
        local ang = spine:GetAngles()
        ang:Add(AngleRand(-5, 5))
        ang:RotateAroundAxis(ang:Up(), 180)
        for i = 1, #taserBones do
            local physBone = taserBones[i]
            if skip[physBone] then continue end
            local realPhysBone = hg.realPhysNum and hg.realPhysNum(rag, physBone) or physBone
            local phys = rag:GetPhysicsObjectNum(realPhysBone)
            if not IsValid(phys) then continue end
            local targetAng = ang
            local legOffset = legs and legBones[physBone] and legs[physBone]
            if legOffset and legOffset.ang then
                local base = (rag.brainfuckv2Base or {})[physBone]
                if base then
                    local _, localAng = LocalToWorld(vector_origin, legOffset.ang, vector_origin, base)
                    _, targetAng = LocalToWorld(vector_origin, localAng, vector_origin, referenceAng)
                end
            end
            driveBone(rag, phys, physBone, targetAng, mul, damp, brake, ss)
        end
    end

    local function driveStatic(rag, skip, modelOffsets, legs, referenceAng, mul, damp, brake, ss)
        local baseTbl = rag.brainfuckv2Base or {}
        local worst = 0
        for physBone, offset in pairs(modelOffsets) do
            if not offset.ang then continue end
            if skip[physBone] then continue end
            if legs and legBones[physBone] then
                local legOffset = legs[physBone]
                if legOffset and legOffset.ang then offset = legOffset end
            end
            local base = baseTbl[physBone]
            if not base then continue end
            local realPhysBone = hg.realPhysNum and hg.realPhysNum(rag, physBone) or physBone
            local phys = rag:GetPhysicsObjectNum(realPhysBone)
            if not IsValid(phys) then continue end
            local _, localAng = LocalToWorld(vector_origin, offset.ang, vector_origin, base)
            local _, targetAng = LocalToWorld(vector_origin, localAng, vector_origin, referenceAng)
            local cur = phys:GetAngles()
            local err = math.abs(targetAng.p - cur.p)
                + math.abs(((targetAng.y - cur.y + 180) % 360) - 180)
                + math.abs(targetAng.r - cur.r)
            if err > worst then worst = err end
            driveBone(rag, phys, physBone, targetAng, mul, damp, brake, ss)
        end
        return worst
    end

    local function getNeutralBase(rag)
        hg.brainfuckv2.neutralBase = hg.brainfuckv2.neutralBase or {}
        local model = string.lower(rag:GetModel() or "")
        local cached = hg.brainfuckv2.neutralBase[model]
        if istable(cached) then return cached end
        local probe = ents.Create("prop_ragdoll")
        if not IsValid(probe) then return nil end
        probe:SetModel(rag:GetModel())
        probe:SetPos(rag:GetPos())
        probe:Spawn()
        local refProbe = probe:GetPhysicsObjectNum(hg.realPhysNum and hg.realPhysNum(probe, 0) or 0)
        if not IsValid(refProbe) then probe:Remove() return nil end
        local refAng = refProbe:GetAngles()
        local neutral = {}
        for physBone = 1, 14 do
            local realPhysBone = hg.realPhysNum and hg.realPhysNum(probe, physBone) or physBone
            local phys = probe:GetPhysicsObjectNum(realPhysBone)
            if not IsValid(phys) then continue end
            local _, base = WorldToLocal(vector_origin, phys:GetAngles(), vector_origin, refAng)
            neutral[physBone] = base
        end
        probe:Remove()
        hg.brainfuckv2.neutralBase[model] = neutral
        return neutral
    end

    local function getLegOffsets(rag, female)
        local idx = rag.brainfuckv2Legs
        local variants = hg.brainfuckv2.legVariants
        local variant = idx and variants and variants[idx]
        if not variant then return nil end
        return female and variant.female06 or variant.male09
    end

    local function applyPosture(rag, posture)
        if not IsValid(rag) then return end

        local data = hg.brainfuckv2.postures[posture]
        if not data then return end

        local org = rag.organism or {}
        local referenceNumber = hg.realPhysNum and hg.realPhysNum(rag, 0) or 0
        local reference = rag:GetPhysicsObjectNum(referenceNumber)
        if not IsValid(reference) then return end

        local start = rag.brainfuckv2PoseStart
        local skip  = rag.brainfuckv2Skip
        if not start or not istable(skip) then
            start = CurTime()
            rag.brainfuckv2PoseStart = start
            skip = {}
            local skipped = {}
            for i = 1, 14 do
                if math.Rand(0, 1) < (skipChance or 0.25) then
                    skip[i] = true
                    skipped[#skipped + 1] = i
                end
            end
            rag.brainfuckv2Skip = skip

            local flop = math.Rand(0, 1) < (flopChance or 0.35)
            rag.brainfuckv2Flop = flop
            if flop then
                for i = 0, rag:GetPhysicsObjectCount() - 1 do
                    local phys = rag:GetPhysicsObjectNum(i)
                    if IsValid(phys) then phys:AddVelocity(Vector(0, 0, -flopSpeed)) end
                end
            end

            local legCount = hg.brainfuckv2.legVariants and #hg.brainfuckv2.legVariants or 0
            if legCount > 0 and math.Rand(0, 1) < (legChance or 0.3) then
                rag.brainfuckv2Legs = math.random(1, legCount)
            else
                rag.brainfuckv2Legs = nil
            end

            rag.brainfuckv2Base = getNeutralBase(rag)
            if not istable(rag.brainfuckv2Base) then
                rag.brainfuckv2Base = {}
                local initPos = reference:GetPos()
                local initAng = reference:GetAngles()
                for physBone = 1, 14 do
                    local realPhysBone = hg.realPhysNum and hg.realPhysNum(rag, physBone) or physBone
                    local phys = rag:GetPhysicsObjectNum(realPhysBone)
                    if not IsValid(phys) then continue end
                    local _, base = WorldToLocal(vector_origin, phys:GetAngles(), initPos, initAng)
                    rag.brainfuckv2Base[physBone] = base
                end
            end
            rag.brainfuckv2RefAng = reference:GetAngles()
        end

        local elapsed = CurTime() - start
        local pulseMul = 1500
        local damp = 50
        local brake = nil
        local brakeOwner = org.owner
        if (org.brainfuckv2SlowUntil or 0) > CurTime() and not rag.brainfuckv2Flop
            and IsValid(brakeOwner) and brakeOwner:IsPlayer() and brakeOwner:Alive() then
            brake = data.taser and {160, 25} or {40, 60}
        end

        local fade = math.Clamp(1 - elapsed / poseFadeTime, 0, 1)
        if elapsed > poseFadeTime + 10 then return end
        if (rag.brainfuckv2PoseError or 0) > 25 then fade = math.max(fade, 0.4) end
        if fade <= 0 then return end

        local dampNow = 10 + 40 * fade
        local ssNow   = 0.001 + (1 - fade) * 0.4

        local female = string.find(string.lower(rag:GetModel() or ""), "female", 1, true) ~= nil
        local legs = getLegOffsets(rag, female)

        local fixData = data.fix
        if not fixData and data.taser then
            local decorticate = hg.brainfuckv2.postures.decorticate
            fixData = decorticate and decorticate.fix
        end

        if elapsed < taserPhaseTime and fixData then
            local fixOffsets = female and fixData.female06 or fixData.male09
            if fixOffsets then
                rag.brainfuckv2PoseError = driveStatic(
                    rag, skip, fixOffsets, legs,
                    rag.brainfuckv2RefAng or reference:GetAngles(),
                    pulseMul * fade, dampNow, brake, ssNow)
                return
            end
        end

        if data.taser then
            rag.brainfuckv2PoseError = 0
            driveTaser(rag, skip, legs, reference:GetAngles(), pulseMul * fade, dampNow, brake, ssNow)
            return
        end

        local offsets = getOffsets(data, org)
        if not offsets then return end

        local modelOffsets = female and offsets.female06 or offsets.male09
        if not modelOffsets then return end

        rag.brainfuckv2PoseError = driveStatic(
            rag, skip, modelOffsets, legs,
            reference:GetAngles(),
            pulseMul * fade, dampNow, brake, ssNow)
    end

    local function setPosture(org, posture, severity, rag)
        local oldPosture = org.brainfuckv2Posture
        local lastSeverity = org.brainfuckv2LastSeverity or 0
        if oldPosture ~= posture then
            org.brainfuckv2Posture = posture
            org.brainfuckv2Severity = severity
            local data = posture and hg.brainfuckv2.postures[posture]
            org.brainfuckv2Variant = data and data.variants
                and math.max(#data.variants, 1) > 1 and math.random(#data.variants) or 1
            if IsValid(rag) then
                local smooth = (oldPosture == "decorticate" and posture == "decerebrate")
                    or (oldPosture == "decerebrate" and posture == "decorticate")
                if smooth then
                    rag.brainfuckv2PoseStart = CurTime() - poseFadeTime * 0.4
                else
                    rag.brainfuckv2Base     = nil
                    rag.brainfuckv2PoseStart= nil
                    rag.brainfuckv2Skip     = nil
                    rag.brainfuckv2Flop     = nil
                    rag.brainfuckv2Legs     = nil
                end
            end
        elseif posture then
            org.brainfuckv2Severity = severity
            if (severity or 0) - lastSeverity > 0.15 and IsValid(rag) then
                rag.brainfuckv2Base     = nil
                rag.brainfuckv2PoseStart= nil
                rag.brainfuckv2Skip     = nil
                rag.brainfuckv2Flop     = nil
                rag.brainfuckv2Legs     = nil
            end
        end

        if posture then
            org.brainfuckv2LastSeverity = severity
        else
            org.brainfuckv2LastSeverity = nil
        end

        if posture and IsValid(rag) then
            rag.organism = rag.organism or org
            applyPosture(rag, posture)
        end
    end

    local function forceFake(ply, org)
        if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive()
            or IsValid(ply.FakeRagdoll) or ply:InVehicle() then return end

        local time = CurTime()
        if (org.brainfuckv2NextFake or 0) > time then return end
        org.brainfuckv2NextFake = time + 1

        timer.Simple(0, function()
            if not IsValid(ply) or ply.organism ~= org or not ply:Alive()
                or IsValid(ply.FakeRagdoll) or not org.brainfuckv2Posture then return end
            dbgPrint("[BrainfuckV2] forcefake " .. tostring(ply))
            if hg.Fake then hg.Fake(ply, nil, true) end
        end)
    end

    -- -----------------------------------------------------------------
    --  Hooks
    -- -----------------------------------------------------------------
    hook.Add("Org Clear", "BrainfuckV2", function(org)
        if not org then return end

        org.brainfuckv2Posture      = nil
        org.brainfuckv2Severity     = nil
        org.brainfuckv2Variant      = nil
        org.brainfuckv2NextFake     = nil
        org.brainfuckv2SlowUntil    = nil
        org.brainfuckv2Severe       = nil
        org.brainfuckv2LastSeverity = nil
        org.brainfuckv2Allowed      = nil
    end)

    hook.Add("Should Fake Up", "BrainfuckV2", function(ply)
        local org = IsValid(ply) and ply.organism
        if org and org.brainfuckv2Posture then return false end
    end)

    hook.Add("CanControlFake", "BrainfuckV2", function(ply, rag)
        local org = IsValid(rag) and rag.organism or IsValid(ply) and ply.organism
        if org and org.brainfuckv2Posture then return false end
    end)

    hook.Add("Org Think", "BrainfuckV2", function(owner, org)
        if not IsValid(owner) or not org then return end

        local posture, severity = getPostureState(org)
        local rag = getRagdoll(owner, org)
        if posture or (org.brain or 0) > 0 then
            dbgPrint("[BrainfuckV2] think " .. tostring(owner)
                .. " brain "  .. tostring(org.brain)
                .. " posture ".. tostring(posture)
                .. " severity ".. tostring(severity)
                .. " ragvalid " .. tostring(IsValid(rag)))
        end
        setPosture(org, posture, severity, rag)

        if posture and owner:IsPlayer() and owner:Alive() and not IsValid(rag) then
            org.brainfuckv2SlowUntil = CurTime() + slowTime
            forceFake(owner, org)
        end
    end)

    hook.Add("RagdollDeath", "BrainfuckV2", function(ply, rag)
        if not IsValid(rag) then return end

        local org = rag.organism or (IsValid(ply) and ply.organism)
        if not org then return end

        timer.Simple(0.1, function()
            if not IsValid(rag) then return end
            rag.organism = rag.organism or org
            local posture, severity = getPostureState(rag.organism)
            dbgPrint("[BrainfuckV2] death " .. tostring(rag)
                .. " brain "  .. tostring(rag.organism.brain)
                .. " posture ".. tostring(posture)
                .. " severity ".. tostring(severity))
            setPosture(rag.organism, posture, severity, rag)
        end)
    end)

    -- -----------------------------------------------------------------
    --  Admin command to open the client UI
    -- -----------------------------------------------------------------
    concommand.Add("hg_posture_maker", function(ply)
        if not IsValid(ply) or not ply:IsAdmin() then return end
        net.Start(NET_NAME)
        net.Send(ply)
    end, nil, "Open the Brainfuck posture maker (admin only).")

    dbgPrint("[BrainfuckV2] loaded rev " .. brainfuckv2Rev)

    return
end

-- =====================================================================
--  CLIENT  —  cl_brainfuck_posturemaker.lua content
-- =====================================================================
if not CLIENT then return end

-- forward declare so both original signature and our stub work
local openPostureMaker

local models = {
    {name = "Male 09",   key = "male09",   model = "models/player/group01/male_09.mdl",   offset = Vector(0, -24, 42)},
    {name = "Female 06", key = "female06", model = "models/player/group01/female_06.mdl", offset = Vector(0,  24, 42)}
}

local bones = {
    {1,  "Spine",            "ValveBiped.Bip01_Spine2"},
    {2,  "Right Upper Arm",  "ValveBiped.Bip01_R_UpperArm"},
    {3,  "Left Upper Arm",   "ValveBiped.Bip01_L_UpperArm"},
    {4,  "Left Forearm",     "ValveBiped.Bip01_L_Forearm"},
    {5,  "Left Hand",        "ValveBiped.Bip01_L_Hand"},
    {6,  "Right Forearm",    "ValveBiped.Bip01_R_Forearm"},
    {7,  "Right Hand",       "ValveBiped.Bip01_R_Hand"},
    {8,  "Right Thigh",      "ValveBiped.Bip01_R_Thigh"},
    {9,  "Right Calf",       "ValveBiped.Bip01_R_Calf"},
    {10, "Head",             "ValveBiped.Bip01_Head1"},
    {11, "Left Thigh",       "ValveBiped.Bip01_L_Thigh"},
    {12, "Left Calf",        "ValveBiped.Bip01_L_Calf"},
    {13, "Left Foot",        "ValveBiped.Bip01_L_Foot"},
    {14, "Right Foot",       "ValveBiped.Bip01_R_Foot"}
}

local boneNames = {}
for i = 1, #bones do
    boneNames[bones[i][1]] = bones[i][3]
end

local oppositeBones = {
    [2]  = 3,
    [3]  = 2,
    [4]  = 6,
    [6]  = 4,
    [5]  = 7,
    [7]  = 5,
    [8]  = 11,
    [11] = 8,
    [9]  = 12,
    [12] = 9,
    [13] = 14,
    [14] = 13
}

local function roundNumber(value)
    if math.abs(value) < 0.0005 then value = 0 end
    return string.format("%.3f", value)
end

local function angleString(value)
    return "Angle(" .. roundNumber(value.p) .. ", " .. roundNumber(value.y) .. ", " .. roundNumber(value.r) .. ")"
end

openPostureMaker = function()
    if IsValid(hgPostureMaker) then hgPostureMaker:Remove() end

    local frame = vgui.Create("DFrame")
    hgPostureMaker = frame
    frame:SetSize(math.min(ScrW() - 40, 1450), math.min(ScrH() - 40, 900))
    frame:Center()
    frame:SetTitle("Ragdoll ShadowControl Posture Maker")
    frame:SetSizable(true)
    frame:SetDeleteOnClose(true)
    frame:MakePopup()

    local poses = {}
    for modelIndex = 1, #models do
        poses[modelIndex] = {}
        for i = 1, #bones do
            poses[modelIndex][bones[i][1]] = {ang = Angle()}
        end
    end

    local ragdolls = {}
    local selected = 2
    local activeModel = 1
    local updatingControls = false
    local sliders = {}

    local function activePose()
        return poses[activeModel]
    end

    local function createRagdoll(definition)
        local rag = ClientsideRagdoll(definition.model)
        if not IsValid(rag) then return end

        rag:SetNoDraw(true)
        rag:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)

        local reference = rag:GetPhysicsObjectNum(0)
        if not IsValid(reference) then
            rag:Remove()
            return
        end

        local referencePos, referenceAng = reference:GetPos(), reference:GetAngles()
        local targetAng = Angle(referenceAng.p, referenceAng.y + 180, referenceAng.r)
        local base = {}

        for physBone = 0, rag:GetPhysicsObjectCount() - 1 do
            local phys = rag:GetPhysicsObjectNum(physBone)
            if not IsValid(phys) then continue end

            local localPos, localAng = WorldToLocal(phys:GetPos(), phys:GetAngles(), referencePos, referenceAng)
            local worldPos, worldAng = LocalToWorld(localPos, localAng, definition.offset, targetAng)
            phys:EnableMotion(false)
            phys:EnableCollisions(false)
            phys:SetPos(worldPos)
            phys:SetAngles(worldAng)
            base[physBone] = {pos = localPos, ang = localAng}
        end

        return {entity = rag, definition = definition, base = base}
    end

    for i = 1, #models do
        ragdolls[i] = createRagdoll(models[i])
    end

    local function applyPose()
        for i = 1, #ragdolls do
            local data = ragdolls[i]
            if not data or not IsValid(data.entity) then continue end

            local reference = data.entity:GetPhysicsObjectNum(0)
            if not IsValid(reference) then continue end

            for physBone, change in pairs(poses[i]) do
                local phys = data.entity:GetPhysicsObjectNum(physBone)
                local base = data.base[physBone]
                if not IsValid(phys) or not base then continue end

                local localPos = base.pos
                local _, localAng = LocalToWorld(vector_origin, change.ang, vector_origin, base.ang)
                local worldPos, worldAng = LocalToWorld(localPos, localAng, reference:GetPos(), reference:GetAngles())
                phys:SetPos(worldPos)
                phys:SetAngles(worldAng)
            end
        end
    end

    local function showActiveModel()
        for i = 1, #ragdolls do
            local data = ragdolls[i]
            if data and IsValid(data.entity) then
                data.entity:SetNoDraw(i ~= activeModel)
            end
        end
    end

    local left = vgui.Create("DPanel", frame)
    left:Dock(LEFT)
    left:SetWide(250)
    left:DockMargin(8, 8, 4, 8)

    local boneList = vgui.Create("DListView", left)
    boneList:Dock(FILL)
    boneList:AddColumn("Phys"):SetFixedWidth(42)
    boneList:AddColumn("Limb")

    for i = 1, #bones do
        local line = boneList:AddLine(bones[i][1], bones[i][2])
        line.physBone = bones[i][1]
    end

    local right = vgui.Create("DPanel", frame)
    right:Dock(RIGHT)
    right:SetWide(320)
    right:DockMargin(4, 8, 8, 8)

    local selectedLabel = vgui.Create("DLabel", right)
    selectedLabel:Dock(TOP)
    selectedLabel:SetTall(48)
    selectedLabel:SetFont("DermaDefaultBold")
    selectedLabel:SetContentAlignment(5)

    local function refreshControls()
        local change = activePose()[selected]
        if not change then return end

        updatingControls = true
        sliders.angP:SetValue(change.ang.p)
        sliders.angY:SetValue(change.ang.y)
        sliders.angR:SetValue(change.ang.r)
        updatingControls = false
        selectedLabel:SetText(models[activeModel].name .. "\n" .. (boneNames[selected] or "Unknown") .. " [" .. selected .. "]")
    end

    local function addSlider(label, minimum, maximum, decimals, changed)
        local slider = vgui.Create("DNumSlider", right)
        slider:Dock(TOP)
        slider:SetTall(40)
        slider:SetText(label)
        slider:SetMinMax(minimum, maximum)
        slider:SetDecimals(decimals)
        slider.OnValueChanged = function(_, value)
            local pose = activePose()
            if updatingControls or not pose[selected] then return end
            changed(pose[selected], tonumber(value) or 0)
            applyPose()
        end
        return slider
    end

    sliders.angP = addSlider("Angle Pitch", -180, 180, 1, function(change, value) change.ang.p = value end)
    sliders.angY = addSlider("Angle Yaw",   -180, 180, 1, function(change, value) change.ang.y = value end)
    sliders.angR = addSlider("Angle Roll",  -180, 180, 1, function(change, value) change.ang.r = value end)

    local help = vgui.Create("DLabel", right)
    help:Dock(TOP)
    help:SetTall(72)
    help:SetWrap(true)
    help:SetContentAlignment(5)
    help:SetText("Left-click selects a limb, right-drag rotates it, middle-drag rotates the camera. Hold Shift and use the wheel to zoom.")

    local switchModel = vgui.Create("DButton", right)
    switchModel:Dock(TOP)
    switchModel:SetTall(34)
    switchModel:SetText("Switch Model")
    switchModel.DoClick = function()
        activeModel = activeModel % #models + 1
        showActiveModel()
        refreshControls()
    end

    local resetSelected = vgui.Create("DButton", right)
    resetSelected:Dock(TOP)
    resetSelected:SetTall(34)
    resetSelected:SetText("Reset Selected Limb")
    resetSelected.DoClick = function()
        activePose()[selected] = {ang = Angle()}
        applyPose()
        refreshControls()
    end

    local resetAll = vgui.Create("DButton", right)
    resetAll:Dock(TOP)
    resetAll:SetTall(34)
    resetAll:SetText("Reset Entire Pose")
    resetAll.DoClick = function()
        for i = 1, #bones do
            activePose()[bones[i][1]] = {ang = Angle()}
        end
        applyPose()
        refreshControls()
    end

    local mirrorAngles = vgui.Create("DButton", right)
    mirrorAngles:Dock(TOP)
    mirrorAngles:SetTall(34)
    mirrorAngles:SetText("Copy Mirrored Angles")
    mirrorAngles.DoClick = function()
        local opposite = oppositeBones[selected]
        if not opposite then
            notification.AddLegacy("Selected bone cannot mirror.", NOTIFY_ERROR, 3)
            return
        end

        local pose = activePose()
        local angle = pose[selected].ang
        pose[opposite].ang = Angle(angle.p, -angle.y, -angle.r)
        selected = opposite
        applyPose()
        refreshControls()
    end

    local transferModel = vgui.Create("DButton", right)
    transferModel:Dock(TOP)
    transferModel:SetTall(34)
    transferModel:SetText("Transfer To Other Model")
    transferModel.DoClick = function()
        local targetModel = activeModel % #models + 1
        for i = 1, #bones do
            local physBone = bones[i][1]
            local angle = poses[activeModel][physBone].ang
            poses[targetModel][physBone].ang = Angle(angle.p, angle.y, angle.r)
        end

        applyPose()
        notification.AddLegacy("Angles transferred to " .. models[targetModel].name .. ".", NOTIFY_GENERIC, 4)
    end

    local applyPreset = vgui.Create("DButton", right)
    applyPreset:Dock(TOP)
    applyPreset:SetTall(34)
    applyPreset:SetText("Apply Copied Preset")

    local copy = vgui.Create("DButton", right)
    copy:Dock(BOTTOM)
    copy:SetTall(46)
    copy:SetText("Copy Angles")

    local viewport = vgui.Create("DPanel", frame)
    viewport:Dock(FILL)
    viewport:DockMargin(4, 8, 4, 8)
    viewport:SetMouseInputEnabled(true)

    local cameraTarget   = Vector(0, 0, 40)
    local cameraYaw      = 0
    local cameraPitch    = 3
    local cameraDistance = 145
    local cameraFov      = 42
    local dragMode
    local lastMouseX, lastMouseY

    local function cameraPosition()
        return cameraTarget + Angle(cameraPitch, cameraYaw, 0):Forward() * cameraDistance
    end

    local function cameraAngles()
        return (cameraTarget - cameraPosition()):Angle()
    end

    local function selectFromMouse()
        local mouseX, mouseY = viewport:CursorPos()
        local width, height = viewport:GetSize()
        local angles = cameraAngles()
        local direction = util.AimVector(angles, cameraFov, mouseX, mouseY, width, height)
        local cameraPos = cameraPosition()
        local bestDistance
        local bestBone
        local bestModel

        local data = ragdolls[activeModel]
        if data and IsValid(data.entity) then
            for i = 1, #bones do
                local physBone = bones[i][1]
                local phys = data.entity:GetPhysicsObjectNum(physBone)
                if not IsValid(phys) then continue end

                local along = (phys:GetPos() - cameraPos):Dot(direction)
                if along <= 0 then continue end

                local distance = phys:GetPos():DistToSqr(cameraPos + direction * along)
                local radius = 3.5 + along * 0.008
                if distance <= radius * radius and (not bestDistance or distance < bestDistance) then
                    bestDistance = distance
                    bestBone = physBone
                    bestModel = activeModel
                end
            end
        end

        if not bestBone then return false end
        selected = bestBone
        activeModel = bestModel
        refreshControls()
        return true
    end

    function viewport:Paint(width, height)
        surface.SetDrawColor(18, 20, 24, 255)
        surface.DrawRect(0, 0, width, height)

        local screenX, screenY = self:LocalToScreen(0, 0)
        local angles = cameraAngles()
        cam.Start3D(cameraPosition(), angles, cameraFov, screenX, screenY, width, height, 1, 4096)
            render.SuppressEngineLighting(true)
            render.SetColorModulation(1, 1, 1)

            for grid = -60, 60, 10 do
                render.DrawLine(Vector(-45, grid, 2), Vector(45, grid, 2), Color(45, 48, 54), true)
                render.DrawLine(Vector(grid, -70, 2), Vector(grid, 70, 2), Color(45, 48, 54), true)
            end

            local data = ragdolls[activeModel]
            if data and IsValid(data.entity) then
                data.entity:DrawModel()

                for i = 1, #bones do
                    local physBone = bones[i][1]
                    local phys = data.entity:GetPhysicsObjectNum(physBone)
                    if not IsValid(phys) then continue end

                    local isSelected = selected == physBone
                    render.DrawWireframeSphere(phys:GetPos(), isSelected and 2.8 or 1.1, 8, 8,
                        isSelected and Color(255, 190, 40) or Color(80, 180, 255), true)
                end
            end

            local active = ragdolls[activeModel]
            if active and IsValid(active.entity) then
                local phys = active.entity:GetPhysicsObjectNum(selected)
                if IsValid(phys) then
                    local position, anglesSelected = phys:GetPos(), phys:GetAngles()
                    render.DrawLine(position, position + anglesSelected:Forward() * 9, Color(255, 70, 70), true)
                    render.DrawLine(position, position + anglesSelected:Right()   * 9, Color(70, 255, 70), true)
                    render.DrawLine(position, position + anglesSelected:Up()      * 9, Color(70, 130, 255), true)
                end
            end

            render.SuppressEngineLighting(false)
        cam.End3D()
    end

    function viewport:OnMousePressed(code)
        if code == MOUSE_MIDDLE then
            dragMode = "camera"
            lastMouseX, lastMouseY = gui.MouseX(), gui.MouseY()
            self:MouseCapture(true)
            return
        end

        if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
        if not selectFromMouse() then return end

        if code == MOUSE_LEFT then return end

        dragMode = "angle"
        lastMouseX, lastMouseY = gui.MouseX(), gui.MouseY()
        self:MouseCapture(true)
    end

    function viewport:OnMouseReleased(code)
        if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT and code ~= MOUSE_MIDDLE then return end
        dragMode = nil
        self:MouseCapture(false)
    end

    function viewport:OnMouseWheeled(delta)
        if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT) then
            cameraDistance = math.Clamp(cameraDistance - delta * 8, 70, 260)
            return true
        end

        return false
    end

    function viewport:Think()
        local pose = activePose()
        if not dragMode or not pose[selected] then return end

        local mouseX, mouseY = gui.MouseX(), gui.MouseY()
        local deltaX, deltaY = mouseX - lastMouseX, mouseY - lastMouseY
        lastMouseX, lastMouseY = mouseX, mouseY
        if deltaX == 0 and deltaY == 0 then return end

        if dragMode == "camera" then
            cameraPitch = math.Clamp(cameraPitch + deltaY * 0.4, -80, 80)
            cameraYaw = math.NormalizeAngle(cameraYaw - deltaX * 0.4)
            return
        end

        local change = pose[selected]
        change.ang.p = math.NormalizeAngle(change.ang.p - deltaY * 0.5)
        change.ang.y = math.NormalizeAngle(change.ang.y + deltaX * 0.5)

        applyPose()
        refreshControls()
    end

    boneList.OnRowSelected = function(_, _, line)
        selected = line.physBone
        refreshControls()
    end

    local function applyPresetText(text)
        text = tostring(text or "")
        local body = text:match("postureOffsets%s*=%s*(%b{})")
            or text:match("return%s*(%b{})")
            or text:match("^%s*(%b{})%s*$")
        if not body then
            notification.AddLegacy("Invalid posture preset.", NOTIFY_ERROR, 4)
            return false
        end

        local compiled = CompileString("return " .. body, "hg_posture_preset", false)
        if isstring(compiled) then
            notification.AddLegacy("Invalid posture preset.", NOTIFY_ERROR, 4)
            return false
        end

        local ok, preset = pcall(compiled)
        if not ok or not istable(preset) then
            notification.AddLegacy("Invalid posture preset.", NOTIFY_ERROR, 4)
            return false
        end

        for modelIndex = 1, #models do
            local modelPreset = preset[models[modelIndex].key]
            if istable(modelPreset) then
                for i = 1, #bones do
                    local physBone = bones[i][1]
                    local entry = modelPreset[physBone]
                    if istable(entry) and entry.ang then
                        poses[modelIndex][physBone].ang = Angle(
                            tonumber(entry.ang.p) or 0,
                            tonumber(entry.ang.y) or 0,
                            tonumber(entry.ang.r) or 0)
                    end
                end
            end
        end

        applyPose()
        refreshControls()
        notification.AddLegacy("Posture preset applied.", NOTIFY_GENERIC, 4)
        return true
    end

    local function openPresetPaste(text)
        local pasteFrame = vgui.Create("DFrame")
        pasteFrame:SetSize(700, 500)
        pasteFrame:Center()
        pasteFrame:SetTitle("Paste Posture Preset")
        pasteFrame:MakePopup()

        local entry = vgui.Create("DTextEntry", pasteFrame)
        entry:Dock(FILL)
        entry:DockMargin(8, 8, 8, 8)
        entry:SetMultiline(true)
        entry:SetText(text or "")

        local apply = vgui.Create("DButton", pasteFrame)
        apply:Dock(BOTTOM)
        apply:DockMargin(8, 0, 8, 8)
        apply:SetTall(34)
        apply:SetText("Apply Preset")
        apply.DoClick = function()
            if applyPresetText(entry:GetValue()) then
                pasteFrame:Remove()
            end
        end
    end

    applyPreset.DoClick = function()
        local text = ""
        if input and isfunction(input.GetClipboardText) then
            text = input.GetClipboardText()
        elseif isfunction(GetClipboardText) then
            text = GetClipboardText()
        elseif system and isfunction(system.GetClipboardText) then
            text = system.GetClipboardText()
        end
        text = tostring(text or "")

        if text:find("postureOffsets", 1, true)
            or text:find("male09", 1, true)
            or text:find("female06", 1, true) then
            if not applyPresetText(text) then
                openPresetPaste(text)
            end
            return
        end

        openPresetPaste(text)
    end

    copy.DoClick = function()
        local output = {
            "local postureOffsets = {",
            "\treference = 0,"
        }

        for modelIndex = 1, #ragdolls do
            local data = ragdolls[modelIndex]
            if not data or not IsValid(data.entity) then continue end

            output[#output + 1] = "\t[\"" .. data.definition.key .. "\"] = {"
            for i = 1, #bones do
                local physBone = bones[i][1]
                output[#output + 1] = "\t\t[" .. physBone .. "] = {bone = \"" .. boneNames[physBone]
                    .. "\", ang = " .. angleString(poses[modelIndex][physBone].ang) .. "},"
            end
            output[#output + 1] = "\t},"
        end

        output[#output + 1] = "}"
        SetClipboardText(table.concat(output, "\n"))
        notification.AddLegacy("ShadowControl posture angles copied.", NOTIFY_GENERIC, 4)
        surface.PlaySound("buttons/button15.wav")
    end

    frame.OnRemove = function()
        for i = 1, #ragdolls do
            if ragdolls[i] and IsValid(ragdolls[i].entity) then
                ragdolls[i].entity:Remove()
            end
        end
        if hgPostureMaker == frame then hgPostureMaker = nil end
    end

    showActiveModel()
    applyPose()
    refreshControls()
    boneList:SelectFirstItem()
end

net.Receive(NET_NAME, function()
    openPostureMaker()
end)

-- Optional manual open command (doesn't require admin)
concommand.Add("hg_posture_maker_open", function()
    openPostureMaker()
end, nil, "Open the Brainfuck posture maker locally (client-side)")