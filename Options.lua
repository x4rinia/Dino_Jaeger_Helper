local _, NS = ...

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil

local optionsFrame
local minimapBtn
local chkLocked, chkShowIcons, chkShowMinimap, chkWarnAspect, chkBreathTimer, chkCombatAlert
local btnTestMode
local fontSizeValueText, alphaValueText, alphaSlider
local addInput
local selectedSource = "any"
local quickAddMode = "class" -- "class" = Klassen-Liste, "active" = gerade aktiv
local quickModeButtons = {}
local sourceButtons = {}
local sec2Title
local buffListContent
local buffRowPool = {}
local quickAddButtons = {}
local quickAddEmptyText

local function ApplyPanelBackdrop(frame, bgR, bgG, bgB, bgA, bdR, bdG, bdB, bdA)
    if not frame.SetBackdrop then return end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    frame:SetBackdropColor(bgR, bgG, bgB, bgA)
    frame:SetBackdropBorderColor(bdR, bdG, bdB, bdA)
end

local function AttachTooltip(widget, title, desc)
    if not widget then return end
    widget:HookScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(title or "", 0.2, 0.82, 0.48)
        if desc and desc ~= "" then
            GameTooltip:AddLine(desc, 0.92, 0.92, 0.92, true)
        end
        GameTooltip:Show()
    end)
    widget:HookScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
end

local function CreateCheckbox(parent, label, x, y, onClick, tooltipDesc)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(22, 22)
    cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    cb:SetHitRectInsets(0, -145, 0, 0)

    local txt = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    txt:SetText(label)
    cb.label = txt

    cb:SetScript("OnClick", function(self)
        onClick(self:GetChecked() and true or false)
    end)
    if tooltipDesc and tooltipDesc ~= "" then
        AttachTooltip(cb, label, tooltipDesc)
    end
    return cb
end

local function CreateFlatButton(parent, text, width, height, onClick)
    local btn = CreateFrame("Button", nil, parent, BACKDROP)
    btn:SetSize(width, height)
    ApplyPanelBackdrop(btn, 0.14, 0.17, 0.22, 0.95, 0.28, 0.34, 0.42, 1)

    local lbl = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("CENTER", 0, 0)
    lbl:SetText(text)
    btn.label = lbl

    btn:SetScript("OnEnter", function(self)
        if not self.isSelected then
            ApplyPanelBackdrop(self, 0.20, 0.25, 0.32, 1, 0.35, 0.78, 0.52, 1)
        end
    end)
    btn:SetScript("OnLeave", function(self)
        if self.isSelected then
            ApplyPanelBackdrop(self, 0.14, 0.34, 0.24, 1, 0.20, 0.82, 0.48, 1)
        else
            ApplyPanelBackdrop(self, 0.14, 0.17, 0.22, 0.95, 0.28, 0.34, 0.42, 1)
        end
    end)
    btn:SetScript("OnClick", onClick)
    return btn
end

local function SetButtonSelected(btn, selected)
    btn.isSelected = selected and true or false
    if btn.isSelected then
        ApplyPanelBackdrop(btn, 0.14, 0.34, 0.24, 1, 0.20, 0.82, 0.48, 1)
        btn.label:SetTextColor(0.85, 1, 0.90)
    else
        ApplyPanelBackdrop(btn, 0.14, 0.17, 0.22, 0.95, 0.28, 0.34, 0.42, 1)
        btn.label:SetTextColor(0.82, 0.85, 0.90)
    end
end

-- =========================================================
-- Minimap-Button (frei um die Minimap ziehbar & ausblendbar)
-- =========================================================
local function GetMinimapShapeSafe()
    if GetMinimapShape then
        local ok, s = pcall(GetMinimapShape)
        if ok and s then return s end
    end
    return "ROUND"
end

local function PositionMinimapButton()
    if not minimapBtn or not Minimap or not NS.db then return end
    local deg = (NS.db.minimap and NS.db.minimap.angle) or 185
    if type(deg) ~= "number" or deg ~= deg then deg = 185 end
    local angle = math.rad(deg)
    local x, y = math.cos(angle), math.sin(angle)
    local mw = Minimap:GetWidth()
    local mh = Minimap:GetHeight()
    if not mw or mw < 50 then mw = 140 end
    if not mh or mh < 50 then mh = 140 end
    local w = mw / 2 + 8
    local h = mh / 2 + 8
    if GetMinimapShapeSafe() == "SQUARE" then
        local m = math.max(math.abs(x), math.abs(y))
        if m > 0 then
            x, y = (x / m) * (w - 2), (y / m) * (h - 2)
        end
    else
        x, y = x * w, y * h
    end
    minimapBtn:ClearAllPoints()
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function NS.UpdateMinimapButton()
    if not minimapBtn or not NS.db then return end
    if NS.db.minimap and NS.db.minimap.hide then
        minimapBtn:Hide()
    else
        PositionMinimapButton()
        minimapBtn:Show()
    end
end

function NS.CreateMinimapButton()
    if minimapBtn or not Minimap then return end

    minimapBtn = CreateFrame("Button", "DinoHelperMinimapButton", Minimap)
    minimapBtn:SetSize(31, 31)
    minimapBtn:SetFrameStrata("MEDIUM")
    minimapBtn:SetFrameLevel(12)
    minimapBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    minimapBtn:RegisterForDrag("LeftButton")
    minimapBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = minimapBtn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetPoint("CENTER", 0, 0)
    bg:SetColorTexture(0, 0, 0, 0.7)

    local icon = minimapBtn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER", 0, 0)
    icon:SetTexture(132158) -- Falken-Icon
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local border = minimapBtn:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    minimapBtn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            cx, cy = cx / scale, cy / scale
            local deg = math.deg(math.atan2(cy - my, cx - mx))
            NS.db.minimap.angle = deg
            PositionMinimapButton()
        end)
    end)

    minimapBtn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    minimapBtn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            NS.db.locked = not NS.db.locked
            NS.RefreshAll()
        else
            if NS.ToggleOptions then NS.ToggleOptions() end
        end
    end)

    minimapBtn:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Dino Helper", 0.2, 0.82, 0.48)
        GameTooltip:AddLine("Linksklick: Einstellungen öffnen", 1, 1, 1)
        GameTooltip:AddLine("Rechtsklick: Fenster sperren / entsperren", 0.8, 0.8, 0.8)
        GameTooltip:AddLine("Ziehen: Button verschieben", 0.65, 0.65, 0.65)
        GameTooltip:Show()
    end)

    minimapBtn:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    NS.UpdateMinimapButton()
end

-- =========================================================
-- Liste der zusätzlichen Buffs
-- =========================================================
local function RefreshTrackedBuffList()
    if not buffListContent or not NS.db then return end

    for _, row in ipairs(buffRowPool) do
        row:Hide()
    end

    local rowHeight = 24
    local list = NS.db.buffs or {}

    for i, item in ipairs(list) do
        local row = buffRowPool[i]
        if not row then
            row = CreateFrame("Frame", nil, buffListContent, BACKDROP)
            row:SetHeight(rowHeight)
            ApplyPanelBackdrop(row, 0.10, 0.12, 0.16, 0.9, 0.18, 0.22, 0.28, 0.8)

            local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
            cb:SetSize(20, 20)
            cb:SetPoint("LEFT", row, "LEFT", 4, 0)
            AttachTooltip(cb, "Aktivieren / Deaktivieren", "Schaltet diesen Effekt vorübergehend ein oder aus, ohne ihn aus der Liste zu löschen.")
            row.cb = cb

            local nameTxt = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            nameTxt:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            nameTxt:SetPoint("RIGHT", row, "RIGHT", -30, 0)
            nameTxt:SetJustifyH("LEFT")
            nameTxt:SetWordWrap(false)
            row.nameTxt = nameTxt

            local delBtn = CreateFlatButton(row, "X", 20, 18, function() end)
            delBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
            delBtn.label:SetTextColor(1, 0.48, 0.45)
            AttachTooltip(delBtn, "Eintrag entfernen", "Entfernt diesen Effekt aus deiner Überwachungsliste.")
            row.delBtn = delBtn

            buffRowPool[i] = row
        end

        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", buffListContent, "TOPLEFT", 0, -((i - 1) * (rowHeight + 2)))
        row:SetPoint("TOPRIGHT", buffListContent, "TOPRIGHT", -2, -((i - 1) * (rowHeight + 2)))
        row:Show()

        row.cb:SetChecked(item.enabled and true or false)
        row.cb:SetScript("OnClick", function(self)
            item.enabled = self:GetChecked() and true or false
            NS.UpdateTracker()
        end)

        local srcTag = NS.SOURCE_LABELS[item.source or "any"] or "Alle"
        row.nameTxt:SetText(string.format("%s  |cff8899aa(%s)|r", item.query or "", srcTag))

        row.delBtn:SetScript("OnClick", function()
            NS.RemoveTrackedBuff(i)
        end)
    end

    if sec2Title then
        local count = #(NS.db.buffs or {})
        sec2Title:SetText(string.format("|cff33d17aÜberwachte Effekte (%d/%d)|r |cff8899aa(alles zusammen: Buffs, Begleiter, Stiche)|r",
            count, NS.MAX_TRACKED_ITEMS or 8))
    end

    buffListContent:SetHeight(math.max(1, #list * (rowHeight + 2)))
end

-- UTF-8-sicher kürzen (Umlaute dürfen nicht zerschnitten werden)
local function ShortenUTF8(s, maxChars)
    if type(s) ~= "string" then return "" end
    local count, cut = 0, nil
    for i = 1, #s do
        local b = s:byte(i)
        if b < 0x80 or b >= 0xC0 then
            count = count + 1
            if count == maxChars then cut = i end
            if count > maxChars then
                return s:sub(1, i - 1) .. "…"
            end
        end
    end
    return s
end

local SOURCE_COLORS = {
    totem  = "|cff73d9ff",
    target = "|cffff9426",
    pet    = "|cff73d9ff",
    player = "|cff73d9ff",
    any    = "|cffdddddd",
}

local function FillQuickButton(btn, name, src)
    local col = SOURCE_COLORS[src] or SOURCE_COLORS.any
    btn.label:SetText(col .. "+ " .. ShortenUTF8(name, 15) .. "|r")
    btn.fullName = name
    btn.srcKey = src
    btn:SetScript("OnClick", function()
        local ok, info = NS.AddTrackedBuff(name, src)
        if not ok and info then NS.Print(info) end
    end)
    btn:Show()
end

function NS.RefreshActiveBuffButtons()
    if not optionsFrame or not optionsFrame:IsShown() or not NS.db then return end

    for _, btn in ipairs(quickAddButtons) do
        btn:Hide()
    end

    local trackedLower = {}
    for _, item in ipairs(NS.db.buffs or {}) do
        if item.query then
            trackedLower[string.lower(item.query)] = true
        end
    end

    local shown = 0

    if quickAddMode == "class" then
        -- Klassen-Liste: feste Vorschläge, egal ob gerade aktiv
        for _, p in ipairs(NS.GetClassPresets()) do
            if not trackedLower[string.lower(p.q)] then
                shown = shown + 1
                if shown <= #quickAddButtons then
                    FillQuickButton(quickAddButtons[shown], p.q, p.src)
                end
            end
        end
        quickAddEmptyText:SetText("Alle Jäger-Vorschläge sind bereits in der Liste.")
    else
        -- Gerade aktive Buffs/Debuffs (Spieler, Begleiter, Ziel)
        local active = NS.ScanQuickAddAuras(selectedSource)
        local seenNames = {}
        for _, aura in ipairs(active) do
            if aura.name and not seenNames[aura.name] and not trackedLower[string.lower(aura.name)] then
                seenNames[aura.name] = true
                shown = shown + 1
                if shown <= #quickAddButtons then
                    FillQuickButton(quickAddButtons[shown], aura.name, aura.source or selectedSource)
                end
            end
        end
        quickAddEmptyText:SetText("Keine weiteren aktiven Buffs/Debuffs gefunden.")
    end

    if shown == 0 then
        quickAddEmptyText:Show()
    else
        quickAddEmptyText:Hide()
    end
end

function NS.RefreshOptions()
    if not optionsFrame or not NS.db then return end
    local db = NS.db

    chkLocked:SetChecked(db.locked)
    chkShowIcons:SetChecked(db.showIcons ~= false)
    chkShowMinimap:SetChecked(not (db.minimap and db.minimap.hide))
    chkWarnAspect:SetChecked(db.warnMissingAspect and true or false)
    chkBreathTimer:SetChecked(db.showBreathTimer ~= false)
    chkCombatAlert:SetChecked(db.showCombatAlert and true or false)

    if btnTestMode then
        SetButtonSelected(btnTestMode, NS.testMode)
        btnTestMode.label:SetText(NS.testMode and "Testmodus: AN" or "Testmodus: Aus")
    end

    fontSizeValueText:SetText(tostring(db.fontSize or 18))
    local alphaPct = math.floor((db.alpha or 1) * 100 + 0.5)
    alphaValueText:SetText(string.format("%d%%", alphaPct))
    if alphaSlider then
        alphaSlider.updating = true
        alphaSlider:SetValue(alphaPct)
        alphaSlider.updating = false
    end

    RefreshTrackedBuffList()
    NS.RefreshActiveBuffButtons()
end

function NS.ToggleOptions()
    if not optionsFrame then
        NS.CreateOptions()
    end
    if optionsFrame:IsShown() then
        optionsFrame:Hide()
    else
        NS.RefreshOptions()
        optionsFrame:Show()
    end
end

function NS.CreateOptions()
    if optionsFrame then return end

    optionsFrame = CreateFrame("Frame", "DinoHelperOptionsFrame", UIParent, BACKDROP)
    optionsFrame:SetSize(392, 620)
    optionsFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    optionsFrame:SetFrameStrata("DIALOG")
    optionsFrame:SetMovable(true)
    optionsFrame:EnableMouse(true)
    optionsFrame:SetClampedToScreen(true)
    optionsFrame:RegisterForDrag("LeftButton")
    optionsFrame:SetScript("OnDragStart", optionsFrame.StartMoving)
    optionsFrame:SetScript("OnDragStop", optionsFrame.StopMovingOrSizing)
    ApplyPanelBackdrop(optionsFrame, 0.07, 0.09, 0.12, 0.96, 0.20, 0.82, 0.48, 0.9)
    optionsFrame:Hide()

    tinsert(UISpecialFrames, "DinoHelperOptionsFrame")

    -- Titelleiste
    local titleBar = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    titleBar:SetHeight(30)
    titleBar:SetPoint("TOPLEFT", optionsFrame, "TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -1, -1)
    ApplyPanelBackdrop(titleBar, 0.05, 0.07, 0.10, 1, 0.16, 0.22, 0.28, 1)

    local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleText:SetPoint("LEFT", titleBar, "LEFT", 10, 0)
    titleText:SetText("|cff33d17aDino Helper|r |cff8899aa– Einstellungen|r")

    local closeBtn = CreateFrame("Button", nil, optionsFrame, "UIPanelCloseButton")
    closeBtn:SetSize(24, 24)
    closeBtn:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -3, -4)
    closeBtn:SetScript("OnClick", function()
        optionsFrame:Hide()
    end)

    -- Bereich 1: Anzeige, Schrift & Farbe
    local sec1 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec1:SetPoint("TOPLEFT", optionsFrame, "TOPLEFT", 12, -40)
    sec1:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -12, -40)
    sec1:SetHeight(182)
    ApplyPanelBackdrop(sec1, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    local sec1Title = sec1:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec1Title:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -8)
    sec1Title:SetText("|cff33d17aAnzeige & Schrift|r")

    chkLocked = CreateCheckbox(sec1, "Fenster sperren (Lock)", 8, -26, function(val)
        NS.db.locked = val
        NS.UpdateTracker()
    end, "Sperrt das Tracker-Fenster gegen versehentliches Verschieben. Ist nichts aktiv, bleibt es komplett unsichtbar. Entsperrt kannst du es frei mit der Maus ziehen.")
    chkShowIcons = CreateCheckbox(sec1, "Icons anzeigen", 190, -26, function(val)
        NS.db.showIcons = val
        NS.UpdateTracker()
    end, "Zeigt das passende Zauber-Icon links neben jedem aktiven Effekt an.")
    chkShowMinimap = CreateCheckbox(sec1, "Minimap-Button anzeigen", 8, -50, function(val)
        NS.db.minimap.hide = not val
        NS.UpdateMinimapButton()
    end, "Blendet den Falken-Button an der Minimap ein oder aus. Das Menü bleibt jederzeit über /dh erreichbar.")
    chkWarnAspect = CreateCheckbox(sec1, "Warnung: Aspekt fehlt", 190, -50, function(val)
        NS.db.warnMissingAspect = val
        NS.UpdateAspectWarning()
    end, "Zeigt eine rote Warnung 'Kein Aspekt aktiv!' mittig über deinem Charakter an, solange kein Aspekt aktiv ist (ausgeblendet bei Tod, Reittier oder Flug).")
    chkBreathTimer = CreateCheckbox(sec1, "Atem-Timer (Unterwasser)", 8, -74, function(val)
        NS.db.showBreathTimer = val
        if val and NS.SyncBreathTimer then
            NS.SyncBreathTimer()
        elseif NS.UpdateBreathTimer then
            NS.UpdateBreathTimer()
        end
    end, "Zeigt beim Tauchen automatisch die verbleibende Atemzeit in dicker Schrift rechts neben Blizzards Atem-Leiste an (ab 15 orange, ab 5 rot).")
    chkCombatAlert = CreateCheckbox(sec1, "Meldung: Kampf", 190, -74, function(val)
        NS.db.showCombatAlert = val
        if NS.UpdateCombatAlert then
            NS.UpdateCombatAlert()
        end
    end, "Zeigt während des Kampfes 'Kampf' in Rot leicht pulsierend direkt über deinem Charakterfenster an und blendet es bei Kampfende sofort wieder aus.")

    -- Schriftgröße
    local fontLabel = sec1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fontLabel:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -104)
    fontLabel:SetText("Schriftgröße:")

    local btnFontMinus = CreateFlatButton(sec1, "-", 22, 18, function()
        NS.db.fontSize = math.max(10, (NS.db.fontSize or 18) - 1)
        NS.RefreshAll()
    end)
    btnFontMinus:SetPoint("LEFT", fontLabel, "RIGHT", 6, 0)
    AttachTooltip(btnFontMinus, "Schriftgröße verringern", "Verkleinert die Schrift der überwachten Effekte (10 bis 36).")

    fontSizeValueText = sec1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fontSizeValueText:SetPoint("LEFT", btnFontMinus, "RIGHT", 4, 0)
    fontSizeValueText:SetWidth(28)
    fontSizeValueText:SetJustifyH("CENTER")

    local btnFontPlus = CreateFlatButton(sec1, "+", 22, 18, function()
        NS.db.fontSize = math.min(36, (NS.db.fontSize or 18) + 1)
        NS.RefreshAll()
    end)
    btnFontPlus:SetPoint("LEFT", fontSizeValueText, "RIGHT", 4, 0)
    AttachTooltip(btnFontPlus, "Schriftgröße vergrößern", "Vergrößert die Schrift der überwachten Effekte (10 bis 36).")

    -- Intensität / Transparenz Slider (10% - 100%)
    local alphaLabel = sec1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    alphaLabel:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -130)
    alphaLabel:SetText("Intensität:")

    alphaSlider = CreateFrame("Slider", nil, sec1, BACKDROP)
    alphaSlider:SetSize(205, 14)
    alphaSlider:SetPoint("LEFT", alphaLabel, "RIGHT", 18, 0)
    alphaSlider:SetOrientation("HORIZONTAL")
    alphaSlider:SetMinMaxValues(10, 100)
    alphaSlider:SetValueStep(5)
    if alphaSlider.SetObeyStepOnDrag then
        alphaSlider:SetObeyStepOnDrag(true)
    end
    ApplyPanelBackdrop(alphaSlider, 0.05, 0.07, 0.10, 1, 0.22, 0.28, 0.34, 1)

    local thumb = alphaSlider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(12, 18)
    thumb:SetColorTexture(0.20, 0.82, 0.48, 1)
    alphaSlider:SetThumbTexture(thumb)

    alphaValueText = sec1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    alphaValueText:SetPoint("LEFT", alphaSlider, "RIGHT", 8, 0)
    alphaValueText:SetWidth(38)
    alphaValueText:SetJustifyH("LEFT")

    alphaSlider:SetScript("OnValueChanged", function(self, value)
        if self.updating or not NS.db then return end
        local pct = math.floor(value + 0.5)
        NS.db.alpha = math.max(0.1, math.min(1.0, pct / 100))
        alphaValueText:SetText(string.format("%d%%", pct))
        NS.UpdateTracker()
    end)
    AttachTooltip(alphaSlider, "Intensität / Transparenz", "Stellt die Deckkraft des Tracker-Fensters von 10% bis 100% ein.")

    -- Testmodus & Position zurücksetzen
    btnTestMode = CreateFlatButton(sec1, "Testmodus: Aus", 122, 18, function()
        NS.testMode = not NS.testMode
        NS.RefreshAll()
    end)
    btnTestMode:SetPoint("BOTTOMLEFT", sec1, "BOTTOMLEFT", 10, 8)
    AttachTooltip(btnTestMode, "Testmodus", "Zeigt eine Vorschau deiner überwachten Effekte sowie aktiver Warnungen sofort an – auch wenn das Fenster gesperrt und gerade nichts aktiv ist.")

    local btnResetPos = CreateFlatButton(sec1, "Position zurücksetzen", 142, 18, function()
        NS.ResetPosition()
    end)
    btnResetPos:SetPoint("BOTTOMRIGHT", sec1, "BOTTOMRIGHT", -10, 8)
    AttachTooltip(btnResetPos, "Position zurücksetzen", "Setzt das Tracker-Fenster auf die Standardposition neben deinem Charakter zurück.")

    -- Bereich 2: Zusätzliche Buffs & Debuffs (Spieler, Begleiter, Gegner/Fallen)
    local sec2 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec2:SetPoint("TOPLEFT", sec1, "BOTTOMLEFT", 0, -10)
    sec2:SetPoint("TOPRIGHT", sec1, "BOTTOMRIGHT", 0, -10)
    sec2:SetHeight(188)
    ApplyPanelBackdrop(sec2, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    sec2Title = sec2:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec2Title:SetPoint("TOPLEFT", sec2, "TOPLEFT", 10, -8)
    sec2Title:SetText("|cff33d17aÜberwachte Effekte (0/8)|r |cff8899aa(alles zusammen: Buffs, Begleiter, Stiche)|r")

    -- Quellen-Auswahl: Alle / Spieler / Begleiter / Gegner
    local srcOrder = {
        { key = "any",    label = "Alle",      w = 64, title = "Quelle: Alle",      desc = "Sucht den Effekt auf Spieler, Begleiter, Beschwörungen und dem aktuellen Ziel." },
        { key = "player", label = "Spieler",   w = 78, title = "Quelle: Spieler",   desc = "Überwacht eigene Buffs oder Debuffs auf dir selbst (z. B. Schnellfeuer, Abschreckung) in Hellblau." },
        { key = "pet",    label = "Begleiter", w = 88, title = "Quelle: Begleiter", desc = "Überwacht Effekte auf deinem Begleiter (z. B. Tier heilen, Zorn des Wildtiers) in Hellblau." },
        { key = "target", label = "Gegner",    w = 78, title = "Quelle: Gegner",    desc = "Überwacht eigene Stiche/Debuffs am aktuell anvisierten Ziel (z. B. Schlangenbiss) in Orange." },
    }
    wipe(sourceButtons)
    local sx = 10
    for _, s in ipairs(srcOrder) do
        local sb = CreateFlatButton(sec2, s.label, s.w, 18, function()
            selectedSource = s.key
            for k, b in pairs(sourceButtons) do
                SetButtonSelected(b, k == selectedSource)
            end
            NS.RefreshActiveBuffButtons()
        end)
        sb:SetPoint("TOPLEFT", sec2, "TOPLEFT", sx, -26)
        AttachTooltip(sb, s.title, s.desc)
        sourceButtons[s.key] = sb
        SetButtonSelected(sb, s.key == selectedSource)
        sx = sx + s.w + 6
    end

    addInput = CreateFrame("EditBox", "DinoHelperAddBuffInput", sec2, "InputBoxTemplate")
    addInput:SetSize(244, 22)
    addInput:SetPoint("TOPLEFT", sec2, "TOPLEFT", 14, -50)
    addInput:SetAutoFocus(false)
    AttachTooltip(addInput, "Effekt eingeben", "Gib einen Buff-/Debuff-Namen (oder ein Teilwort / eine Zauber-ID) ein und drücke Enter oder klicke auf 'Hinzufügen'.")
    addInput:SetScript("OnEnterPressed", function(self)
        local ok, info = NS.AddTrackedBuff(self:GetText(), selectedSource)
        if ok then
            self:SetText("")
        else
            NS.Print(info)
        end
        self:ClearFocus()
    end)
    addInput:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    local btnAdd = CreateFlatButton(sec2, "Hinzufügen", 92, 22, function()
        local ok, info = NS.AddTrackedBuff(addInput:GetText(), selectedSource)
        if ok then
            addInput:SetText("")
        else
            NS.Print(info)
        end
        addInput:ClearFocus()
    end)
    btnAdd:SetPoint("LEFT", addInput, "RIGHT", 8, 0)
    AttachTooltip(btnAdd, "Effekt hinzufügen", "Fügt den eingegebenen Namen oder die Zauber-ID mit der gewählten Quelle oben zur Liste hinzu (max. 8 Einträge).")

    local scrollFrame = CreateFrame("ScrollFrame", "DinoHelperBuffScrollFrame", sec2, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", sec2, "TOPLEFT", 10, -78)
    scrollFrame:SetPoint("BOTTOMRIGHT", sec2, "BOTTOMRIGHT", -28, 8)

    buffListContent = CreateFrame("Frame", nil, scrollFrame)
    buffListContent:SetWidth(326)
    buffListContent:SetHeight(1)
    scrollFrame:SetScrollChild(buffListContent)

    -- Bereich 3: Aktive Buffs/Debuffs (1-Klick übernehmen)
    local sec3 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec3:SetPoint("TOPLEFT", sec2, "BOTTOMLEFT", 0, -10)
    sec3:SetPoint("TOPRIGHT", sec2, "BOTTOMRIGHT", 0, -10)
    sec3:SetHeight(156)
    ApplyPanelBackdrop(sec3, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    local sec3Title = sec3:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec3Title:SetPoint("TOPLEFT", sec3, "TOPLEFT", 10, -8)
    sec3Title:SetText("|cff33d17aVorschläge (1-Klick)|r")

    -- Reiter: Klassen-Liste / Gerade aktiv
    local function SetQuickMode(mode)
        quickAddMode = mode
        for k, b in pairs(quickModeButtons) do
            SetButtonSelected(b, k == quickAddMode)
        end
        NS.RefreshActiveBuffButtons()
    end

    local btnModeActive = CreateFlatButton(sec3, "Gerade aktiv", 86, 18, function() SetQuickMode("active") end)
    btnModeActive:SetPoint("TOPRIGHT", sec3, "TOPRIGHT", -8, -5)
    AttachTooltip(btnModeActive, "Gerade aktiv", "Zeigt alle aktuell aktiven Buffs und Debuffs (passend zur gewählten Quelle oben) zum schnellen Übernehmen.")
    local btnModeClass = CreateFlatButton(sec3, "Jäger-Liste", 86, 18, function() SetQuickMode("class") end)
    btnModeClass:SetPoint("RIGHT", btnModeActive, "LEFT", -4, 0)
    AttachTooltip(btnModeClass, "Jäger-Liste", "Zeigt typische Jäger-Fähigkeiten (Falken, Buffs, Begleiter, Stiche) zum Hinzufügen per 1-Klick.")
    quickModeButtons.class = btnModeClass
    quickModeButtons.active = btnModeActive
    SetButtonSelected(btnModeClass, true)
    SetButtonSelected(btnModeActive, false)

    local legend = sec3:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    legend:SetPoint("BOTTOMLEFT", sec3, "BOTTOMLEFT", 10, 6)
    legend:SetText("|cff73d9ffHellblau|r = Eigene / Begleiter / Falken   •   |cffff9426Orange|r = Stiche am Ziel")

    quickAddEmptyText = sec3:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    quickAddEmptyText:SetPoint("CENTER", sec3, "CENTER", 0, 0)
    quickAddEmptyText:SetText("")

    for i = 1, 15 do
        local col = (i - 1) % 3
        local row = math.floor((i - 1) / 3)
        local qb = CreateFlatButton(sec3, "", 115, 19, function() end)
        qb:SetPoint("TOPLEFT", sec3, "TOPLEFT", 10 + col * 119, -28 - row * 21)
        qb:HookScript("OnEnter", function(self)
            if not GameTooltip or not self.fullName then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(self.fullName, 1, 1, 1)
            GameTooltip:AddLine("Quelle: " .. (NS.SOURCE_LABELS[self.srcKey or "any"] or "Alle"), 0.7, 0.7, 0.7)
            GameTooltip:AddLine("Klicken zum Hinzufügen", 0.2, 0.82, 0.48)
            GameTooltip:Show()
        end)
        qb:HookScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        qb:Hide()
        quickAddButtons[i] = qb
    end

    -- Fußzeile
    local footerHint = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    footerHint:SetPoint("BOTTOM", optionsFrame, "BOTTOM", 0, 12)
    footerHint:SetText("Chat: /dh (Menü)  •  /dh lock (Sperren)  •  /dh test (Testmodus)")
end
