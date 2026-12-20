local _, NS = ...

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil

local optionsFrame
local minimapBtn
local chkLocked, chkShowIcons, chkShowOutlines, chkShowMinimap, chkWarnAspect, chkBreathTimer, chkCombatAlert
local btnTestMode
local fontSizeValueText, alphaValueText, alphaSlider
local sec2Title
local buffListContent
local buffRowPool = {}
local presetListContent
local specFilterButtons = {}
local selectedSpecFilter = "all"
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

    minimapBtn = CreateFrame("Button", "DinoJaegerHelperMinimapButton", Minimap)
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
            if not mx or not my or not cx or not cy or not scale or scale == 0 then return end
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
        GameTooltip:AddLine("Dino Jaeger Helper", 0.2, 0.82, 0.48)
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

        local p = NS.FindHunterPreset and NS.FindHunterPreset(item.query)
        if p and p.isCC then
            row.nameTxt:SetText(string.format("%s  |cffffe038(Außer Gefecht)|r", item.query or ""))
        else
            local srcTag = NS.SOURCE_LABELS[item.source or "any"] or "Alle"
            row.nameTxt:SetText(string.format("%s  |cff8899aa(%s)|r", item.query or "", srcTag))
        end

        row.delBtn:SetScript("OnClick", function()
            NS.RemoveTrackedBuff(i)
        end)
    end

    if sec2Title then
        local count = #(NS.db.buffs or {})
        sec2Title:SetText(string.format("|cff33d17aÜberwachte Effekte (%d/%d)|r |cff8899aa(Buffs, Begleiter, Ziel)|r",
            count, NS.MAX_TRACKED_ITEMS or 10))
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
    cc     = "|cffffe038",
    pet    = "|cff73d9ff",
    player = "|cff73d9ff",
    any    = "|cffdddddd",
}

local function GetOrCreateQuickAddButton(index)
    if quickAddButtons[index] then return quickAddButtons[index] end
    local col = (index - 1) % 3
    local row = math.floor((index - 1) / 3)
    local qb = CreateFlatButton(presetListContent, "", 113, 20, function() end)
    qb:SetPoint("TOPLEFT", presetListContent, "TOPLEFT", col * 117, -(row * 22))
    qb:HookScript("OnEnter", function(self)
        if not GameTooltip or not self.fullName then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(self.fullName, 1, 1, 1)
        local specLabel = (NS.SPEC_LABELS and NS.SPEC_LABELS[self.specKey or "basis"]) or "Basis"
        local srcLabel = (NS.SOURCE_LABELS and NS.SOURCE_LABELS[self.srcKey or "any"]) or "Alle"
        if self.isCC then
            GameTooltip:AddLine("Specc: " .. specLabel .. "  •  Quelle: Gegner (Außer Gefecht)", 1.0, 0.88, 0.22)
        else
            GameTooltip:AddLine("Specc: " .. specLabel .. "  •  Quelle: " .. srcLabel, 0.7, 0.82, 0.9)
        end
        if self.presetDesc and self.presetDesc ~= "" then
            GameTooltip:AddLine(self.presetDesc, 0.92, 0.92, 0.92, true)
        end
        GameTooltip:AddLine("Klicken zum Hinzufügen", 0.2, 0.82, 0.48)
        GameTooltip:Show()
    end)
    qb:HookScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    qb:Hide()
    quickAddButtons[index] = qb
    return qb
end

local function FillQuickButton(btn, preset)
    local col = preset.isCC and SOURCE_COLORS.cc or (SOURCE_COLORS[preset.src] or SOURCE_COLORS.any)
    btn.label:SetText(col .. "+ " .. ShortenUTF8(preset.q, 14) .. "|r")
    btn.fullName = preset.q
    btn.srcKey = preset.src
    btn.specKey = preset.spec
    btn.isCC = preset.isCC and true or false
    btn.presetDesc = preset.desc
    btn:SetScript("OnClick", function()
        local ok, info = NS.AddTrackedBuff(preset.q, preset.src)
        if not ok and info then NS.Print(info) end
    end)
    btn:Show()
end

function NS.SetPresetSpecFilter(specKey)
    selectedSpecFilter = specKey or "all"
    for _, fBtn in ipairs(specFilterButtons) do
        SetButtonSelected(fBtn, fBtn.specKey == selectedSpecFilter)
    end
    NS.RefreshActiveBuffButtons()
end

function NS.RefreshActiveBuffButtons()
    if not optionsFrame or not optionsFrame:IsShown() or not NS.db or not presetListContent then return end

    for _, fBtn in ipairs(specFilterButtons) do
        SetButtonSelected(fBtn, fBtn.specKey == selectedSpecFilter)
    end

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
    for _, p in ipairs(NS.GetClassPresets()) do
        local matchesSpec = (selectedSpecFilter == "all") or (p.spec == selectedSpecFilter)
        if matchesSpec and not trackedLower[string.lower(p.q)] then
            shown = shown + 1
            local qb = GetOrCreateQuickAddButton(shown)
            FillQuickButton(qb, p)
        end
    end

    local rows = math.max(1, math.ceil(shown / 3))
    presetListContent:SetHeight(rows * 22)

    if shown == 0 then
        if selectedSpecFilter == "all" then
            quickAddEmptyText:SetText("Alle Einträge aus der Jäger-Liste sind bereits aktiv.")
        else
            quickAddEmptyText:SetText("Alle Einträge dieses Speccs sind bereits aktiv.")
        end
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
    chkShowOutlines:SetChecked(db.showOutlines ~= false)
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
        optionsFrame:Show()
        NS.RefreshOptions()
    end
end

function NS.CreateOptions()
    if optionsFrame then return end

    optionsFrame = CreateFrame("Frame", "DinoJaegerHelperOptionsFrame", UIParent, BACKDROP)
    optionsFrame:SetSize(412, 656)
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

    tinsert(UISpecialFrames, "DinoJaegerHelperOptionsFrame")

    -- Titelleiste
    local titleBar = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    titleBar:SetHeight(30)
    titleBar:SetPoint("TOPLEFT", optionsFrame, "TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -1, -1)
    ApplyPanelBackdrop(titleBar, 0.05, 0.07, 0.10, 1, 0.16, 0.22, 0.28, 1)

    local titleText = titleBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleText:SetPoint("LEFT", titleBar, "LEFT", 10, 0)
    titleText:SetText("|cff33d17aDino Jaeger Helper|r |cff8899aa– Einstellungen|r")

    local closeBtn = CreateFrame("Button", nil, optionsFrame, "UIPanelCloseButton")
    closeBtn:SetSize(24, 24)
    closeBtn:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -3, -4)
    closeBtn:SetScript("OnClick", function()
        optionsFrame:Hide()
    end)

    -- Bereich 1: Anzeige, Schrift & Farbe
    local sec1 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec1:SetPoint("TOPLEFT", optionsFrame, "TOPLEFT", 12, -38)
    sec1:SetPoint("TOPRIGHT", optionsFrame, "TOPRIGHT", -12, -38)
    sec1:SetHeight(158)
    ApplyPanelBackdrop(sec1, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    local sec1Title = sec1:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec1Title:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -8)
    sec1Title:SetText("|cff33d17aAnzeige & Schrift|r")

    chkLocked = CreateCheckbox(sec1, "Fenster sperren (Lock)", 8, -26, function(val)
        NS.db.locked = val
        NS.UpdateTracker()
    end, "Sperrt das Tracker-Fenster gegen versehentliches Verschieben. Ist nichts aktiv, bleibt es komplett unsichtbar. Entsperrt kannst du es frei mit der Maus ziehen.")
    chkShowIcons = CreateCheckbox(sec1, "Icons anzeigen", 196, -26, function(val)
        NS.db.showIcons = val
        NS.UpdateTracker()
    end, "Zeigt das passende Zauber-Icon links neben jedem aktiven Effekt an.")
    chkShowMinimap = CreateCheckbox(sec1, "Minimap-Button anzeigen", 8, -49, function(val)
        NS.db.minimap.hide = not val
        NS.UpdateMinimapButton()
    end, "Blendet den Falken-Button an der Minimap ein oder aus. Das Menü bleibt jederzeit über /djh erreichbar.")
    chkShowOutlines = CreateCheckbox(sec1, "Dunkler Rahmen", 196, -49, function(val)
        NS.db.showOutlines = val
        NS.UpdateTracker()
        if NS.UpdateBreathTimer then
            NS.UpdateBreathTimer()
        end
    end, "Zeigt einen kräftigen dunklen Rahmen um Buchstaben, Countdown-Zahlen, Zauber-Icons sowie Warnungen ('Kein Aspekt aktiv!', 'Kampf') an – oder blendet ihn für alle gemeinsam aus.")

    -- Schriftgröße
    local fontLabel = sec1:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fontLabel:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -78)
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
    alphaLabel:SetPoint("TOPLEFT", sec1, "TOPLEFT", 10, -103)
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

    -- Bereich 2: Optionale Warnungen & Anzeigen (alle 3 optionalen Extras zusammen)
    local secExtras = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    secExtras:SetPoint("TOPLEFT", sec1, "BOTTOMLEFT", 0, -8)
    secExtras:SetPoint("TOPRIGHT", sec1, "BOTTOMRIGHT", 0, -8)
    secExtras:SetHeight(78)
    ApplyPanelBackdrop(secExtras, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    local secExtrasTitle = secExtras:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    secExtrasTitle:SetPoint("TOPLEFT", secExtras, "TOPLEFT", 10, -8)
    secExtrasTitle:SetText("|cff33d17aOptionale Warnungen & Anzeigen|r")

    chkWarnAspect = CreateCheckbox(secExtras, "Warnung: Aspekt fehlt", 8, -26, function(val)
        NS.db.warnMissingAspect = val
        NS.UpdateAspectWarning()
    end, "Zeigt eine rote Warnung 'Kein Aspekt aktiv!' mittig über deinem Charakter an, solange kein Aspekt aktiv ist (ausgeblendet bei Tod, Reittier oder Flug).")
    chkCombatAlert = CreateCheckbox(secExtras, "Meldung: Kampf", 196, -26, function(val)
        NS.db.showCombatAlert = val
        if NS.UpdateCombatAlert then
            NS.UpdateCombatAlert()
        end
    end, "Zeigt während des Kampfes 'Kampf' in Rot leicht pulsierend direkt über deinem Charakterfenster an und blendet es bei Kampfende sofort wieder aus.")
    chkBreathTimer = CreateCheckbox(secExtras, "Atem-Timer (Unterwasser)", 8, -49, function(val)
        NS.db.showBreathTimer = val
        if val and NS.SyncBreathTimer then
            NS.SyncBreathTimer()
        elseif NS.UpdateBreathTimer then
            NS.UpdateBreathTimer()
        end
    end, "Zeigt beim Tauchen automatisch die verbleibende Atemzeit in dicker Schrift rechts neben Blizzards Atem-Leiste an (ab 15 orange, ab 5 rot).")

    -- Bereich 3: Überwachte Effekte (nur aus Jäger-Liste, max. 10)
    local sec2 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec2:SetPoint("TOPLEFT", secExtras, "BOTTOMLEFT", 0, -8)
    sec2:SetPoint("TOPRIGHT", secExtras, "BOTTOMRIGHT", 0, -8)
    sec2:SetHeight(146)
    ApplyPanelBackdrop(sec2, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    sec2Title = sec2:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec2Title:SetPoint("TOPLEFT", sec2, "TOPLEFT", 10, -8)
    sec2Title:SetText("|cff33d17aÜberwachte Effekte (0/10)|r |cff8899aa(Buffs, Begleiter, Ziel)|r")

    local scrollFrame = CreateFrame("ScrollFrame", "DinoJaegerHelperBuffScrollFrame", sec2, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", sec2, "TOPLEFT", 10, -26)
    scrollFrame:SetPoint("BOTTOMRIGHT", sec2, "BOTTOMRIGHT", -28, 8)

    buffListContent = CreateFrame("Frame", nil, scrollFrame)
    buffListContent:SetWidth(346)
    buffListContent:SetHeight(1)
    scrollFrame:SetScrollChild(buffListContent)

    -- Bereich 4: Jäger-Liste (1-Klick hinzufügen, alle Speccs, scrollbar)
    local sec3 = CreateFrame("Frame", nil, optionsFrame, BACKDROP)
    sec3:SetPoint("TOPLEFT", sec2, "BOTTOMLEFT", 0, -8)
    sec3:SetPoint("TOPRIGHT", sec2, "BOTTOMRIGHT", 0, -8)
    sec3:SetHeight(184)
    ApplyPanelBackdrop(sec3, 0.09, 0.11, 0.15, 0.9, 0.18, 0.22, 0.28, 0.9)

    local sec3Title = sec3:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sec3Title:SetPoint("TOPLEFT", sec3, "TOPLEFT", 10, -8)
    sec3Title:SetText("|cff33d17aJäger-Liste (1-Klick)|r |cff8899aa(Alle Speccs – zuverlässig trackbar)|r")

    local filterDefs = {
        { key = "all",   label = "Alle",       w = 52, tip = "Zeigt zuverlässig trackbare Fähigkeiten aller Jäger-Spezialisierungen." },
        { key = "basis", label = "Basis",      w = 60, tip = "Grundfähigkeiten, Begleiter-Buffs, Stiche und Eiskältefalle für alle Speccs." },
        { key = "bm",    label = "Tierherr.",  w = 82, tip = "Tierherrschafts-Fähigkeiten wie Falke beschwören, Tödliche Aspekte, Raserei und Einschüchterung." },
        { key = "mm",    label = "Treffsich.", w = 82, tip = "Treffsicherheits-Fähigkeiten wie Heckenschützenschuss, Schneller Tod, Rasche Erholung und Streuschuss." },
        { key = "sv",    label = "Überleben",  w = 80, tip = "Überlebens-Fähigkeiten wie Abschreckung, Streichertritt, Beute aufspüren, Aufschlitzende Schläge und Einfangen." },
    }
    local filterX = 10
    for _, fd in ipairs(filterDefs) do
        local fBtn = CreateFlatButton(sec3, fd.label, fd.w, 18, function()
            NS.SetPresetSpecFilter(fd.key)
        end)
        fBtn:SetPoint("TOPLEFT", sec3, "TOPLEFT", filterX, -26)
        fBtn.specKey = fd.key
        SetButtonSelected(fBtn, fd.key == selectedSpecFilter)
        AttachTooltip(fBtn, "Filter: " .. ((NS.SPEC_LABELS and NS.SPEC_LABELS[fd.key]) or fd.label), fd.tip)
        specFilterButtons[#specFilterButtons + 1] = fBtn
        filterX = filterX + fd.w + 3
    end

    local presetScrollFrame = CreateFrame("ScrollFrame", "DinoJaegerHelperPresetScrollFrame", sec3, "UIPanelScrollFrameTemplate")
    presetScrollFrame:SetPoint("TOPLEFT", sec3, "TOPLEFT", 10, -48)
    presetScrollFrame:SetPoint("BOTTOMRIGHT", sec3, "BOTTOMRIGHT", -28, 24)

    presetListContent = CreateFrame("Frame", nil, presetScrollFrame)
    presetListContent:SetWidth(350)
    presetListContent:SetHeight(1)
    presetScrollFrame:SetScrollChild(presetListContent)

    local legend = sec3:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    legend:SetPoint("BOTTOMLEFT", sec3, "BOTTOMLEFT", 10, 7)
    legend:SetText("|cff73d9ffHellblau|r = Eigene/Pet  •  |cffff9426Orange|r = Ziel  •  |cffffe038Gelb|r = Außer Gefecht")

    quickAddEmptyText = sec3:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    quickAddEmptyText:SetPoint("CENTER", presetScrollFrame, "CENTER", 0, 0)
    quickAddEmptyText:SetText("")

    -- Fußzeile
    local footerHint = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    footerHint:SetPoint("BOTTOM", optionsFrame, "BOTTOM", 0, 10)
    footerHint:SetText("Chat: /djh (Menü)  •  /djh lock (Sperren)  •  /djh test (Testmodus)")
end
