local ADDON_NAME, ns = ...
local L = ns.L -- Locales/<idioma>.lua

-- Un marco que se arrastra y al que se pega un boton o una barra del juego. Lo suyo se guarda
-- en MoveExtraActionButtonDB[tag] = { point, relativePoint, x, y, scale }.
local MIN_SCALE, MAX_SCALE = 0.5, 3
local movers = {}

local function Print(tag, text) print("|cffff4444[" .. tag .. "]|r " .. text) end

local function CreateMover(tag, targetName, width, height, y, label, r, g, b)
    local mover = CreateFrame("Frame", tag .. "Mover", UIParent, "BackdropTemplate")
    mover.tag, mover.targetName, mover.width, mover.height, mover.y = tag, targetName, width, height, y
    mover:SetSize(width, height)
    mover:SetPoint("CENTER", UIParent, "CENTER", 0, y)
    mover:SetFrameStrata("HIGH")
    mover:SetClampedToScreen(true)
    mover:Hide()
    mover:SetBackdrop({
        bgFile = "Interface/Tooltips/UI-Tooltip-Background",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    mover:SetBackdropColor(r, g, b, 0.6)
    local text = mover:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOP", mover, "BOTTOM", 0, -4)
    text:SetText(label)

    mover:EnableMouse(true)
    mover:SetMovable(true)
    mover:RegisterForDrag("LeftButton")
    mover:SetScript("OnDragStart", function(self)
        if not InCombatLockdown() then self:StartMoving() end
    end)
    mover:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        self:SetUserPlaced(false) -- la posicion la guarda el addon, no el juego
        local db = MoveExtraActionButtonDB[tag]
        local point, _, relativePoint, px, py = self:GetPoint()
        db.point, db.relativePoint, db.x, db.y = point, relativePoint, px, py
        self:Apply()
    end)

    -- Pega el boton al marco, a su escala. En combate son marcos protegidos: se repite al acabar.
    function mover:Apply()
        local target = _G[targetName]
        if InCombatLockdown() or not target then return end
        local scale = MoveExtraActionButtonDB[tag].scale or 1
        self:SetSize(width * scale, height * scale)
        target:SetScale(scale)
        target:ClearAllPoints()
        target:SetPoint("CENTER", self, "CENTER")
    end

    -- Sin posicion guardada se queda donde lo dejo el juego (asi se movia hasta la 1.05)
    function mover:Restore()
        local db = MoveExtraActionButtonDB[tag]
        if not db.point then return end
        self:ClearAllPoints()
        self:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)
    end

    movers[#movers + 1] = mover
    return mover
end

local function PrintHelp()
    Print(movers[1].tag, L["HELP_HEADER"])
    for _, mover in ipairs(movers) do
        local command = "/" .. mover.tag:lower()
        print(command .. " - " .. L["HELP_" .. mover.tag])
        print(command .. " scale 1.5 - " .. L["HELP_SCALE"])
        print(command .. " reset - " .. L["HELP_RESET"])
    end
end

-- Sin nada, muestra u oculta el marco
local function Command(mover, msg)
    local command, value = (msg or ""):lower():match("^%s*(%S*)%s*(%S*)")
    local scale = command == "scale" and tonumber((value:gsub(",", ".")))
    if command ~= "" and command ~= "reset" and not (scale and scale >= MIN_SCALE and scale <= MAX_SCALE) then
        return PrintHelp()
    end
    if InCombatLockdown() then return Print(mover.tag, L["IN_COMBAT"]) end
    if command == "" then
        mover:SetShown(not mover:IsShown())
        return
    end
    if command == "reset" then
        MoveExtraActionButtonDB[mover.tag] = {}
        mover:SetUserPlaced(false)
        mover:ClearAllPoints()
        mover:SetPoint("CENTER", UIParent, "CENTER", 0, mover.y)
    else
        MoveExtraActionButtonDB[mover.tag].scale = scale
    end
    mover:Apply()
end

local eab = CreateMover("EAB", "ExtraActionButton1", 60, 60, -150, L["EXTRA_ACTION_BUTTON"], 0, 0.6, 1)
SLASH_EAB1 = "/eab"
SlashCmdList["EAB"] = function(msg) Command(eab, msg) end

if WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC then
    local eap = CreateMover("EAP", "PlayerPowerBarAlt", 220, 40, -230, L["ALT_POWER_BAR"], 0.8, 0.4, 0)
    SLASH_EAP1 = "/eap"
    SlashCmdList["EAP"] = function(msg) Command(eap, msg) end
end

local f = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGIN", "PLAYER_REGEN_ENABLED", "UPDATE_EXTRA_ACTIONBAR", "VEHICLE_UPDATE",
    "UNIT_POWER_BAR_SHOW", "UNIT_POWER_BAR_HIDE" }) do
    f:RegisterEvent(event)
end
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        MoveExtraActionButtonDB = MoveExtraActionButtonDB or {}
        for _, mover in ipairs(movers) do
            MoveExtraActionButtonDB[mover.tag] = MoveExtraActionButtonDB[mover.tag] or {}
            mover:Restore()
        end
    end
    for _, mover in ipairs(movers) do mover:Apply() end
end)

-- Menu de addons del minimapa (## AddonCompartmentFunc del .toc): lo mismo que el comando
function MoveExtraActionButton_OnAddonCompartmentClick()
    local open = SlashCmdList and SlashCmdList.EAB
    if open then open("") end
end
