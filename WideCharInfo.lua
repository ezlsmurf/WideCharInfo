-- WideCharInfo.lua
-- WoW Midnight (12.0+) - Widens the character and inspect panel model areas.
-- Author: Ezlx
-- Version: 1.0.0

local MODEL_EXTRA    = 150
local WEAPON_SHIFT   = MODEL_EXTRA / 2
local CF_TARGET      = 693
local INSPECT_TARGET = 488
local HEADER_W       = 200
local TABS_X         = -19
local TEXT_X         = -104
local TITLE_X        = -109

local charDone, inspectDone, titleText

local function widenScene(scene, leftNames, shiftNames)
    scene:SetWidth(scene:GetWidth() + MODEL_EXTRA)
    for _, r in ipairs({ scene:GetRegions() }) do
        local n = (r.GetName and r:GetName()) or ""
        if leftNames[n] then
            pcall(function() r:SetWidth(r:GetWidth() + MODEL_EXTRA) end)
        elseif shiftNames[n] then
            for p = 1, (r.GetNumPoints and r:GetNumPoints()) or 0 do
                local pt, rel, rpt, x, y = r:GetPoint(p)
                pcall(function() r:SetPoint(pt, rel, rpt, (x or 0) + MODEL_EXTRA, y or 0) end)
            end
        end
    end
    for _, c in ipairs({ scene:GetChildren() }) do
        pcall(function()
            if c:GetNumPoints() > 0 and c:GetPoint(1) == "TOP" then
                c:AdjustPointsOffset(0, 15)
            end
        end)
    end
end

local function ApplyShifts()
    if charDone then return end
    if not (CharacterFrame and CharacterModelScene and CharacterHandsSlot
        and CharacterFrameInsetRight and CharacterFrameInset) then return end

    widenScene(CharacterModelScene,
        { CharacterModelFrameBackgroundTopLeft=true, CharacterModelFrameBackgroundBotLeft=true },
        { PaperDollInnerBorderTopRight=true, PaperDollInnerBorderBottomRight=true, PaperDollInnerBorderBottom2=true })

    CharacterHandsSlot:AdjustPointsOffset(MODEL_EXTRA, 0)
    CharacterFrameInsetRight:SetPoint("TOPLEFT", CharacterFrameInset, "TOPRIGHT", 1 + MODEL_EXTRA, 0)
    if CharacterMainHandSlot then CharacterMainHandSlot:AdjustPointsOffset(WEAPON_SHIFT, 0) end

    if CharacterStatsPane then
        for _, c in ipairs({ CharacterStatsPane:GetChildren() }) do
            if c:GetWidth() > 190 then c:SetWidth(HEADER_W) end
        end
    end

    for _, c in ipairs({ CharacterFrameInsetRight:GetChildren() }) do
        if (c.GetName and c:GetName()) == "PaperDollSidebarTabs" then
            c:SetPoint("BOTTOMRIGHT", CharacterFrameInsetRight, "TOPRIGHT", TABS_X, 0)
            break
        end
    end

    charDone = true
end

local function ApplyPerOpen()
    if not CharacterFrame then return end
    if CharacterFrame:GetWidth() < CF_TARGET then
        CharacterFrame:SetWidth(CF_TARGET)
        if CharacterFrame.NineSlice then CharacterFrame.NineSlice:SetWidth(CF_TARGET) end
    end
    if CharacterLevelText then
        pcall(function()
            CharacterLevelText:ClearAllPoints()
            CharacterLevelText:SetPoint("CENTER", PaperDollFrame, "TOP", TEXT_X, -43)
        end)
    end
    if not titleText then
        local name = UnitName("player")
        if name then
            for _, c in ipairs({ CharacterFrame:GetChildren() }) do
                for _, r in ipairs({ c:GetRegions() }) do
                    if r.GetObjectType and r:GetObjectType() == "FontString" then
                        local t = r.GetText and r:GetText()
                        if t and t:find(name, 1, true) then titleText = r; break end
                    end
                end
                if titleText then break end
            end
        end
    end
    if titleText then
        pcall(function()
            titleText:ClearAllPoints()
            titleText:SetPoint("CENTER", CharacterFrame, "TOP", TITLE_X, -15)
        end)
    end
end

local function ApplyInspectShifts()
    if inspectDone then return end
    if not (InspectFrame and InspectModelFrame and InspectFrameInset) then return end

    widenScene(InspectModelFrame,
        { InspectModelFrameBackgroundTopLeft=true, InspectModelFrameBackgroundBotLeft=true },
        { InspectModelFrameBorderTopRight=true, InspectModelFrameBorderBottomRight=true, InspectModelFrameBorderBottom2=true })

    if InspectMainHandSlot then InspectMainHandSlot:AdjustPointsOffset(WEAPON_SHIFT, 0) end

    inspectDone = true
end

local function ApplyInspectPerOpen()
    if not InspectFrame then return end
    if InspectFrame:GetWidth() < INSPECT_TARGET then
        InspectFrame:SetWidth(INSPECT_TARGET)
        if InspectFrame.NineSlice then InspectFrame.NineSlice:SetWidth(INSPECT_TARGET) end
    end
    if InspectLevelText then
        pcall(function()
            InspectLevelText:ClearAllPoints()
            InspectLevelText:SetPoint("CENTER", InspectPaperDollFrame, "TOP", 0, -27)
        end)
    end
end

local lf = CreateFrame("Frame")
lf:RegisterEvent("PLAYER_LOGIN")
lf:SetScript("OnEvent", function(self)
    ApplyShifts()
    self:UnregisterEvent("PLAYER_LOGIN")
end)

hooksecurefunc("ShowUIPanel", function(panel)
    if panel == CharacterFrame then
        ApplyShifts(); C_Timer.After(0, ApplyPerOpen)
    elseif panel == InspectFrame then
        ApplyInspectShifts(); C_Timer.After(0, ApplyInspectPerOpen)
    end
end)

PaperDollFrame:HookScript("OnShow", function() C_Timer.After(0, ApplyPerOpen) end)
InspectPaperDollFrame:HookScript("OnShow", function() C_Timer.After(0, ApplyInspectPerOpen) end)
