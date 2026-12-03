local _, UUF = ...

function UUF:CreateUnitRaidTargetMarker(unitFrame, unit)
    local RaidTargetMarkerDB = UUF:GetUnitDB(unitFrame, unit).Indicators.RaidTargetMarker

    local RaidTargetMarker = unitFrame.HighLevelContainer:CreateTexture(UUF:FetchFrameName(unit) .. "_RaidTargetMarkerIndicator", "OVERLAY")
    RaidTargetMarker:SetSize(RaidTargetMarkerDB.Size, RaidTargetMarkerDB.Size)
    RaidTargetMarker:SetPoint(RaidTargetMarkerDB.Layout[1], unitFrame.HighLevelContainer, RaidTargetMarkerDB.Layout[2], RaidTargetMarkerDB.Layout[3], RaidTargetMarkerDB.Layout[4])
    RaidTargetMarker.Override = function(frame)
        local Indicator = frame.RaidTargetIndicator
        if Indicator.PreUpdate then Indicator:PreUpdate() end

        local RaidTargetIndex = GetRaidTargetIndex(frame.__unit)
        -- The 12.2 PTR rejects secret raid marker indices in SetSpriteSheetCell.
        if UUF:IsSecretValue(RaidTargetIndex) then RaidTargetIndex = nil end

        if RaidTargetIndex then
            SetRaidTargetIconTexture(Indicator, RaidTargetIndex)
            Indicator:Show()
        else
            Indicator:Hide()
        end

        if Indicator.PostUpdate then return Indicator:PostUpdate(RaidTargetIndex) end
    end
    unitFrame.UUFRaidTargetIndicator = RaidTargetMarker

    if RaidTargetMarkerDB.Enabled then
        unitFrame.RaidTargetIndicator = RaidTargetMarker
        unitFrame.RaidTargetIndicator:Show()
    else
        if unitFrame:IsElementEnabled("RaidTargetIndicator") then unitFrame:DisableElement("RaidTargetIndicator") end
        RaidTargetMarker:Hide()
    end

    return RaidTargetMarker
end

function UUF:UpdateUnitRaidTargetMarker(unitFrame, unit)
    local RaidTargetMarkerDB = UUF:GetUnitDB(unitFrame, unit).Indicators.RaidTargetMarker

    if RaidTargetMarkerDB.Enabled then
        unitFrame.RaidTargetIndicator = unitFrame.RaidTargetIndicator or unitFrame.UUFRaidTargetIndicator or UUF:CreateUnitRaidTargetMarker(unitFrame, unit)

        if not unitFrame:IsElementEnabled("RaidTargetIndicator") then unitFrame:EnableElement("RaidTargetIndicator") end

        if unitFrame.RaidTargetIndicator then
            unitFrame.RaidTargetIndicator:ClearAllPoints()
            unitFrame.RaidTargetIndicator:SetSize(RaidTargetMarkerDB.Size, RaidTargetMarkerDB.Size)
            unitFrame.RaidTargetIndicator:SetPoint(RaidTargetMarkerDB.Layout[1], unitFrame.HighLevelContainer, RaidTargetMarkerDB.Layout[2], RaidTargetMarkerDB.Layout[3], RaidTargetMarkerDB.Layout[4])
            unitFrame.RaidTargetIndicator:Show()
            unitFrame.RaidTargetIndicator:ForceUpdate()
        end
    else
        if not unitFrame.RaidTargetIndicator then return end
        if unitFrame:IsElementEnabled("RaidTargetIndicator") then unitFrame:DisableElement("RaidTargetIndicator") end
        if unitFrame.RaidTargetIndicator then
            unitFrame.RaidTargetIndicator:Hide()
            unitFrame.RaidTargetIndicator = nil
        end
    end
end
