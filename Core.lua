local ADDON_NAME, NS = ...

NS.ADDON_NAME = ADDON_NAME
NS.VERSION = "1.7.7"

NS.DB_VERSION = 4
NS.MAX_TRACKED_ITEMS = 10
NS.testMode = false
NS.inCombat = false

function NS.IsPlayerInCombat()
    return (NS.inCombat and true or false)
        or (NS.SafeBool and NS.SafeBool(InCombatLockdown))
        or (NS.SafeBool and NS.SafeBool(UnitAffectingCombat, "player"))
end

-- Quellen-Kategorien für zusätzliche Buffs/Debuffs
NS.SOURCE_LABELS = {
    any    = "Alle",
    totem  = "Beschwörung",
    player = "Spieler",
    pet    = "Begleiter",
    target = "Gegner",
}

-- Spezialisierungs-Kategorien für die kuratierte Jäger-Liste
NS.SPEC_LABELS = {
    all   = "Alle",
    basis = "Basis / Alle Speccs",
    bm    = "Tierherrschaft",
    mm    = "Treffsicherheit",
    sv    = "Überleben",
}

-- Jäger-Vorschläge über alle Speccs (deutsche Namen + Aliase für Procs/Auren).
-- src: "totem" = Beschwörung/Totem, "player" = eigener Buff, "pet" = Begleiter, "target" = Ziel-Debuff
NS.HUNTER_PRESETS = {
    -- Tierherrschaft (Beast Mastery)
    { q = "Falke beschwören",        src = "totem",  dur = 18,  icon = 132158, spec = "bm",    desc = "Beschworene Falken (max. 2 gleichzeitig, 18 Sek.)" },
    { q = "Tödliche Aspekte",        src = "player", dur = 12,  icon = 132152, spec = "bm",    aliases = { "Schnellschüsse", "Schnelle Schläge", "Quick Shots", "Quick Strikes" }, noCastFallback = true, desc = "+30% Angriffstempo-Proc durch Aspekt des Falken / Wildtiers (12 Sek.)" },
    { q = "Zorn des Wildtiers",      src = "pet",    dur = 18,  icon = 132127, spec = "bm",    desc = "Begleiter-Enrage mit erhöhtem Schaden (18 Sek.)" },
    { q = "Raserei",                 src = "pet",    dur = 8,   icon = 132183, spec = "bm",    aliases = { "Frenzy" }, noCastFallback = true, desc = "+30% Begleiter-Angriffstempo nach kritischem Treffer (8 Sek.)" },
    { q = "Einschüchterung",         src = "target", dur = 3,   icon = 132111, spec = "bm",    isCC = true, noCastFallback = true, desc = "Betäubung am aktuellen Ziel durch deinen Begleiter (3 Sek., außer Gefecht)" },

    -- Treffsicherheit (Marksmanship)
    { q = "Heckenschützenschuss",    src = "player", dur = 10,  icon = 132222, spec = "mm",    aliases = { "Heckenschütze", "Sniper Shot" }, desc = "+10m Reichweite für deine nächsten 3 Schüsse (10 Sek.)" },
    { q = "Schneller Tod",           src = "player", dur = 20,  icon = 132205, spec = "mm",    aliases = { "Rapid Killing" }, noCastFallback = true, desc = "+20% Schaden für die nächste Schussfähigkeit nach einem Kill (20 Sek.)" },
    { q = "Rasche Erholung",         src = "player", dur = 15,  icon = 132206, spec = "mm",    aliases = { "Schnelle Erholung", "Rapid Recuperation" }, noCastFallback = true, desc = "Manaregeneration läuft nach Schlangenbiss während des Wirkens weiter (15 Sek.)" },
    { q = "Streuschuss",             src = "target", dur = 4,   icon = 132153, spec = "mm",    isCC = true, desc = "Orientierungslosigkeit am aktuellen Ziel (4 Sek., außer Gefecht)" },

    -- Überleben (Survival)
    { q = "Abschreckung",            src = "player", dur = 10,  icon = 132369, spec = "sv",    desc = "+25% Ausweichen- und Parierchance (10 Sek.)" },
    { q = "Streichertritt",          src = "player", dur = 3,   icon = 132294, spec = "sv",    aliases = { "Strider Kick" }, desc = "+30% Bewegungstempo nach Streichertritt (3 Sek.)" },
    { q = "Beute aufspüren",         src = "player", dur = 10,  icon = 132163, spec = "sv",    aliases = { "Beute entblößen", "Expose Prey" }, noCastFallback = true, desc = "Proc-Fenster für Mungobiss gegen Ziele mit Mal des Jägers (10 Sek.)" },
    { q = "Aufschlitzende Schläge",  src = "target", dur = 21,  icon = 132155, spec = "sv",    aliases = { "Aufschlitzen", "Lacerating Strikes" }, noCastFallback = true, desc = "Blutungseffekt durch Mungobiss am aktuellen Ziel (21 Sek.)" },
    { q = "Gegenangriff",            src = "target", dur = 5,   icon = 132336, spec = "sv",    isCC = true, desc = "Bewegungsunfähigkeit am aktuellen Ziel nach Parieren (5 Sek., außer Gefecht)" },
    { q = "Einfangen",               src = "target", dur = 5,   icon = 136100, spec = "sv",    isCC = true, aliases = { "Entrapment" }, noCastFallback = true, allowUnknownSource = true, desc = "Hält das aktuelle Ziel durch Fallen bewegungsunfähig fest (5 Sek., außer Gefecht)" },
    { q = "Stich des Flügeldrachen", src = "target", dur = 12,  icon = 135125, spec = "sv",    isCC = true, desc = "Schlaf- bzw. DoT-Stich am aktuellen Ziel (12 Sek., außer Gefecht)" },

    -- Basis / Alle Speccs (Spieler, Begleiter & Ziel-Debuffs)
    { q = "Schnellfeuer",            src = "player", dur = 15,  icon = 132208, spec = "basis", desc = "+40% Distanzangriffstempo (15 Sek.)" },
    { q = "Wutgeheul",               src = "player", dur = 10,  icon = 132242, spec = "basis", aliases = { "Furious Howl" }, noCastFallback = true, desc = "Angriffskraft-Buff deines Wolf-Begleiters für den nächsten Angriff (10 Sek.)" },
    { q = "Tier heilen",             src = "pet",    dur = 15,  icon = 132179, spec = "basis", desc = "Heilung über Zeit auf deinem Begleiter (15 Sek.)" },
    { q = "Spurt",                   src = "pet",    dur = 15,  icon = 132120, spec = "basis", aliases = { "Sturzflug", "Dash", "Dive" }, noCastFallback = true, desc = "Tempo-Buff deines Begleiters – erkennt Spurt und Sturzflug (15 Sek.)" },
    { q = "Panzerschild",            src = "pet",    dur = 12,  icon = 132199, spec = "basis", aliases = { "Shell Shield" }, noCastFallback = true, desc = "50% Schadensreduktion deines Schildkröten-Begleiters (12 Sek.)" },
    { q = "Mal des Jägers",          src = "target", dur = 120, icon = 132212, spec = "basis", desc = "Distanzangriffskraft-Markierung am aktuellen Ziel (2 Min.)" },
    { q = "Schlangenbiss",           src = "target", dur = 15,  icon = 132204, spec = "basis", aliases = { "Schlangengift" }, desc = "Natur-Schaden über Zeit am aktuellen Ziel (15 Sek.)" },
    { q = "Vipernbiss",              src = "target", dur = 8,   icon = 132157, spec = "basis", desc = "Manaentzug über Zeit am aktuellen Ziel (8 Sek.)" },
    { q = "Skorpidstich",            src = "target", dur = 20,  icon = 132169, spec = "basis", desc = "Verringert Stärke und Beweglichkeit des aktuellen Ziels (20 Sek.)" },
    { q = "Erschütternder Schuss",   src = "target", dur = 4,   icon = 135860, spec = "basis", desc = "Verlangsamung (inkl. Betäubungs-Proc) am aktuellen Ziel (4 Sek.)" },
    { q = "Zurechtstutzen",          src = "target", dur = 10,  icon = 132309, spec = "basis", desc = "Nahkampf-Verlangsamung (inkl. Festsetzen-Proc) am aktuellen Ziel (10 Sek.)" },
    { q = "Eiskältefalle",           src = "target", dur = 20,  icon = 135834, spec = "basis", isCC = true, aliases = { "Eiskältefalleneffekt", "Freezing Trap", "Freezing Trap Effect" }, noCastFallback = true, allowUnknownSource = true, desc = "Friert das aktuelle Ziel ein (außer Gefecht – läuft erst, wenn der Gegner wirklich eingefroren ist)" },
    { q = "Wildtier ängstigen",      src = "target", dur = 20,  icon = 132118, spec = "basis", isCC = true, desc = "Furcht-Effekt auf einem Wildtier-Ziel (bis 20 Sek., außer Gefecht)" },
}

-- Klassen-Kennung des Spielers (z. B. "HUNTER")
function NS.GetPlayerClassFile()
    if not UnitClass then return nil end
    local ok, _, classFile = pcall(UnitClass, "player")
    if ok and type(classFile) == "string" and not NS.IsSecret(classFile) then
        return classFile
    end
    return nil
end

function NS.IsHunter()
    return NS.GetPlayerClassFile() == "HUNTER"
end

function NS.GetClassPresets()
    return NS.HUNTER_PRESETS
end

-- Feste Farben: Hellblau für eigene/Begleiter/Falken, Orange für Ziel-DoTs/Stiche/Slows, Gelb für Außer-Gefecht (CC)
NS.COLOR_GOOD  = { r = 0.45, g = 0.85, b = 1.00 }
NS.COLOR_ENEMY = { r = 1.00, g = 0.58, b = 0.15 }
NS.COLOR_CC    = { r = 1.00, g = 0.88, b = 0.22 }

NS.DEFAULTS = {
    dbVersion = NS.DB_VERSION,
    locked = false,
    showIcons = true,
    showOutlines = true,      -- dunkler Rahmen um Zahlen, Buchstaben & Icons
    warnMissingAspect = false, -- rote Warnung in der Bildschirmmitte, wenn kein Aspekt aktiv ist
    showBreathTimer = true,    -- Restzeit in Sekunden an Blizzards Atem-Leiste (Unterwasser) anzeigen
    showCombatAlert = false,   -- rote Meldung "Kampf" mittig oben über dem Atem-Balken während des Kampfes
    fontSize = 18,
    alpha = 1.0,
    pos = {
        point = "CENTER",
        relativePoint = "CENTER",
        x = 175,
        y = 20,
    },
    minimap = {
        hide = false,
        angle = 185,
    },
    buffs = {}, -- Standardmäßig leer (für Jäger mit "Falke beschwören" befüllt)
}

-- Secret-Value-Schutz für WoW 12.0 / Forever (16001)
local function IsSecret(...)
    if not issecretvalue then return false end
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v ~= nil and issecretvalue(v) then
            return true
        end
    end
    return false
end
NS.IsSecret = IsSecret
NS.lastError = nil

local errorCooldowns = {}
function NS.ReportError(context, err)
    local msg = tostring(context or "Addon") .. ": " .. tostring(err)
    NS.lastError = msg
    local now = GetTime and GetTime() or 0
    local last = errorCooldowns[msg]
    if not last or (now - last) >= 30 then
        errorCooldowns[msg] = now
        if NS.Print then
            pcall(NS.Print, "|cffff5555Fehler (" .. tostring(context) .. "):|r " .. tostring(err))
        end
    end
end

local function SafeBool(fn, ...)
    if not fn then return false end
    local ok, v = pcall(fn, ...)
    if ok and not IsSecret(v) and v == true then
        return true
    end
    return false
end
NS.SafeBool = SafeBool

local function SafeField(tbl, key)
    if tbl == nil or IsSecret(tbl) or type(tbl) ~= "table" then
        return nil, true
    end
    local ok, v = pcall(function() return tbl[key] end)
    if not ok or IsSecret(v) then
        return nil, true
    end
    return v, false
end
NS.SafeField = SafeField

local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local dst = {}
    for k, v in pairs(src) do
        dst[k] = DeepCopy(v)
    end
    return dst
end
NS.DeepCopy = DeepCopy

function NS.Trim(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Nur echte beschworene Falken (niemals Aspekt des Falken!)
function NS.IsSummonedHawkName(name)
    if type(name) ~= "string" then return false end
    local lower = string.lower(name)
    if lower:find("aspekt", 1, true) or lower:find("aspect", 1, true) then
        return false
    end
    return lower:find("falke", 1, true) ~= nil or lower:find("hawk", 1, true) ~= nil
end

-- Gelernte Icon-/Laufzeit-Metadaten & Kampf-Fallback für Spieler-Zauber (z. B. Schnellfeuer)
local learnedSpellMeta = {}
local castIdToName = {}
local combatCastAuras = {}

local function NoteSpellMeta(name, icon, duration, spellId)
    if type(name) ~= "string" or name == "" then return end
    local lower = string.lower(name)
    local meta = learnedSpellMeta[lower]
    if not meta then
        meta = {}
        learnedSpellMeta[lower] = meta
    end
    if icon and not NS.IsSecret(icon) then
        meta.icon = icon
    end
    if duration and not NS.IsSecret(duration) and tonumber(duration) and tonumber(duration) > 0 then
        meta.duration = tonumber(duration)
    end
    if spellId and not NS.IsSecret(spellId) and type(spellId) == "number" then
        castIdToName[spellId] = name
    end
end

local function PresetHasTerm(p, lowerTerm, allowSubstring)
    if not p or not lowerTerm or lowerTerm == "" then return false end
    local function CheckTerm(term)
        if type(term) ~= "string" or term == "" then return false end
        local pLower = string.lower(term)
        if pLower == lowerTerm then return true end
        if allowSubstring and (pLower:find(lowerTerm, 1, true) or lowerTerm:find(pLower, 1, true)) then
            return true
        end
        return false
    end
    if CheckTerm(p.q) then return true end
    if p.aliases then
        for _, alias in ipairs(p.aliases) do
            if CheckTerm(alias) then return true end
        end
    end
    return false
end

function NS.FindHunterPreset(query)
    local q = NS.Trim(query)
    if q == "" then return nil end
    local lowerQ = string.lower(q)
    for _, p in ipairs(NS.HUNTER_PRESETS) do
        if PresetHasTerm(p, lowerQ, false) then
            return p
        end
    end
    return nil
end

-- Bekannte Jäger-Aspekte (Deutsch & Englisch) sowie klassische/Forever Spell-IDs
local ASPECT_NAMES = {
    "Aspekt des Falken",
    "Aspekt des Affen",
    "Aspekt des Geparden",
    "Aspekt des Rudels",
    "Aspekt des Wildtiers",
    "Aspekt der Wildnis",
    "Aspekt der Viper",
    "Aspekt des Drachenfalken",
    "Aspekt des Fuchses",
    "Aspekt der Schildkröte",
    "Aspect of the Hawk",
    "Aspect of the Monkey",
    "Aspect of the Cheetah",
    "Aspect of the Pack",
    "Aspect of the Beast",
    "Aspect of the Wild",
    "Aspect of the Viper",
    "Aspect of the Dragonhawk",
    "Aspect of the Fox",
    "Aspect of the Turtle",
}

local ASPECT_SPELL_IDS = {
    [13165] = true, [14318] = true, [14319] = true, [14320] = true, [14321] = true, [14322] = true, [25296] = true, -- Falke
    [13163] = true, -- Affe
    [5118]  = true, -- Gepard
    [13159] = true, -- Rudel
    [13161] = true, -- Wildtier
    [20043] = true, [20190] = true, -- Wildnis
    [34074] = true, -- Viper
    [61846] = true, [61847] = true, -- Drachenfalke
}

local function IsAspectNameOrId(name, spellId)
    if spellId ~= nil and not IsSecret(spellId) and ASPECT_SPELL_IDS[spellId] then
        return true
    end
    if type(name) == "string" and not IsSecret(name) then
        local lower = string.lower(name)
        if lower:find("aspekt", 1, true) or lower:find("aspect", 1, true) then
            return true
        end
    end
    return false
end

local FREEZING_TRAP_SPELL_DURATIONS = {
    [1499]  = 10, -- Eiskältefalle Rang 1 (Zauber)
    [3355]  = 10, -- Eiskältefalle Rang 1 (Effekt)
    [14310] = 15, -- Eiskältefalle Rang 2 (Zauber)
    [14308] = 15, -- Eiskältefalle Rang 2 (Effekt)
    [14311] = 20, -- Eiskältefalle Rang 3 (Zauber)
    [14309] = 20, -- Eiskältefalle Rang 3 (Effekt)
}

local armedFreezingTrap = nil
local targetHarmfulBaseline = {}
local lastUntrackedEnemyCastTime = 0
local recentPlayerCasts = {}

local function ClearExpiredArmedTrap(now)
    if armedFreezingTrap and (now or GetTime()) > (armedFreezingTrap.expiresAt or 0) then
        armedFreezingTrap = nil
    end
end

local function IsFreezingTrapSpell(name, spellId)
    if spellId ~= nil and not IsSecret(spellId) and FREEZING_TRAP_SPELL_DURATIONS[spellId] then
        return true
    end
    if type(name) == "string" and not IsSecret(name) then
        local lower = string.lower(name)
        if lower:find("eiskältefalle", 1, true) or lower:find("freezing trap", 1, true) then
            return true
        end
    end
    return false
end

local OTHER_TRAP_SPELL_IDS = {
    [13809] = true, -- Frostfalle
    [13795] = true, [14302] = true, [14303] = true, [14304] = true, [14305] = true, -- Feuerbrandfalle
    [13813] = true, [14316] = true, [14317] = true, -- Sprengfalle
}

local function IsOtherHunterTrapSpell(name, spellId)
    if spellId ~= nil and not IsSecret(spellId) and OTHER_TRAP_SPELL_IDS[spellId] then
        return true
    end
    if type(name) ~= "string" or IsSecret(name) then return false end
    local lower = string.lower(name)
    if lower:find("eiskältefalle", 1, true) or lower:find("freezing trap", 1, true) then
        return false
    end
    return lower:find("frostfalle", 1, true) ~= nil
        or lower:find("feuerbrandfalle", 1, true) ~= nil
        or lower:find("sprengfalle", 1, true) ~= nil
        or lower:find("frost trap", 1, true) ~= nil
        or lower:find("immolation trap", 1, true) ~= nil
        or lower:find("explosive trap", 1, true) ~= nil
end

local function ResolveFreezingTrapDuration(spellId, spellName)
    if spellId ~= nil and not IsSecret(spellId) then
        local desc
        if C_Spell and C_Spell.GetSpellDescription then
            local ok, d = pcall(C_Spell.GetSpellDescription, spellId)
            if ok and type(d) == "string" and not IsSecret(d) then desc = d end
        elseif GetSpellDescription then
            local ok, d = pcall(GetSpellDescription, spellId)
            if ok and type(d) == "string" and not IsSecret(d) then desc = d end
        end
        if desc and desc ~= "" then
            local dLower = string.lower(desc)
            local raw = dLower:match("bis%s+zu%s+(%d+[%.,]?%d*)%s*sek")
                or dLower:match("up%s+to%s+(%d+[%.,]?%d*)%s*sec")
                or dLower:match("(%d+[%.,]?%d*)%s*sek")
                or dLower:match("(%d+[%.,]?%d*)%s*sec")
            if raw then
                local parsed = tonumber((raw:gsub(",", ".")))
                if parsed and parsed > 0 then
                    return parsed
                end
            end
        end
        if FREEZING_TRAP_SPELL_DURATIONS[spellId] then
            return FREEZING_TRAP_SPELL_DURATIONS[spellId]
        end
    end
    local learned = learnedSpellMeta["eiskältefalle"]
    if learned and learned.duration and learned.duration > 0 then
        return learned.duration
    end
    return ResolveSpellDuration(spellName) or 20
end

local function IsFreezingTrapEnabled()
    if not NS.db or not NS.db.buffs then return false end
    for _, cfg in ipairs(NS.db.buffs) do
        if cfg.enabled and cfg.query and cfg.query ~= "" then
            local p = NS.FindHunterPreset(cfg.query)
            if (p and p.q == "Eiskältefalle") or IsFreezingTrapSpell(cfg.query, nil) then
                return true
            end
        end
    end
    return false
end

-- Merkt sich außerhalb des Kampfes Spell-IDs der überwachten Effekte, Falken & Aspekte,
-- damit sie im Kampf auch dann erkannt werden, wenn C_Spell.GetSpellName secret ist.
local function NoteWatchedSpellIDs()
    if InCombatLockdown and InCombatLockdown() then return end
    local function LearnQuery(q, isAspect)
        if not q or q == "" then return end
        local key = tonumber(q) or q
        if C_Spell and C_Spell.GetSpellInfo then
            local ok, info = pcall(C_Spell.GetSpellInfo, key)
            if ok and type(info) == "table" and not IsSecret(info.spellID, info.name, info.iconID) then
                if info.spellID and info.name then
                    NoteSpellMeta(info.name, info.iconID, nil, info.spellID)
                    if (isAspect or IsAspectNameOrId(info.name, info.spellID)) and type(info.spellID) == "number" then
                        ASPECT_SPELL_IDS[info.spellID] = true
                    end
                end
            end
        elseif GetSpellInfo then
            local ok, n, _, icon, _, _, _, id = pcall(GetSpellInfo, key)
            if ok and n and id and not IsSecret(n, icon, id) then
                NoteSpellMeta(n, icon, nil, id)
                if (isAspect or IsAspectNameOrId(n, id)) and type(id) == "number" then
                    ASPECT_SPELL_IDS[id] = true
                end
            end
        end
    end

    LearnQuery("Falke beschwören", false)
    castIdToName[1499] = castIdToName[1499] or "Eiskältefalle"
    castIdToName[14310] = castIdToName[14310] or "Eiskältefalle"
    castIdToName[14311] = castIdToName[14311] or "Eiskältefalle"
    for _, aspectName in ipairs(ASPECT_NAMES) do
        LearnQuery(aspectName, true)
    end
    if NS.db and NS.db.buffs then
        for _, cfg in ipairs(NS.db.buffs) do
            if cfg.query then
                LearnQuery(cfg.query, false)
                local p = NS.FindHunterPreset(cfg.query)
                if p and p.aliases then
                    for _, alias in ipairs(p.aliases) do
                        LearnQuery(alias, false)
                    end
                end
            end
        end
    end
    if GetActionInfo then
        for slot = 1, 120 do
            local okA, aType, id = pcall(GetActionInfo, slot)
            if okA and aType == "spell" and type(id) == "number" and not IsSecret(id) then
                LearnQuery(id, false)
            end
        end
    end
end

function NS.ResolveSpellIcon(query)
    if type(query) ~= "string" and type(query) ~= "number" then
        return 134400
    end
    local qStr = tostring(query)
    local lower = string.lower(qStr)
    local preset = NS.FindHunterPreset(qStr)

    -- 1) Gelernte echte Icon-Daten bevorzugen (inkl. Aliase)
    local learned = learnedSpellMeta[lower]
    if learned and learned.icon then
        return learned.icon
    end
    if preset and preset.aliases then
        for _, alias in ipairs(preset.aliases) do
            local aliasMeta = learnedSpellMeta[string.lower(alias)]
            if aliasMeta and aliasMeta.icon then
                return aliasMeta.icon
            end
        end
    end

    -- 2) Live WoW-Spell-API befragen (inkl. Aliase)
    local function TryGetSpellTexture(keyOrName)
        local key = tonumber(keyOrName) or tostring(keyOrName)
        if C_Spell and C_Spell.GetSpellTexture then
            local ok, tex = pcall(C_Spell.GetSpellTexture, key)
            if ok and tex and not NS.IsSecret(tex) then
                return tex
            end
        end
        if GetSpellTexture then
            local ok, tex = pcall(GetSpellTexture, key)
            if ok and tex and not NS.IsSecret(tex) then
                return tex
            end
        end
        return nil
    end

    local liveTex = TryGetSpellTexture(query)
    if liveTex then return liveTex end
    if preset and preset.aliases then
        for _, alias in ipairs(preset.aliases) do
            local aliasTex = TryGetSpellTexture(alias)
            if aliasTex then return aliasTex end
        end
    end

    -- 3) Jäger-Presets durchsuchen (exakt, Teilwort oder Alias)
    for _, p in ipairs(NS.HUNTER_PRESETS) do
        if PresetHasTerm(p, lower, true) and p.icon then
            return p.icon
        end
    end

    -- 4) Fallback
    if NS.IsSummonedHawkName(qStr) then
        return 132158
    end
    return 134400
end

local function ResolveSpellDuration(spellName)
    if type(spellName) ~= "string" or spellName == "" then return nil end
    local lower = string.lower(spellName)

    local learned = learnedSpellMeta[lower]
    if learned and learned.duration and learned.duration > 0 then
        return learned.duration
    end

    for _, p in ipairs(NS.HUNTER_PRESETS) do
        if PresetHasTerm(p, lower, true) and p.dur and p.dur > 0 then
            return p.dur
        end
    end
    return nil
end

local combatTargetCasts = {}
local lastReadableTargetKey = nil
local prevTargetAuraSnapshot = {}
local recentTargetAdded = {}

local function IsEnemyConfig(cfg)
    if not cfg then return false end
    local src = cfg.source or "any"
    if src == "target" then return true end
    if src == "any" and type(cfg.query) == "string" and cfg.query ~= "" then
        local qLower = string.lower(cfg.query)
        for _, p in ipairs(NS.HUNTER_PRESETS) do
            if p.src == "target" and PresetHasTerm(p, qLower, true) then
                return true
            end
        end
    end
    return false
end

local function IsCCConfig(cfg)
    if not cfg or type(cfg.query) ~= "string" or cfg.query == "" then return false end
    local p = NS.FindHunterPreset(cfg.query)
    return (p and p.isCC) and true or false
end

local function AllowsUnknownSourceConfig(cfg)
    if not cfg or type(cfg.query) ~= "string" or cfg.query == "" then return false end
    local p = NS.FindHunterPreset(cfg.query)
    return (p and p.allowUnknownSource) and true or false
end

local function GetCurrentTargetKey()
    if not SafeBool(UnitExists, "target") then return nil end
    if SafeBool(UnitInParty, "target") or SafeBool(UnitInRaid, "target") then return nil end
    local okG, guid = pcall(UnitGUID, "target")
    if okG and type(guid) == "string" and guid ~= "" and not IsSecret(guid) then
        lastReadableTargetKey = guid
        return guid
    end
    return lastReadableTargetKey or "__target__"
end

local function RecordCombatCastAura(spellName, spellId, icon)
    if type(spellName) ~= "string" or spellName == "" then return end
    local dur = ResolveSpellDuration(spellName)
    if not dur or dur <= 0 then return end
    local now = GetTime()
    local resolvedIcon = icon or NS.ResolveSpellIcon(spellName)
    NoteSpellMeta(spellName, resolvedIcon, dur, spellId)
    combatCastAuras[string.lower(spellName)] = {
        name = spellName,
        spellId = spellId,
        icon = resolvedIcon,
        duration = dur,
        expirationTime = now + dur,
        castTime = now,
    }
end

local function IsLocalPlayerGUID(guid)
    if type(guid) ~= "string" or IsSecret(guid) then return false end
    if UnitGUID then
        local okP, pGuid = pcall(UnitGUID, "player")
        if okP and not IsSecret(pGuid) and guid == pGuid then return true end
        if UnitExists("pet") then
            local okPet, petGuid = pcall(UnitGUID, "pet")
            if okPet and not IsSecret(petGuid) and guid == petGuid then return true end
        end
    end
    return false
end

local function ResolveAuraOwnership(unit, filter, sourceUnit, isFromPlayerOrPet, safeInstanceId)
    local isPlayerFiltered = type(filter) == "string" and (filter:find("PLAYER", 1, true) ~= nil)
    local isMine, sourceKnown, isForeignPlayer = false, false, false
    local hasUnitSrc = (sourceUnit ~= nil and not IsSecret(sourceUnit) and type(sourceUnit) == "string" and sourceUnit ~= "")
    if isPlayerFiltered then
        sourceKnown = true
        isMine = true
    elseif hasUnitSrc then
        if sourceUnit == "none" or sourceUnit == "target" then
            sourceKnown = false
            isMine = false
            isForeignPlayer = false
        else
            sourceKnown = true
            isMine = (sourceUnit == "player" or sourceUnit == "pet")
            isForeignPlayer = not isMine
        end
    else
        if isFromPlayerOrPet ~= nil and not IsSecret(isFromPlayerOrPet) and type(isFromPlayerOrPet) == "boolean" and isFromPlayerOrPet == true then
            sourceKnown = true
            isMine = true
        end
        if not isMine and safeInstanceId and C_UnitAuras and C_UnitAuras.GetAuraCasterGUID then
            local okG, cGuid = pcall(C_UnitAuras.GetAuraCasterGUID, unit, safeInstanceId)
            if okG and type(cGuid) == "string" and cGuid ~= "" and not IsSecret(cGuid) then
                if IsLocalPlayerGUID(cGuid) then
                    sourceKnown = true
                    isMine = true
                elseif cGuid:sub(1, 7) == "Player-" then
                    sourceKnown = true
                    isForeignPlayer = true
                end
            end
        end
    end
    return isMine, sourceKnown, isForeignPlayer
end

local lastTargetAuraEventDiag = "none"

local function CollectRawUnitAuras(unit, filter)
    if not unit or not UnitExists(unit) then
        return {}, false, false, true
    end

    local anyApiAvailable = false
    local anyApiSucceeded = false
    local list = {}
    local sawSecret = false
    local hasAllIds = true

    -- 1) C_UnitAuras.GetAuraDataByIndex (Standard Retail/Forever)
    local getByIndex = type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraDataByIndex
    if getByIndex then
        anyApiAvailable = true
        local okAll = true
        local tmp = {}
        local sec = false
        for i = 1, 40 do
            local ok, aura = pcall(getByIndex, unit, i, filter)
            if not ok then
                okAll = false
                sec = true
                break
            end
            if not aura then
                break
            end
            tmp[#tmp + 1] = aura
            if IsSecret(aura) or type(aura) ~= "table" or aura.auraInstanceID == nil or IsSecret(aura.auraInstanceID) then
                hasAllIds = false
            end
            if IsSecret(aura) or (type(aura) == "table" and (aura.name == nil or IsSecret(aura.name))) then
                sec = true
            end
        end
        if okAll or #tmp > 0 then
            anyApiSucceeded = true
            list = tmp
            sawSecret = sec
            return list, sawSecret, false, hasAllIds and okAll
        end
    end

    -- 2) C_UnitAuras.GetUnitAuras
    local getUnitAuras = type(C_UnitAuras) == "table" and C_UnitAuras.GetUnitAuras
    if getUnitAuras then
        anyApiAvailable = true
        local ok, rawList = pcall(getUnitAuras, unit, filter)
        if ok then
            anyApiSucceeded = true
            if IsSecret(rawList) then
                return {}, true, false, false
            elseif type(rawList) == "table" then
                local sec = false
                local allIds = true
                for _, aura in ipairs(rawList) do
                    list[#list + 1] = aura
                    if IsSecret(aura) or type(aura) ~= "table" or aura.auraInstanceID == nil or IsSecret(aura.auraInstanceID) then
                        allIds = false
                    end
                    if IsSecret(aura) or (type(aura) == "table" and (aura.name == nil or IsSecret(aura.name))) then
                        sec = true
                    end
                end
                return list, sec, false, allIds
            end
            return {}, false, false, true
        end
    end

    -- 3) C_UnitAuras.GetAuraSlots + C_UnitAuras.GetAuraDataBySlot
    local getSlots = type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraSlots
    local getBySlot = type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraDataBySlot
    if getSlots and getBySlot then
        anyApiAvailable = true
        local contToken = nil
        local pages = 0
        local slotOk = true
        local sec = false
        local allIds = true
        local tmp = {}
        local function PackArgs(...)
            return { n = select("#", ...), ... }
        end
        repeat
            pages = pages + 1
            local res = PackArgs(pcall(getSlots, unit, filter, nil, contToken))
            if not res[1] then
                slotOk = false
                break
            end
            contToken = (not IsSecret(res[2])) and res[2] or nil
            for idx = 3, res.n do
                local slot = res[idx]
                if slot ~= nil and not IsSecret(slot) then
                    local okA, aura = pcall(getBySlot, unit, slot)
                    if not okA then
                        sec = true
                        allIds = false
                    elseif aura then
                        tmp[#tmp + 1] = aura
                        if IsSecret(aura) or type(aura) ~= "table" or aura.auraInstanceID == nil or IsSecret(aura.auraInstanceID) then
                            allIds = false
                        end
                        if IsSecret(aura) or (type(aura) == "table" and (aura.name == nil or IsSecret(aura.name))) then
                            sec = true
                        end
                    end
                end
            end
        until not contToken or pages >= 4
        if slotOk or #tmp > 0 then
            anyApiSucceeded = true
            return tmp, sec, false, allIds and slotOk
        end
    end

    -- 4) Legacy UnitAura
    if UnitAura then
        anyApiAvailable = true
        local okAll = true
        local sec = false
        local tmp = {}
        for i = 1, 40 do
            local ok, name, icon, _, dispelName, duration, expirationTime, sourceUnit, _, _, spellId = pcall(UnitAura, unit, i, filter)
            if not ok then
                okAll = false
                sec = true
                break
            end
            if not name then
                break
            end
            tmp[#tmp + 1] = {
                name = name,
                icon = icon,
                dispelName = dispelName,
                duration = duration,
                expirationTime = expirationTime,
                sourceUnit = sourceUnit,
                spellId = spellId,
            }
            if IsSecret(name) then
                sec = true
            end
        end
        if okAll or #tmp > 0 then
            anyApiSucceeded = true
            return tmp, sec, false, false
        end
    end

    if anyApiAvailable and not anyApiSucceeded then
        return {}, true, true, false
    end
    return {}, false, false, false
end

local function SnapshotTargetDebuffsByFilter(filter)
    local count = 0
    local ids = {}
    local metaById = {}
    if not UnitExists("target") then
        return 0, ids, true, false, metaById, false
    end
    local rawList, sawSecret, allApisFailed, hasAllIds = CollectRawUnitAuras("target", filter)
    for _, aura in ipairs(rawList) do
        count = count + 1
        if IsSecret(aura) or type(aura) ~= "table" then
            sawSecret = true
            hasAllIds = false
        else
            local uid = SafeField(aura, "auraInstanceID")
            if uid ~= nil then
                ids[uid] = true
                local rawName, nameSec = SafeField(aura, "name")
                local sName = (type(rawName) == "string") and rawName or nil
                local sId = SafeField(aura, "spellId")
                local rawDispel = SafeField(aura, "dispelName")
                local dispel = (type(rawDispel) == "string") and rawDispel or nil
                local rawDur = SafeField(aura, "duration")
                local sDur = (type(rawDur) == "number") and rawDur or nil
                local rawExp = SafeField(aura, "expirationTime")
                local sExp = (type(rawExp) == "number") and rawExp or nil
                local srcUnit = SafeField(aura, "sourceUnit")
                local fromPP = SafeField(aura, "isFromPlayerOrPlayerPet")
                local isMine, _, isForeignPlayer = ResolveAuraOwnership("target", filter, srcUnit, fromPP, uid)
                metaById[uid] = {
                    name = sName,
                    spellId = sId,
                    dispelName = dispel,
                    dur = sDur,
                    exp = sExp,
                    isMine = isMine,
                    isForeignPlayer = isForeignPlayer,
                }
                if nameSec or sName == nil then
                    sawSecret = true
                end
            else
                hasAllIds = false
                local rawName, nameSec = SafeField(aura, "name")
                if nameSec or rawName == nil then
                    sawSecret = true
                end
            end
        end
    end
    return count, ids, hasAllIds, sawSecret, metaById, allApisFailed
end

local function SnapshotTargetOwnDebuffs()
    local count, ids, hasAllIds, sawSecret = SnapshotTargetDebuffsByFilter("HARMFUL|PLAYER")
    return count, ids, hasAllIds, sawSecret
end

local function RecordTargetTrapBaseline(targetKey)
    if not targetKey then return end
    local _, ownIDs = SnapshotTargetDebuffsByFilter("HARMFUL|PLAYER")
    local _, allIDs = SnapshotTargetDebuffsByFilter("HARMFUL")
    local _, ccIDs  = SnapshotTargetDebuffsByFilter("HARMFUL|CROWD_CONTROL")
    targetHarmfulBaseline[targetKey] = {
        ownIDs = ownIDs,
        allIDs = allIDs,
        ccIDs  = ccIDs,
    }
end

local function RecordRecentTargetAdditions(targetKey, curOwnIDs, curAllIDs, now, suppressAdditions)
    if not targetKey then return end
    local prev = prevTargetAuraSnapshot[targetKey]
    if not suppressAdditions and prev then
        local recent = recentTargetAdded[targetKey]
        if not recent then
            recent = { own = {}, all = {} }
            recentTargetAdded[targetKey] = recent
        end
        for uid, ts in pairs(recent.own) do
            if (now - ts) > 0.6 then recent.own[uid] = nil end
        end
        for uid, ts in pairs(recent.all) do
            if (now - ts) > 0.6 then recent.all[uid] = nil end
        end
        for uid in pairs(curOwnIDs) do
            if not prev.ownIDs[uid] and not recent.own[uid] then
                recent.own[uid] = now
            end
        end
        for uid in pairs(curAllIDs) do
            if not prev.allIDs[uid] and not recent.all[uid] then
                recent.all[uid] = now
            end
        end
    end
    local ownCopy, allCopy = {}, {}
    for uid in pairs(curOwnIDs) do ownCopy[uid] = true end
    for uid in pairs(curAllIDs) do allCopy[uid] = true end
    prevTargetAuraSnapshot[targetKey] = { ownIDs = ownCopy, allIDs = allCopy }
end

local function RecordCombatTargetCast(spellName, spellId, icon)
    if type(spellName) ~= "string" or spellName == "" then return end
    if not SafeBool(UnitExists, "target") then return end
    if SafeBool(UnitIsDeadOrGhost, "target") then return end
    if SafeBool(UnitIsFriend, "player", "target") then return end
    local targetKey = GetCurrentTargetKey()
    if not targetKey then return end
    local dur = ResolveSpellDuration(spellName)
    if not dur or dur <= 0 then return end
    local now = GetTime()
    local resolvedIcon = icon or NS.ResolveSpellIcon(spellName)
    NoteSpellMeta(spellName, resolvedIcon, dur, spellId)
    local baseCount, baseIDs, baseHasAllIds, baseSawSecret = SnapshotTargetDebuffsByFilter("HARMFUL|PLAYER")
    local baseAllCount, baseAllIDs, baseAllHasAllIds, baseAllSawSecret, baseAllMeta = SnapshotTargetDebuffsByFilter("HARMFUL")
    combatTargetCasts[targetKey] = combatTargetCasts[targetKey] or {}

    local claimed = {}
    for _, ex in pairs(combatTargetCasts[targetKey]) do
        if ex.confirmed and ex.auraInstanceID ~= nil then
            claimed[ex.auraInstanceID] = true
        end
    end

    local recent = recentTargetAdded[targetKey]
    local matchedRecentId, matchedFromAll = nil, false
    if recent then
        for uid, ts in pairs(recent.own) do
            if (now - ts) <= 0.45 and baseIDs[uid] and not claimed[uid] then
                matchedRecentId = uid
                recent.own[uid] = nil
                recent.all[uid] = nil
                break
            end
        end
        if matchedRecentId == nil and baseCount == 0 and not baseSawSecret and baseAllSawSecret then
            for uid, ts in pairs(recent.all) do
                local m = baseAllMeta and baseAllMeta[uid]
                local nameOk = (not m or not m.name) and true or MatchesEntry(m, spellName)
                if (now - ts) <= 0.45 and baseAllIDs[uid] and not claimed[uid] and not (m and m.isForeignPlayer) and nameOk then
                    matchedRecentId = uid
                    matchedFromAll = true
                    recent.all[uid] = nil
                    break
                end
            end
        end
    end

    local lowerName = string.lower(spellName)
    local existing = combatTargetCasts[targetKey][lowerName]
    if existing and existing.confirmed and (existing.expirationTime or 0) > now then
        if matchedRecentId ~= nil then
            existing.expirationTime = now + dur
            existing.auraInstanceID = matchedRecentId
            existing.usesAllHarmfulPool = matchedFromAll or existing.usesAllHarmfulPool
            existing.pendingRefresh = nil
        else
            existing.pendingRefresh = {
                castTime = now,
                pendingUntil = now + 1.8,
                duration = dur,
                baselineCount = baseCount,
                baselineIDs = baseIDs,
                baselineHasAllIds = baseHasAllIds,
                baselineAllCount = baseAllCount,
                baselineAllIDs = baseAllIDs,
                baselineAllHasAllIds = baseAllHasAllIds,
            }
        end
    else
        combatTargetCasts[targetKey][lowerName] = {
            name = spellName,
            spellId = spellId,
            icon = resolvedIcon,
            duration = dur,
            castTime = now,
            expirationTime = now + dur,
            confirmed = (matchedRecentId ~= nil),
            pendingUntil = now + 1.8,
            baselineCount = baseCount,
            baselineIDs = baseIDs,
            baselineHasAllIds = baseHasAllIds,
            baselineAllCount = baseAllCount,
            baselineAllIDs = baseAllIDs,
            baselineAllHasAllIds = baseAllHasAllIds,
            auraInstanceID = matchedRecentId,
            usesAllHarmfulPool = matchedFromAll,
        }
    end
end

local function ConfirmOrPruneTargetCasts(updateInfo, isTargetChange)
    if not SafeBool(UnitExists, "target") then return end
    if SafeBool(UnitIsDeadOrGhost, "target") then return end
    if SafeBool(UnitInParty, "target") or SafeBool(UnitInRaid, "target") then return end
    local targetKey = GetCurrentTargetKey()
    if not targetKey then return end
    local now = GetTime()
    ClearExpiredArmedTrap(now)

    local map = combatTargetCasts[targetKey]
    local hasArmedTrap = (armedFreezingTrap ~= nil and IsFreezingTrapEnabled())

    local curCount, curIDs, curHasAllIds, curSawSecret, curOwnMeta, ownAllApisFailed = SnapshotTargetDebuffsByFilter("HARMFUL|PLAYER")
    local curAllCount, curAllIDs, curAllHasAllIds, curAllSawSecret, curAllMeta, allAllApisFailed = SnapshotTargetDebuffsByFilter("HARMFUL")
    RecordRecentTargetAdditions(targetKey, curIDs, curAllIDs, now, isTargetChange)

    local isFullUpdate = false
    local updateInfoSecret = false
    local updatedIDs = {}
    local removedIDs = {}
    local addedIDs = {}
    local addedMeta = {}
    local addedCCIDs = {}
    local addedHarmfulCount = 0
    local addedSecretCount = 0

    if updateInfo ~= nil then
        if IsSecret(updateInfo) then
            updateInfoSecret = true
            addedSecretCount = addedSecretCount + 1
        elseif type(updateInfo) == "table" then
            local okF, rawFull = pcall(function() return updateInfo.isFullUpdate end)
            if okF and not IsSecret(rawFull) and rawFull == true then
                isFullUpdate = true
            end
            local okU, rawUpdated = pcall(function() return updateInfo.updatedAuraInstanceIDs end)
            if okU and type(rawUpdated) == "table" and not IsSecret(rawUpdated) then
                for _, uid in ipairs(rawUpdated) do
                    if uid ~= nil and not IsSecret(uid) then
                        updatedIDs[uid] = true
                    end
                end
            end
            local okR, rawRemoved = pcall(function() return updateInfo.removedAuraInstanceIDs end)
            if okR and type(rawRemoved) == "table" and not IsSecret(rawRemoved) then
                for _, uid in ipairs(rawRemoved) do
                    if uid ~= nil and not IsSecret(uid) then
                        removedIDs[uid] = true
                    end
                end
            end
            local okA, rawAdded = pcall(function() return updateInfo.addedAuras end)
            if not okA or IsSecret(rawAdded) then
                addedSecretCount = addedSecretCount + 1
            elseif type(rawAdded) == "table" then
                for _, a in ipairs(rawAdded) do
                    if IsSecret(a) or type(a) ~= "table" then
                        addedSecretCount = addedSecretCount + 1
                    else
                        local skipHelpful = false
                        local okH, isHarm = pcall(function() return a.isHarmful end)
                        if okH and not IsSecret(isHarm) and isHarm == false then
                            skipHelpful = true
                        end
                        if not skipHelpful then
                            addedHarmfulCount = addedHarmfulCount + 1
                            local uid = (a.auraInstanceID ~= nil and not IsSecret(a.auraInstanceID)) and a.auraInstanceID or nil
                            if uid ~= nil then
                                addedIDs[uid] = true
                                local sName = (type(a.name) == "string" and not IsSecret(a.name)) and a.name or nil
                                local sId = (a.spellId ~= nil and not IsSecret(a.spellId)) and a.spellId or nil
                                local dispel = (type(a.dispelName) == "string" and not IsSecret(a.dispelName)) and a.dispelName or nil
                                local sDur = (a.duration ~= nil and not IsSecret(a.duration) and type(a.duration) == "number") and a.duration or nil
                                local sExp = (a.expirationTime ~= nil and not IsSecret(a.expirationTime) and type(a.expirationTime) == "number") and a.expirationTime or nil
                                local isMine, _, isForeignPlayer = ResolveAuraOwnership("target", "HARMFUL", a.sourceUnit, a.isFromPlayerOrPlayerPet, uid)
                                addedMeta[uid] = {
                                    name = sName,
                                    spellId = sId,
                                    dispelName = dispel,
                                    dur = sDur,
                                    exp = sExp,
                                    isMine = isMine,
                                    isForeignPlayer = isForeignPlayer,
                                }
                                if C_UnitAuras and C_UnitAuras.IsAuraFilteredOutByInstanceID then
                                    local okCC, fCC = pcall(C_UnitAuras.IsAuraFilteredOutByInstanceID, "target", uid, "HARMFUL|CROWD_CONTROL")
                                    if okCC and not IsSecret(fCC) and fCC == false then
                                        addedCCIDs[uid] = true
                                    end
                                    local okPl, fPl = pcall(C_UnitAuras.IsAuraFilteredOutByInstanceID, "target", uid, "HARMFUL|PLAYER")
                                    if okPl and not IsSecret(fPl) and fPl == false then
                                        addedMeta[uid].isMine = true
                                        addedMeta[uid].isForeignPlayer = false
                                    end
                                end
                            else
                                addedSecretCount = addedSecretCount + 1
                            end
                        end
                    end
                end
            end
        end
    end

    if not isTargetChange then
        lastTargetAuraEventDiag = string.format("full=%s,add=%d,sec=%d,upd=%s,rem=%s,ownErr=%s,allErr=%s", tostring(isFullUpdate or updateInfoSecret), addedHarmfulCount, addedSecretCount, tostring(next(updatedIDs) ~= nil), tostring(next(removedIDs) ~= nil), tostring(ownAllApisFailed), tostring(allAllApisFailed))
    end

    if not map and not hasArmedTrap then
        return
    end

    local curOwnCCIDs, curOwnCCMeta, sawOwnCCSecret = {}, {}, false
    local curAllCCIDs, curAllCCMeta, sawAllCCSecret = {}, {}, false
    if hasArmedTrap then
        local _, oCCIDs, _, oCCSec, oCCMeta = SnapshotTargetDebuffsByFilter("HARMFUL|PLAYER|CROWD_CONTROL")
        curOwnCCIDs, curOwnCCMeta, sawOwnCCSecret = oCCIDs, oCCMeta, oCCSec
        local _, aCCIDs, _, aCCSec, aCCMeta = SnapshotTargetDebuffsByFilter("HARMFUL|CROWD_CONTROL")
        curAllCCIDs, curAllCCMeta, sawAllCCSecret = aCCIDs, aCCMeta, aCCSec
    end

    local claimedIDs = {}
    local pendingEntries = {}
    local refreshEntries = {}

    if map then
        for k, entry in pairs(map) do
            if entry.confirmed then
                local useAll = entry.usesAllHarmfulPool
                    or (entry.allowUnknownSource and not entry.auraInstanceID)
                    or (curCount == 0 and not curSawSecret and curAllSawSecret and entry.auraInstanceID ~= nil and curAllIDs[entry.auraInstanceID] and true or false)
                local poolCount = useAll and curAllCount or curCount
                local poolSawSecret = useAll and curAllSawSecret or curSawSecret
                local poolHasAllIds = useAll and curAllHasAllIds or curHasAllIds
                local poolIDs = useAll and curAllIDs or curIDs
                local poolApisFailed = useAll and allAllApisFailed or ownAllApisFailed
                if (entry.expirationTime or 0) <= now then
                    map[k] = nil
                elseif entry.auraInstanceID ~= nil and removedIDs[entry.auraInstanceID] then
                    map[k] = nil
                elseif (not poolApisFailed) and poolCount == 0 and not poolSawSecret then
                    map[k] = nil
                elseif (not poolApisFailed) and entry.auraInstanceID ~= nil and poolHasAllIds and not poolIDs[entry.auraInstanceID] then
                    map[k] = nil
                else
                    if entry.auraInstanceID ~= nil then
                        claimedIDs[entry.auraInstanceID] = true
                    end
                    if entry.pendingRefresh then
                        if now > (entry.pendingRefresh.pendingUntil or 0) then
                            entry.pendingRefresh = nil
                        else
                            refreshEntries[#refreshEntries + 1] = entry
                        end
                    end
                end
            else
                if now > (entry.pendingUntil or 0) then
                    map[k] = nil
                else
                    pendingEntries[#pendingEntries + 1] = entry
                end
            end
        end

        -- Pass 2: Offene frische Ziel-Zauber anhand neu erschienener eigener Debuffs oder updateInfo.addedAuras bestätigen
        table.sort(pendingEntries, function(a, b)
            return (a.castTime or 0) < (b.castTime or 0)
        end)
        local usedBlindAddSignal = false
        for _, entry in ipairs(pendingEntries) do
            local newId, usedAll = nil, false
            if curHasAllIds and entry.baselineHasAllIds then
                for uid in pairs(curIDs) do
                    if not claimedIDs[uid] and not (entry.baselineIDs and entry.baselineIDs[uid]) then
                        newId = uid
                        break
                    end
                end
            end
            if newId == nil and (not ownAllApisFailed) and curCount == 0 and not curSawSecret and curAllSawSecret and curAllHasAllIds and entry.baselineAllHasAllIds then
                for uid in pairs(curAllIDs) do
                    local m = curAllMeta and curAllMeta[uid]
                    local nameOk = (not m or not m.name) and true or MatchesEntry(m, entry.name)
                    if not claimedIDs[uid] and not (entry.baselineAllIDs and entry.baselineAllIDs[uid]) and not (m and m.isForeignPlayer) and nameOk then
                        newId = uid
                        usedAll = true
                        break
                    end
                end
            end
            if newId == nil then
                for uid in pairs(addedIDs) do
                    local m = addedMeta[uid]
                    local nameOk = (not m or not m.name) and true or MatchesEntry(m, entry.name)
                    if not claimedIDs[uid] and not (m and m.isForeignPlayer) and nameOk then
                        newId = uid
                        usedAll = not (m and m.isMine)
                        break
                    end
                end
            end
            if newId ~= nil then
                entry.confirmed = true
                entry.auraInstanceID = newId
                entry.usesAllHarmfulPool = usedAll or entry.usesAllHarmfulPool
                entry.expirationTime = now + (entry.duration or 0)
                claimedIDs[newId] = true
            elseif (not ownAllApisFailed) and (not curHasAllIds or not entry.baselineHasAllIds) and curCount > (entry.baselineCount or 0) then
                entry.confirmed = true
                entry.expirationTime = now + (entry.duration or 0)
            elseif ownAllApisFailed and not isTargetChange and not usedBlindAddSignal then
                local hasDeltaAdd = (addedHarmfulCount > 0 or addedSecretCount > 0)
                local hasFullSync = ((updateInfo == nil or isFullUpdate) and next(removedIDs) == nil)
                if hasDeltaAdd or hasFullSync then
                    usedBlindAddSignal = true
                    entry.confirmed = true
                    entry.usesAllHarmfulPool = true
                    entry.expirationTime = now + (entry.duration or 0)
                end
            end
        end

        -- Pass 3: Offene Erneuerungen bestätigter Ziel-Debuffs bestätigen
        for _, entry in ipairs(refreshEntries) do
            local pr = entry.pendingRefresh
            if pr then
                local confirmedRefresh = false
                local newId, usedAll = nil, false
                if entry.auraInstanceID ~= nil and updatedIDs[entry.auraInstanceID] then
                    confirmedRefresh = true
                elseif curHasAllIds and pr.baselineHasAllIds then
                    for uid in pairs(curIDs) do
                        if not claimedIDs[uid] and not (pr.baselineIDs and pr.baselineIDs[uid]) then
                            newId = uid
                            confirmedRefresh = true
                            break
                        end
                    end
                elseif entry.usesAllHarmfulPool and curAllHasAllIds and pr.baselineAllHasAllIds then
                    for uid in pairs(curAllIDs) do
                        local m = curAllMeta and curAllMeta[uid]
                        if not claimedIDs[uid] and not (pr.baselineAllIDs and pr.baselineAllIDs[uid]) and not (m and m.isForeignPlayer) then
                            newId = uid
                            usedAll = true
                            confirmedRefresh = true
                            break
                        end
                    end
                elseif (not ownAllApisFailed) and (not curHasAllIds or not pr.baselineHasAllIds) and curSawSecret and curCount >= (pr.baselineCount or 0) then
                    confirmedRefresh = true
                elseif ownAllApisFailed and not isTargetChange and (next(updatedIDs) ~= nil or addedHarmfulCount > 0 or addedSecretCount > 0) then
                    confirmedRefresh = true
                end
                if confirmedRefresh then
                    entry.expirationTime = now + (pr.duration or entry.duration or 0)
                    if newId ~= nil then
                        entry.auraInstanceID = newId
                        entry.usesAllHarmfulPool = usedAll or entry.usesAllHarmfulPool
                        claimedIDs[newId] = true
                    end
                    entry.pendingRefresh = nil
                end
            end
        end
    end

    -- Pass 4: Scharf geschaltete Eiskältefalle bestätigen, sobald das Ziel tatsächlich einfriert
    if hasArmedTrap and not (map and map["eiskältefalle"] and map["eiskältefalle"].confirmed) then
        local prevBase = targetHarmfulBaseline[targetKey]
        local isGrouped = SafeBool(IsInGroup) or SafeBool(IsInRaid)
        local matchedTrapId = nil
        local matchedBlindTrap = false
        local matchedMeta = nil

        local function MetaAllowsTrap(meta, requireMagic)
            if not meta then return true end
            if meta.isForeignPlayer then return false end
            if meta.name ~= nil then
                return IsFreezingTrapSpell(meta.name, meta.spellId)
            end
            if requireMagic and meta.dispelName ~= nil and meta.dispelName ~= "Magic" then
                return false
            end
            return true
        end

        local function FindFreshTrapID(idSet, metaMap, baseSet, requireMagic)
            for uid in pairs(idSet) do
                if uid ~= nil and not claimedIDs[uid] and not (baseSet and baseSet[uid]) then
                    if MetaAllowsTrap(metaMap and metaMap[uid], requireMagic) then
                        return uid
                    end
                end
            end
            return nil
        end

        -- Priorität 0: Direkt lesbare Eiskältefalle am Ziel (z. B. grauer/niedrigstufiger Gegner vor Kampfbeginn)
        for uid, m in pairs(curAllMeta) do
            if not claimedIDs[uid] and m and not m.isForeignPlayer and m.name ~= nil and IsFreezingTrapSpell(m.name, m.spellId) then
                matchedTrapId = uid
                matchedMeta = m
                break
            end
        end
        if matchedTrapId == nil then
            for uid, m in pairs(curOwnMeta) do
                if not claimedIDs[uid] and m and not m.isForeignPlayer and m.name ~= nil and IsFreezingTrapSpell(m.name, m.spellId) then
                    matchedTrapId = uid
                    matchedMeta = m
                    break
                end
            end
        end
        if matchedTrapId == nil then
            for uid, m in pairs(addedMeta) do
                if not claimedIDs[uid] and m and not m.isForeignPlayer and m.name ~= nil and IsFreezingTrapSpell(m.name, m.spellId) then
                    matchedTrapId = uid
                    matchedMeta = m
                    break
                end
            end
        end

        -- Priorität 1: Eigene Crowd-Control-Aura (Polling + addedCCIDs)
        if matchedTrapId == nil and (sawOwnCCSecret or (InCombatLockdown and InCombatLockdown()) or not isTargetChange) then
            matchedTrapId = FindFreshTrapID(curOwnCCIDs, curOwnCCMeta, prevBase and prevBase.ccIDs, false)
        end
        if matchedTrapId == nil then
            for uid in pairs(addedCCIDs) do
                local m = addedMeta[uid]
                if not claimedIDs[uid] and m and m.isMine and MetaAllowsTrap(m, false) then
                    matchedTrapId = uid
                    matchedMeta = m
                    break
                end
            end
        end

        -- Priorität 2: Allgemeine Crowd-Control-Aura (Classic-Falle ohne PLAYER-Zuordnung)
        if matchedTrapId == nil and (not isTargetChange or not isGrouped) then
            if sawAllCCSecret or (InCombatLockdown and InCombatLockdown()) or not isTargetChange then
                matchedTrapId = FindFreshTrapID(curAllCCIDs, curAllCCMeta, prevBase and prevBase.ccIDs, true)
            end
            if matchedTrapId == nil then
                matchedTrapId = FindFreshTrapID(addedCCIDs, addedMeta, nil, true)
            end
        end

        -- Priorität 3: Neue eigene Secret-Aura bei UNIT_AURA ohne frischen unüberwachten Gegner-Cast
        if matchedTrapId == nil and not isTargetChange and #pendingEntries == 0 and (now - lastUntrackedEnemyCastTime) > 1.5 then
            if curSawSecret then
                matchedTrapId = FindFreshTrapID(curIDs, curOwnMeta, prevBase and prevBase.ownIDs, false)
            end
            if matchedTrapId == nil then
                for uid in pairs(addedIDs) do
                    local m = addedMeta[uid]
                    if not claimedIDs[uid] and m and m.isMine and MetaAllowsTrap(m, false) then
                        matchedTrapId = uid
                        matchedMeta = m
                        break
                    end
                end
            end
        end

        -- Priorität 4: Solo im Kampf – neue HARMFUL-Secret-Aura (Magie, kein fremder Spieler) ohne frischen unüberwachten Gegner-Cast
        if matchedTrapId == nil and not isTargetChange and not isGrouped and #pendingEntries == 0 and (now - lastUntrackedEnemyCastTime) > 1.5 then
            if curAllSawSecret then
                matchedTrapId = FindFreshTrapID(curAllIDs, curAllMeta, prevBase and prevBase.allIDs, true)
            end
            if matchedTrapId == nil then
                matchedTrapId = FindFreshTrapID(addedIDs, addedMeta, nil, true)
            end
        end

        -- Priorität 5: Alle Polling-APIs im Kampf blockiert -> Solo-Bestätigung über addedAuras/Secret-Delta oder Full-Sync
        if matchedTrapId == nil and allAllApisFailed and not isTargetChange and not isGrouped and #pendingEntries == 0 and (now - lastUntrackedEnemyCastTime) > 1.5 then
            local hasDeltaAdd = (addedHarmfulCount > 0 or addedSecretCount > 0)
            local hasFullSync = ((updateInfo == nil or isFullUpdate) and next(removedIDs) == nil)
            if hasDeltaAdd or hasFullSync then
                matchedBlindTrap = true
            end
        end

        if matchedTrapId ~= nil or matchedBlindTrap then
            combatTargetCasts[targetKey] = combatTargetCasts[targetKey] or {}
            map = combatTargetCasts[targetKey]
            local trapDur = (matchedMeta and matchedMeta.dur and matchedMeta.dur > 0) and matchedMeta.dur or (armedFreezingTrap.duration or 20)
            local trapExp = (matchedMeta and matchedMeta.exp and matchedMeta.exp > now) and matchedMeta.exp or (now + trapDur)
            map["eiskältefalle"] = {
                name = armedFreezingTrap.name or "Eiskältefalle",
                spellId = (matchedMeta and matchedMeta.spellId) or armedFreezingTrap.spellId,
                icon = armedFreezingTrap.icon or NS.ResolveSpellIcon("Eiskältefalle"),
                duration = trapDur,
                castTime = now,
                expirationTime = trapExp,
                confirmed = true,
                auraInstanceID = matchedTrapId,
                allowUnknownSource = true,
                usesAllHarmfulPool = not (matchedTrapId and curIDs[matchedTrapId] and true or false),
            }
            if matchedTrapId ~= nil then
                claimedIDs[matchedTrapId] = true
            end
            armedFreezingTrap = nil
        end
    end

    if hasArmedTrap then
        targetHarmfulBaseline[targetKey] = {
            ownIDs = curIDs,
            allIDs = curAllIDs,
            ccIDs  = curAllCCIDs,
        }
    end

    if map and next(map) == nil then
        combatTargetCasts[targetKey] = nil
    end
end

-- Laufende Falken-Liste für den Kampf (fängt Secret-Values in WoW 12.0 / Forever ab)
local combatHawks = {}
local learnedHawkDuration = 18
local lastCastHawkTime = 0
local lastSecretPlayerCastTime = 0

local function PruneExpiredCombatHawks(now)
    local kept = {}
    for _, h in ipairs(combatHawks) do
        if (h.expirationTime or 0) > now then
            kept[#kept + 1] = h
        end
    end
    combatHawks = kept
end

local function RecordSummonedHawk(slot, icon)
    local now = GetTime()
    PruneExpiredCombatHawks(now)

    -- Wenn ein konkreter Slot aktualisiert wurde, diesen ersetzen
    if slot then
        for i, h in ipairs(combatHawks) do
            if h.slot == slot then
                h.expirationTime = now + learnedHawkDuration
                if icon then h.icon = icon end
                return
            end
        end
    end

    -- Max. 2 Falken: ältester despawnt, wenn ein 3. beschworen wird
    if #combatHawks >= 2 then
        table.sort(combatHawks, function(a, b)
            return (a.expirationTime or 0) < (b.expirationTime or 0)
        end)
        table.remove(combatHawks, 1)
    end

    combatHawks[#combatHawks + 1] = {
        name = "Falke",
        icon = icon or 132158,
        expirationTime = now + learnedHawkDuration,
        slot = slot,
        isHawk = true,
    }
end

local function IsHawkSummonSpellName(spellName)
    if type(spellName) ~= "string" then return false end
    local lower = string.lower(spellName)
    return (lower:find("falke", 1, true) and lower:find("beschw", 1, true))
        or (lower:find("summon", 1, true) and lower:find("hawk", 1, true))
        or lower == "falke beschwören"
end

-- Alle aktiven Totem-/Beschwörungs-Slots auslesen (nur mit echtem Namen & Restzeit > 0)
function NS.ScanActiveTotems()
    local results = {}
    local sawSecret = false
    if not GetTotemInfo then return results, false end
    local maxSlots = MAX_TOTEMS or 4
    local now = GetTime()

    for slot = 1, maxSlots do
        local ok, haveTotem, totemName, startTime, duration, icon = pcall(GetTotemInfo, slot)
        if not ok then
            sawSecret = true
        elseif IsSecret(haveTotem, totemName, startTime, duration) then
            sawSecret = true
        elseif haveTotem and type(totemName) == "string" and totemName ~= "" then
            local exp = 0
            local st = tonumber(startTime) or 0
            local dur = tonumber(duration) or 0

            if st > 0 and dur > 0 then
                local rem = (st + dur) - now
                if rem > 0 and rem <= 3600 then
                    exp = st + dur
                    if NS.IsSummonedHawkName(totemName) and dur >= 5 and dur <= 60 then
                        learnedHawkDuration = dur
                    end
                end
            end

            if exp <= 0 and GetTotemTimeLeft then
                local okTL, tl = pcall(GetTotemTimeLeft, slot)
                if not okTL or IsSecret(tl) then
                    sawSecret = true
                elseif tl then
                    local tlNum = tonumber(tl) or 0
                    if tlNum > 0 then
                        exp = now + tlNum
                    end
                end
            end

            if exp > now then
                local safeIcon = (not IsSecret(icon) and icon) or 132158
                NoteSpellMeta(totemName, safeIcon, dur)
                results[#results + 1] = {
                    name = totemName,
                    icon = safeIcon,
                    expirationTime = exp,
                    duration = dur,
                    slot = slot,
                    isTotem = true,
                }
            end
        end
    end

    return results, sawSecret
end

-- Aktive beschworene Falken filtern (mit Kampf-Cache falls GetTotemInfo im Kampf secret ist)
function NS.ScanSummonedHawks(totems, sawSecret)
    local now = GetTime()
    local allTotems, wasSecret = totems, sawSecret
    if allTotems == nil then
        allTotems, wasSecret = NS.ScanActiveTotems()
    end

    local results = {}
    for _, t in ipairs(allTotems) do
        if NS.IsSummonedHawkName(t.name) then
            results[#results + 1] = {
                name = "Falke",
                icon = t.icon or 132158,
                expirationTime = t.expirationTime,
                slot = t.slot,
                isHawk = true,
            }
        end
    end

    -- Wenn GetTotemInfo im Kampf secret war, oder kurz nach dem Wirken (< 1.5s), oder im Kampf mit leerem Ergebnis:
    -- Echte lesbare Server-Falken IMMER bevorzugen; Kampf-Cache nur für fehlende/geheime Slots nutzen.
    if #results > 0 then
        if wasSecret and #results < 2 then
            PruneExpiredCombatHawks(now)
            local usedSlots = {}
            for _, h in ipairs(results) do
                if h.slot then usedSlots[h.slot] = true end
            end
            for _, h in ipairs(combatHawks) do
                if #results >= 2 then break end
                if (h.expirationTime or 0) > now and not (h.slot and usedSlots[h.slot]) then
                    results[#results + 1] = {
                        name = "Falke",
                        icon = h.icon or 132158,
                        expirationTime = h.expirationTime,
                        slot = h.slot,
                        isHawk = true,
                    }
                    if h.slot then usedSlots[h.slot] = true end
                end
            end
        end
        combatHawks = {}
        for _, h in ipairs(results) do
            combatHawks[#combatHawks + 1] = {
                name = "Falke",
                icon = h.icon,
                expirationTime = h.expirationTime,
                slot = h.slot,
                isHawk = true,
            }
        end
    elseif wasSecret or (InCombatLockdown and InCombatLockdown()) or (now - lastCastHawkTime) < 1.5 then
        PruneExpiredCombatHawks(now)
        results = {}
        for _, h in ipairs(combatHawks) do
            results[#results + 1] = {
                name = "Falke",
                icon = h.icon or 132158,
                expirationTime = h.expirationTime,
                slot = h.slot,
                isHawk = true,
            }
        end
    else
        combatHawks = {}
    end

    table.sort(results, function(a, b)
        return (a.expirationTime or 0) < (b.expirationTime or 0)
    end)
    return results
end

-- Generischer Aura-Scanner für beliebige Einheit (player, pet, target, focus, nameplateX) und Filter (HELPFUL / HARMFUL / HARMFUL|PLAYER)
local lastKnownCache = {}
local secretAuraTimerCache = {}

function NS.ScanUnitAuras(unit, filter)
    local results = {}
    if not unit or not UnitExists(unit) then return results, false end

    local cacheKey = unit .. ":" .. filter
    local sawSecret = false
    local now = GetTime()
    local presentTimerKeys = {}

    local function PushAura(name, icon, duration, expirationTime, sourceUnit, spellId, auraInstanceID, isFromPlayerOrPet, index)
        if not name or IsSecret(name) or type(name) ~= "string" or name == "" then
            sawSecret = true
            return
        end

        local safeSpellId = (spellId ~= nil and not IsSecret(spellId)) and spellId or nil
        local safeInstanceId = (auraInstanceID ~= nil and not IsSecret(auraInstanceID)) and auraInstanceID or nil
        local safeIcon = (icon ~= nil and not IsSecret(icon)) and icon or NS.ResolveSpellIcon(name)

        local safeDur, safeExp = 0, 0
        if not IsSecret(duration, expirationTime) then
            safeDur = tonumber(duration) or 0
            safeExp = tonumber(expirationTime) or 0
            if safeDur > 0 and safeExp > 0 and safeExp <= now then
                return
            end
        else
            sawSecret = true
            -- Falls Laufzeit im Kampf secret ist, aber der Name lesbar ist:
            -- echten Cast-Timer bevorzugen, sonst lokalen Fallback-Timer einmalig nutzen
            local castEntry = combatCastAuras[string.lower(name)]
            if castEntry and castEntry.expirationTime and castEntry.expirationTime > now then
                safeDur = castEntry.duration or ResolveSpellDuration(name) or 0
                safeExp = castEntry.expirationTime
            else
                local fallbackDur = ResolveSpellDuration(name)
                if fallbackDur and fallbackDur > 0 then
                    local tKey = cacheKey .. ":" .. tostring(safeInstanceId or safeSpellId or string.lower(name))
                    presentTimerKeys[tKey] = true
                    local cached = secretAuraTimerCache[tKey]
                    if not cached then
                        cached = { exp = now + fallbackDur, dur = fallbackDur }
                        secretAuraTimerCache[tKey] = cached
                    end
                    if cached.exp <= now then
                        return
                    end
                    safeDur = cached.dur
                    safeExp = cached.exp
                end
            end
        end

        -- Strikte Besitzer-Prüfung: NUR eigener Spieler oder eigener Begleiter (niemals Gruppenmitglieder!)
        -- Hinweis: Boden-Fallen (z. B. Eiskältefalle) haben in Classic/Forever oft sourceUnit = nil / GameObject-GUID.
        local isMine, sourceKnown, isForeignPlayer = ResolveAuraOwnership(unit, filter, sourceUnit, isFromPlayerOrPet, safeInstanceId)

        NoteSpellMeta(name, safeIcon, safeDur, safeSpellId)
        results[#results + 1] = {
            name = name,
            icon = safeIcon,
            duration = safeDur,
            expirationTime = safeExp,
            spellId = safeSpellId,
            auraInstanceID = safeInstanceId,
            isMine = isMine,
            sourceKnown = sourceKnown,
            isForeignPlayer = isForeignPlayer,
            unit = unit,
            filter = filter,
            index = index,
        }
    end

    local rawList, rawSecret, allApisFailed = CollectRawUnitAuras(unit, filter)
    if rawSecret then sawSecret = true end
    for i, aura in ipairs(rawList) do
        if IsSecret(aura) or type(aura) ~= "table" then
            sawSecret = true
        else
            local okP, aName, aIcon, aDur, aExp, aSrc, aId, aInst, aFromPP = pcall(function()
                return aura.name, aura.icon, aura.duration, aura.expirationTime, aura.sourceUnit, aura.spellId, aura.auraInstanceID, aura.isFromPlayerOrPlayerPet
            end)
            if okP then
                PushAura(aName, aIcon, aDur, aExp, aSrc, aId, aInst, aFromPP, i)
            else
                sawSecret = true
            end
        end
    end

    -- Nicht mehr vorhandene Secret-Aura-Timer für diese Einheit/Filter entfernen
    local prefix = cacheKey .. ":"
    for k in pairs(secretAuraTimerCache) do
        if k:sub(1, #prefix) == prefix and not presentTimerKeys[k] then
            secretAuraTimerCache[k] = nil
        end
    end

    if sawSecret and #results == 0 and lastKnownCache[cacheKey] then
        local kept = {}
        for _, a in ipairs(lastKnownCache[cacheKey]) do
            if a.duration == 0 or (a.expirationTime and a.expirationTime > now) then
                kept[#kept + 1] = a
            end
        end
        return kept, true
    end

    if not sawSecret then
        lastKnownCache[cacheKey] = results
    end
    return results, sawSecret
end

-- Entfernte unbenutzte ScanQuickAddAuras-Funktion (nur kuratierte Jäger-Liste erlaubt)
local function MatchesEntry(aura, query)
    if not aura or not aura.name or not query or query == "" then
        return false
    end
    local num = tonumber(query)
    if num then
        return aura.spellId == num
    end
    local auraLower = string.lower(aura.name)
    local qLower = string.lower(query)
    if auraLower:find(qLower, 1, true) ~= nil then
        return true
    end
    local preset = NS.FindHunterPreset(query)
    if preset then
        if auraLower:find(string.lower(preset.q), 1, true) ~= nil then
            return true
        end
        if preset.aliases then
            for _, alias in ipairs(preset.aliases) do
                if auraLower:find(string.lower(alias), 1, true) ~= nil then
                    return true
                end
            end
        end
    end
    return false
end

-- Prüft, ob der Spieler aktuell irgendeinen Aspekt-Buff aktiv hat
local enteredWorld = false
local lastKnownHasAspect = true
local lastKnownAspectName = nil
local lastKnownAspectInstanceID = nil
local lastKnownPlayerAuraIDs = {}
local hasBaselinePlayerAuraIDs = false
local lastAspectRemovedTime = 0
local lastAspectCastTime = 0
local aspectLoginGraceUntil = 0

local function IsPossibleAspectCandidate(aura, requireZeroDuration)
    if type(aura) ~= "table" or IsSecret(aura) then
        return not requireZeroDuration
    end
    if aura.isHarmful ~= nil and not IsSecret(aura.isHarmful) and aura.isHarmful == true then
        return false
    end
    local dur = aura.duration
    if dur ~= nil and not IsSecret(dur) and type(dur) == "number" then
        if dur > 0 then
            return false
        end
        if dur == 0 then
            return true
        end
    end
    return not requireZeroDuration
end

local function PickAspectCandidate(newAuraIDs, requireZeroDuration)
    for _, item in ipairs(newAuraIDs) do
        local a = item.aura
        if type(a) == "table" and not IsSecret(a) and a.duration ~= nil and not IsSecret(a.duration) and a.duration == 0 then
            if IsPossibleAspectCandidate(a, true) then
                return item
            end
        end
    end
    if not requireZeroDuration then
        for _, item in ipairs(newAuraIDs) do
            if IsPossibleAspectCandidate(item.aura, false) then
                return item
            end
        end
    end
    return nil
end

local function SyncAspectState(forceAllowEmpty)
    if not enteredWorld then
        return lastKnownHasAspect
    end

    -- A) Haltungs-/Aspekt-Leiste prüfen
    local shapeshiftActive = false
    local shapeshiftName = nil
    if GetNumShapeshiftForms and GetShapeshiftFormInfo then
        local okN, numForms = pcall(GetNumShapeshiftForms)
        if okN and type(numForms) == "number" and not IsSecret(numForms) and numForms > 0 then
            local sawAspectForm = false
            local sawSecretForm = false
            for i = 1, numForms do
                local okF, _, active, _, spellId = pcall(GetShapeshiftFormInfo, i)
                if not okF or IsSecret(active) then
                    sawSecretForm = true
                else
                    local sName = nil
                    if spellId ~= nil and not IsSecret(spellId) then
                        sName = castIdToName[spellId]
                        if not sName and C_Spell and C_Spell.GetSpellName then
                            local okS, n = pcall(C_Spell.GetSpellName, spellId)
                            if okS and not IsSecret(n) and type(n) == "string" then sName = n end
                        elseif not sName and GetSpellInfo then
                            local okS, n = pcall(GetSpellInfo, spellId)
                            if okS and not IsSecret(n) and type(n) == "string" then sName = n end
                        end
                    end
                    local isAspectForm = IsAspectNameOrId(sName, spellId) or (spellId == nil)
                    if IsSecret(spellId) then
                        sawSecretForm = true
                    elseif isAspectForm then
                        sawAspectForm = true
                    end
                    if active == true and (isAspectForm or IsSecret(spellId)) then
                        shapeshiftActive = true
                        if type(sName) == "string" and sName ~= "" then
                            shapeshiftName = sName
                        end
                        break
                    end
                end
            end
            if sawAspectForm and not sawSecretForm and not shapeshiftActive then
                lastKnownHasAspect = false
                lastKnownAspectName = nil
                lastKnownAspectInstanceID = nil
                return false
            end
        end
    end

    -- B) Alle "player" HELPFUL-Auren in einem Durchlauf scannen (inkl. auraInstanceIDs)
    local sawSecret = false
    local sawSecretInstanceID = false
    local totalAuras = 0
    local currentPlayerAuraIDs = {}
    local foundReadableAspect = false
    local foundName = shapeshiftName
    local foundInstanceID = nil

    local rawPlayerAuras, pSec, pAllFailed, pHasAllIds = CollectRawUnitAuras("player", "HELPFUL")
    if pSec then sawSecret = true end
    if pAllFailed or not pHasAllIds then sawSecretInstanceID = true end
    for _, aura in ipairs(rawPlayerAuras) do
        totalAuras = totalAuras + 1
        if IsSecret(aura) or type(aura) ~= "table" then
            sawSecret = true
            sawSecretInstanceID = true
        else
            local instId = SafeField(aura, "auraInstanceID")
            if instId ~= nil then
                currentPlayerAuraIDs[instId] = aura
            else
                sawSecretInstanceID = true
            end
            local aName, aNameSec = SafeField(aura, "name")
            local aId, aIdSec = SafeField(aura, "spellId")
            if IsAspectNameOrId(aName, aId) then
                foundReadableAspect = true
                if type(aName) == "string" then
                    foundName = aName
                end
                if instId ~= nil then
                    foundInstanceID = instId
                end
            elseif aNameSec and (aId == nil or aIdSec) then
                sawSecret = true
            end
        end
    end

    -- Direkte Abfrage per Namen / SpellID, falls im Index nicht lesbar
    -- Im Kampf überspringen, wenn alle Polling-APIs bereits blockiert sind (spart 35+ sinnlose Calls pro Event)
    if not foundReadableAspect and not (pAllFailed and SafeBool(InCombatLockdown)) and type(C_UnitAuras) == "table" then
        if C_UnitAuras.GetAuraDataBySpellName then
            for _, name in ipairs(ASPECT_NAMES) do
                local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, "player", name, "HELPFUL")
                if ok and aura ~= nil then
                    foundReadableAspect = true
                    foundName = name
                    if type(aura) == "table" and not IsSecret(aura) and aura.auraInstanceID ~= nil and not IsSecret(aura.auraInstanceID) then
                        foundInstanceID = aura.auraInstanceID
                    end
                    break
                end
            end
        end
        if not foundReadableAspect and C_UnitAuras.GetPlayerAuraBySpellID then
            for id in pairs(ASPECT_SPELL_IDS) do
                local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
                if ok and aura ~= nil then
                    foundReadableAspect = true
                    if type(aura) == "table" and not IsSecret(aura) and aura.auraInstanceID ~= nil and not IsSecret(aura.auraInstanceID) then
                        foundInstanceID = aura.auraInstanceID
                    end
                    break
                end
            end
        end
    end

    local newAuraIDs = {}
    if hasBaselinePlayerAuraIDs and not sawSecretInstanceID then
        for id, aura in pairs(currentPlayerAuraIDs) do
            if lastKnownPlayerAuraIDs[id] == nil then
                newAuraIDs[#newAuraIDs + 1] = { id = id, aura = aura }
            end
        end
    end
    lastKnownPlayerAuraIDs = currentPlayerAuraIDs
    hasBaselinePlayerAuraIDs = (not sawSecretInstanceID)

    -- C) Aspekt-Zustand auflösen
    -- Fall 1: Lesbarer Aspekt oder aktive Haltungsleiste
    if shapeshiftActive or foundReadableAspect then
        lastKnownHasAspect = true
        if type(foundName) == "string" and foundName ~= "" then
            lastKnownAspectName = string.lower(foundName)
        end
        if foundInstanceID ~= nil then
            lastKnownAspectInstanceID = foundInstanceID
        end
        lastAspectRemovedTime = 0
        return true
    end

    -- Fall 2: Alle Spieler-Buffs lesbar und keiner war ein Aspekt
    if not sawSecret then
        local allowEmpty = forceAllowEmpty or (GetTime() >= aspectLoginGraceUntil)
        if totalAuras == 0 and not allowEmpty then
            return lastKnownHasAspect
        end
        lastKnownHasAspect = false
        lastKnownAspectName = nil
        lastKnownAspectInstanceID = nil
        return false
    end

    -- Fall 3: Namen im Kampf secret, aber auraInstanceIDs lesbar -> Wegklicken & Wechsel erkennen!
    if not sawSecretInstanceID then
        local now = GetTime()
        if lastKnownAspectInstanceID ~= nil then
            local stillThere = (currentPlayerAuraIDs[lastKnownAspectInstanceID] ~= nil)
            if not stillThere and type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraDataByAuraInstanceID then
                local okI, instAura = pcall(C_UnitAuras.GetAuraDataByAuraInstanceID, "player", lastKnownAspectInstanceID)
                if okI and instAura ~= nil then
                    stillThere = true
                end
            end
            if stillThere then
                lastKnownHasAspect = true
                return true
            end

            -- Bisherige Aspekt-InstanceID ist weg: prüfen, ob im selben Tick ein neuer Aspekt kam
            local rep = PickAspectCandidate(newAuraIDs, false)
            if rep then
                lastKnownAspectInstanceID = rep.id
                lastKnownHasAspect = true
                lastAspectRemovedTime = 0
                return true
            end

            -- Kein Ersatz -> Aspekt wurde im Kampf weggeklickt / deaktiviert!
            lastKnownAspectInstanceID = nil
            lastKnownHasAspect = false
            lastKnownAspectName = nil
            lastAspectRemovedTime = now
            return false
        else
            if lastAspectRemovedTime > 0 and (now - lastAspectRemovedTime) <= 0.35 then
                local rep = PickAspectCandidate(newAuraIDs, false)
                if rep then
                    lastKnownAspectInstanceID = rep.id
                    lastKnownHasAspect = true
                    lastAspectRemovedTime = 0
                    return true
                end
            end
            if lastAspectCastTime > 0 and (now - lastAspectCastTime) <= 0.35 then
                local rep = PickAspectCandidate(newAuraIDs, false)
                if rep then
                    lastKnownAspectInstanceID = rep.id
                    lastKnownHasAspect = true
                    lastAspectCastTime = 0
                    return true
                end
            end
            if not lastKnownHasAspect and lastSecretPlayerCastTime > 0 and (now - lastSecretPlayerCastTime) <= 0.30 then
                local rep = PickAspectCandidate(newAuraIDs, true)
                if rep then
                    lastKnownAspectInstanceID = rep.id
                    lastKnownHasAspect = true
                    return true
                end
            end
            return lastKnownHasAspect
        end
    end

    -- Fall 4: Sowohl Namen als auch InstanceIDs secret -> letzten Zustand beibehalten
    return lastKnownHasAspect
end

function NS.IsAspectMissing()
    if not NS.db or not NS.db.warnMissingAspect then return false end
    if NS.testMode then return true end
    if not enteredWorld then return false end

    -- Aspekt-Status auch bei Reittier/Tod/Flug aktuell halten, damit nach dem Abmounten kein falscher Zustand bleibt
    local hasAspect = SyncAspectState(false)

    if SafeBool(UnitIsDeadOrGhost, "player") then return false end
    if SafeBool(IsMounted) then return false end
    if SafeBool(UnitOnTaxi, "player") then return false end

    return not hasAspect
end

-- Prüft, ob ein konfigurierter Eintrag das Beschwören der Falken steuert
function NS.IsHawkConfigEntry(cfg)
    if not cfg or not cfg.enabled or not cfg.query or cfg.query == "" then
        return false
    end
    local src = cfg.source or "any"
    if src ~= "totem" and src ~= "any" then
        return false
    end
    return NS.IsSummonedHawkName(cfg.query)
end

-- Prüft ob überhaupt zusätzliche Aura-basierte Buffs/Debuffs aktiv konfiguriert sind
function NS.HasEnabledCustomBuffs()
    if not NS.db or not NS.db.buffs then return false end
    for _, cfg in ipairs(NS.db.buffs) do
        if cfg.enabled and cfg.query and cfg.query ~= "" and (cfg.source or "any") ~= "totem" then
            return true
        end
    end
    return false
end

-- Liefert realistische Vorschau-Einträge für den Testmodus (mit echten Zauber-Icons)
function NS.GetTestDisplayEntries()
    local entries = {}
    local db = NS.db
    local addedHawk = false

    if db and db.buffs then
        for idx, cfg in ipairs(db.buffs) do
            if cfg.enabled and cfg.query and cfg.query ~= "" then
                if NS.IsHawkConfigEntry(cfg) then
                    if not addedHawk then
                        addedHawk = true
                        local hawkIcon = NS.ResolveSpellIcon(cfg.query)
                        entries[#entries + 1] = {
                            name = "Falke",
                            icon = hawkIcon,
                            isPreview = true,
                            previewRemaining = 12,
                            isHawk = true,
                            isEnemy = false,
                            isCC = false,
                        }
                        entries[#entries + 1] = {
                            name = "Falke",
                            icon = hawkIcon,
                            isPreview = true,
                            previewRemaining = 17,
                            isHawk = true,
                            isEnemy = false,
                            isCC = false,
                        }
                    end
                else
                    entries[#entries + 1] = {
                        name = cfg.query,
                        icon = NS.ResolveSpellIcon(cfg.query),
                        isPreview = true,
                        previewRemaining = 10 + ((idx * 4) % 15),
                        isHawk = false,
                        isEnemy = IsEnemyConfig(cfg),
                        isCC = IsCCConfig(cfg),
                    }
                end
            end
        end
    end

    if #entries == 0 then
        local hawkIcon = NS.ResolveSpellIcon("Falke beschwören")
        entries = {
            { name = "Falke", icon = hawkIcon, isPreview = true, previewRemaining = 12, isHawk = true, isEnemy = false, isCC = false },
            { name = "Falke", icon = hawkIcon, isPreview = true, previewRemaining = 17, isHawk = true, isEnemy = false, isCC = false },
            { name = "Schlangenbiss", icon = NS.ResolveSpellIcon("Schlangenbiss"), isPreview = true, previewRemaining = 15, isHawk = false, isEnemy = true, isCC = false },
        }
    end

    while #entries > NS.MAX_TRACKED_ITEMS do
        table.remove(entries)
    end

    return entries
end

-- Liefert alle aktuell aktiven Einträge aus der überwachten Liste (max. 10)
function NS.GetActiveDisplayEntries()
    local entries = {}
    local db = NS.db
    local now = GetTime()

    if not db or not db.buffs or #db.buffs == 0 then
        return entries
    end

    -- Abgelaufene Kampf-Zauber (Spieler/Pet & pro Ziel) bereinigen
    for k, c in pairs(combatCastAuras) do
        if (c.expirationTime or 0) <= now then
            combatCastAuras[k] = nil
        end
    end
    for tKey, map in pairs(combatTargetCasts) do
        local anyLeft = false
        for k, c in pairs(map) do
            if not c.confirmed and now > (c.pendingUntil or 0) then
                map[k] = nil
            elseif (c.expirationTime or 0) <= now then
                map[k] = nil
            else
                if c.pendingRefresh and now > (c.pendingRefresh.pendingUntil or 0) then
                    c.pendingRefresh = nil
                end
                anyLeft = true
            end
        end
        if not anyLeft then
            combatTargetCasts[tKey] = nil
        end
    end

    -- Nur die wirklich benötigten Quellen & Einheiten scannen
    local needHawks, needTotems, needPlayer, needPet, needTarget = false, false, false, false, false
    for _, cfg in ipairs(db.buffs) do
        if cfg.enabled and cfg.query and cfg.query ~= "" then
            if NS.IsHawkConfigEntry(cfg) then
                needHawks = true
                needTotems = true
            else
                local src = cfg.source or "any"
                if src == "any" then
                    needPlayer, needPet, needTarget, needTotems = true, true, true, true
                elseif src == "totem" then
                    needTotems = true
                elseif src == "player" then
                    needPlayer = true
                elseif src == "pet" then
                    needPet = true
                elseif src == "target" then
                    needTarget = true
                end
            end
        end
    end

    local totems, sawTotemSecret = {}, false
    if needTotems then
        totems, sawTotemSecret = NS.ScanActiveTotems()
    end

    if needHawks then
        for _, h in ipairs(NS.ScanSummonedHawks(totems, sawTotemSecret)) do
            h.isEnemy = false
            entries[#entries + 1] = h
        end
    end

    local playerAuras, sawPlayerSecret = {}, false
    if needPlayer then
        local h, s1 = NS.ScanUnitAuras("player", "HELPFUL")
        local d, s2 = NS.ScanUnitAuras("player", "HARMFUL")
        sawPlayerSecret = s1 or s2
        for _, a in ipairs(h) do playerAuras[#playerAuras + 1] = a end
        for _, a in ipairs(d) do playerAuras[#playerAuras + 1] = a end
    end

    local petAuras, sawPetSecret = {}, false
    if needPet and UnitExists("pet") then
        local h, s1 = NS.ScanUnitAuras("pet", "HELPFUL")
        local d, s2 = NS.ScanUnitAuras("pet", "HARMFUL")
        sawPetSecret = s1 or s2
        for _, a in ipairs(h) do petAuras[#petAuras + 1] = a end
        for _, a in ipairs(d) do petAuras[#petAuras + 1] = a end
    end

    -- Gegner-Auren: NUR aktuelles Ziel ("target"), lebendig, nicht in Gruppe/Raid!
    -- Strikt nur eigene Debuffs/Stiche – niemals von Gruppenmitgliedern!
    local enemyAuras, unknownSourceEnemyAuras, sawTargetSecret, sawOwnTargetSecret = {}, {}, false, false
    local currentTargetKey = nil
    local targetIsLiveEnemy = false

    if needTarget and SafeBool(UnitExists, "target")
        and not SafeBool(UnitIsDeadOrGhost, "target")
        and not (SafeBool(UnitInParty, "target") or SafeBool(UnitInRaid, "target")) then

        targetIsLiveEnemy = true
        currentTargetKey = GetCurrentTargetKey()
        local seenPerUnit = {}

        local ownHarm, sOwn = NS.ScanUnitAuras("target", "HARMFUL|PLAYER")
        if sOwn then
            sawTargetSecret = true
            sawOwnTargetSecret = true
        end
        for _, a in ipairs(ownHarm) do
            local k = tostring(a.auraInstanceID or string.lower(a.name or ""))
            if not seenPerUnit[k] then
                seenPerUnit[k] = true
                a.unitGUID = currentTargetKey
                a.isEnemy = true
                enemyAuras[#enemyAuras + 1] = a
            end
        end

        local allHarm, sAll = NS.ScanUnitAuras("target", "HARMFUL")
        if sAll then sawTargetSecret = true end
        for _, a in ipairs(allHarm) do
            local k = tostring(a.auraInstanceID or string.lower(a.name or ""))
            if a.isMine then
                if not seenPerUnit[k] then
                    seenPerUnit[k] = true
                    a.unitGUID = currentTargetKey
                    a.isEnemy = true
                    enemyAuras[#enemyAuras + 1] = a
                end
            elseif not a.isForeignPlayer then
                if not seenPerUnit[k] then
                    seenPerUnit[k] = true
                    a.unitGUID = currentTargetKey
                    a.isEnemy = true
                    unknownSourceEnemyAuras[#unknownSourceEnemyAuras + 1] = a
                end
            end
        end

        if not SafeBool(UnitIsFriend, "player", "target") then
            local helpList, sHelp = NS.ScanUnitAuras("target", "HELPFUL")
            if sHelp then sawTargetSecret = true end
            for _, a in ipairs(helpList) do
                a.unitGUID = currentTargetKey
                a.isEnemy = true
                enemyAuras[#enemyAuras + 1] = a
            end
        end
    end

    local seenEntry = {}
    local seenNames = {}

    local function TryMatchList(list, cfg, isEnemyEntry)
        for _, aura in ipairs(list) do
            if MatchesEntry(aura, cfg.query) then
                local dedupKey = tostring(aura.unitGUID or aura.unit or "totem") .. ":" .. tostring(aura.spellId or aura.name) .. ":" .. tostring(aura.auraInstanceID or aura.index or aura.slot or 0)
                if not seenEntry[dedupKey] then
                    seenEntry[dedupKey] = true
                    local lowerName = string.lower(aura.name or "")
                    seenNames[lowerName] = true
                    local castMap = isEnemyEntry and (currentTargetKey and combatTargetCasts[currentTargetKey]) or combatCastAuras
                    if isEnemyEntry and IsFreezingTrapSpell(aura.name, aura.spellId) then
                        armedFreezingTrap = nil
                        if currentTargetKey then
                            combatTargetCasts[currentTargetKey] = combatTargetCasts[currentTargetKey] or {}
                            castMap = combatTargetCasts[currentTargetKey]
                            local durVal = (aura.duration and aura.duration > 0) and aura.duration or ResolveFreezingTrapDuration(aura.spellId, aura.name)
                            local expVal = (aura.expirationTime and aura.expirationTime > now) and aura.expirationTime or (now + durVal)
                            castMap[lowerName] = castMap[lowerName] or {
                                name = aura.name,
                                spellId = aura.spellId,
                                icon = aura.icon or NS.ResolveSpellIcon(aura.name),
                                duration = durVal,
                                castTime = now,
                                expirationTime = expVal,
                                confirmed = true,
                                allowUnknownSource = true,
                                usesAllHarmfulPool = not (aura.isMine and true or false),
                            }
                        end
                    end
                    if castMap and castMap[lowerName] then
                        castMap[lowerName].confirmed = true
                        castMap[lowerName].pendingRefresh = nil
                        if aura.auraInstanceID ~= nil then
                            castMap[lowerName].auraInstanceID = aura.auraInstanceID
                        end
                        if aura.expirationTime and aura.expirationTime > now then
                            castMap[lowerName].expirationTime = aura.expirationTime
                        end
                        if aura.icon then
                            castMap[lowerName].icon = aura.icon
                        end
                        if isEnemyEntry and aura.usesAllHarmfulPool ~= nil then
                            castMap[lowerName].usesAllHarmfulPool = aura.usesAllHarmfulPool
                        elseif isEnemyEntry and not aura.isMine then
                            castMap[lowerName].usesAllHarmfulPool = true
                        end
                    end
                    if not ((aura.duration and aura.duration > 0) and (aura.expirationTime and aura.expirationTime > 0 and aura.expirationTime <= now)) then
                        entries[#entries + 1] = {
                            name = aura.name,
                            icon = aura.icon or NS.ResolveSpellIcon(aura.name),
                            expirationTime = aura.expirationTime or 0,
                            duration = aura.duration or 0,
                            isHawk = false,
                            isEnemy = isEnemyEntry and true or false,
                            isCC = IsCCConfig(cfg),
                        }
                    end
                end
            end
        end
    end

    -- Außerhalb des Kampfes mit vollständig lesbaren Auren: abgelaufene/weggeklickte Spieler- & Pet-Buffs bereinigen
    if not InCombatLockdown() then
        local petReady = UnitExists("pet") and not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("pet"))
        for k, cast in pairs(combatCastAuras) do
            if (now - (cast.castTime or 0)) > 1.5 then
                local ownerSrc = nil
                for _, cfg in ipairs(db.buffs) do
                    if cfg.enabled and (cfg.source == "player" or cfg.source == "pet") and MatchesEntry(cast, cfg.query) then
                        ownerSrc = cfg.source
                        break
                    end
                end
                if ownerSrc == "player" and needPlayer and not sawPlayerSecret then
                    local foundReal = false
                    for _, a in ipairs(playerAuras) do
                        if string.lower(a.name or "") == k then
                            foundReal = true
                            break
                        end
                    end
                    if not foundReal then
                        combatCastAuras[k] = nil
                    end
                elseif ownerSrc == "pet" and needPet and (not petReady or not sawPetSecret) then
                    local foundReal = false
                    if petReady then
                        for _, a in ipairs(petAuras) do
                            if string.lower(a.name or "") == k then
                                foundReal = true
                                break
                            end
                        end
                    end
                    if not foundReal then
                        combatCastAuras[k] = nil
                    end
                end
            end
        end
    end

    if not InCombatLockdown() and targetIsLiveEnemy and currentTargetKey and not sawTargetSecret and combatTargetCasts[currentTargetKey] then
        for k, cast in pairs(combatTargetCasts[currentTargetKey]) do
            local foundReal = false
            for _, a in ipairs(enemyAuras) do
                if string.lower(a.name or "") == k then
                    foundReal = true
                    break
                end
            end
            if not foundReal and cast.allowUnknownSource then
                for _, a in ipairs(unknownSourceEnemyAuras) do
                    if string.lower(a.name or "") == k then
                        foundReal = true
                        break
                    end
                end
            end
            if not foundReal and (now - (cast.castTime or 0)) > 1.5 then
                combatTargetCasts[currentTargetKey][k] = nil
            end
        end
    end

    for _, cfg in ipairs(db.buffs) do
        if cfg.enabled and cfg.query and cfg.query ~= "" and not NS.IsHawkConfigEntry(cfg) then
            local src = cfg.source or "any"
            if src == "player" or src == "any" then
                TryMatchList(playerAuras, cfg, false)
            end
            if src == "pet" or src == "any" then
                TryMatchList(petAuras, cfg, false)
            end
            if src == "target" or src == "any" then
                TryMatchList(enemyAuras, cfg, true)
                if AllowsUnknownSourceConfig(cfg) then
                    TryMatchList(unknownSourceEnemyAuras, cfg, true)
                end
            end
            -- Auch aktive Nicht-Falken-Totems am Boden mitprüfen
            if src == "totem" or src == "any" then
                for _, t in ipairs(totems) do
                    if not NS.IsSummonedHawkName(t.name) and MatchesEntry(t, cfg.query) then
                        local dedupKey = "totem:" .. tostring(t.slot)
                        if not seenEntry[dedupKey] then
                            seenEntry[dedupKey] = true
                            seenNames[string.lower(t.name or "")] = true
                            entries[#entries + 1] = {
                                name = t.name,
                                icon = t.icon or NS.ResolveSpellIcon(t.name),
                                expirationTime = t.expirationTime or 0,
                                duration = t.duration or 0,
                                isHawk = false,
                                isEnemy = false,
                            }
                        end
                    end
                end
            end

            -- Kampf-Fallback über UNIT_SPELLCAST_SUCCEEDED / scharfe Eiskältefalle:
            if IsEnemyConfig(cfg) then
                -- Stiche / Gegner-DoTs / CC NUR anzeigen, wenn das betreffende Ziel gerade anvisiert ist
                -- und der Debuff tatsächlich am Ziel bestätigt wurde (nie bei Immun/Widerstanden/Verfehlt!)
                local allowEnemySecretFallback = sawOwnTargetSecret or sawTargetSecret or (InCombatLockdown and InCombatLockdown())
                if targetIsLiveEnemy and currentTargetKey and combatTargetCasts[currentTargetKey] and allowEnemySecretFallback then
                    for k, cast in pairs(combatTargetCasts[currentTargetKey]) do
                        if cast.confirmed and (cast.expirationTime or 0) > now and not seenNames[k] and MatchesEntry(cast, cfg.query) then
                            seenNames[k] = true
                            entries[#entries + 1] = {
                                name = cast.name,
                                icon = cast.icon or NS.ResolveSpellIcon(cast.name),
                                expirationTime = cast.expirationTime,
                                duration = cast.duration or 0,
                                isHawk = false,
                                isEnemy = true,
                                isCC = IsCCConfig(cfg),
                            }
                        end
                    end
                end
            else
                local allowCastFallback = InCombatLockdown()
                    or (src == "player" and sawPlayerSecret)
                    or (src == "pet" and sawPetSecret)
                    or (src == "any" and (sawPlayerSecret or sawPetSecret))

                for k, cast in pairs(combatCastAuras) do
                    if (cast.expirationTime or 0) > now and not seenNames[k] and MatchesEntry(cast, cfg.query) then
                        if allowCastFallback or (now - (cast.castTime or 0)) < 1.5 then
                            seenNames[k] = true
                            entries[#entries + 1] = {
                                name = cast.name,
                                icon = cast.icon or NS.ResolveSpellIcon(cast.name),
                                expirationTime = cast.expirationTime,
                                duration = cast.duration or 0,
                                isHawk = false,
                                isEnemy = false,
                            }
                        end
                    end
                end
            end
        end
    end

    -- Maximal 10 Zeilen gleichzeitig untereinander anzeigen
    while #entries > NS.MAX_TRACKED_ITEMS do
        table.remove(entries)
    end

    return entries
end

function NS.AddTrackedBuff(rawQuery, _)
    local preset = NS.FindHunterPreset(rawQuery)
    if not preset then
        return false, "Es können nur Effekte aus der Jäger-Liste hinzugefügt werden."
    end
    local q = preset.q
    local src = preset.src
    local lowerQ = string.lower(q)
    for _, item in ipairs(NS.db.buffs) do
        if string.lower(item.query or "") == lowerQ then
            item.source = src
            item.enabled = true
            NS.RefreshAll()
            return false, "Eintrag ist bereits in der Liste (aktiviert)."
        end
    end
    if #NS.db.buffs >= NS.MAX_TRACKED_ITEMS then
        return false, "Maximal " .. NS.MAX_TRACKED_ITEMS .. " Einträge möglich."
    end
    table.insert(NS.db.buffs, { query = q, source = src, enabled = true })
    NoteWatchedSpellIDs()
    NS.RefreshAll()
    return true, "Hinzugefügt: " .. q .. " (" .. (NS.SOURCE_LABELS[src] or src) .. ")"
end

function NS.RemoveTrackedBuff(index)
    if NS.db.buffs[index] then
        table.remove(NS.db.buffs, index)
        NS.RefreshAll()
    end
end

function NS.ResetPosition()
    NS.db.pos = DeepCopy(NS.DEFAULTS.pos)
    if NS.ApplyTrackerPosition then
        NS.ApplyTrackerPosition()
    end
end

function NS.RefreshAll()
    if NS.UpdateTracker then NS.UpdateTracker() end
    if NS.UpdateBreathTimer then NS.UpdateBreathTimer() end
    if NS.UpdateCombatAlert then NS.UpdateCombatAlert() end
    if NS.UpdateMinimapButton then NS.UpdateMinimapButton() end
    if NS.RefreshOptions then NS.RefreshOptions() end
end

local function InitDB()
    if type(DinoJaegerHelperDB) ~= "table" then
        DinoJaegerHelperDB = {}
    end

    local oldVer = DinoJaegerHelperDB.dbVersion or 0
    if oldVer < 2 then
        DinoJaegerHelperDB.buffs = {}
    end

    for k, v in pairs(NS.DEFAULTS) do
        if DinoJaegerHelperDB[k] == nil then
            DinoJaegerHelperDB[k] = DeepCopy(v)
        end
    end
    if type(DinoJaegerHelperDB.pos) ~= "table" then
        DinoJaegerHelperDB.pos = DeepCopy(NS.DEFAULTS.pos)
    end
    if type(DinoJaegerHelperDB.minimap) ~= "table" then
        DinoJaegerHelperDB.minimap = DeepCopy(NS.DEFAULTS.minimap)
    elseif DinoJaegerHelperDB.minimap.angle == 220 then
        -- Weg von Dino_Questfortschritt (222°) schieben
        DinoJaegerHelperDB.minimap.angle = 185
    end
    if type(DinoJaegerHelperDB.buffs) ~= "table" then
        DinoJaegerHelperDB.buffs = {}
    end

    -- Migration v3: Für Jäger "Falke beschwören" direkt in die reguläre Liste legen,
    -- damit man ihn normal ein-/ausschalten, entfernen oder wieder hinzufügen kann.
    if oldVer < 3 then
        if NS.GetPlayerClassFile() == "HUNTER" then
            local hasHawk = false
            for _, item in ipairs(DinoJaegerHelperDB.buffs) do
                if NS.IsSummonedHawkName(item.query) then
                    hasHawk = true
                    break
                end
            end
            if not hasHawk and #DinoJaegerHelperDB.buffs < NS.MAX_TRACKED_ITEMS then
                table.insert(DinoJaegerHelperDB.buffs, 1, {
                    query = "Falke beschwören",
                    source = "totem",
                    enabled = true,
                })
            end
        end
    end

    -- Migration v4: Nur noch zuverlässig trackbare Einträge aus der Jäger-Liste behalten
    -- (entfernt alte Fallen wie Eiskältefalle / Frostfalle sowie freie Einträge automatisch)
    if oldVer < 4 then
        local cleaned = {}
        local seen = {}
        for _, item in ipairs(DinoJaegerHelperDB.buffs) do
            local preset = NS.FindHunterPreset(item and item.query)
            if preset then
                local key = string.lower(preset.q)
                if not seen[key] then
                    seen[key] = true
                    cleaned[#cleaned + 1] = {
                        query = preset.q,
                        source = preset.src,
                        enabled = (item.enabled ~= false),
                    }
                end
            end
        end
        DinoJaegerHelperDB.buffs = cleaned
        DinoJaegerHelperDB.dbVersion = NS.DB_VERSION
    end

    while #DinoJaegerHelperDB.buffs > NS.MAX_TRACKED_ITEMS do
        table.remove(DinoJaegerHelperDB.buffs)
    end

    NS.db = DinoJaegerHelperDB
end

function NS.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33d17a[Dino Jaeger Helper]|r " .. tostring(msg))
end

SLASH_DINOJAEGERHELPER1 = "/djh"
SLASH_DINOJAEGERHELPER2 = "/dinojaegerhelper"
SLASH_DINOJAEGERHELPER3 = "/dh"
SlashCmdList["DINOJAEGERHELPER"] = function(msg)
    if not NS.IsHunter() or not NS.db then
        NS.Print("Dino Jaeger Helper ist nur für Jäger aktiv.")
        return
    end
    local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = string.lower(cmd or "")

    if cmd == "" or cmd == "config" or cmd == "options" or cmd == "menu" then
        if NS.ToggleOptions then NS.ToggleOptions() end
    elseif cmd == "lock" or cmd == "unlock" then
        NS.db.locked = not NS.db.locked
        NS.Print(NS.db.locked and "Fenster gesperrt." or "Fenster entsperrt – du kannst es jetzt verschieben.")
        NS.RefreshAll()
    elseif cmd == "reset" then
        NS.ResetPosition()
        NS.Print("Position neben dem Charakter zurückgesetzt.")
    elseif cmd == "add" then
        local _, info = NS.AddTrackedBuff(rest, "any")
        NS.Print(info)
    elseif cmd == "test" then
        NS.testMode = not NS.testMode
        NS.Print(NS.testMode and "Testmodus aktiviert." or "Testmodus deaktiviert.")
        NS.RefreshAll()
    elseif cmd == "debug" then
        local inC = InCombatLockdown and InCombatLockdown() or false
        local listParts = {}
        for _, cfg in ipairs(NS.db.buffs or {}) do
            listParts[#listParts + 1] = string.format("%s(%s%s)", tostring(cfg.query), tostring(cfg.source or "any"), cfg.enabled and "" or ",aus")
        end
        local aspectDiag = lastKnownHasAspect and ("aktiv(id=" .. tostring(lastKnownAspectInstanceID or "?") .. ")") or "fehlt"
        local trapDiag = armedFreezingTrap and string.format("scharf(%.0fs)", math.max(0, (armedFreezingTrap.expiresAt or 0) - GetTime())) or "aus"
        local tKeyDiag = GetCurrentTargetKey()
        local castSummary = {}
        if tKeyDiag and combatTargetCasts[tKeyDiag] then
            for ck, cv in pairs(combatTargetCasts[tKeyDiag]) do
                castSummary[#castSummary + 1] = string.format("%s:%s(id=%s,%.0fs)", tostring(ck), cv.confirmed and "ok" or "wait", tostring(cv.auraInstanceID or "?"), math.max(0, (cv.expirationTime or 0) - GetTime()))
            end
        end
        local recentSummary = {}
        for _, rc in ipairs(recentPlayerCasts) do
            recentSummary[#recentSummary + 1] = string.format("%s#%s", tostring(rc.name), tostring(rc.id))
        end
        NS.Print(string.format("Debug v%s | Kampf=%s | Aspekt=%s | Falle=%s | TargetKey=%s | TargetCasts=%s | LetzteCasts=%s | LastErr=%s | Liste: %s", NS.VERSION, tostring(inC), aspectDiag, trapDiag, tostring(tKeyDiag or "nil"), (#castSummary > 0 and table.concat(castSummary, ",") or "leer"), (#recentSummary > 0 and table.concat(recentSummary, ",") or "leer"), tostring(NS.lastError or "keiner"), (#listParts > 0 and table.concat(listParts, ", ") or "leer")))

        local maxSlots = MAX_TOTEMS or 4
        for slot = 1, maxSlots do
            local ok, have, name, _, dur = pcall(GetTotemInfo, slot)
            local ok2, tl = pcall(GetTotemTimeLeft, slot)
            if IsSecret(have, name) or (type(name) == "string" and name ~= "") then
                local nStr = IsSecret(name) and "(SECRET)" or tostring(name)
                local dStr = IsSecret(dur) and "(SECRET)" or tostring(dur)
                local tlStr = IsSecret(tl) and "(SECRET)" or tostring(tl)
                NS.Print(string.format("  Totem %d: %s dur=%s tl=%s", slot, nStr, dStr, tlStr))
            end
        end

        local function DumpAuras(unit, filter, onlyIfAny)
            if not UnitExists(unit) then
                if not onlyIfAny then NS.Print(string.format("  %s [%s]: kein Ziel", unit, filter)) end
                return 0
            end
            local get = type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraDataByIndex
            if not get then return 0 end
            local nowT = GetTime()
            local count = 0
            for i = 1, 10 do
                local ok, a = pcall(get, unit, i, filter)
                if not ok then NS.Print(string.format("  %s [%s] #%d: pcall error (%s)", unit, filter, i, tostring(a):sub(1, 90))); break end
                if not a then break end
                count = count + 1
                local nm = IsSecret(a.name) and "(SECRET)" or tostring(a.name)
                local aid = IsSecret(a.auraInstanceID) and "(SECRET)" or tostring(a.auraInstanceID)
                local su = IsSecret(a.sourceUnit) and "(SECRET)" or tostring(a.sourceUnit)
                local fp = IsSecret(a.isFromPlayerOrPlayerPet) and "(SECRET)" or tostring(a.isFromPlayerOrPlayerPet)
                local rem = IsSecret(a.expirationTime) and "(SECRET)" or string.format("%.1fs", math.max(0, (tonumber(a.expirationTime) or 0) - nowT))
                NS.Print(string.format("  %s [%s] #%d: %s id=%s src=%s mine=%s rem=%s", unit, filter, i, nm, aid, su, fp, rem))
            end
            if count == 0 and not onlyIfAny then
                NS.Print(string.format("  %s [%s]: 0 Auren", unit, filter))
            end
            return count
        end

        if UnitExists("target") then
            DumpAuras("target", "HARMFUL|PLAYER", false)
            DumpAuras("target", "HARMFUL", false)
            DumpAuras("target", "HARMFUL|CROWD_CONTROL", true)
            local uaOk = (type(C_UnitAuras) == "table" and C_UnitAuras.GetUnitAuras) and select(1, pcall(C_UnitAuras.GetUnitAuras, "target", "HARMFUL")) or "n/a"
            local slOk = (type(C_UnitAuras) == "table" and C_UnitAuras.GetAuraSlots) and select(1, pcall(C_UnitAuras.GetAuraSlots, "target", "HARMFUL")) or "n/a"
            local legOk = UnitAura and select(1, pcall(UnitAura, "target", 1, "HARMFUL")) or "n/a"
            NS.Print(string.format("  APIs: GetUnitAuras=%s GetAuraSlots=%s UnitAura=%s | LastTargetAura=%s", tostring(uaOk), tostring(slOk), tostring(legOk), tostring(lastTargetAuraEventDiag)))
        else
            NS.Print("  target: kein Ziel")
        end
        DumpAuras("player", "HELPFUL", false)
    else
        NS.Print("Befehle: |cffffffff/djh|r (Menü), |cffffffff/djh lock|r (Sperren/Verschieben), |cffffffff/djh test|r (Testmodus), |cffffffff/djh reset|r (Position)")
    end
end

function DinoJaegerHelper_OnCompartmentClick(_, buttonName)
    if not NS.IsHunter() or not NS.db then
        NS.Print("Dino Jaeger Helper ist nur für Jäger aktiv.")
        return
    end
    if buttonName == "RightButton" then
        NS.db.locked = not NS.db.locked
        NS.RefreshAll()
    else
        if NS.ToggleOptions then NS.ToggleOptions() end
    end
end

function DinoJaegerHelper_OnCompartmentEnter(_, menuButtonFrame)
    if not GameTooltip then return end
    GameTooltip:SetOwner(menuButtonFrame, "ANCHOR_LEFT")
    GameTooltip:AddLine("Dino Jaeger Helper", 0.2, 0.82, 0.48)
    GameTooltip:AddLine("Linksklick: Einstellungen öffnen", 1, 1, 1)
    GameTooltip:AddLine("Rechtsklick: Sperren / Verschieben", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end

function DinoJaegerHelper_OnCompartmentLeave()
    if GameTooltip then GameTooltip:Hide() end
end

local eventFrame = CreateFrame("Frame")
-- Events einzeln & abgesichert registrieren: kennt der Client ein Event nicht,
-- darf das NICHT das ganze Addon abbrechen.
local function SafeRegister(ev)
    local ok = pcall(eventFrame.RegisterEvent, eventFrame, ev)
    return ok
end
SafeRegister("ADDON_LOADED")
SafeRegister("PLAYER_ENTERING_WORLD")
SafeRegister("PLAYER_TOTEM_UPDATE")
SafeRegister("UNIT_SPELLCAST_SUCCEEDED")
SafeRegister("UNIT_AURA")
SafeRegister("PLAYER_TARGET_CHANGED")
SafeRegister("UNIT_HEALTH")
SafeRegister("UNIT_PET")
SafeRegister("PLAYER_REGEN_DISABLED")
SafeRegister("PLAYER_REGEN_ENABLED")
SafeRegister("UPDATE_SHAPESHIFT_FORM")
SafeRegister("PLAYER_ALIVE")
SafeRegister("PLAYER_UNGHOST")
SafeRegister("PLAYER_MOUNT_DISPLAY_CHANGED")
SafeRegister("MIRROR_TIMER_START")
SafeRegister("MIRROR_TIMER_STOP")
SafeRegister("MIRROR_TIMER_PAUSE")

local initialized = false

local function TryInitialize()
    if initialized then return true end
    local cls = NS.GetPlayerClassFile()
    if cls == nil then
        -- Falls UnitClass bei ADDON_LOADED noch nil ist, auf PLAYER_ENTERING_WORLD warten
        return false
    end
    if cls ~= "HUNTER" then
        eventFrame:UnregisterAllEvents()
        return false
    end
    initialized = true
    InitDB()
    -- Jeden Startschritt einzeln absichern: ein Fehler darf nicht Minimap-Button & Co. mitreißen
    local function SafeStep(label, fn)
        if not fn then return end
        local ok, err = pcall(fn)
        if not ok then
            NS.Print("|cffff5555Fehler in " .. label .. ":|r " .. tostring(err))
        end
    end
    SafeStep("Tracker", NS.CreateTracker)
    SafeStep("Atem-Timer", NS.CreateBreathTimer)
    SafeStep("Kampf-Meldung", NS.CreateCombatAlert)
    SafeStep("Menü", NS.CreateOptions)
    SafeStep("Minimap-Button", NS.CreateMinimapButton)
    SafeStep("Zauber-Cache", NoteWatchedSpellIDs)
    NS.inCombat = (InCombatLockdown and InCombatLockdown() and true or false)
        or (UnitAffectingCombat and UnitAffectingCombat("player") and true or false)
    SafeStep("Aktualisierung", NS.RefreshAll)
    SafeStep("Atem-Sync", NS.SyncBreathTimer)
    return true
end

local function HandleEvent(_, event, arg1, arg2, arg3, arg4, arg5, arg6)
    if event == "ADDON_LOADED" then
        if IsSecret(arg1) or arg1 ~= ADDON_NAME then return end
        TryInitialize()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if not IsSecret(arg1) and arg1 == "player" and NS.db then
            -- Secret-Check IMMER vor jedem Wahrheitstest (sonst Lua-Fehler im Kampf)
            local spellId
            if IsSecret(arg3) then
                lastSecretPlayerCastTime = GetTime()
            elseif type(arg3) == "number" then
                spellId = arg3
            elseif not IsSecret(arg2) and type(arg2) == "number" then
                spellId = arg2
            end
            local spellName
            if spellId then
                spellName = castIdToName[spellId]
                if not spellName then
                    if C_Spell and C_Spell.GetSpellName then
                        local ok, n = pcall(C_Spell.GetSpellName, spellId)
                        if ok and not IsSecret(n) then spellName = n end
                    elseif GetSpellInfo then
                        local ok, n = pcall(GetSpellInfo, spellId)
                        if ok and not IsSecret(n) then spellName = n end
                    end
                    if spellName and not InCombatLockdown() then
                        castIdToName[spellId] = spellName
                    end
                end
            end
            if spellId or spellName then
                table.insert(recentPlayerCasts, 1, { name = spellName or "?", id = spellId or "SECRET", t = GetTime() })
                while #recentPlayerCasts > 3 do table.remove(recentPlayerCasts) end
            end
            if IsHawkSummonSpellName(spellName) then
                local icon = 132158
                if spellId then
                    if C_Spell and C_Spell.GetSpellTexture then
                        local ok, tex = pcall(C_Spell.GetSpellTexture, spellId)
                        if ok and tex and not IsSecret(tex) then icon = tex end
                    elseif GetSpellTexture then
                        local ok, tex = pcall(GetSpellTexture, spellId)
                        if ok and tex and not IsSecret(tex) then icon = tex end
                    end
                end
                lastCastHawkTime = GetTime()
                RecordSummonedHawk(nil, icon)
                if NS.UpdateTracker then NS.UpdateTracker() end
            elseif IsAspectNameOrId(spellName, spellId) then
                if InCombatLockdown and InCombatLockdown() then
                    local lowerCast = (type(spellName) == "string" and not IsSecret(spellName)) and string.lower(spellName) or nil
                    if not lastKnownHasAspect then
                        lastKnownHasAspect = true
                        lastKnownAspectName = lowerCast
                        lastAspectCastTime = GetTime()
                    elseif lowerCast and lastKnownAspectName and lowerCast == lastKnownAspectName then
                        lastKnownHasAspect = false
                        lastKnownAspectName = nil
                        lastKnownAspectInstanceID = nil
                    else
                        lastKnownHasAspect = true
                        lastAspectCastTime = GetTime()
                        if lowerCast then lastKnownAspectName = lowerCast end
                    end
                    if NS.UpdateAspectWarning then NS.UpdateAspectWarning() end
                else
                    SyncAspectState(true)
                    if NS.UpdateAspectWarning then NS.UpdateAspectWarning() end
                end
            elseif IsFreezingTrapSpell(spellName, spellId) then
                if IsFreezingTrapEnabled() then
                    local icon = 135834
                    if spellId then
                        if C_Spell and C_Spell.GetSpellTexture then
                            local ok, tex = pcall(C_Spell.GetSpellTexture, spellId)
                            if ok and tex and not IsSecret(tex) then icon = tex end
                        elseif GetSpellTexture then
                            local ok, tex = pcall(GetSpellTexture, spellId)
                            if ok and tex and not IsSecret(tex) then icon = tex end
                        end
                    end
                    local now = GetTime()
                    local trapDur = ResolveFreezingTrapDuration(spellId, spellName)
                    armedFreezingTrap = {
                        name = "Eiskältefalle",
                        spellId = spellId,
                        icon = icon,
                        duration = trapDur,
                        placedTime = now,
                        expiresAt = now + 60,
                    }
                    targetHarmfulBaseline = {}
                    local targetKey = GetCurrentTargetKey()
                    if targetKey and not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("target")) then
                        RecordTargetTrapBaseline(targetKey)
                    end
                end
            elseif IsOtherHunterTrapSpell(spellName, spellId) then
                armedFreezingTrap = nil
            elseif spellName and NS.db.buffs then
                local matchedTracked = false
                local icon
                if spellId then
                    if C_Spell and C_Spell.GetSpellTexture then
                        local ok, tex = pcall(C_Spell.GetSpellTexture, spellId)
                        if ok and tex and not IsSecret(tex) then icon = tex end
                    elseif GetSpellTexture then
                        local ok, tex = pcall(GetSpellTexture, spellId)
                        if ok and tex and not IsSecret(tex) then icon = tex end
                    end
                end
                local fakeAura = { name = spellName, spellId = spellId }
                for _, cfg in ipairs(NS.db.buffs) do
                    if cfg.enabled and cfg.query and cfg.query ~= "" and not NS.IsHawkConfigEntry(cfg) then
                        if MatchesEntry(fakeAura, cfg.query) then
                            matchedTracked = true
                            local preset = NS.FindHunterPreset(cfg.query)
                            if not (preset and preset.noCastFallback) then
                                if IsEnemyConfig(cfg) then
                                    RecordCombatTargetCast(spellName, spellId, icon)
                                else
                                    RecordCombatCastAura(spellName, spellId, icon)
                                end
                                if NS.UpdateTracker then NS.UpdateTracker() end
                            end
                            break
                        end
                    end
                end
                if not matchedTracked then
                    local lowerCastName = string.lower(spellName)
                    for _, p in ipairs(NS.HUNTER_PRESETS) do
                        if p.src == "target" and PresetHasTerm(p, lowerCastName, true) then
                            lastUntrackedEnemyCastTime = GetTime()
                            break
                        end
                    end
                end
            end
        end
    elseif event == "PLAYER_TOTEM_UPDATE" then
        if NS.db then
            local slot = (not IsSecret(arg1)) and tonumber(arg1) or nil
            local now = GetTime()
            -- Fallback nur, wenn gerade ein Spieler-Zauber mit geheimer SpellID stattfand
            if slot and InCombatLockdown()
                and (now - lastSecretPlayerCastTime) <= 0.30
                and (now - lastCastHawkTime) > 0.30
                and GetTotemInfo then
                local ok, haveTotem, totemName, startTime, duration = pcall(GetTotemInfo, slot)
                if (not ok) or IsSecret(haveTotem, totemName, startTime, duration) then
                    lastCastHawkTime = now
                    RecordSummonedHawk(slot, 132158)
                end
            end
            if NS.UpdateTracker then NS.UpdateTracker() end
        end
    elseif event == "UNIT_AURA" then
        if not NS.db or IsSecret(arg1) then return end
        if arg1 == "player" then
            SyncAspectState(false)
            if NS.db.warnMissingAspect and NS.UpdateAspectWarning then
                NS.UpdateAspectWarning()
            end
        elseif arg1 == "target" then
            ConfirmOrPruneTargetCasts(arg2)
        elseif arg1 ~= "pet" then
            return
        end
        if NS.HasEnabledCustomBuffs() then
            if arg1 == "player" or arg1 == "pet" or arg1 == "target" then
                if NS.UpdateTracker then NS.UpdateTracker() end
            end
        end
    elseif event == "UPDATE_SHAPESHIFT_FORM" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" or event == "PLAYER_MOUNT_DISPLAY_CHANGED" then
        if not NS.db then return end
        SyncAspectState(false)
        if NS.UpdateAspectWarning then NS.UpdateAspectWarning() end
    elseif event == "PLAYER_TARGET_CHANGED" then
        lastReadableTargetKey = nil
        combatTargetCasts["__target__"] = nil
        prevTargetAuraSnapshot["__target__"] = nil
        recentTargetAdded["__target__"] = nil
        lastKnownCache["target:HARMFUL|PLAYER"] = nil
        lastKnownCache["target:HARMFUL"] = nil
        lastKnownCache["target:HELPFUL"] = nil
        if NS.db then
            ConfirmOrPruneTargetCasts(nil, true)
        end
        if NS.db and NS.HasEnabledCustomBuffs() and NS.UpdateTracker then
            NS.UpdateTracker()
        end
    elseif event == "UNIT_HEALTH" then
        if not IsSecret(arg1) and arg1 == "target" and NS.db and SafeBool(UnitIsDeadOrGhost, "target") then
            local deadKey = GetCurrentTargetKey()
            if deadKey then
                combatTargetCasts[deadKey] = nil
                prevTargetAuraSnapshot[deadKey] = nil
                recentTargetAdded[deadKey] = nil
            end
            combatTargetCasts["__target__"] = nil
            lastReadableTargetKey = nil
            if NS.HasEnabledCustomBuffs() and NS.UpdateTracker then
                NS.UpdateTracker()
            end
        end
    elseif event == "UNIT_PET" then
        if NS.db and NS.HasEnabledCustomBuffs() and NS.UpdateTracker then
            NS.UpdateTracker()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        enteredWorld = true
        if not initialized then
            TryInitialize()
        end
        if NS.db then
            NS.inCombat = (InCombatLockdown and InCombatLockdown() and true or false)
                or (UnitAffectingCombat and UnitAffectingCombat("player") and true or false)
            NoteWatchedSpellIDs()
            if C_Timer and C_Timer.After then
                aspectLoginGraceUntil = GetTime() + 1.5
                C_Timer.After(0.5, function()
                    if not NS.db then return end
                    pcall(SyncAspectState, false)
                    if NS.UpdateAspectWarning then pcall(NS.UpdateAspectWarning) end
                end)
                C_Timer.After(2.0, function()
                    if not NS.db then return end
                    pcall(SyncAspectState, true)
                    if NS.UpdateAspectWarning then pcall(NS.UpdateAspectWarning) end
                end)
            else
                aspectLoginGraceUntil = 0
            end
            SyncAspectState(false)
            if NS.UpdateMinimapButton then NS.UpdateMinimapButton() end
            if NS.UpdateTracker then NS.UpdateTracker() end
            if NS.UpdateCombatAlert then NS.UpdateCombatAlert() end
            if NS.SyncBreathTimer then NS.SyncBreathTimer() end
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        NS.inCombat = true
        NoteWatchedSpellIDs()
        if NS.db and NS.UpdateCombatAlert then
            NS.UpdateCombatAlert()
        end
        if NS.db and NS.UpdateTracker then
            NS.UpdateTracker()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        NS.inCombat = false
        if NS.db then
            SyncAspectState(true)
        end
        if NS.db and NS.UpdateCombatAlert then
            NS.UpdateCombatAlert()
        end
        if NS.db and NS.UpdateTracker then
            NS.UpdateTracker()
        end
    elseif event == "MIRROR_TIMER_START" then
        if NS.db and NS.OnMirrorTimerStart then
            NS.OnMirrorTimerStart(arg1, arg2, arg3, arg4, arg5, arg6)
        end
    elseif event == "MIRROR_TIMER_STOP" then
        if NS.db and NS.OnMirrorTimerStop then
            NS.OnMirrorTimerStop(arg1)
        end
    elseif event == "MIRROR_TIMER_PAUSE" then
        if NS.db and NS.OnMirrorTimerPause then
            NS.OnMirrorTimerPause(arg1)
        end
    end
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    local ok, err = pcall(HandleEvent, self, event, ...)
    if not ok then
        NS.ReportError("Event:" .. tostring(event), err)
    end
end)
