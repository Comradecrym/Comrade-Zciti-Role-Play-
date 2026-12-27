if CLIENT then
    local function LookingAlmostStraightDown()
        local ply = LocalPlayer and LocalPlayer() or nil
        if not IsValid(ply) then return false end
        return ply:EyeAngles().p < -70
    end

    hook.Add("PrePlayerDraw", "ZC_ArteryTopDownSelfHide", function(ply)
        if not IsValid(ply) or ply ~= LocalPlayer() then return end
        if not LookingAlmostStraightDown() then return end

        if ply:GetNWBool("ZC_AA_Active", false)
            or ply:GetNWBool("ZC_NeckDown", false) then
            return true
        end
    end)

    hook.Add("PreDrawViewModel", "ZC_ArteryTopDownViewModelHide", function(vm, ply)
        local lp = LocalPlayer and LocalPlayer() or nil
        if not IsValid(lp) then return end
        if IsValid(ply) and ply ~= lp then return end
        if lp:EyeAngles().p > -70 then return end
        if lp:GetNWBool("ZC_AA_Active", false)
            or lp:GetNWBool("ZC_NeckDown", false) then
            return true
        end
    end)

    hook.Add("Think", "ZC_ArteryTopDownRagdollHide", function()
        local lp = LocalPlayer and LocalPlayer() or nil
        if not IsValid(lp) then return end
        local down = lp:EyeAngles().p < -70
        local active = lp:GetNWBool("ZC_AA_Active", false)
            or lp:GetNWBool("ZC_NeckDown", false)

        local rag = IsValid(lp.FakeRagdoll) and lp.FakeRagdoll or nil
        if not IsValid(rag) and lp.GetNWEntity then
            rag = lp:GetNWEntity("RagdollDeath")
        end
        if not IsValid(rag) then return end

        local hide = down and active
        if rag.ZC_TopDownHidden ~= hide then
            rag.ZC_TopDownHidden = hide
            rag:SetNoDraw(hide)
        end
    end)
end
