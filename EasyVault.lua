local addonName = ...

local CreateFrame = CreateFrame
local LoadAddOn = C_AddOns and C_AddOns.LoadAddOn
local InCombatLockdown = InCombatLockdown

local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LibStub("LibDBIcon-1.0")
local configuredWeeklyRewardsFrame

local DEFAULT_VAULT_POSITION = {
    point = "CENTER",
    relativeTo = "UIParent",
    relativePoint = "CENTER",
    x = 0,
    y = 0,
}

local function CopyDefaults(target, defaults)
    for key, value in pairs(defaults) do
        if target[key] == nil then
            target[key] = value
        end
    end
end

local function GetDatabase()
    EasyVaultDB = EasyVaultDB or {}
    EasyVaultDB.minimap = EasyVaultDB.minimap or {}
    EasyVaultDB.weeklyRewardsFrame = EasyVaultDB.weeklyRewardsFrame or {}

    if EasyVaultDB.minimap.minimapPos == nil and EasyVaultDB.minimap.angle ~= nil then
        EasyVaultDB.minimap.minimapPos = EasyVaultDB.minimap.angle
    end

    CopyDefaults(EasyVaultDB.minimap, {
        minimapPos = 225,
        hide = false,
    })
    CopyDefaults(EasyVaultDB.weeklyRewardsFrame, DEFAULT_VAULT_POSITION)

    return EasyVaultDB
end

local function SavePosition(frame, store, defaultRelativeTo)
    local point, _, relativePoint, x, y = frame:GetPoint(1)
    store.point = point or store.point
    store.relativeTo = defaultRelativeTo
    store.relativePoint = relativePoint or store.relativePoint
    store.x = x or 0
    store.y = y or 0
end

local function ApplyPosition(frame, store, defaultRelativeTo, defaultRelativePoint)
    frame:ClearAllPoints()
    frame:SetPoint(
        store.point or defaultRelativePoint,
        _G[store.relativeTo or defaultRelativeTo] or _G[defaultRelativeTo],
        store.relativePoint or defaultRelativePoint,
        store.x or 0,
        store.y or 0
    )
end

local function MakeWeeklyRewardsFrameMovable(db)
    local frame = WeeklyRewardsFrame
    if not frame or InCombatLockdown() or configuredWeeklyRewardsFrame == frame then
        return
    end

    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    -- Preserve Blizzard's scripts and keep addon bookkeeping off its frame.
    frame:HookScript("OnDragStart", function(self)
        if not InCombatLockdown() then
            self:StartMoving()
        end
    end)
    frame:HookScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if not InCombatLockdown() then
            SavePosition(self, db.weeklyRewardsFrame, "UIParent")
        end
    end)
    -- ShowUIPanel restores Blizzard's anchors on each open, before OnShow.
    frame:HookScript("OnShow", function(self)
        if not InCombatLockdown() then
            ApplyPosition(self, db.weeklyRewardsFrame, "UIParent", "CENTER")
        end
    end)
    configuredWeeklyRewardsFrame = frame
end

local function ToggleWeeklyRewards(db)
    -- Blizzard's panel manager rejects addon show/hide requests in combat.
    -- Do this before loading or modifying any Blizzard UI.
    if InCombatLockdown() then
        UIErrorsFrame:AddMessage("EasyVault: Weekly Rewards cannot be toggled during combat.", 1, 0.2, 0.2)
        return
    end

    if LoadAddOn and not WeeklyRewardsFrame then
        local loaded = LoadAddOn("Blizzard_WeeklyRewards")
        if not loaded then
            UIErrorsFrame:AddMessage("EasyVault: Could not load the Weekly Rewards UI.", 1, 0.2, 0.2)
            return
        end
    end

    if not WeeklyRewardsFrame then
        return
    end

    MakeWeeklyRewardsFrameMovable(db)

    if WeeklyRewardsFrame:IsShown() then
        HideUIPanel(WeeklyRewardsFrame)
    else
        ShowUIPanel(WeeklyRewardsFrame)
    end
end

-- Read-only Great Vault summary. These are the game's reported activity
-- thresholds, not predictions of loot or a request to generate/claim rewards.
local function Public(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

local function Read(api, name)
    local fn = Public(api[name])
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn)
    if ok then return Public(value) end
end

local function Integer(value, minimum)
    value = Public(value)
    if type(value) == "number" and value >= minimum and value < math.huge and value % 1 == 0 then
        return value
    end
end

local function Label(value, fallback)
    value = Public(value)
    return type(value) == "string" and value ~= "" and value or fallback
end

local function BuildVaultSummary()
    local lines = {}
    local function Add(text, r, g, b)
        lines[#lines + 1] = { text, r or 0.8, g or 0.8, b or 0.8 }
    end
    local api = Public(C_WeeklyRewards)
    if type(api) ~= "table" then
        Add("Great Vault data unavailable.")
        return lines
    end
    if Read(api, "IsWeeklyChestRetired") == true then
        Add("Great Vault is retired for this period.")
    end

    local available = Read(api, "HasAvailableRewards")
    if available == true then
        Add("Reward available! Choose it in the Great Vault.", 0.3, 1, 0.35)
        if Read(api, "AreRewardsForCurrentRewardPeriod") == false then
            Add("Unclaimed reward from an earlier period.", 1, 0.8, 0.35)
        end
    elseif available == false then
        Add("No unclaimed reward reported.")
    else
        Add("Reward availability unknown.")
    end

    local activities = Read(api, "GetActivities")
    local enum = Public(Enum)
    local kinds = type(enum) == "table" and Public(enum.WeeklyRewardChestThresholdType)
    if type(activities) ~= "table" or type(kinds) ~= "table" then
        Add("Activity progress unavailable.")
        return lines
    end
    local categories = {
        { kind = Integer(kinds.Raid, 0), title = Label(RAIDS, "Raids"), slots = {} },
        { kind = Integer(kinds.Activities, 0), title = Label(DUNGEONS, "Dungeons"), slots = {} },
        { kind = Integer(kinds.World, 0), title = Label(WORLD, "World"), slots = {} },
        { kind = Integer(kinds.RankedPvP, 0), title = Label(PVP, "PvP"), slots = {} },
    }
    local concession = Integer(kinds.Concession, 0)
    local byKind, found, partial, ready = {}, false, false, false
    for _, category in ipairs(categories) do
        if category.kind then byKind[category.kind] = category end
    end
    for _, raw in ipairs(activities) do
        local activity = Public(raw)
        if type(activity) ~= "table" then
            partial = true
        else
            local kind = Integer(activity.type, 0)
            local category = kind and byKind[kind]
            local index = Integer(activity.index, 1)
            if category and index then
                if category.slots[index] then
                    -- An ambiguous duplicate is not reliable evidence of progress.
                    category.slots[index] = false
                    partial = true
                elseif category.slots[index] == false then
                    partial = true
                else
                    category.slots[index] = {
                        progress = Integer(activity.progress, 0),
                        threshold = Integer(activity.threshold, 1),
                        claimID = Integer(activity.claimID, 1),
                    }
                end
                found = true
            elseif kind == nil or kind ~= concession then
                partial = true
            end
        end
    end
    if not found then
        Add("Activity progress not reported yet.")
    else
        Add("Reported activity progress:", 1, 0.82, 0.2)
        for _, category in ipairs(categories) do
            local indices = {}
            for index in pairs(category.slots) do indices[#indices + 1] = index end
            table.sort(indices)
            if #indices > 0 then
                Add(category.title, 1, 1, 1)
                for _, index in ipairs(indices) do
                    local slot = category.slots[index]
                    local message = "  Slot " .. index .. ": "
                    if slot and slot.progress and slot.threshold then
                        message = message .. string.format("%d/%d", slot.progress, slot.threshold)
                        if slot.progress >= slot.threshold then message = message .. " (unlocked)" end
                    else
                        message = message .. "progress unavailable"
                    end
                    -- An unlocked activity is not a claimable reward. Only a
                    -- real claim ID together with the live available flag says so.
                    if slot and available == true and slot.claimID then
                        ready = true
                        Add(message .. " - reward ready", 0.3, 1, 0.35)
                    else
                        Add(message)
                    end
                end
            end
        end
    end
    if partial then Add("Some activity data is unavailable.") end
    if available == true and not ready then
        Add("Reward category details unavailable; open the Vault to review.")
    end
    return lines
end

local function AddVaultSummary(tooltip)
    -- A missing/restricted API or an unexpected return shape must never prevent
    -- the minimap launcher (or its normal instructions) from working.
    local ok, lines = pcall(BuildVaultSummary)
    if not ok then
        tooltip:AddLine("Great Vault data unavailable.", 0.8, 0.8, 0.8)
        return
    end
    for _, line in ipairs(lines) do tooltip:AddLine(line[1], line[2], line[3], line[4]) end
end

local launcher = LDB:NewDataObject(addonName, {
    type = "launcher",
    icon = "Interface\\Icons\\INV_Misc_Coin_01",
    label = "Weekly Rewards",
    OnClick = function(_, button)
        if button == "LeftButton" then
            ToggleWeeklyRewards(EasyVaultDB)
        end
    end,
    OnTooltipShow = function(tooltip)
        tooltip:AddLine("Weekly Rewards", 1, 1, 1)
        AddVaultSummary(tooltip)
        tooltip:AddLine(" ")
        tooltip:AddLine("Left-click to open or close the Weekly Rewards window.", 0.8, 0.8, 0.8)
        tooltip:AddLine("Press ESC to close the Weekly Rewards window.", 0.8, 0.8, 0.8)
        tooltip:AddLine("Drag to move this button around the minimap.", 0.8, 0.8, 0.8)
    end,
})

local addonFrame = CreateFrame("Frame")
addonFrame:RegisterEvent("PLAYER_LOGIN")
addonFrame:SetScript("OnEvent", function(_, event)
    if event ~= "PLAYER_LOGIN" then
        return
    end

    local db = GetDatabase()
    LDBIcon:Register(addonName, launcher, db.minimap)
end)
