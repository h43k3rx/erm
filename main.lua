
--==================================================
-- LOW RESOURCE OPTIMIZER
-- Single-file Roblox LocalScript / Executor script
--==================================================

--==================================================
-- IN-GAME LOADING SCREEN
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- DUPLICATE INSTANCE GUARD (must run before creating any UI)
--==================================================

local ExecutorEnv = _G
pcall(function()
    if type(getgenv) == "function" then
        ExecutorEnv = getgenv()
    end
end)

local INSTANCE_STATE_KEY = "__LowResourceOptimizerState"
local InstanceToken = {}
local currentJobId = tostring(game.JobId or "")
local previousState = type(ExecutorEnv) == "table"
    and ExecutorEnv[INSTANCE_STATE_KEY]
    or nil

local function HasExistingGui()
    local coreGui
    pcall(function()
        coreGui = game:GetService("CoreGui")
    end)

    local containers = {PlayerGui}
    if coreGui then
        table.insert(containers, coreGui)
    end

    for _, container in ipairs(containers) do
        if container then
            if container:FindFirstChild("LowResourceOptimizer")
                or container:FindFirstChild("LowResourceLoading") then
                return true
            end
        end
    end

    return false
end

local stateIsActive = type(previousState) == "table"
    and previousState.jobId == currentJobId
    and (previousState.status == "initializing" or previousState.status == "running")
local initializationIsStale = stateIsActive
    and previousState.status == "initializing"
    and type(previousState.startedAt) == "number"
    and (os.clock() - previousState.startedAt) > 90

if stateIsActive and not initializationIsStale or HasExistingGui() then
    warn("[Low Resources] Double UI")
    return
end

ExecutorEnv[INSTANCE_STATE_KEY] = {
    token = InstanceToken,
    status = "initializing",
    startedAt = os.clock(),
    jobId = currentJobId
}

local LoadingGui = Instance.new("ScreenGui")
LoadingGui.Name = "LowResourceLoading"
LoadingGui.IgnoreGuiInset = true
LoadingGui.ResetOnSpawn = false
LoadingGui.DisplayOrder = 2000
LoadingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local LoadingBackground = Instance.new("Frame")
LoadingBackground.Size = UDim2.fromScale(1, 1)
LoadingBackground.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
LoadingBackground.BorderSizePixel = 0
LoadingBackground.Parent = LoadingGui

local LoadingPanel = Instance.new("Frame")
LoadingPanel.AnchorPoint = Vector2.new(0.5, 0.5)
LoadingPanel.Position = UDim2.fromScale(0.5, 0.5)
LoadingPanel.Size = UDim2.fromOffset(360, 142)
LoadingPanel.BackgroundColor3 = Color3.fromRGB(23, 23, 28)
LoadingPanel.BorderSizePixel = 0
LoadingPanel.Parent = LoadingBackground

local LoadingPanelCorner = Instance.new("UICorner")
LoadingPanelCorner.CornerRadius = UDim.new(0, 12)
LoadingPanelCorner.Parent = LoadingPanel

local LoadingTitle = Instance.new("TextLabel")
LoadingTitle.BackgroundTransparency = 1
LoadingTitle.Position = UDim2.fromOffset(20, 16)
LoadingTitle.Size = UDim2.new(1, -40, 0, 26)
LoadingTitle.Font = Enum.Font.GothamBold
LoadingTitle.Text = "LOW RESOURCE OPTIMIZER"
LoadingTitle.TextColor3 = Color3.fromRGB(240, 240, 245)
LoadingTitle.TextSize = 16
LoadingTitle.TextXAlignment = Enum.TextXAlignment.Left
LoadingTitle.Parent = LoadingPanel

local LoadingStatus = Instance.new("TextLabel")
LoadingStatus.BackgroundTransparency = 1
LoadingStatus.Position = UDim2.fromOffset(20, 53)
LoadingStatus.Size = UDim2.new(1, -40, 0, 18)
LoadingStatus.Font = Enum.Font.Gotham
LoadingStatus.Text = "INITIALIZING..."
LoadingStatus.TextColor3 = Color3.fromRGB(165, 165, 175)
LoadingStatus.TextSize = 11
LoadingStatus.TextXAlignment = Enum.TextXAlignment.Left
LoadingStatus.Parent = LoadingPanel

local LoadingBarBackground = Instance.new("Frame")
LoadingBarBackground.Position = UDim2.fromOffset(20, 84)
LoadingBarBackground.Size = UDim2.new(1, -40, 0, 9)
LoadingBarBackground.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
LoadingBarBackground.BorderSizePixel = 0
LoadingBarBackground.ClipsDescendants = true
LoadingBarBackground.Parent = LoadingPanel

local LoadingBarCorner = Instance.new("UICorner")
LoadingBarCorner.CornerRadius = UDim.new(1, 0)
LoadingBarCorner.Parent = LoadingBarBackground

local LoadingBarFill = Instance.new("Frame")
LoadingBarFill.Size = UDim2.new(0, 0, 1, 0)
LoadingBarFill.BackgroundColor3 = Color3.fromRGB(45, 190, 105)
LoadingBarFill.BorderSizePixel = 0
LoadingBarFill.Parent = LoadingBarBackground

local LoadingFillCorner = Instance.new("UICorner")
LoadingFillCorner.CornerRadius = UDim.new(1, 0)
LoadingFillCorner.Parent = LoadingBarFill

local LoadingPercent = Instance.new("TextLabel")
LoadingPercent.BackgroundTransparency = 1
LoadingPercent.Position = UDim2.fromOffset(20, 101)
LoadingPercent.Size = UDim2.new(1, -40, 0, 20)
LoadingPercent.Font = Enum.Font.GothamSemibold
LoadingPercent.Text = "0%"
LoadingPercent.TextColor3 = Color3.fromRGB(190, 190, 200)
LoadingPercent.TextSize = 11
LoadingPercent.TextXAlignment = Enum.TextXAlignment.Right
LoadingPercent.Parent = LoadingPanel

local function ParentLoadingGui()
    local success = pcall(function()
        LoadingGui.Parent = game:GetService("CoreGui")
    end)

    if not success or not LoadingGui.Parent then
        LoadingGui.Parent = PlayerGui
    end
end

ParentLoadingGui()

local LoadingDuration = 15
local LoadingStart = os.clock()

while true do
    local progress = math.clamp((os.clock() - LoadingStart) / LoadingDuration, 0, 1)
    local percent = math.floor(progress * 100)

    LoadingPercent.Text = tostring(percent) .. "%"
    TweenService:Create(
        LoadingBarFill,
        TweenInfo.new(0.12, Enum.EasingStyle.Linear),
        {Size = UDim2.new(progress, 0, 1, 0)}
    ):Play()

    if progress >= 1 then
        break
    end

    task.wait(0.1)
end

LoadingStatus.Text = "READY"
LoadingStatus.TextColor3 = Color3.fromRGB(75, 220, 130)
LoadingPercent.TextColor3 = Color3.fromRGB(75, 220, 130)

--==================================================
-- AUTO RUN + RE-QUEUE AFTER EVERY TELEPORT
--==================================================

local SCRIPT_URL =
    "https://raw.githubusercontent.com/h43k3rx/erm/refs/heads/main/main.lua"

ExecutorEnv.__LowResourceShutdown = false

local QueueFunction =
    queue_on_teleport
    or queueonteleport
    or (type(ExecutorEnv) == "table" and (
        ExecutorEnv.queue_on_teleport
        or ExecutorEnv.queueonteleport
    ))

if type(QueueFunction) == "function" then
    local queuedCode = string.format(
        'repeat task.wait(0.25) until game:IsLoaded(); local e = _G; pcall(function() if type(getgenv) == "function" then e = getgenv() end end); if not (type(e) == "table" and e.__LowResourceShutdown) then loadstring(game:HttpGet(%q))() end',
        SCRIPT_URL
    )

    local queued, queueError = pcall(function()
        QueueFunction(queuedCode)
    end)

    if queued then
        print("[LowResource] Re-queue registered for next server.")
    else
        warn("[LowResource] Queue registration failed:", queueError)
    end
else
    warn("[LowResource] No supported queue_on_teleport function found.")
end

--==================================================
-- ORIGINAL OPTIMIZER
--==================================================

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

--==================================================
-- EXECUTOR IDENTIFICATION
--==================================================

local function IdentifyExecutor()
    local name = "Unknown Executor"
    local version = "Unknown"

    local success, detectedName, detectedVersion = pcall(function()
        if RunService:IsStudio() then
            return "Roblox Studios", "Studio"
        elseif type(identifyexecutor) == "function" then
            return identifyexecutor()
        elseif type(getexecutorname) == "function" then
            return getexecutorname()
        end
    end)

    if success then
        if type(detectedName) == "string" and detectedName ~= "" then
            name = detectedName
        end

        if type(detectedVersion) == "string" or type(detectedVersion) == "number" then
            version = tostring(detectedVersion)
        end
    end

    print("================================")
    print("[LowResource] Executor Detection")
    print("[LowResource] Name: " .. tostring(name))
    print("[LowResource] Version: " .. tostring(version))
    print("================================")

    return name, version
end

local ExecutorName, ExecutorVersion = IdentifyExecutor()

--==================================================
-- VERSION MANAGER
--==================================================

local SCRIPT_VERSION = "1.3.9"
local VERSION_URL =
    "https://raw.githubusercontent.com/h43k3rx/erm/refs/heads/main/versions.txt"

local function ParseVersion(value)
    if type(value) ~= "string" then
        return nil
    end

    -- Accept prerelease labels such as 1.3.3-SNAPSHOT while comparing numeric parts.
    local major, minor, patch = value:match("^v?(%d+)%.(%d+)%.(%d+)")
    if not major then
        return nil
    end

    return tonumber(major), tonumber(minor), tonumber(patch)
end

local function IsRemoteNewer(remote, current)
    local a, b, c = ParseVersion(remote)
    local x, y, z = ParseVersion(current)

    if not a or not x then
        return false
    end

    if a ~= x then return a > x end
    if b ~= y then return b > y end
    return c > z
end

local function FetchLatestVersion()
    local ok, result = pcall(function()
        return game:HttpGet(VERSION_URL)
    end)

    if not ok or type(result) ~= "string" then
        return nil
    end

    result = result:match("^%s*(.-)%s*$")
    if not ParseVersion(result) then
        return nil
    end

    return result
end


--==================================================
-- CONFIG
--==================================================

local Defaults = {
    FPS = 10,
    Grayscale = true,
    Shadows = true,
    Particles = true,
    Lights = true,
    BlackScreen = false,
    RemoveMaps = false,
    UnloadTextures = false,
    AutoEnable = true,
    Mode = "CUSTOM",
    OpenGuiKey = "Home",
    ToggleOptimizeKey = "Insert"
}

local Presets = {
    BALANCED = {
        FPS = 30,
        Grayscale = false,
        Shadows = true,
        Particles = true,
        Lights = false,
        BlackScreen = false
    },
    PERFORMANCE = {
        FPS = 60,
        Grayscale = true,
        Shadows = true,
        Particles = true,
        Lights = true,
        BlackScreen = false
    },
    ULTRA_LOW = {
        FPS = 15,
        Grayscale = true,
        Shadows = true,
        Particles = true,
        Lights = true,
        BlackScreen = false
    },
    SUPER_ULTRA_LOW = {
        FPS = 15,
        Grayscale = true,
        Shadows = true,
        Particles = true,
        Lights = true,
        BlackScreen = false,
        RemoveMaps = true
    },
    AFK_BALANCE = {
        FPS = 25,
        Grayscale = true,
        Shadows = true,
        Particles = true,
        Lights = true,
        BlackScreen = true,
        RemoveMaps = true
    }
}

local Config = {}

for k, v in pairs(Defaults) do
    Config[k] = v
end

local Folder = "LowResource"
local ConfigFile = Folder .. "/config.json"

local Enabled = false
local Destroyed = false
local SavedSettings = {}
local Processed = {}
local Connections = {}

local OriginalFPS = nil
local ScanId = 0
local SaveId = 0

--==================================================
-- FILE SYSTEM
--==================================================

local function HasFileSystem()
    return type(makefolder) == "function"
        and type(writefile) == "function"
        and type(readfile) == "function"
end

local function SaveConfig()
    if not HasFileSystem() then
        return false
    end

    local success = pcall(function()
        if type(isfolder) == "function" then
            if not isfolder(Folder) then
                makefolder(Folder)
            end
        else
            pcall(makefolder, Folder)
        end

        writefile(ConfigFile, HttpService:JSONEncode(Config))
    end)

    return success
end

local function LoadConfig()
    if not HasFileSystem() then
        return
    end

    local success, data = pcall(function()
        if type(isfile) == "function" and not isfile(ConfigFile) then
            return nil
        end

        return HttpService:JSONDecode(readfile(ConfigFile))
    end)

    if not success or type(data) ~= "table" then
        return
    end

    if type(data.FPS) == "number" then
        Config.FPS = math.clamp(math.floor(data.FPS), 5, 120)
    end

    for key, default in pairs(Defaults) do
        if key ~= "FPS" and key ~= "Mode" and type(data[key]) == "boolean" then
            Config[key] = data[key]
        end
    end

    if type(data.Mode) == "string"
    and (Presets[data.Mode] or data.Mode == "CUSTOM") then
        Config.Mode = data.Mode
    end

    if type(data.OpenGuiKey) == "string" and Enum.KeyCode[data.OpenGuiKey] then
        Config.OpenGuiKey = data.OpenGuiKey
    end

    if type(data.ToggleOptimizeKey) == "string" and Enum.KeyCode[data.ToggleOptimizeKey] then
        Config.ToggleOptimizeKey = data.ToggleOptimizeKey
    end
end

local function AutoSave()
    SaveId += 1
    local currentId = SaveId

    task.delay(0.4, function()
        if currentId == SaveId then
            SaveConfig()
        end
    end)
end

LoadConfig()
-- UNLOAD TEXTURES is persisted in config and applied after initialization.

--==================================================
-- FPS
--==================================================

pcall(function()
    if type(getfpscap) == "function" then
        OriginalFPS = getfpscap()
    end
end)

local function ApplyFPS()
    if type(setfpscap) == "function" then
        pcall(setfpscap, Config.FPS)
    end
end

local function RestoreFPS()
    if OriginalFPS and type(setfpscap) == "function" then
        pcall(setfpscap, OriginalFPS)
    end
end

--==================================================
-- PROPERTY SAVE / RESTORE
--==================================================

local function SaveProperty(obj, property, value)
    SavedSettings[obj] = SavedSettings[obj] or {}

    if SavedSettings[obj][property] == nil then
        local success, original = pcall(function()
            return obj[property]
        end)

        if success then
            SavedSettings[obj][property] = original
        end
    end

    pcall(function()
        obj[property] = value
    end)
end

local function RestoreSettings()
    for obj, properties in pairs(SavedSettings) do
        if obj and obj.Parent then
            for property, original in pairs(properties) do
                pcall(function()
                    obj[property] = original
                end)
            end
        end
    end

    table.clear(SavedSettings)
    table.clear(Processed)
end

-- REMOVE MAPS: hide map visuals without deleting instances or changing physics.
-- Interactive models/parts are kept visible; scripts, prompts, detectors,
-- collisions, touch and query properties are never modified.
local MapSavedSettings = {}

local function SaveMapProperty(obj, property, value)
    MapSavedSettings[obj] = MapSavedSettings[obj] or {}

    if MapSavedSettings[obj][property] == nil then
        local ok, original = pcall(function()
            return obj[property]
        end)
        if ok then
            MapSavedSettings[obj][property] = original
        end
    end

    pcall(function()
        obj[property] = value
    end)
end

local MapRemovalRunId = 0
local MAP_REMOVAL_BATCH_SIZE = 150

-- DEEP ASSET UNLOAD: strip local visual assets while preserving gameplay instances.
-- This cannot force Roblox to release engine-managed GPU/texture cache memory.
local TextureUnloadCount = 0
local TextureUnloadLabel

-- Blox Fruits place IDs (First Sea, Second Sea, Third Sea).
local BLOX_FRUITS_PLACE_IDS = {
    [2753915549] = true,
    [4442272183] = true,
    [7449423635] = true
}

local function IsBloxFruits()
    return BLOX_FRUITS_PLACE_IDS[game.PlaceId] == true
end

local function IsBloxFruitsWaterPlane(obj)
    if not IsBloxFruits() or not obj:IsA("BasePart") then
        return false
    end

    -- Support both a literal "Map.WaterBase-Plane" name and
    -- WaterBase-Plane parented directly under a Map instance.
    if obj.Name == "Map.WaterBase-Plane" then
        return true
    end

    return obj.Name == "WaterBase-Plane"
        and obj.Parent ~= nil
        and obj.Parent.Name == "Map"
end

local function SetGraySky()
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    if not atmosphere then
        atmosphere = Instance.new("Atmosphere")
        atmosphere.Name = "LowResourceGrayAtmosphere"
        atmosphere.Parent = Lighting
    end

    pcall(function()
        atmosphere.Color = Color3.fromRGB(135, 135, 135)
        atmosphere.Decay = Color3.fromRGB(100, 100, 100)
        atmosphere.Density = 0.65
        atmosphere.Haze = 2
        atmosphere.Glare = 0
    end)
end
local function IsProtectedTextureObject(obj)
    if obj:IsA("BasePart") then
        if obj:IsA("Seat") or obj:IsA("VehicleSeat")
            or obj:IsA("SpawnLocation") or obj:IsA("TrussPart") then
            return true
        end
        local model = obj:FindFirstAncestorOfClass("Model")
        if model and Players:GetPlayerFromCharacter(model) then return true end
        for _, child in ipairs(obj:GetDescendants()) do
            if child:IsA("ProximityPrompt") or child:IsA("ClickDetector")
                or child.ClassName == "TouchTransmitter" then
                return true
            end
        end
    end

    local ancestor = obj
    while ancestor and ancestor ~= Workspace and ancestor ~= Lighting do
        if ancestor:IsA("Tool") or ancestor:IsA("Accessory") then return true end
        if ancestor:IsA("Model") and Players:GetPlayerFromCharacter(ancestor) then return true end
        ancestor = ancestor.Parent
    end
    return false
end

local function CountTextureUnload()
    TextureUnloadCount += 1
end

local function UnloadTextureObject(obj)
    if not Config.UnloadTextures or not obj or not obj.Parent then return end
    if IsProtectedTextureObject(obj) then return end

    local class = obj.ClassName
    local ok = false

    if IsBloxFruitsWaterPlane(obj) then
        -- Hide the sea surface locally without changing collision or touch behavior.
        ok = pcall(function()
            obj.Transparency = 1
            obj.LocalTransparencyModifier = 1
        end)
    elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
        ok = pcall(function() obj:Destroy() end)
    elseif obj:IsA("MeshPart") then
        ok = pcall(function()
            obj.TextureID = ""
            obj.MaterialVariant = ""
            obj.Transparency = 1
            obj.LocalTransparencyModifier = 1
        end)
    elseif obj:IsA("BasePart") then
        -- Hide geometry without changing collision, touch, query or physics.
        ok = pcall(function()
            obj.Transparency = 1
            obj.LocalTransparencyModifier = 1
        end)
    elseif obj:IsA("SpecialMesh") then
        ok = pcall(function() obj.TextureId = "" end)
    elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        -- Clear only the image; ImageButton input/click behavior remains.
        ok = pcall(function() obj.Image = "" end)
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")
        or obj:IsA("Highlight") or obj:IsA("PointLight") or obj:IsA("SpotLight")
        or obj:IsA("SurfaceLight") then
        ok = pcall(function() obj.Enabled = false end)
    elseif obj:IsA("PostEffect") then
        ok = pcall(function() obj.Enabled = false end)
    elseif class == "Sky" then
        ok = pcall(function()
            obj:Destroy()
            SetGraySky()
        end)
    elseif class == "Atmosphere" then
        ok = pcall(function()
            obj.Color = Color3.fromRGB(135, 135, 135)
            obj.Decay = Color3.fromRGB(100, 100, 100)
            obj.Density = 0.65
            obj.Haze = 2
            obj.Glare = 0
        end)
    elseif class == "Clouds" then
        ok = pcall(function() obj:Destroy() end)
    end

    if ok then CountTextureUnload() end
end

local function ApplyTextureUnload()
    if not Config.UnloadTextures then
        if TextureUnloadLabel then TextureUnloadLabel.Text = "OFF - REJOIN TO RESTORE VISUAL ASSETS" end
        return
    end

    TextureUnloadCount = 0
    if TextureUnloadLabel then TextureUnloadLabel.Text = "DEEP UNLOAD: SCANNING..." end

    -- Replace the skybox with a neutral gray atmosphere.
    SetGraySky()

    task.spawn(function()
        local workspaceObjects = Workspace:GetDescendants()
        local lightingObjects = Lighting:GetDescendants()
        local guiObjects = PlayerGui:GetDescendants()
        local total = #workspaceObjects + #lightingObjects + #guiObjects
        local processed = 0

        local function ProcessList(objects)
            for _, obj in ipairs(objects) do
                if not Config.UnloadTextures then return false end
                UnloadTextureObject(obj)
                processed += 1
                if processed % 150 == 0 then
                    if TextureUnloadLabel then
                        TextureUnloadLabel.Text = string.format("DEEP UNLOAD: %d/%d", processed, total)
                    end
                    task.wait()
                end
            end
            return true
        end

        if not ProcessList(workspaceObjects) then return end
        if not ProcessList(lightingObjects) then return end
        if not ProcessList(guiObjects) then return end

        if TextureUnloadLabel then
            TextureUnloadLabel.Text = string.format(
                "DEEP UNLOAD: %d VISUAL ASSETS | REJOIN TO RESTORE",
                TextureUnloadCount
            )
        end
    end)
end
local MapProgressLabel, MapProgressFill
local function SetMapProgress(done, total, state)
    if MapProgressLabel then
        MapProgressLabel.Text = string.format("REMOVE MAPS: %s  %d/%d", state, done, total)
    end
    if MapProgressFill then
        MapProgressFill.Size = UDim2.new(total > 0 and math.clamp(done / total, 0, 1) or 0, 0, 1, 0)
    end
end

local function RestoreMapVisuals()
    -- Cancel any in-progress gradual map pass before restoring visuals.
    MapRemovalRunId += 1

    for obj, properties in pairs(MapSavedSettings) do
        if obj and obj.Parent then
            for property, original in pairs(properties) do
                pcall(function()
                    obj[property] = original
                end)
            end
        end
    end
    table.clear(MapSavedSettings)
end

local function IsInteractionObject(obj)
    return obj:IsA("ProximityPrompt")
        or obj:IsA("ClickDetector")
        or obj.ClassName == "TouchTransmitter"
end

local function RestoreInteractionHost(interaction)
    local host = interaction and interaction.Parent
    while host and host ~= Workspace and not host:IsA("BasePart") do
        host = host.Parent
    end

    local saved = host and MapSavedSettings[host]
    if not saved then
        return
    end

    -- Keep a newly-added prompt/detector host visible while preserving its physics.
    for property, original in pairs(saved) do
        pcall(function()
            host[property] = original
        end)
    end
    MapSavedSettings[host] = nil
end

local function IsProtectedMapPart(part, interactionHosts)
    if part:IsA("Seat") or part:IsA("VehicleSeat")
        or part:IsA("SpawnLocation") or part:IsA("TrussPart") then
        return true
    end

    local character = part:FindFirstAncestorOfClass("Model")
    if character and Players:GetPlayerFromCharacter(character) then
        return true
    end

    local ancestor = part
    while ancestor and ancestor ~= Workspace do
        if ancestor:IsA("Tool") or ancestor:IsA("Accessory") then
            return true
        end
        ancestor = ancestor.Parent
    end

    -- Protect only the actual part hosting an interaction, not its entire Model.
    if interactionHosts and interactionHosts[part] then
        return true
    end

    if not interactionHosts then
        for _, descendant in ipairs(part:GetDescendants()) do
            if IsInteractionObject(descendant) then
                return true
            end
        end
    end

    return false
end

local function ApplyMapObject(obj, interactionHosts)
    if not Config.RemoveMaps or not obj or not obj.Parent then
        return
    end

    if obj:IsA("BasePart") then
        if not IsProtectedMapPart(obj, interactionHosts) then
            -- Visual-only changes: keep collision, touch, query, anchoring and physics intact.
            SaveMapProperty(obj, "Transparency", 1)
            SaveMapProperty(obj, "LocalTransparencyModifier", 1)
        end
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        local parent = obj.Parent
        if not (parent and parent:IsA("BasePart") and IsProtectedMapPart(parent, interactionHosts)) then
            SaveMapProperty(obj, "Transparency", 1)
        end
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail")
        or obj:IsA("Beam") or obj:IsA("Fire")
        or obj:IsA("Smoke") or obj:IsA("Sparkles")
        or obj:IsA("Highlight") then
        SaveMapProperty(obj, "Enabled", false)
    elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        SaveMapProperty(obj, "Enabled", false)
    end
end

local function GetMapObjectPosition(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    end

    local parent = obj.Parent
    while parent and parent ~= Workspace do
        if parent:IsA("BasePart") then
            return parent.Position
        elseif parent:IsA("Attachment") then
            return parent.WorldPosition
        end
        parent = parent.Parent
    end

    return nil
end

local function ApplyMapRemoval()
    if not Config.RemoveMaps then
        MapRemovalRunId += 1
        SetMapProgress(0, 0, "OFF")
        return
    end

    MapRemovalRunId += 1
    local runId = MapRemovalRunId

    task.spawn(function()
        SetMapProgress(0, 0, "SCANNING")
        local descendants = Workspace:GetDescendants()
        local interactionHosts = {}
        local candidates = {}

        -- Find only the exact BasePart that hosts each prompt/detector.
        for _, obj in ipairs(descendants) do
            if IsInteractionObject(obj) then
                local host = obj.Parent
                while host and host ~= Workspace and not host:IsA("BasePart") do
                    host = host.Parent
                end
                if host and host:IsA("BasePart") then
                    interactionHosts[host] = true
                end
            end
        end

        local character = Players.LocalPlayer and Players.LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local origin = root and root.Position

        for _, obj in ipairs(descendants) do
            if obj:IsA("BasePart") then
                if not IsProtectedMapPart(obj, interactionHosts) then
                    local distance = origin and (obj.Position - origin).Magnitude or math.huge
                    candidates[#candidates + 1] = {Object = obj, Distance = distance}
                end
            elseif obj:IsA("Decal") or obj:IsA("Texture")
                or obj:IsA("ParticleEmitter") or obj:IsA("Trail")
                or obj:IsA("Beam") or obj:IsA("Fire")
                or obj:IsA("Smoke") or obj:IsA("Sparkles")
                or obj:IsA("Highlight") or obj:IsA("PointLight")
                or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
                local position = GetMapObjectPosition(obj)
                local distance = origin and position and (position - origin).Magnitude or math.huge
                candidates[#candidates + 1] = {Object = obj, Distance = distance}
            end
        end

        table.sort(candidates, function(a, b)
            return a.Distance < b.Distance
        end)

        local total = #candidates
        local done = 0
        SetMapProgress(0, total, "REMOVING")

        for _, candidate in ipairs(candidates) do
            if Destroyed or not Config.RemoveMaps or runId ~= MapRemovalRunId then
                return
            end

            ApplyMapObject(candidate.Object, interactionHosts)
            done += 1

            if done % MAP_REMOVAL_BATCH_SIZE == 0 then
                SetMapProgress(done, total, "REMOVING")
                task.wait()
            end
        end

        if not Destroyed and Config.RemoveMaps and runId == MapRemovalRunId then
            SetMapProgress(total, total, "DONE")
        end
    end)
end

local function ToGray(color)
    local gray = color.R * 0.299
        + color.G * 0.587
        + color.B * 0.114

    return Color3.new(gray, gray, gray)
end

--==================================================
-- OBJECT OPTIMIZATION
--==================================================

local function OptimizeObject(obj)
    if not Enabled or Processed[obj] then
        return
    end

    Processed[obj] = true

    if Config.Grayscale then
        if obj:IsA("BasePart") then
            SaveProperty(obj, "Color", ToGray(obj.Color))
            SaveProperty(obj, "Material", Enum.Material.SmoothPlastic)

        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            SaveProperty(obj, "Color3", ToGray(obj.Color3))
        end
    end

    if Config.Shadows and obj:IsA("BasePart") then
        SaveProperty(obj, "CastShadow", false)
    end

    if Config.Particles then
        if obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Fire")
        or obj:IsA("Smoke")
        or obj:IsA("Sparkles") then
            SaveProperty(obj, "Enabled", false)
        end
    end

    if Config.Lights then
        if obj:IsA("PointLight")
        or obj:IsA("SpotLight")
        or obj:IsA("SurfaceLight") then
            SaveProperty(obj, "Enabled", false)
        end
    end

    if Config.Lights and obj:IsA("PostEffect") then
        SaveProperty(obj, "Enabled", false)
    end
end

local function ApplyLighting()
    if Config.Shadows then
        SaveProperty(Lighting, "GlobalShadows", false)
    end

    if Config.Grayscale then
        -- Không thay đổi toàn bộ màu Lighting để tránh ảnh hưởng quá mức.
    end

    if Config.Particles then
        local terrain = Workspace:FindFirstChildOfClass("Terrain")

        if terrain then
            SaveProperty(terrain, "Decoration", false)
        end
    end
end

local function ApplyAll()
    if not Enabled then
        return
    end

    ScanId += 1
    local thisScan = ScanId

    ApplyFPS()
    ApplyLighting()

    task.spawn(function()
        local descendants = Workspace:GetDescendants()

        for i, obj in ipairs(descendants) do
            if not Enabled or thisScan ~= ScanId then
                return
            end

            OptimizeObject(obj)

            if i % 100 == 0 then
                task.wait()
            end
        end
    end)
end

local function Reapply()
    if not Enabled then
        return
    end

    ScanId += 1
    RestoreSettings()
    ApplyAll()
end

--==================================================
-- BLACK SCREEN
--==================================================

local BlackGui = Instance.new("ScreenGui")
BlackGui.Name = "LowResourceBlackScreen"
BlackGui.IgnoreGuiInset = true
BlackGui.ResetOnSpawn = false
BlackGui.DisplayOrder = 900
BlackGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local BlackFrame = Instance.new("Frame")
BlackFrame.Name = "Black"
BlackFrame.Size = UDim2.fromScale(1, 1)
BlackFrame.Position = UDim2.fromScale(0, 0)
BlackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
BlackFrame.BackgroundTransparency = 0
BlackFrame.BorderSizePixel = 0
BlackFrame.Visible = false
BlackFrame.Active = false
BlackFrame.ZIndex = 1
BlackFrame.Parent = BlackGui

local function ApplyBlackScreen()
    BlackFrame.Visible = Enabled and Config.BlackScreen
end

--==================================================
-- ENABLE / DISABLE
--==================================================

local function EnableOptimizer()
    if Enabled or Destroyed then
        return
    end

    Enabled = true

    table.clear(SavedSettings)
    table.clear(Processed)

    ApplyAll()
    ApplyBlackScreen()
end

local function DisableOptimizer()
    if not Enabled then
        return
    end

    Enabled = false
    ScanId += 1

    RestoreSettings()
    RestoreFPS()
    ApplyBlackScreen()
end

local function ToggleOptimizer()
    if Enabled then
        DisableOptimizer()
    else
        EnableOptimizer()
    end
end

--==================================================
-- GUI
--==================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LowResourceOptimizer"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 1000
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(330, 750)
Main.Position = UDim2.new(0.5, -165, 0.5, -375)
Main.BackgroundColor3 = Color3.fromRGB(23, 23, 28)
Main.BorderSizePixel = 0
Main.Visible = false -- Start hidden on every server; press HOME to show.
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 65, 75)
MainStroke.Thickness = 1
MainStroke.Parent = Main

local function MakeLabel(parent, text, position, size, textSize)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = position
    label.Size = size
    label.Font = Enum.Font.Gotham
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 235)
    label.TextSize = textSize or 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function MakeButton(parent, text, position, size)
    local button = Instance.new("TextButton")
    button.Position = position
    button.Size = size
    button.BackgroundColor3 = Color3.fromRGB(43, 43, 52)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.TextColor3 = Color3.fromRGB(240, 240, 245)
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    return button
end

-- Header: only this area can drag the window.
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
Header.BorderSizePixel = 0
Header.Active = true
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 10)
HeaderCorner.Parent = Header

local HeaderTitle = MakeLabel(
    Header,
    "LOW RESOURCE OPTIMIZER",
    UDim2.fromOffset(15, 4),
    UDim2.new(1, -30, 0, 23),
    14
)
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.Size = UDim2.new(1, -105, 0, 23)

local MinimizeButton = MakeButton(
    Header,
    "–",
    UDim2.new(1, -78, 0, 12),
    UDim2.fromOffset(28, 30)
)
MinimizeButton.TextSize = 20
MinimizeButton.MouseButton1Click:Connect(function()
    if not Destroyed then
        Main.Visible = false
    end
end)

local CloseButton = MakeButton(
    Header,
    "X",
    UDim2.new(1, -42, 0, 12),
    UDim2.fromOffset(28, 30)
)
CloseButton.BackgroundColor3 = Color3.fromRGB(155, 55, 55)
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)

local Status = MakeLabel(
    Main,
    "STATUS: DISABLED",
    UDim2.fromOffset(15, 61),
    UDim2.new(1, -30, 0, 20),
    12
)

local function UpdateStatus()
    if Enabled then
        Status.Text = "STATUS: ENABLED"
        Status.TextColor3 = Color3.fromRGB(100, 220, 140)
    else
        Status.Text = "STATUS: DISABLED"
        Status.TextColor3 = Color3.fromRGB(230, 110, 110)
    end

    EnableButton.Text = Enabled and "DISABLE OPTIMIZER [F]" or "ENABLE OPTIMIZER [F]"
end

EnableButton = MakeButton(
    Main,
    "ENABLE OPTIMIZER [F]",
    UDim2.fromOffset(15, 88),
    UDim2.new(1, -30, 0, 35)
)

EnableButton.BackgroundColor3 = Color3.fromRGB(55, 105, 75)

EnableButton.MouseButton1Click:Connect(function()
    ToggleOptimizer()
    UpdateStatus()
end)

--==================================================
-- MODE PRESETS
--==================================================

local ModeButtons = {}
local ModeNames = {
    {"BALANCED", "BALANCED"},
    {"PERFORMANCE", "PERFORMANCE"},
    {"ULTRA LOW", "ULTRA_LOW"},
    {"SUPER ULTRA LOW", "SUPER_ULTRA_LOW"},
    {"AFK BALANCE", "AFK_BALANCE"}
}

local function UpdateModeUI()
    for mode, button in pairs(ModeButtons) do
        local selected = Config.Mode == mode
        button.BackgroundColor3 = selected
            and Color3.fromRGB(55, 105, 75)
            or Color3.fromRGB(43, 43, 52)
    end
end

for index, item in ipairs(ModeNames) do
    local x, y
    if index <= 3 then
        x = 15 + (index - 1) * 101
        y = 188
    else
        x = 65 + (index - 4) * 101
        y = 220
    end

    local button = MakeButton(
        Main,
        item[1],
        UDim2.fromOffset(x, y),
        UDim2.fromOffset(96, 28)
    )
    button.TextSize = index >= 4 and 8 or 10
    ModeButtons[item[2]] = button
end

UpdateModeUI()

--==================================================
-- FPS SLIDER
--==================================================

MakeLabel(
    Main,
    "FPS LIMIT",
    UDim2.fromOffset(15, 135),
    UDim2.fromOffset(100, 20),
    12
)

local FPSValue = MakeLabel(
    Main,
    tostring(Config.FPS),
    UDim2.new(1, -75, 0, 135),
    UDim2.fromOffset(60, 20),
    12
)

FPSValue.TextXAlignment = Enum.TextXAlignment.Right

local SliderBack = Instance.new("Frame")
SliderBack.Position = UDim2.fromOffset(15, 165)
SliderBack.Size = UDim2.new(1, -30, 0, 8)
SliderBack.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
SliderBack.BorderSizePixel = 0
SliderBack.Parent = Main

local SliderCorner = Instance.new("UICorner")
SliderCorner.CornerRadius = UDim.new(1, 0)
SliderCorner.Parent = SliderBack

local SliderFill = Instance.new("Frame")
SliderFill.Size = UDim2.new((Config.FPS - 5) / 115, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromRGB(100, 170, 255)
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderBack

local FillCorner = Instance.new("UICorner")
FillCorner.CornerRadius = UDim.new(1, 0)
FillCorner.Parent = SliderFill

local SliderButton = Instance.new("TextButton")
SliderButton.Size = UDim2.new(1, 0, 0, 24)
SliderButton.Position = UDim2.new(0, 0, 0.5, -12)
SliderButton.BackgroundTransparency = 1
SliderButton.Text = ""
SliderButton.Parent = SliderBack

local Sliding = false

local function SetFPSFromX(x)
    local left = SliderBack.AbsolutePosition.X
    local width = SliderBack.AbsoluteSize.X

    local alpha = math.clamp((x - left) / width, 0, 1)
    local value = math.floor((5 + alpha * 115) / 5 + 0.5) * 5

    Config.FPS = math.clamp(value, 5, 120)
    Config.Mode = "CUSTOM"
    UpdateModeUI()

    local progress = (Config.FPS - 5) / 115

    SliderFill.Size = UDim2.new(progress, 0, 1, 0)
    FPSValue.Text = tostring(Config.FPS)

    if Enabled then
        ApplyFPS()
    end

    AutoSave()
end

SliderButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Sliding = true
        SetFPSFromX(input.Position.X)
    end
end)

Connections.SliderChanged = UIS.InputChanged:Connect(function(input)
    if Sliding then
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            SetFPSFromX(input.Position.X)
        end
    end
end)

Connections.SliderEnded = UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Sliding = false
    end
end)

--==================================================
-- SETTING TOGGLES
--==================================================

local function MakeToggle(name, key, y)
    local button = MakeButton(
        Main,
        "",
        UDim2.fromOffset(15, y),
        UDim2.new(1, -30, 0, 32)
    )

    local function Update()
        local state = Config[key]

        button.Text = name .. "     [" .. (state and "ON" or "OFF") .. "]"

        if state then
            button.TextColor3 = Color3.fromRGB(120, 220, 150)
        else
            button.TextColor3 = Color3.fromRGB(210, 210, 215)
        end
    end

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        Config.Mode = "CUSTOM"
        UpdateModeUI()

        Update()

        if key == "BlackScreen" then
            ApplyBlackScreen()
        elseif key == "RemoveMaps" then
            if Config.RemoveMaps then
                ApplyMapRemoval()
            else
                RestoreMapVisuals()
            end
        elseif Enabled then
            Reapply()
        end

        AutoSave()
    end)

    Update()

    return Update
end

local UpdateGrayscale = MakeToggle("GRAYSCALE", "Grayscale", 258)
local UpdateShadows = MakeToggle("DISABLE SHADOWS", "Shadows", 296)
local UpdateParticles = MakeToggle("DISABLE PARTICLES", "Particles", 334)
local UpdateLights = MakeToggle("DISABLE LIGHTS", "Lights", 372)
local UpdateBlackScreen = MakeToggle("BLACK SCREEN", "BlackScreen", 410)
local UpdateRemoveMaps = MakeToggle("REMOVE MAPS", "RemoveMaps", 448)

-- One-way for this session: OFF stops future removals but does not restore assets.
local UnloadTexturesButton = MakeButton(Main, "", UDim2.fromOffset(15, 516), UDim2.new(1, -30, 0, 32))
local function UpdateUnloadTexturesUI()
    local enabled = Config.UnloadTextures
    UnloadTexturesButton.Text = "UNLOAD TEXTURES     [" .. (enabled and "ON" or "OFF") .. "]"
    UnloadTexturesButton.TextColor3 = enabled and Color3.fromRGB(230, 175, 105) or Color3.fromRGB(210, 210, 215)
end
UnloadTexturesButton.MouseButton1Click:Connect(function()
    Config.UnloadTextures = not Config.UnloadTextures
    UpdateUnloadTexturesUI()
    if Config.UnloadTextures then
        ApplyTextureUnload()
    elseif TextureUnloadLabel then
        TextureUnloadLabel.Text = "OFF - REJOIN REQUIRED TO RESTORE TEXTURES"
    end
    AutoSave()
end)
TextureUnloadLabel = MakeLabel(Main, "OFF - REJOIN REQUIRED TO RESTORE TEXTURES", UDim2.fromOffset(15, 550), UDim2.new(1, -30, 0, 16), 9)
TextureUnloadLabel.TextColor3 = Color3.fromRGB(220, 170, 105)
UpdateUnloadTexturesUI()

-- REMOVE MAPS progress indicator
MapProgressLabel = MakeLabel(
    Main,
    "REMOVE MAPS: IDLE",
    UDim2.fromOffset(15, 482),
    UDim2.new(1, -30, 0, 16),
    9
)
MapProgressLabel.TextColor3 = Color3.fromRGB(145, 185, 220)

local MapProgressBack = Instance.new("Frame")
MapProgressBack.Position = UDim2.fromOffset(15, 501)
MapProgressBack.Size = UDim2.new(1, -30, 0, 7)
MapProgressBack.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
MapProgressBack.BorderSizePixel = 0
MapProgressBack.Parent = Main

local MapProgressBackCorner = Instance.new("UICorner")
MapProgressBackCorner.CornerRadius = UDim.new(1, 0)
MapProgressBackCorner.Parent = MapProgressBack

MapProgressFill = Instance.new("Frame")
MapProgressFill.Size = UDim2.new(0, 0, 1, 0)
MapProgressFill.BackgroundColor3 = Color3.fromRGB(90, 175, 125)
MapProgressFill.BorderSizePixel = 0
MapProgressFill.Parent = MapProgressBack

local MapProgressFillCorner = Instance.new("UICorner")
MapProgressFillCorner.CornerRadius = UDim.new(1, 0)
MapProgressFillCorner.Parent = MapProgressFill

--==================================================
-- CONFIG BUTTONS
--==================================================

local LoadConfigButton = MakeButton(
    Main,
    "LOAD CONFIG",
    UDim2.fromOffset(15, 390),
    UDim2.new(0.5, -20, 0, 30)
)

local ResetConfigButton = MakeButton(
    Main,
    "RESET CONFIG",
    UDim2.new(0.5, 5, 0, 390),
    UDim2.new(0.5, -20, 0, 30)
)

local UpdateKeybindUI

local function UpdateConfigUI()
    FPSValue.Text = tostring(Config.FPS)
    SliderFill.Size = UDim2.new((Config.FPS - 5) / 115, 0, 1, 0)
    UpdateModeUI()

    UpdateGrayscale()
    UpdateShadows()
    UpdateParticles()
    UpdateLights()
    UpdateBlackScreen()
    UpdateRemoveMaps()
    UpdateUnloadTexturesUI()
    if UpdateKeybindUI then UpdateKeybindUI() end

    if Enabled then
        Reapply()
    else
        ApplyBlackScreen()
    end

    if Config.RemoveMaps then
        ApplyMapRemoval()
    else
        RestoreMapVisuals()
    end
    if Config.UnloadTextures then ApplyTextureUnload() end
end

for mode, button in pairs(ModeButtons) do
    button.MouseButton1Click:Connect(function()
        local preset = Presets[mode]

        for key, value in pairs(preset) do
            Config[key] = value
        end

        Config.Mode = mode
        UpdateConfigUI()
        AutoSave()
        print("[LowResource] Mode selected:", mode)
    end)
end

LoadConfigButton.Position = UDim2.fromOffset(15, 578)
ResetConfigButton.Position = UDim2.new(0.5, 5, 0, 578)

LoadConfigButton.MouseButton1Click:Connect(function()
    LoadConfig()
    UpdateConfigUI()
    print("[LowResource] Config loaded.")
end)

ResetConfigButton.MouseButton1Click:Connect(function()
    for key, value in pairs(Defaults) do
        Config[key] = value
    end

    UpdateConfigUI()
    AutoSave()
    print("[LowResource] Config reset to defaults.")
end)

--==================================================
-- CUSTOM KEYBINDS
--==================================================

local PendingKeybind = nil

local OpenGuiKeyButton = MakeButton(
    Main,
    "",
    UDim2.fromOffset(15, 616),
    UDim2.new(0.5, -20, 0, 26)
)

local ToggleOptimizeKeyButton = MakeButton(
    Main,
    "",
    UDim2.new(0.5, 5, 0, 616),
    UDim2.new(0.5, -20, 0, 26)
)

OpenGuiKeyButton.TextSize = 10
ToggleOptimizeKeyButton.TextSize = 10

UpdateKeybindUI = function()
    OpenGuiKeyButton.Text = "TOGGLE GUI: " .. string.upper(Config.OpenGuiKey)
    ToggleOptimizeKeyButton.Text = "TOGGLE: " .. string.upper(Config.ToggleOptimizeKey)
end

OpenGuiKeyButton.MouseButton1Click:Connect(function()
    PendingKeybind = "OpenGuiKey"
    OpenGuiKeyButton.Text = "PRESS A KEY..."
end)

ToggleOptimizeKeyButton.MouseButton1Click:Connect(function()
    PendingKeybind = "ToggleOptimizeKey"
    ToggleOptimizeKeyButton.Text = "PRESS A KEY..."
end)

UpdateKeybindUI()

MakeLabel(
    Main,
    "Click a keybind button, then press your desired key.",
    UDim2.fromOffset(15, 646),
    UDim2.new(1, -30, 0, 16),
    9
).TextColor3 = Color3.fromRGB(145, 145, 155)

MakeLabel(
    Main,
    "CONFIG AUTO-SAVES WHEN SETTINGS CHANGE",
    UDim2.fromOffset(15, 669),
    UDim2.new(1, -30, 0, 16),
    9
).TextColor3 = Color3.fromRGB(120, 220, 150)

local RuntimeLabel = MakeLabel(
    Main,
    string.format("Executor: %s | Versions: v%s", ExecutorName, SCRIPT_VERSION),
    UDim2.fromOffset(15, 694),
    UDim2.new(1, -30, 0, 18),
    9
)
RuntimeLabel.TextColor3 = Color3.fromRGB(145, 145, 160)

local UpdateCheckLabel = MakeLabel(
    Main,
    "UPDATE CHECK: STARTING...",
    UDim2.fromOffset(15, 714),
    UDim2.new(1, -30, 0, 18),
    9
)
UpdateCheckLabel.TextColor3 = Color3.fromRGB(145, 145, 160)

--==================================================
-- DRAG WINDOW
--==================================================

local Dragging = false
local DragStart = nil
local StartPosition = nil

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

Connections.DragChanged = UIS.InputChanged:Connect(function(input)
    if Dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
    end
end)

Connections.DragEnded = UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        Dragging = false
    end
end)

--==================================================
-- PARENT GUI
--==================================================

local function SetGuiParent(gui)
    local success = pcall(function()
        gui.Parent = game:GetService("CoreGui")
    end)

    if not success or not gui.Parent then
        gui.Parent = PlayerGui
    end
end

SetGuiParent(BlackGui)
SetGuiParent(ScreenGui)

local activeInstanceState = ExecutorEnv[INSTANCE_STATE_KEY]
if type(activeInstanceState) == "table" and activeInstanceState.token == InstanceToken then
    activeInstanceState.status = "running"
end

--==================================================
-- SHUTDOWN
--==================================================

local function ShutdownScript()
    if Destroyed then
        return
    end

    Destroyed = true
    ExecutorEnv.__LowResourceShutdown = true

    local activeState = ExecutorEnv[INSTANCE_STATE_KEY]
    if type(activeState) == "table" and activeState.token == InstanceToken then
        ExecutorEnv[INSTANCE_STATE_KEY] = nil
    end

    if Enabled then
        DisableOptimizer()
    else
        ScanId += 1
        RestoreSettings()
        RestoreFPS()
    end

    RestoreMapVisuals()

    for _, connection in pairs(Connections) do
        if connection then
            pcall(function()
                connection:Disconnect()
            end)
        end
    end
    table.clear(Connections)

    pcall(function() LoadingGui:Destroy() end)
    pcall(function() BlackGui:Destroy() end)
    pcall(function() ScreenGui:Destroy() end)

    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Low Resource Optimizer",
            Text = "Script stopped successfully",
            Duration = 4
        })
    end)

    print("[LowResource] Script shutdown successfully.")
end

CloseButton.MouseButton1Click:Connect(ShutdownScript)

-- Fade the loading screen away to reveal the main optimizer UI.
task.spawn(function()
    local fadeInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    for _, object in ipairs(LoadingGui:GetDescendants()) do
        if object:IsA("Frame") then
            TweenService:Create(object, fadeInfo, {BackgroundTransparency = 1}):Play()
        elseif object:IsA("TextLabel") then
            TweenService:Create(object, fadeInfo, {
                BackgroundTransparency = 1,
                TextTransparency = 1
            }):Play()
        elseif object:IsA("UIStroke") then
            TweenService:Create(object, fadeInfo, {Transparency = 1}):Play()
        end
    end

    TweenService:Create(LoadingBackground, fadeInfo, {BackgroundTransparency = 1}):Play()
    task.wait(0.6)
    LoadingGui:Destroy()
end)

--==================================================
-- HOTKEYS
--==================================================

Connections.Hotkeys = UIS.InputBegan:Connect(function(input, gameProcessed)
    if Destroyed or UIS:GetFocusedTextBox() then
        return
    end

    if PendingKeybind then
        if input.KeyCode == Enum.KeyCode.Unknown then
            return
        end

        if input.KeyCode == Enum.KeyCode.Escape then
            PendingKeybind = nil
            UpdateKeybindUI()
            return
        end

        local newKey = input.KeyCode.Name
        local otherKey = PendingKeybind == "OpenGuiKey"
            and Config.ToggleOptimizeKey
            or Config.OpenGuiKey

        if newKey == otherKey then
            warn("[LowResource] That key is already assigned to the other action.")
            PendingKeybind = nil
            UpdateKeybindUI()
            return
        end

        Config[PendingKeybind] = newKey
        PendingKeybind = nil
        UpdateKeybindUI()
        AutoSave()
        print("[LowResource] Keybind updated:", newKey)
        return
    end

    if input.KeyCode.Name == Config.ToggleOptimizeKey then
        ToggleOptimizer()
        UpdateStatus()
    elseif input.KeyCode == Enum.KeyCode.Home
        or input.KeyCode.Name == Config.OpenGuiKey then
        Main.Visible = not Main.Visible
    end
end)

--==================================================
-- NEW OBJECTS
--==================================================

Connections.DescendantAdded = Workspace.DescendantAdded:Connect(function(obj)
    if Destroyed then
        return
    end

    task.defer(function()
        if Destroyed then
            return
        end

        if IsInteractionObject(obj) then
            RestoreInteractionHost(obj)
        end

        if Enabled then
            OptimizeObject(obj)
        end

        if Config.RemoveMaps then
            ApplyMapObject(obj)
        end
        if Config.UnloadTextures then
            UnloadTextureObject(obj)
        end
    end)
end)

Connections.LightingDescendantAdded = Lighting.DescendantAdded:Connect(function(obj)
    if Destroyed then return end
    task.defer(function()
        if not Destroyed and Config.UnloadTextures then
            UnloadTextureObject(obj)
        end
    end)
end)

Connections.PlayerGuiDescendantAdded = PlayerGui.DescendantAdded:Connect(function(obj)
    if Destroyed then return end
    task.defer(function()
        if not Destroyed and Config.UnloadTextures then
            UnloadTextureObject(obj)
        end
    end)
end)

--==================================================
-- INITIALIZE
--==================================================

UpdateStatus()
ApplyBlackScreen()
if Config.UnloadTextures then
    ApplyTextureUnload()
end

task.spawn(function()
    for attempt = 1, 6 do
        if Destroyed then
            return
        end

        local ok = pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "Script initialized",
                Text = "Toggle GUI by pressing HOME",
                Duration = 5
            })
        end)

        if ok then
            break
        end

        task.wait(0.5)
    end
end)

task.delay(1, function()
    if Destroyed then
        return
    end

    if Config.AutoEnable then
        EnableOptimizer()
        UpdateStatus()
    end
end)

print("[LowResource] Loaded successfully.")
print("[LowResource] Home = Open GUI | Insert = Toggle optimizer (default keybinds)")

--==================================================
-- VERSION CHECKER
-- Checks immediately, then every 10 seconds and reports status in the GUI.
--==================================================

local VERSION_CHECK_INTERVAL = 10
local versionElapsed = VERSION_CHECK_INTERVAL
local versionCheckBusy = false
local nextCheckIn = VERSION_CHECK_INTERVAL
local updateStatusText = "UPDATE CHECK: STARTING..."
local updateStatusColor = Color3.fromRGB(145, 145, 160)

local function RenderUpdateStatus()
    if versionCheckBusy then
        UpdateCheckLabel.Text = "UPDATE CHECK: CHECKING..."
        UpdateCheckLabel.TextColor3 = Color3.fromRGB(230, 190, 95)
        return
    end

    UpdateCheckLabel.Text = updateStatusText .. " | NEXT: " .. tostring(nextCheckIn) .. "s"
    UpdateCheckLabel.TextColor3 = updateStatusColor
end

local function CheckForUpdate()
    if versionCheckBusy then
        return
    end

    versionCheckBusy = true
    RenderUpdateStatus()

    task.spawn(function()
        local latest = FetchLatestVersion()

        if Destroyed then
            versionCheckBusy = false
            return
        end

        if not latest then
            updateStatusText = "UPDATE CHECK: UNAVAILABLE"
            updateStatusColor = Color3.fromRGB(220, 145, 100)
        elseif IsRemoteNewer(latest, SCRIPT_VERSION) then
            updateStatusText = "UPDATE AVAILABLE: v" .. latest
            updateStatusColor = Color3.fromRGB(100, 190, 255)
            warn("[LowResource] Update available:", latest)
        else
            updateStatusText = "UPDATE CHECK: UP TO DATE"
            updateStatusColor = Color3.fromRGB(100, 220, 140)
        end

        versionCheckBusy = false
        versionElapsed = 0
        nextCheckIn = VERSION_CHECK_INTERVAL
        RenderUpdateStatus()
    end)
end

-- Run the first check immediately after the GUI is ready.
CheckForUpdate()

Connections.VersionHeartbeat = RunService.Heartbeat:Connect(function(deltaTime)
    if Destroyed or versionCheckBusy then
        return
    end

    versionElapsed += deltaTime
    local remaining = math.max(0, math.ceil(VERSION_CHECK_INTERVAL - versionElapsed))

    if remaining ~= nextCheckIn then
        nextCheckIn = remaining
        RenderUpdateStatus()
    end

    if versionElapsed >= VERSION_CHECK_INTERVAL then
        CheckForUpdate()
    end
end)
