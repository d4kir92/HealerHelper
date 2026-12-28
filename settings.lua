local _, HealerHelper = ...
HealerHelper.DEBUG = false
local heahel_settings = nil
local DEFAULT_WIDTH = 660
local DEFAULT_HEIGHT = 540
local MIN_WIDTH = 580
local MIN_HEIGHT = 300
local LAYOUTCHOICES = {
    {
        ["value"] = "BOTTOM",
        ["label"] = "LID_BOTTOM"
    },
    {
        ["value"] = "RIGHT",
        ["label"] = "LID_RIGHT"
    },
    {
        ["value"] = "LEFT",
        ["label"] = "LID_LEFT"
    },
}

function HealerHelper:GetConfig(key, value)
    HEAHELPC = HEAHELPC or {}
    if HEAHELPC[key] == nil then HEAHELPC[key] = value end
    return HEAHELPC[key]
end

function HealerHelper:ToggleSettings()
    if heahel_settings == nil then return end
    heahel_settings:Toggle()
end

local function GetSettingsTitle()
    return format("|T%s:16:16:0:0|t HealerHelper v%s", HealerHelper:GetAddonIcon(), HealerHelper:GetVersion())
end

local function GetCollapsed(key)
    if key == nil then return nil end
    if type(HEAHELPC) ~= "table" then return nil end
    if type(HEAHELPC["COLLAPSED"]) ~= "table" then return nil end
    return HEAHELPC["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(HEAHELPC) ~= "table" then return end
    if type(HEAHELPC["COLLAPSED"]) ~= "table" then HEAHELPC["COLLAPSED"] = {} end
    if collapsed then
        HEAHELPC["COLLAPSED"][key] = true
    else
        HEAHELPC["COLLAPSED"][key] = nil
    end
end

local function AddCategory(key, level, labelKey, navIcon, navSection)
    heahel_settings:AddCategory({
        ["label"] = "LID_" .. (labelKey or key),
        ["key"] = key,
        ["search"] = key,
        ["level"] = level or 1,
        ["navIcon"] = navIcon,
        ["navSection"] = navSection
    })
end

local function AddCheckbox(key, value, func)
    return heahel_settings:AddCheckbox({
        ["label"] = "LID_" .. key,
        ["search"] = key,
        ["value"] = HealerHelper:GetConfig(key, value),
        ["func"] = function(newValue)
            HEAHELPC[key] = newValue
            if func then func(newValue) end
            heahel_settings:UpdateDependencies()
        end
    })
end

local function AddSlider(key, value, min, max, step, decimals, func)
    return heahel_settings:AddSlider({
        ["label"] = "LID_" .. key,
        ["search"] = key,
        ["value"] = HealerHelper:GetConfig(key, value),
        ["min"] = min,
        ["max"] = max,
        ["step"] = step,
        ["decimals"] = decimals,
        ["func"] = function(newValue)
            HEAHELPC[key] = newValue
            if func then func(newValue) end
        end
    })
end

local function AddDropdown(key, value, choices, func)
    return heahel_settings:AddDropdown({
        ["label"] = "LID_" .. key,
        ["search"] = key,
        ["value"] = HealerHelper:GetConfig(key, value),
        ["choices"] = choices,
        ["func"] = function(newValue)
            HEAHELPC[key] = newValue
            if func then func(newValue) end
        end
    })
end

local function AddDependent(control, reqControl, key)
    heahel_settings:AddRequirement(control, reqControl)
    heahel_settings:AddDependency(control, function() return HealerHelper:GetConfig(key, true) == true end, 1)
    return control
end

function HealerHelper:InitSettings()
    HealerHelper:SetVersion()
    HEAHEL = HEAHEL or {}
    HEAHEL["WHATSNEW"] = HEAHEL["WHATSNEW"] or {}
    HEAHELPC = HEAHELPC or {}
    HealerHelper:InitLanguage({
        ["getDB"] = function() return HEAHEL end,
        ["key"] = "LANGUAGE"
    })

    HealerHelper:InitAddonDesign({
        ["getDB"] = function() return HEAHEL end,
        ["key"] = "DESIGN",
        ["default"] = "modern"
    })

    if HealerHelper.CreateUIWhatsNew then
        HealerHelper.WhatsNew = HealerHelper:CreateUIWhatsNew({
            ["name"] = "HealerHelperWhatsNew",
            ["title"] = GetSettingsTitle(),
            ["db"] = HEAHEL["WHATSNEW"],
            ["since"] = "2026-12-28",
            ["getSettings"] = function() return heahel_settings end
        })
    end

    heahel_settings = HealerHelper:CreateUIWindow({
        ["name"] = "HealerHelperSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = math.max(MIN_WIDTH, HealerHelper:GetConfig("WINDOWWIDTH", DEFAULT_WIDTH)),
        ["height"] = math.max(MIN_HEIGHT, HealerHelper:GetConfig("WINDOWHEIGHT", DEFAULT_HEIGHT)),
        ["minWidth"] = MIN_WIDTH,
        ["minHeight"] = MIN_HEIGHT,
        ["navigation"] = "pages",
        ["navWidth"] = 192,
        ["design"] = HealerHelper:GetDesign(),
        ["onResize"] = function(width, height)
            HEAHELPC["WINDOWWIDTH"] = width
            HEAHELPC["WINDOWHEIGHT"] = height
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = GetSettingsTitle()
    })

    heahel_settings:SuspendLayout()
    heahel_settings:AddSearch()
    heahel_settings:AddDiscordFooter("https://discord.gg/3Zjmv9GXpg")

    AddCategory("PARTY", 1, "PARTY", "Interface\\Icons\\Spell_Holy_PrayerOfHealing02", "LID_NAV_FRAMES")
    AddCategory("PARTYINDICATORS", 2, "CATINDICATORS")
    AddCheckbox("LEVE", true, function() HealerHelper:UpdateLevels() end)
    local flagCb = AddCheckbox("FLAG", true, function() HealerHelper:UpdateFlagStatus() end)
    AddDependent(AddSlider("FLAGSCALE", 1, 0.6, 2, 0.1, 1, function() HealerHelper:UpdateFlagStatus() end), flagCb, "FLAG")
    AddCategory("PARTYACTIONBAR", 2, "CATACTIONBAR")
    local actCb = AddCheckbox("ACTIONBUTTONS", true, function() HealerHelper:UpdateHealBarsLayout() end)
    AddDependent(AddDropdown("LAYOUT", "BOTTOM", LAYOUTCHOICES, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")
    AddDependent(AddSlider("ACTIONBUTTONPERROW", 5, 1, 6, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")
    AddDependent(AddSlider("ROWS", 2, 1, 3, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")
    AddDependent(AddSlider("OFFSET", 2, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")
    AddDependent(AddSlider("GAPX", 6, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")
    AddDependent(AddSlider("GAPY", 6, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), actCb, "ACTIONBUTTONS")

    AddCategory("RAID", 1, "RAID", "Interface\\Icons\\Ability_Warrior_BattleShout", "LID_NAV_FRAMES")
    AddCategory("RAIDINDICATORS", 2, "CATINDICATORS")
    AddCheckbox("RLEVE", true, function() HealerHelper:UpdateLevels() end)
    local rflagCb = AddCheckbox("RFLAG", true, function() HealerHelper:UpdateFlagStatus() end)
    AddDependent(AddSlider("RFLAGSCALE", 1, 0.6, 2, 0.1, 1, function() HealerHelper:UpdateFlagStatus() end), rflagCb, "RFLAG")
    AddCategory("RAIDACTIONBAR", 2, "CATACTIONBAR")
    local ractCb = AddCheckbox("RACTIONBUTTONS", true, function() HealerHelper:UpdateHealBarsLayout() end)
    AddDependent(AddDropdown("RLAYOUT", "BOTTOM", LAYOUTCHOICES, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")
    AddDependent(AddSlider("RACTIONBUTTONPERROW", 5, 1, 6, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")
    AddDependent(AddSlider("RROWS", 2, 1, 3, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")
    AddDependent(AddSlider("ROFFSET", 2, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")
    AddDependent(AddSlider("RGAPX", 6, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")
    AddDependent(AddSlider("RGAPY", 6, 0, 20, 1, 0, function() HealerHelper:UpdateHealBarsLayout() end), ractCb, "RACTIONBUTTONS")

    AddCategory("GENERAL", 1, "GENERAL", "Interface\\Icons\\Trade_Engineering", "LID_NAV_ADDON")
    heahel_settings:AddAddonGeneralSettings({
        ["getDB"] = function() return HEAHELPC end,
        ["mmBtnName"] = "HealerHelper",
        ["mmBtnKey"] = "MMBTN",
        ["mmBtnDefault"] = HealerHelper:GetWoWBuild() ~= "RETAIL",
        ["designAdded"] = "2026-12-28",
        ["compAdded"] = "2026-12-28",
        ["whatsNew"] = HealerHelper.WhatsNew,
        ["whatsNewAdded"] = "2026-12-28"
    })

    heahel_settings:UpdateDependencies()
    heahel_settings:ResumeLayout()
    HealerHelper:AddSlash("healerhelper", HealerHelper.ToggleSettings)
    HealerHelper:AddSlash("heahel", HealerHelper.ToggleSettings)
    HealerHelper:CreateMinimapButton({
        ["name"] = "HealerHelper",
        ["icon"] = HealerHelper:GetAddonIcon(),
        ["dbtab"] = HEAHELPC,
        ["addoncompEnabled"] = HealerHelper:GetConfig("ADDONCOMPARTMENT", true),
        ["vTT"] = {{format("|T%s:16:16:0:0|t HealerHelper", HealerHelper:GetAddonIcon()), "v" .. HealerHelper:GetVersion()}, {HealerHelper:Trans("LID_LEFTCLICK"), HealerHelper:Trans("LID_OPENSETTINGS")}, {HealerHelper:Trans("LID_RIGHTCLICK"), HealerHelper:Trans("LID_OPENSETTINGS")}, {HealerHelper:Trans("LID_SHIFTRIGHTCLICK"), HealerHelper:Trans("LID_HIDEMINIMAPBUTTON")}},
        ["funcL"] = function() HealerHelper:ToggleSettings() end,
        ["funcR"] = function() HealerHelper:ToggleSettings() end,
        ["funcSR"] = function()
            HEAHELPC["MMBTN"] = false
            HealerHelper:HideMMBtn("HealerHelper")
            if heahel_settings and heahel_settings.SyncMMBtn then heahel_settings:SyncMMBtn("HealerHelper", false) end
        end,
        ["dbkey"] = "MMBTN"
    })

    if HealerHelper.WhatsNew then
        C_Timer.After(2, function()
            if HealerHelper.WhatsNew and not InCombatLockdown() then HealerHelper.WhatsNew:ShowIfNew() end
        end)
    end
end
