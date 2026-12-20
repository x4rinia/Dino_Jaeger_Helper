local _, NS = ...

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil
local SIMPLE_FONT = "Fonts\\ARIALN.TTF"
local BOLD_FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"

local trackerFrame
local aspectWarningFrame
local aspectWarningText
local hintText
local linePool = {}
local activeLines = {}
local updateElapsed = 0
local inUpdateTracker = false
local lastLockedBackdrop = nil
local reportedErrors = {}

local function IsSafeFrame(f)
    if not f or (NS.IsSecret and NS.IsSecret(f)) or type(f) ~= "table" then
        return false
    end
    if f.IsForbidden then
        local ok, forb = pcall(f.IsForbidden, f)
        if (not ok) or forb == true then
            return false
        end
    end
    return true
end

local function ReportSafeError(context, err)
    local msg = tostring(context or "Tracker") .. ": " .. tostring(err)
    NS.lastError = msg
    if NS.ReportError then
        NS.ReportError(context, err)
        return
    end
    if not reportedErrors[msg] then
        reportedErrors[msg] = true
        if NS.Print then
            pcall(NS.Print, "|cffff5555Fehler (" .. tostring(context) .. "):|r " .. tostring(err))
        end
    end
end

local PREVIEW_ENTRIES = {
    { name = "Falke",         query = "Falke beschwören", icon = 132158, isPreview = true, previewRemaining = 12, isEnemy = false },
    { name = "Schlangenbiss", query = "Schlangenbiss",    icon = 132204, isPreview = true, previewRemaining = 15, isEnemy = true  },
}

local function ApplyBackdrop(frame, bgA, bdA)
    if not frame.SetBackdrop then return end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    frame:SetBackdropColor(0.05, 0.07, 0.10, bgA)
    frame:SetBackdropBorderColor(0.20, 0.82, 0.48, bdA)
end

local function FormatSeconds(remaining)
    local secs = math.ceil(remaining)
    if secs < 0 then secs = 0 end
    if secs >= 3600 then
        local h = math.floor(secs / 3600)
        local m = math.floor((secs % 3600) / 60)
        return string.format("%dh %dm", h, m)
    elseif secs >= 60 then
        local m = math.floor(secs / 60)
        local s = secs % 60
        return string.format("%d:%02d", m, s)
    else
        return tostring(secs)
    end
end

local function GetLine(index)
    if linePool[index] then return linePool[index] end

    local line = CreateFrame("Frame", nil, trackerFrame)

    local iconBorder = line:CreateTexture(nil, "BACKGROUND")
    iconBorder:SetColorTexture(0, 0, 0, 0.95)
    line.iconBorder = iconBorder

    local icon = line:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("LEFT", line, "LEFT", 0, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    line.icon = icon

    local text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    text:SetShadowOffset(1, -1)
    text:SetShadowColor(0, 0, 0, 0.85)
    line.text = text

    local timeText = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    timeText:SetJustifyH("LEFT")
    timeText:SetWordWrap(false)
    timeText:SetShadowOffset(1, -1)
    timeText:SetShadowColor(0, 0, 0, 0.9)
    timeText:SetPoint("LEFT", text, "RIGHT", 6, 0)
    line.timeText = timeText

    linePool[index] = line
    return line
end

local function UpdateLineTexts(allowRefresh)
    local now = GetTime()
    local hasTimed = false
    local anyExpired = false

    for _, item in ipairs(activeLines) do
        local entry = item.entry
        item.text:SetText(entry.name or "")
        if entry.isPreview then
            item.timeText:SetText(tostring(entry.previewRemaining))
            item.timeText:Show()
        elseif entry.expirationTime and entry.expirationTime > 0 then
            local rem = entry.expirationTime - now
            if rem <= 0 then
                anyExpired = true
                item.timeText:SetText("0")
                item.timeText:Show()
            else
                hasTimed = true
                item.timeText:SetText(FormatSeconds(rem))
                item.timeText:Show()
            end
        else
            item.timeText:SetText("")
            item.timeText:Hide()
        end
    end

    if anyExpired and allowRefresh and not inUpdateTracker then
        NS.UpdateTracker()
        return nil
    end
    return hasTimed
end

local function OnUpdate(_, elapsed)
    updateElapsed = updateElapsed + elapsed
    if updateElapsed < 0.1 then return end
    updateElapsed = 0
    local ok, res = pcall(UpdateLineTexts, true)
    if not ok then
        if trackerFrame then trackerFrame:SetScript("OnUpdate", nil) end
        ReportSafeError("OnUpdate", res)
        return
    end
    if res == false then
        trackerFrame:SetScript("OnUpdate", nil)
    end
end

function NS.ApplyTrackerPosition()
    if not trackerFrame or not NS.db then return end
    local pos = NS.db.pos or NS.DEFAULTS.pos
    trackerFrame:ClearAllPoints()
    trackerFrame:SetPoint(pos.point or "CENTER", UIParent, pos.relativePoint or "CENTER", pos.x or 175, pos.y or 20)
    trackerFrame:SetAlpha(NS.db.alpha or 1.0)
end

function NS.UpdateAspectWarning()
    if not aspectWarningFrame or not NS.db then return end
    if NS.IsAspectMissing and NS.IsAspectMissing() then
        local size = math.max(18, (NS.db.fontSize or 18) + 4)
        local flags = (NS.db.showOutlines ~= false) and "THICKOUTLINE" or ""
        if not pcall(aspectWarningText.SetFont, aspectWarningText, SIMPLE_FONT, size, flags) then
            aspectWarningText:SetFont(STANDARD_TEXT_FONT, size, flags)
        end
        aspectWarningFrame:SetAlpha(NS.db.alpha or 1.0)
        aspectWarningFrame:Show()
    else
        aspectWarningFrame:Hide()
    end
end

local function DoUpdateTracker()
    if NS.UpdateAspectWarning then pcall(NS.UpdateAspectWarning) end
    if NS.UpdateCombatAlert then pcall(NS.UpdateCombatAlert) end
    if not trackerFrame or not NS.db then return end
    local db = NS.db

    trackerFrame:SetAlpha(db.alpha or 1.0)

    local isTest = NS.testMode and true or false
    local entries
    local isPreview = false

    if isTest then
        entries = NS.GetTestDisplayEntries()
        isPreview = true
    else
        entries = NS.GetActiveDisplayEntries()
        -- Wenn gesperrt und nichts aktiv -> komplett unsichtbar
        if db.locked and #entries == 0 then
            trackerFrame:Hide()
            trackerFrame:SetScript("OnUpdate", nil)
            return
        end
        -- Wenn entsperrt und nichts aktiv -> kleine Vorschau zum Positionieren
        if not db.locked and #entries == 0 then
            if NS.ResolveSpellIcon then
                for _, p in ipairs(PREVIEW_ENTRIES) do
                    p.icon = NS.ResolveSpellIcon(p.query or p.name)
                end
            end
            entries = PREVIEW_ENTRIES
            isPreview = true
        end
    end

    trackerFrame:Show()
    trackerFrame:EnableMouse(not db.locked)

    if db.locked then
        if lastLockedBackdrop ~= true then
            ApplyBackdrop(trackerFrame, 0, 0)
            lastLockedBackdrop = true
        end
        hintText:Hide()
    else
        if lastLockedBackdrop ~= false then
            ApplyBackdrop(trackerFrame, 0.30, 0.75)
            lastLockedBackdrop = false
        end
        hintText:Show()
    end

    for _, line in ipairs(linePool) do line:Hide() end
    wipe(activeLines)

    local fontSize = db.fontSize or 18
    local showIcons = db.showIcons ~= false
    local showOutlines = db.showOutlines ~= false
    local fontFlags = showOutlines and "THICKOUTLINE" or ""
    local fontKey = tostring(fontSize) .. ":" .. fontFlags
    local iconSize = math.max(14, math.floor(fontSize * 1.15))
    local iconExtra = showOutlines and 4 or 2
    local lineHeight = math.max(fontSize + 4, showIcons and (iconSize + iconExtra) or (fontSize + 4))
    local gap = 3
    local pad = db.locked and 0 or 6

    local goodCol  = NS.COLOR_GOOD  or { r = 0.45, g = 0.85, b = 1.00 }
    local enemyCol = NS.COLOR_ENEMY or { r = 1.00, g = 0.58, b = 0.15 }
    local ccCol    = NS.COLOR_CC    or { r = 1.00, g = 0.88, b = 0.22 }

    local maxWidth = db.locked and 120 or 185

    for i, entry in ipairs(entries) do
        local line = GetLine(i)
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", trackerFrame, "TOPLEFT", pad, -(pad + (i - 1) * (lineHeight + gap)))
        line:SetHeight(lineHeight)

        if showIcons and entry.icon then
            local borderSize = 2
            line.icon:ClearAllPoints()
            line.icon:SetPoint("LEFT", line, "LEFT", showOutlines and borderSize or 0, 0)
            line.icon:SetSize(iconSize, iconSize)
            line.icon:SetTexture(entry.icon)
            line.icon:Show()
            if showOutlines then
                line.iconBorder:ClearAllPoints()
                line.iconBorder:SetPoint("TOPLEFT", line.icon, "TOPLEFT", -borderSize, borderSize)
                line.iconBorder:SetPoint("BOTTOMRIGHT", line.icon, "BOTTOMRIGHT", borderSize, -borderSize)
                line.iconBorder:Show()
            else
                line.iconBorder:Hide()
            end
            line.text:ClearAllPoints()
            line.text:SetPoint("LEFT", line.icon, "RIGHT", showOutlines and (borderSize + 5) or 6, 0)
        else
            line.icon:Hide()
            line.iconBorder:Hide()
            line.text:ClearAllPoints()
            line.text:SetPoint("LEFT", line, "LEFT", 0, 0)
        end

        if line._lastFontKey ~= fontKey then
            line._lastFontKey = fontKey
            if not pcall(line.text.SetFont, line.text, SIMPLE_FONT, fontSize, fontFlags) then
                line.text:SetFont(STANDARD_TEXT_FONT, fontSize, fontFlags)
            end
            if not pcall(line.timeText.SetFont, line.timeText, BOLD_FONT, fontSize, fontFlags) then
                line.timeText:SetFont(SIMPLE_FONT, fontSize, fontFlags)
            end
        end
        line.timeText:ClearAllPoints()
        line.timeText:SetPoint("LEFT", line.text, "RIGHT", 6, 0)

        local col = entry.isCC and ccCol or (entry.isEnemy and enemyCol or goodCol)
        line.text:SetTextColor(col.r, col.g, col.b)
        line.timeText:SetTextColor(col.r, col.g, col.b)

        line:Show()
        activeLines[#activeLines + 1] = {
            entry = entry,
            text = line.text,
            timeText = line.timeText,
            line = line,
        }
    end

    local hasTimed = UpdateLineTexts(false)

    -- Breite sauber an den längsten Text anpassen
    for _, item in ipairs(activeLines) do
        local timeW = (item.timeText and item.timeText:IsShown()) and ((item.timeText:GetStringWidth() or 28) + 6) or 0
        local iconW = showIcons and (iconSize + (showOutlines and 11 or 8)) or 0
        local w = (item.text:GetStringWidth() or 80) + timeW + iconW + pad * 2 + 8
        if w > maxWidth then maxWidth = w end
        item.line:SetWidth(maxWidth - pad * 2)
    end

    local totalHeight = pad * 2 + #entries * lineHeight + math.max(0, #entries - 1) * gap
    if not db.locked then
        totalHeight = totalHeight + 16
    end

    trackerFrame:SetSize(maxWidth, math.max(24, totalHeight))

    if hasTimed and not isPreview then
        updateElapsed = 0
        trackerFrame:SetScript("OnUpdate", OnUpdate)
    else
        trackerFrame:SetScript("OnUpdate", nil)
    end
end

function NS.UpdateTracker()
    if inUpdateTracker then return end
    inUpdateTracker = true
    local ok, err = pcall(DoUpdateTracker)
    inUpdateTracker = false
    if not ok then
        if trackerFrame then trackerFrame:SetScript("OnUpdate", nil) end
        ReportSafeError("UpdateTracker", err)
    end
end

function NS.CreateTracker()
    if trackerFrame then return end

    trackerFrame = CreateFrame("Frame", "DinoJaegerHelperTrackerFrame", UIParent, BACKDROP)
    trackerFrame:SetFrameStrata("MEDIUM")
    trackerFrame:SetClampedToScreen(true)
    trackerFrame:SetMovable(true)
    trackerFrame:RegisterForDrag("LeftButton")

    trackerFrame:SetScript("OnDragStart", function(self)
        if not NS.db.locked then
            self:StartMoving()
        end
    end)

    trackerFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        NS.db.pos = {
            point = point or "CENTER",
            relativePoint = relativePoint or "CENTER",
            x = math.floor((x or 0) + 0.5),
            y = math.floor((y or 0) + 0.5),
        }
    end)

    trackerFrame:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" and NS.ToggleOptions then
            NS.ToggleOptions()
        end
    end)

    hintText = trackerFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hintText:SetPoint("BOTTOMLEFT", trackerFrame, "BOTTOMLEFT", 6, 3)
    hintText:SetText("Ziehen = Verschieben • Rechtsklick = Menü")

    -- Rote Warnung in der Bildschirmmitte, wenn kein Aspekt aktiv ist
    aspectWarningFrame = CreateFrame("Frame", "DinoJaegerHelperAspectWarningFrame", UIParent)
    aspectWarningFrame:SetSize(460, 48)
    aspectWarningFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 140)
    aspectWarningFrame:SetFrameStrata("MEDIUM")
    aspectWarningFrame:EnableMouse(false)
    aspectWarningFrame:Hide()

    aspectWarningText = aspectWarningFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    if not pcall(aspectWarningText.SetFont, aspectWarningText, SIMPLE_FONT, 22, "THICKOUTLINE") then
        aspectWarningText:SetFont(STANDARD_TEXT_FONT, 22, "THICKOUTLINE")
    end
    aspectWarningText:SetPoint("CENTER", aspectWarningFrame, "CENTER", 0, 0)
    aspectWarningText:SetJustifyH("CENTER")
    aspectWarningText:SetWordWrap(false)
    aspectWarningText:SetShadowOffset(1, -1)
    aspectWarningText:SetShadowColor(0, 0, 0, 0.9)
    aspectWarningText:SetTextColor(1.0, 0.22, 0.22)
    aspectWarningText:SetText("Kein Aspekt aktiv!")
    aspectWarningFrame.text = aspectWarningText

    NS.ApplyTrackerPosition()
end

-- =========================================================
-- Unterwasser Atem-Timer (an Blizzards BREATH MirrorTimer)
-- =========================================================
local breathFrame
local breathText
local breathElapsed = 0
local breathState = nil
local lastBreathAnchor = nil

local function FindBlizzardBreathBar()
    if type(MirrorTimerContainer) == "table" and IsSafeFrame(MirrorTimerContainer) then
        if MirrorTimerContainer.GetActiveTimer then
            local ok, f = pcall(MirrorTimerContainer.GetActiveTimer, MirrorTimerContainer, "BREATH")
            if ok and IsSafeFrame(f) then
                local okSB, sb = pcall(function() return f.StatusBar end)
                if okSB and IsSafeFrame(sb) then
                    return sb, f
                end
                return f, f
            end
        end
        local okMT, timers = pcall(function() return MirrorTimerContainer.mirrorTimers end)
        if okMT and type(timers) == "table" and not (NS.IsSecret and NS.IsSecret(timers)) then
            local fallback
            local fallbackBar
            for _, f in ipairs(timers) do
                if IsSafeFrame(f) then
                    local okT, tName = pcall(function() return f.timer end)
                    if okT and not (NS.IsSecret and NS.IsSecret(tName)) and tName == "BREATH" then
                        local okSB, sb = pcall(function() return f.StatusBar end)
                        local barObj = (okSB and IsSafeFrame(sb)) and sb or f
                        local shown = false
                        if f.IsShown then
                            local okS, s = pcall(f.IsShown, f)
                            if okS and not (NS.IsSecret and NS.IsSecret(s)) and s == true then
                                shown = true
                            end
                        end
                        if shown then
                            return barObj, f
                        end
                        if not fallback then
                            fallback = f
                            fallbackBar = barObj
                        end
                    end
                end
            end
            if fallback then
                return fallbackBar, fallback
            end
        end
    end

    local numTimers = MIRRORTIMER_NUMTIMERS or 3
    for i = 1, numTimers do
        local f = _G["MirrorTimer" .. i]
        if IsSafeFrame(f) then
            local okT, tName = pcall(function() return f.timer end)
            if okT and not (NS.IsSecret and NS.IsSecret(tName)) and tName == "BREATH" then
                local okSB, sb = pcall(function() return f.StatusBar end)
                if okSB and IsSafeFrame(sb) then
                    return sb, f
                end
                local sb2 = _G["MirrorTimer" .. i .. "StatusBar"]
                if IsSafeFrame(sb2) then
                    return sb2, f
                end
                return f, f
            end
        end
    end
    return nil, nil
end

local function AnchorBreathFrame()
    if not breathFrame then return end
    local bar = FindBlizzardBreathBar()
    local targetAnchor = (bar and IsSafeFrame(bar)) and bar or UIParent
    if lastBreathAnchor == targetAnchor then return end
    local ok
    breathFrame:ClearAllPoints()
    if targetAnchor ~= UIParent then
        ok = pcall(breathFrame.SetPoint, breathFrame, "LEFT", targetAnchor, "RIGHT", 8, 0)
    end
    if not ok then
        targetAnchor = UIParent
        breathFrame:ClearAllPoints()
        pcall(breathFrame.SetPoint, breathFrame, "TOP", UIParent, "TOP", 0, -110)
    end
    lastBreathAnchor = targetAnchor
end

local function ReadBreathRemainingSeconds()
    if not breathState or not breathState.active then return nil end

    local ms
    if GetMirrorTimerProgress then
        local ok, prog = pcall(GetMirrorTimerProgress, "BREATH")
        if ok and type(prog) == "number" and not NS.IsSecret(prog) and prog >= 0 then
            ms = prog
        end
    end

    if ms == nil then
        local val = breathState.value or 0
        if breathState.paused then
            ms = val
        else
            local elapsed = GetTime() - (breathState.startTime or GetTime())
            ms = val + elapsed * ((breathState.scale or -1) * 1000)
        end
    end

    if ms < 0 then ms = 0 end
    if breathState.maxValue and breathState.maxValue > 0 and ms > breathState.maxValue then
        ms = breathState.maxValue
    end

    if breathState.scale and breathState.scale < 0 then
        return ms / (1000 * math.abs(breathState.scale))
    end
    return ms / 1000
end

local function RenderBreathText()
    if not breathFrame or not breathText then return end
    AnchorBreathFrame()
    local rem = ReadBreathRemainingSeconds()
    if rem == nil then
        breathFrame:Hide()
        breathFrame:SetScript("OnUpdate", nil)
        return
    end
    local flags = (NS.db and NS.db.showOutlines == false) and "" or "THICKOUTLINE"
    if not pcall(breathText.SetFont, breathText, BOLD_FONT, 16, flags) then
        breathText:SetFont(SIMPLE_FONT, 16, flags)
    end
    local secs = math.max(0, math.ceil(rem))
    breathText:SetText(tostring(secs))
    if secs <= 5 then
        breathText:SetTextColor(1.00, 0.25, 0.25)
    elseif secs <= 15 then
        breathText:SetTextColor(1.00, 0.58, 0.15)
    else
        breathText:SetTextColor(1.00, 1.00, 1.00)
    end
end

local function DoBreathTick()
    if not NS.db or NS.db.showBreathTimer == false or not breathState or not breathState.active then
        breathFrame:Hide()
        breathFrame:SetScript("OnUpdate", nil)
        return
    end

    if GetMirrorTimerInfo then
        local found, sawSecret = false, false
        local numTimers = MIRRORTIMER_NUMTIMERS or 3
        for i = 1, numTimers do
            local ok, timer = pcall(GetMirrorTimerInfo, i)
            if not ok or NS.IsSecret(timer) then
                sawSecret = true
            elseif timer == "BREATH" then
                found = true
                break
            end
        end
        if not found and not sawSecret then
            breathState = nil
            breathFrame:Hide()
            breathFrame:SetScript("OnUpdate", nil)
            return
        end
    end

    RenderBreathText()
end

local function BreathOnUpdate(_, elapsed)
    breathElapsed = breathElapsed + elapsed
    if breathElapsed < 0.1 then return end
    breathElapsed = 0
    local ok, err = pcall(DoBreathTick)
    if not ok then
        if breathFrame then breathFrame:SetScript("OnUpdate", nil) end
        ReportSafeError("BreathOnUpdate", err)
    end
end

function NS.CreateBreathTimer()
    if breathFrame then return end

    breathFrame = CreateFrame("Frame", "DinoJaegerHelperBreathTimerFrame", UIParent)
    breathFrame:SetSize(72, 22)
    breathFrame:SetFrameStrata("HIGH")
    breathFrame:EnableMouse(false)
    breathFrame:Hide()

    breathText = breathFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    if not pcall(breathText.SetFont, breathText, BOLD_FONT, 16, "THICKOUTLINE") then
        breathText:SetFont(SIMPLE_FONT, 16, "THICKOUTLINE")
    end
    breathText:SetPoint("LEFT", breathFrame, "LEFT", 0, 0)
    breathText:SetJustifyH("LEFT")
    breathText:SetShadowOffset(1, -1)
    breathText:SetShadowColor(0, 0, 0, 0.95)
    breathFrame.text = breathText
end

function NS.UpdateBreathTimer()
    if not breathFrame or not NS.db then return end
    if NS.db.showBreathTimer == false or not breathState or not breathState.active then
        breathFrame:Hide()
        breathFrame:SetScript("OnUpdate", nil)
        return
    end
    RenderBreathText()
    breathFrame:Show()
    breathElapsed = 0
    breathFrame:SetScript("OnUpdate", BreathOnUpdate)
end

function NS.SyncBreathTimer()
    if not GetMirrorTimerInfo then
        if NS.UpdateBreathTimer then NS.UpdateBreathTimer() end
        return
    end
    local numTimers = MIRRORTIMER_NUMTIMERS or 3
    local found, sawSecret = false, false
    for i = 1, numTimers do
        local ok, timer, value, maxValue, scale, paused = pcall(GetMirrorTimerInfo, i)
        if not ok or NS.IsSecret(timer) then
            sawSecret = true
        elseif timer == "BREATH" then
            found = true
            local v = (not NS.IsSecret(value) and tonumber(value)) or 60000
            local maxV = (not NS.IsSecret(maxValue) and tonumber(maxValue)) or 60000
            local rawScale = (not NS.IsSecret(scale) and tonumber(scale)) or nil
            local sc = (rawScale and rawScale ~= 0) and rawScale or -1
            local p = (not NS.IsSecret(paused) and (tonumber(paused) or 0) > 0) and true or false
            breathState = {
                active = true,
                value = v,
                maxValue = maxV,
                scale = sc,
                paused = p,
                startTime = GetTime(),
            }
            break
        end
    end
    if not found and not sawSecret then
        breathState = nil
    end
    if NS.UpdateBreathTimer then
        NS.UpdateBreathTimer()
    end
end

function NS.OnMirrorTimerStart(timerName, value, maxValue, scale, paused)
    if NS.IsSecret(timerName) or timerName ~= "BREATH" then return end
    local v = (not NS.IsSecret(value) and tonumber(value)) or 60000
    local maxV = (not NS.IsSecret(maxValue) and tonumber(maxValue)) or 60000
    local rawScale = (not NS.IsSecret(scale) and tonumber(scale)) or nil
    local sc = (rawScale and rawScale ~= 0) and rawScale or -1
    local p = (not NS.IsSecret(paused) and (tonumber(paused) or 0) > 0) and true or false
    breathState = {
        active = true,
        value = v,
        maxValue = maxV,
        scale = sc,
        paused = p,
        startTime = GetTime(),
    }
    NS.UpdateBreathTimer()
end

function NS.OnMirrorTimerStop(timerName)
    if NS.IsSecret(timerName) or timerName ~= "BREATH" then return end
    breathState = nil
    NS.UpdateBreathTimer()
end

function NS.OnMirrorTimerPause(duration)
    if not breathState or not breathState.active then return end
    if NS.IsSecret(duration) then return end
    breathState.paused = (tonumber(duration) or 0) > 0
    if GetMirrorTimerProgress then
        local ok, prog = pcall(GetMirrorTimerProgress, "BREATH")
        if ok and type(prog) == "number" and not NS.IsSecret(prog) and prog >= 0 then
            breathState.value = prog
            breathState.startTime = GetTime()
        end
    end
    NS.UpdateBreathTimer()
end

-- =========================================================
-- Rote Kampf-Meldung direkt über dem Charakterfenster (leicht pulsierend)
-- =========================================================
local combatAlertFrame
local combatAlertText
local combatPulseTime = 0
local lastCombatAlertAnchor = nil

local function AnchorCombatAlertFrame()
    if not combatAlertFrame then return end
    local anchor, point, relPoint, offX, offY = UIParent, "TOP", "TOP", 0, -64
    if IsSafeFrame(PlayerName) then
        anchor, point, relPoint, offX, offY = PlayerName, "BOTTOM", "TOP", 0, 6
    elseif IsSafeFrame(PlayerFrame) then
        local okN, pfName = pcall(function() return PlayerFrame.name end)
        if okN and IsSafeFrame(pfName) then
            anchor, point, relPoint, offX, offY = pfName, "BOTTOM", "TOP", 0, 6
        else
            local okB, bar = pcall(function()
                return (PlayerFrame.PlayerFrameContent
                    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
                    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HealthBarsContainer)
                    or PlayerFrameHealthBar
            end)
            if okB and IsSafeFrame(bar) then
                anchor, point, relPoint, offX, offY = bar, "BOTTOM", "TOP", 0, 20
            else
                anchor, point, relPoint, offX, offY = PlayerFrame, "BOTTOM", "TOP", 26, -12
            end
        end
    elseif IsSafeFrame(PlayerFrameHealthBar) then
        anchor, point, relPoint, offX, offY = PlayerFrameHealthBar, "BOTTOM", "TOP", 0, 20
    end

    if lastCombatAlertAnchor == anchor then return end
    combatAlertFrame:ClearAllPoints()
    local ok = pcall(combatAlertFrame.SetPoint, combatAlertFrame, point, anchor, relPoint, offX, offY)
    if not ok then
        anchor = UIParent
        combatAlertFrame:ClearAllPoints()
        pcall(combatAlertFrame.SetPoint, combatAlertFrame, "TOP", UIParent, "TOP", 0, -64)
    end
    lastCombatAlertAnchor = anchor
end

local function CombatAlertOnUpdate(self, elapsed)
    local ok, err = pcall(function()
        combatPulseTime = combatPulseTime + elapsed
        local wave = 0.5 + 0.5 * math.sin(combatPulseTime * 5.0)
        self:SetAlpha(0.55 + 0.45 * wave)
    end)
    if not ok then
        self:SetScript("OnUpdate", nil)
        ReportSafeError("CombatAlertOnUpdate", err)
    end
end

function NS.CreateCombatAlert()
    if combatAlertFrame then return end

    combatAlertFrame = CreateFrame("Frame", "DinoJaegerHelperCombatAlertFrame", UIParent)
    combatAlertFrame:SetSize(160, 28)
    AnchorCombatAlertFrame()
    combatAlertFrame:SetFrameStrata("HIGH")
    combatAlertFrame:EnableMouse(false)
    combatAlertFrame:Hide()

    combatAlertText = combatAlertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    if not pcall(combatAlertText.SetFont, combatAlertText, BOLD_FONT, 22, "THICKOUTLINE") then
        combatAlertText:SetFont(SIMPLE_FONT, 22, "THICKOUTLINE")
    end
    combatAlertText:SetPoint("CENTER", combatAlertFrame, "CENTER", 0, 0)
    combatAlertText:SetJustifyH("CENTER")
    combatAlertText:SetShadowOffset(1, -1)
    combatAlertText:SetShadowColor(0, 0, 0, 0.95)
    combatAlertText:SetTextColor(1.0, 0.22, 0.22)
    combatAlertText:SetText("Kampf")
    combatAlertFrame.text = combatAlertText
end

function NS.UpdateCombatAlert()
    if not combatAlertFrame or not NS.db then return end
    local enabled = NS.db.showCombatAlert and true or false
    local inFight = NS.testMode or (NS.IsPlayerInCombat and NS.IsPlayerInCombat())
    if enabled and inFight then
        local wasShown = combatAlertFrame:IsShown()
        if not wasShown or not lastCombatAlertAnchor then
            AnchorCombatAlertFrame()
        end
        local flags = (NS.db.showOutlines ~= false) and "THICKOUTLINE" or ""
        local fontKey = "22:" .. flags
        if combatAlertFrame._lastFontKey ~= fontKey then
            combatAlertFrame._lastFontKey = fontKey
            if not pcall(combatAlertText.SetFont, combatAlertText, BOLD_FONT, 22, flags) then
                combatAlertText:SetFont(SIMPLE_FONT, 22, flags)
            end
        end
        if not wasShown then
            combatPulseTime = 0
            combatAlertFrame:SetAlpha(1.0)
        end
        combatAlertFrame:Show()
        combatAlertFrame:SetScript("OnUpdate", CombatAlertOnUpdate)
    else
        combatAlertFrame:SetScript("OnUpdate", nil)
        combatAlertFrame:SetAlpha(1.0)
        combatAlertFrame:Hide()
    end
end
