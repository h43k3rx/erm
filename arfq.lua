--==================================================
-- ARFQ.lua | AFK Friend Request Queue Companion
-- Version: 1.0.0
-- Standalone executor companion for h43k3rx/erm
--
-- IMPORTANT:
-- Roblox does not expose supported client APIs for listing and
-- bulk-cancelling outgoing friend requests or bulk-declining
-- incoming requests. This script does NOT call private endpoints,
-- forge requests, or claim that A/B actions succeeded.
--
-- Features:
--   * Lightweight UI with Incoming / Outgoing status panels
--   * Join/leave activity log with duplicate suppression
--   * Clear log / minimize / close controls
--   * Re-queue on teleport using queue_on_teleport or
--     queueonteleport when supplied by the executor
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local UIS = game:GetService("UserInputService")

-- CUSTOM KEYBINDS: change these Enum.KeyCode values as desired.
local KEYBIND_TOGGLE_UI = Enum.KeyCode.RightShift
local KEYBIND_TOGGLE_MONITOR = Enum.KeyCode.RightControl

local REPO_RAW_URL =
    "https://raw.githubusercontent.com/h43k3rx/erm/main/arfq.lua"

--==================================================
-- EXECUTOR ENVIRONMENT + DUPLICATE GUARD
--==================================================

local Env = _G
pcall(function()
    if type(getgenv) == "function" then
        Env = getgenv()
    end
end)

local STATE_KEY = "__ARFQ_State"
local previous = type(Env) == "table" and Env[STATE_KEY] or nil

if type(previous) == "table" and previous.running then
    -- Prefer the previous instance's cleanup routine before starting a fresh copy.
    if type(previous.shutdown) == "function" then
        pcall(previous.shutdown)
    else
        -- Backward-compatible cleanup for older ARFQ versions.
        for _, service in ipairs({game:GetService("CoreGui"), PlayerGui}) do
            pcall(function()
                local old = service:FindFirstChild("ARFQ")
                if old then old:Destroy() end
            end)
        end
    end
end

local token = {}
Env[STATE_KEY] = {
    running = true,
    token = token,
    jobId = tostring(game.JobId or ""),
    shutdown = nil
}

local function IsCurrent()
    local state = type(Env) == "table" and Env[STATE_KEY]
    return type(state) == "table" and state.token == token
end

--==================================================
-- AUTO LOAD AFTER SERVER HOP
--==================================================

local QueueFunction =
    queue_on_tp
    or queue_on_teleport
    or queueonteleport
    or (type(Env) == "table" and (
        Env.queue_on_tp
        or Env.queue_on_teleport
        or Env.queueonteleport
    ))

local function RegisterTeleportQueue()
    if type(QueueFunction) ~= "function" then
        warn("[ARFQ] This executor does not expose a supported teleport queue function.")
        return false
    end

    local queuedCode = string.format([[
repeat task.wait(0.25) until game:IsLoaded()
local source = game:HttpGet(%q)
local loader = loadstring or load
assert(type(loader) == "function", "No supported Lua loader")
loader(source)()
]], REPO_RAW_URL)

    local ok, err = pcall(QueueFunction, queuedCode)
    if ok then
        print("[ARFQ] Auto-load queued for the next server.")
        return true
    end

    warn("[ARFQ] Queue registration failed: " .. tostring(err))
    return false
end

RegisterTeleportQueue()

--==================================================
-- UI
--==================================================

-- Remove stale copies from either supported parent before creating the new UI.
for _, service in ipairs({game:GetService("CoreGui"), PlayerGui}) do
    pcall(function()
        local oldGui = service:FindFirstChild("ARFQ")
        if oldGui then oldGui:Destroy() end
    end)
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "ARFQ"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 2100

local function ParentGui()
    local ok = pcall(function()
        Gui.Parent = game:GetService("CoreGui")
    end)
    if not ok or not Gui.Parent then
        Gui.Parent = PlayerGui
    end
end

ParentGui()

local C = {
    bg = Color3.fromRGB(17, 18, 23),
    panel = Color3.fromRGB(26, 28, 35),
    panel2 = Color3.fromRGB(34, 36, 45),
    text = Color3.fromRGB(235, 237, 243),
    muted = Color3.fromRGB(150, 155, 168),
    accent = Color3.fromRGB(105, 155, 245),
    green = Color3.fromRGB(105, 210, 145),
    orange = Color3.fromRGB(235, 175, 90),
    red = Color3.fromRGB(235, 105, 110)
}

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(430, 340)
Main.Position = UDim2.new(0.5, -215, 0.5, -170)
Main.BackgroundColor3 = C.bg
Main.BorderSizePixel = 0
Main.Parent = Gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(55, 59, 72)
Stroke.Transparency = 0.25
Stroke.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = C.panel
Header.BorderSizePixel = 0
Header.Parent = Main

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 10)
headerCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.BackgroundTransparency = 1
Title.Position = UDim2.fromOffset(14, 0)
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "ARFQ  |  AFK FRIEND REQUEST QUEUE"
Title.TextColor3 = C.text
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local function MakeButton(parent, text, position, size, color)
    local b = Instance.new("TextButton")
    b.Position = position
    b.Size = size
    b.BackgroundColor3 = color or C.panel2
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamSemibold
    b.Text = text
    b.TextColor3 = C.text
    b.TextSize = 10
    b.AutoButtonColor = true
    b.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = b
    return b
end

local Minimize = MakeButton(
    Header, "_", UDim2.new(1, -66, 0, 8), UDim2.fromOffset(25, 25), C.panel2
)
local Close = MakeButton(
    Header, "X", UDim2.new(1, -34, 0, 8), UDim2.fromOffset(25, 25), Color3.fromRGB(115, 48, 54)
)

local Status = Instance.new("TextLabel")
Status.BackgroundTransparency = 1
Status.Position = UDim2.fromOffset(14, 49)
Status.Size = UDim2.new(1, -28, 0, 22)
Status.Font = Enum.Font.Gotham
Status.Text = "STATUS: MONITORING ONLY  |  SERVER: " .. string.sub(tostring(game.JobId), 1, 8)
Status.TextColor3 = C.orange
Status.TextSize = 10
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

local IncomingPanel = Instance.new("Frame")
IncomingPanel.Position = UDim2.fromOffset(14, 78)
IncomingPanel.Size = UDim2.new(0.5, -20, 0, 76)
IncomingPanel.BackgroundColor3 = C.panel
IncomingPanel.BorderSizePixel = 0
IncomingPanel.Parent = Main

local OutgoingPanel = Instance.new("Frame")
OutgoingPanel.Position = UDim2.new(0.5, 6, 0, 78)
OutgoingPanel.Size = UDim2.new(0.5, -20, 0, 76)
OutgoingPanel.BackgroundColor3 = C.panel
OutgoingPanel.BorderSizePixel = 0
OutgoingPanel.Parent = Main

for _, panel in ipairs({IncomingPanel, OutgoingPanel}) do
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = panel
end

local function PanelText(parent, title, detail)
    local a = Instance.new("TextLabel")
    a.BackgroundTransparency = 1
    a.Position = UDim2.fromOffset(10, 8)
    a.Size = UDim2.new(1, -20, 0, 20)
    a.Font = Enum.Font.GothamBold
    a.Text = title
    a.TextColor3 = C.text
    a.TextSize = 11
    a.TextXAlignment = Enum.TextXAlignment.Left
    a.Parent = parent

    local b = Instance.new("TextLabel")
    b.BackgroundTransparency = 1
    b.Position = UDim2.fromOffset(10, 31)
    b.Size = UDim2.new(1, -20, 0, 34)
    b.Font = Enum.Font.Gotham
    b.Text = detail
    b.TextColor3 = C.muted
    b.TextSize = 9
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextYAlignment = Enum.TextYAlignment.Top
    b.Parent = parent
end

PanelText(IncomingPanel, "B  |  INCOMING", "Unavailable: Roblox exposes no supported bulk-decline client API.")
PanelText(OutgoingPanel, "A  |  OUTGOING", "Unavailable: Roblox exposes no supported outgoing-request cancellation client API.")

local LogTitle = Instance.new("TextLabel")
LogTitle.BackgroundTransparency = 1
LogTitle.Position = UDim2.fromOffset(14, 165)
LogTitle.Size = UDim2.fromOffset(180, 20)
LogTitle.Font = Enum.Font.GothamBold
LogTitle.Text = "ACTIVITY LOG"
LogTitle.TextColor3 = C.text
LogTitle.TextSize = 11
LogTitle.TextXAlignment = Enum.TextXAlignment.Left
LogTitle.Parent = Main

local Clear = MakeButton(
    Main, "CLEAR LOG", UDim2.new(1, -104, 0, 162), UDim2.fromOffset(90, 24), C.panel2
)

local LogFrame = Instance.new("ScrollingFrame")
LogFrame.Position = UDim2.fromOffset(14, 190)
LogFrame.Size = UDim2.new(1, -28, 0, 112)
LogFrame.BackgroundColor3 = Color3.fromRGB(12, 13, 17)
LogFrame.BorderSizePixel = 0
LogFrame.ScrollBarThickness = 3
LogFrame.CanvasSize = UDim2.fromOffset(0, 0)
LogFrame.Parent = Main

local logCorner = Instance.new("UICorner")
logCorner.CornerRadius = UDim.new(0, 6)
logCorner.Parent = LogFrame

local LogLayout = Instance.new("UIListLayout")
LogLayout.Padding = UDim.new(0, 3)
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Parent = LogFrame

local Footer = Instance.new("TextLabel")
Footer.BackgroundTransparency = 1
Footer.Position = UDim2.fromOffset(14, 308)
Footer.Size = UDim2.new(1, -28, 0, 20)
Footer.Font = Enum.Font.Gotham
Footer.Text = "A/B actions require Roblox-supported account controls."
Footer.TextColor3 = C.muted
Footer.TextSize = 9
Footer.TextXAlignment = Enum.TextXAlignment.Left
Footer.Parent = Main

--==================================================
-- LOGGING + ANTI-SPAM
--==================================================

local MAX_LOGS = 80
local LOG_COOLDOWN = 2
local monitoringEnabled = true
local lastLogAt = {}
local logCount = 0
local connections = {}
local destroyed = false

local function AddLog(message, color, dedupeKey)
    if destroyed or not IsCurrent() then
        return
    end

    local now = os.clock()
    local key = dedupeKey or message
    if lastLogAt[key] and now - lastLogAt[key] < LOG_COOLDOWN then
        return
    end
    lastLogAt[key] = now

    logCount += 1
    local row = Instance.new("TextLabel")
    row.Name = "Log_" .. tostring(logCount)
    row.Size = UDim2.new(1, -10, 0, 18)
    row.BackgroundTransparency = 1
    row.Font = Enum.Font.Code
    row.Text = string.format("[%s] %s", os.date("%H:%M:%S"), message)
    row.TextColor3 = color or C.muted
    row.TextSize = 9
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.TextTruncate = Enum.TextTruncate.AtEnd
    row.LayoutOrder = logCount
    row.Parent = LogFrame

    local rows = {}
    for _, child in ipairs(LogFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            table.insert(rows, child)
        end
    end

    while #rows > MAX_LOGS do
        rows[1]:Destroy()
        table.remove(rows, 1)
    end

    task.defer(function()
        LogFrame.CanvasSize = UDim2.fromOffset(0, LogLayout.AbsoluteContentSize.Y + 6)
        LogFrame.CanvasPosition = Vector2.new(0, math.max(0, LogLayout.AbsoluteContentSize.Y))
    end)
end

AddLog("ARFQ initialized. Monitoring server activity.", C.green, "init")
AddLog("A/B automation unavailable through supported Roblox client APIs.", C.orange, "api-limits")

--==================================================
-- PLAYER ACTIVITY MONITOR
--==================================================

local function TrackPlayer(player, eventName)
    if not monitoringEnabled then
        return
    end
    if player == LocalPlayer then
        return
    end
    local label = string.format("%s: %s (@%s)", eventName, player.DisplayName, player.Name)
    AddLog(label, eventName == "JOIN" and C.green or C.orange, eventName .. ":" .. player.UserId)
end

connections.PlayerAdded = Players.PlayerAdded:Connect(function(player)
    TrackPlayer(player, "JOIN")
end)

connections.PlayerRemoving = Players.PlayerRemoving:Connect(function(player)
    TrackPlayer(player, "LEAVE")
end)

local function CountPlayers()
    local count = math.max(0, #Players:GetPlayers() - 1)
    Status.Text = string.format(
        "STATUS: %s  |  PLAYERS: %d  |  SERVER: %s",
        monitoringEnabled and "MONITORING ON" or "MONITORING PAUSED",
        count,
        string.sub(tostring(game.JobId), 1, 8)
    )
end

connections.PlayerAddedCount = Players.PlayerAdded:Connect(CountPlayers)
connections.PlayerRemovingCount = Players.PlayerRemoving:Connect(CountPlayers)
CountPlayers()

--==================================================
-- BUTTONS + WINDOW DRAG
--==================================================

Clear.MouseButton1Click:Connect(function()
    for _, child in ipairs(LogFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    table.clear(lastLogAt)
    logCount = 0
    AddLog("Log cleared.", C.muted, "clear")
end)

local minimized = false
Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in ipairs(Main:GetChildren()) do
        if child ~= Header and child ~= Stroke then
            child.Visible = not minimized
        end
    end
    Main.Size = minimized and UDim2.fromOffset(430, 42) or UDim2.fromOffset(430, 340)
    Minimize.Text = minimized and "+" or "_"
end)

local dragging = false
local dragInput
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

connections.Drag = UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

local function Shutdown()
    if destroyed then
        return
    end
    destroyed = true

    for _, connection in pairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)

    if IsCurrent() then
        Env[STATE_KEY] = nil
    end

    pcall(function() Gui:Destroy() end)
    print("[ARFQ] Closed.")
end

Close.MouseButton1Click:Connect(Shutdown)

-- Store cleanup on the singleton so a later execution can replace this instance safely.
if IsCurrent() then
    Env[STATE_KEY].shutdown = Shutdown
end

-- Global keybinds remain active while the window is hidden.
connections.Keybinds = UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or destroyed or not IsCurrent() then
        return
    end

    if input.KeyCode == KEYBIND_TOGGLE_UI then
        Main.Visible = not Main.Visible
        AddLog("UI " .. (Main.Visible and "shown." or "hidden."),
            C.accent, "ui-toggle:" .. tostring(Main.Visible))
    elseif input.KeyCode == KEYBIND_TOGGLE_MONITOR then
        monitoringEnabled = not monitoringEnabled
        CountPlayers()
        AddLog("Player activity monitoring " ..
            (monitoringEnabled and "enabled." or "paused."),
            monitoringEnabled and C.green or C.orange,
            "monitor-toggle:" .. tostring(monitoringEnabled))
    end
end)

AddLog("Keybinds: " .. KEYBIND_TOGGLE_UI.Name .. " = UI, " ..
    KEYBIND_TOGGLE_MONITOR.Name .. " = monitoring.", C.muted, "keybinds")

AddLog("Teleport auto-load: " .. (type(QueueFunction) == "function" and "queued" or "unsupported executor"), C.muted, "queue-status")
print("[ARFQ] Loaded. A/B request actions are intentionally not automated.")
