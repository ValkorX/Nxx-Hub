local NXxHub = {}

local function randomString(length)
    length = length or 32
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
    local result = {}
    for i = 1, length do
        local idx = math.random(1, #chars)
        result[i] = chars:sub(idx, idx)
    end
    return table.concat(result)
end

local Services = setmetatable({}, {
    __index = function(t, k)
        local s = game:GetService(k)
        rawset(t, k, s)
        return s
    end
})

local Players = Services.Players
local RunService = Services.RunService
local UserInputService = Services.UserInputService
local TweenService = Services.TweenService
local TeleportService = Services.TeleportService
local HttpService = Services.HttpService
local CoreGui = Services.CoreGui
local Workspace = Services.Workspace
local VirtualUser = Services.VirtualUser
local Lighting = Services.Lighting

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end
local Camera = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local screenSize = Camera.ViewportSize or Vector2.new(1920, 1080)
local isPortrait = screenSize.Y > screenSize.X

local ControlModule = nil
if isMobile and LocalPlayer then
    task.spawn(function()
        local success, result = pcall(function()
            local playerScripts = LocalPlayer:WaitForChild("PlayerScripts", 5)
            local playerModule = playerScripts:WaitForChild("PlayerModule", 5)
            local controlModule = playerModule:WaitForChild("ControlModule", 5)
            ControlModule = require(controlModule)
        end)
    end)
end

local IsOnMobile = isMobile
local IsOnPC = not isMobile

local State = {
    Speed = false,
    SpeedValue = 100,
    Noclip = false,
    Fly = false,
    FlyValue = 100,
    CFrameFly = false,
    CFrameFlySpeed = 50,
    God = false,
    ESP = false,
    ESPTeam = false,
    Chams = false,
    Aimbot = false,
    TPTool = false,
    InfiniteJump = false,
    AntiAFK = false,
    Spin = false,
    FlyCar = false,
    SpeedCar = false,
    SpeedCarSpeed = 300,
    JumpPowerSpoof = false,
    JumpPowerValue = 150,
    Orbit = false,
    OrbitTarget = nil,
    OrbitDistance = 5,
    OrbitSpeed = 1,
    Hitbox = false,
    HitboxSize = 5,
    Invisible = false,
    NoSit = false,
    WalkFling = false,
    NPCSpeed = false,
    NPCSpeedValue = 50,
    FakeLag = false,
    Viewing = false,
    Connections = {},
    ESPObjects = {},
    Waypoints = {},
}

local Holder = Instance.new("ScreenGui")
Holder.Name = randomString(16)
Holder.ResetOnSpawn = false
Holder.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    Holder.Parent = (gethui and gethui()) or CoreGui
end)

local function DoNotif(text, duration, title)
    duration = duration or 3
    title = title or "NXx Hub"
    notify(title .. ": " .. text, "info")
end

local function DebugNotif(text, duration)
    notify(text, "info")
end

local function getChar()
    return LocalPlayer and LocalPlayer.Character
end

local function getBp()
    return LocalPlayer and LocalPlayer.Backpack
end

local function getRoot(char)
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHead(char)
    return char and char:FindFirstChild("Head")
end

local function getPlrHum(char)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getHumanoid(char)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function breakVelocity()
    local hrp = getRoot(getChar())
    if hrp then
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end)
    end
end

local function Wait(t)
    return task.wait(t or 0)
end

local Insert = table.insert
local Lower = string.lower
local Sub = string.sub
local Format = string.format
local InstanceNew = Instance.new

local function Discover(tbl, val)
    for i, v in ipairs(tbl) do
        if v == val then return i end
    end
    return nil
end

local function SpawnCall(fn, ...)
    return task.spawn(fn, ...)
end

local function SafeGetService(name)
    return game:GetService(name)
end

local NAlib = {
    connections = {},
    reconnections = {}
}

function NAlib.connect(id, conn)
    if NAlib.connections[id] then
        pcall(function() NAlib.connections[id]:Disconnect() end)
    end
    NAlib.connections[id] = conn
    return conn
end

function NAlib.disconnect(id)
    if NAlib.connections[id] then
        pcall(function() NAlib.connections[id]:Disconnect() end)
        NAlib.connections[id] = nil
    end
end

function NAlib.reconnect(id, conn)
    NAlib.reconnections[id] = conn
    return NAlib.connect(id, conn)
end

function NAlib.isConnected(id)
    return NAlib.connections[id] ~= nil
end

function NAlib.setProperty(obj, prop, val)
    pcall(function() obj[prop] = val end)
end

function NAlib.isProperty(obj, prop)
    local ok, val = pcall(function() return obj[prop] end)
    return ok and val
end

local NAStuff = {
    AntiKickMode = "fakeok",
    antiAFKStored = {},
    NPC_SCAN_KEY = "NPC_SCAN",
    npcCandidates = {},
    npcESPList = {},
    NPC_ESP_ScanInterval = 0.6,
    NPC_ESP_MaxCount = 200,
    NPC_ESP_MaxDist = 400,
    _antiKnockbackState = nil,
    _afTracked = {},
    _afOrigCan = {},
    _afSignals = {},
    auraConn = nil,
    auraViz = nil,
    npcauraConn = nil,
    npcauraViz = nil,
    xrayEnabled = false,
    xrayOriginalTrans = {},
    xrayConnection = nil,
    xrayLoopConnection = nil,
    fullBrightEnabled = false,
    fullBrightOriginal = {},
    fullBrightConnections = {},
    tweenFlyEnabled = false,
    tweenFlySpeed = 1,
    tweenFlyConnection = nil,
    tweenFlyCurrentTween = nil,
    tweenFlyLastTarget = nil,
    walkFlingEnabled = false,
    walkFlingConnection = nil,
    jumpPowerSpoofEnabled = false,
    jumpPowerSpoofValue = 50,
    npcAuraCache = {},
    npcAuraLastScan = 0
}

setmetatable(NAStuff.npcAuraCache, {__mode = "k"})

local NAmanage = {}

function NAmanage.ParseFlingSpeed(speed)
    return tonumber(speed) or 10000
end

function NAmanage.WalkFlingBurst(root, speed)
    if not root then return end
    local vel = root.AssemblyLinearVelocity
    root.AssemblyLinearVelocity = Vector3.new(vel.X * 0.1, math.clamp(vel.Y, -speed, speed), vel.Z * 0.1)
end

function NAmanage.UG_clientCFrame(part)
    return part and part.CFrame
end

function NAmanage.UG_pivotModel(model, cf)
    if model and model.PrimaryPart then
        model:SetPrimaryPartCFrame(cf)
    elseif model then
        local root = getRoot(model)
        if root then root.CFrame = cf end
    end
end

function NAmanage.UG_setRootCFrame(root, cf)
    if root then root.CFrame = cf end
end

function NAmanage.qDesc(parent, className)
    local results = {}
    if not parent then return results end
    for _, v in pairs(parent:GetDescendants()) do
        if v:IsA(className) then
            Insert(results, v)
        end
    end
    return results
end

function NAmanage.descAdd(parent, callback, filter)
    if not parent then return nil end
    return parent.DescendantAdded:Connect(function(inst)
        if not filter or filter(inst) then
            callback(inst)
        end
    end)
end

function NAmanage.descRem(parent, callback, filter)
    if not parent then return nil end
    return parent.DescendantRemoving:Connect(function(inst)
        if not filter or filter(inst) then
            callback(inst)
        end
    end)
end

function NAmanage.wsAdd(callback)
    return Workspace.DescendantAdded:Connect(callback)
end

function NAmanage.wsRem(callback)
    return Workspace.DescendantRemoving:Connect(callback)
end

function NAmanage.GetDataPingMs()
    local ok, ping = pcall(function()
        return Players.LocalPlayer:GetNetworkPing() * 1000
    end)
    if ok and ping then return math.floor(ping) end
    local ok2, val = pcall(function()
        return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return ok2 and math.floor(val) or 0
end

function NAmanage.getHeartbeatFPS()
    return math.floor(1 / RunService.Heartbeat:Wait())
end

local _fpsValue = 0
do
    local _frameCount = 0
    local _lastUpdate = tick()
    RunService.PreRender:Connect(function()
        _frameCount = _frameCount + 1
        local now = tick()
        if now - _lastUpdate >= 1 then
            _fpsValue = _frameCount
            _frameCount = 0
            _lastUpdate = now
        end
    end)
end

function NAmanage.getRealFPS()
    return _fpsValue
end

function NAmanage.getRealPhysicsFPS()
    return 60
end

function NAmanage.getMemoryMb()
    local stats = game:GetService("Stats")
    if stats then
        return stats:GetTotalMemoryUsageMb()
    end
    return 0
end

function NAmanage.countInstances()
    return #Workspace:GetDescendants()
end

function NAmanage.getStatsText(keys, suffix, decimals)
    return "0 " .. suffix
end

function NAmanage.AntiKick_EnsureHook()
    if not (getrawmetatable and setreadonly and newcclosure and getnamecallmethod) then return end
    local mt = getrawmetatable(game)
    if mt then
        local oldNamecall = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" then
                if NAStuff.AntiKickMode == "error" then
                    error("Kick blocked")
                else
                    return warn("Kick blocked (fake success)")
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end
end

function NAmanage.antiKBClearState(state)
    if not state then return end
    for _, force in pairs(state.forces or {}) do
        pcall(function() force:Destroy() end)
    end
    for _, conn in pairs(state.objConns or {}) do
        pcall(function() conn:Disconnect() end)
    end
end

function NAmanage.AntiKnockBack(char, state)
    if not char then return end
    state.char = char
    state.root = getRoot(char)

    local hum = getPlrHum(char)
    if hum then
        NAlib.connect("antiknockback_hum_ps", hum:GetPropertyChangedSignal("PlatformStand"):Connect(function()
            if hum.PlatformStand then
                hum.PlatformStand = false
            end
        end))
    end
end

function NAmanage.ESP_RecomputeEnabled()
end

function NAmanage.ClearNpcTables()
    NAStuff.npcCandidates = {}
    NAStuff.npcESPList = {}
end

function NAmanage.SeedNpcCandidates()
    if NAStuff._npcCachingActive then return end
    NAStuff._npcCachingActive = true

    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(v) then
            NAStuff.npcCandidates[v] = true
        end
    end

    if not NAStuff._npcAddedConn then
        NAStuff._npcAddedConn = Workspace.DescendantAdded:Connect(function(inst)
            if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(inst) then
                NAStuff.npcCandidates[inst] = true
            end
        end)

        NAStuff._npcRemovedConn = Workspace.DescendantRemoving:Connect(function(inst)
            NAStuff.npcCandidates[inst] = nil
        end)
    end
end

function NAmanage.AddNpcCandidate(inst)
    if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(inst) then
        NAStuff.npcCandidates[inst] = true
    end
end

function NAmanage.RemoveNpcCandidate(inst)
    NAStuff.npcCandidates[inst] = nil
end

function NAmanage.IsValidESPModel(model, isNPC)
    return model and model.Parent and (isNPC or Players:GetPlayerFromCharacter(model))
end

function NAmanage.ESP_IsWithinDistance(dist, max)
    return dist and dist <= max
end

function NAmanage.ESP_Disconnect(inst)
end

function NAmanage.ESP_Add(inst, isPlayer, isNPC)
end

function NAmanage.ESP_StartGlobal()
end

function NAmanage.cacheReachOrig(part)
end

local flingManager = {
    cFlingOldPos = nil
}

function flingManager.GetPlayerCharacter(plr)
    return plr and plr.Character
end

function flingManager.GetPartVelocity(part)
    return part.Velocity, part.Velocity.Magnitude
end

function flingManager.SetFlingVelocity(part)
    part.Velocity = Vector3.new(10000, 10000, 10000)
end

function flingManager.SetMoverFlingVelocity(mover)
    mover.Velocity = Vector3.new(10000, 10000, 10000)
    mover.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
end

function flingManager.ClearPartVelocity(part)
    part.Velocity = Vector3.zero
end

local flyVariables = {
    TflySpeed = 1,
    tflyToggleKey = "T",
    tflyEnabled = false
}


local originalIO = {
    togXray = function(enabled)
    end
}

local NAstatsUI = {
    Theme = {
        Colors = {
            Good = Color3.fromRGB(67, 181, 129),
            Warn = Color3.fromRGB(255, 170, 0),
            Bad = Color3.fromRGB(240, 71, 71),
            Accent = Color3.fromRGB(88, 101, 242)
        }
    },
    windowRegistry = {}
}

function NAstatsUI.colorToHex(color)
    return string.format("#%02X%02X%02X", color.R * 255, color.G * 255, color.B * 255)
end

function NAstatsUI.createWindow(position, size, title)
    local screenGui = InstanceNew("ScreenGui")
    screenGui.Name = randomString(16)
    screenGui.ResetOnSpawn = false
    screenGui.Parent = Holder

    local frame = InstanceNew("Frame")
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    frame.BorderSizePixel = 0
    screenGui.Parent = Holder

    InstanceNew("UICorner", frame).CornerRadius = UDim.new(0, 12)

    local titleBar = InstanceNew("TextLabel")
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    titleBar.Text = title
    titleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleBar.Font = Enum.Font.GothamBold
    titleBar.TextSize = 16
    titleBar.Parent = frame

    InstanceNew("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

    local closeBtn = InstanceNew("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(240, 71, 71)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Parent = frame

    local content = InstanceNew("Frame")
    content.Size = UDim2.new(1, -20, 1, -60)
    content.Position = UDim2.new(0, 10, 0, 50)
    content.BackgroundTransparency = 1
    content.Parent = frame

    return {
        screenGui = screenGui,
        frame = frame,
        content = content,
        closeButton = closeBtn,
        setCollapsedTitle = function(t) end
    }
end

function NAstatsUI.createInstance(className, props)
    local inst = InstanceNew(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    return inst
end

function NAstatsUI.createStatBox(parent, title)
    local box = InstanceNew("Frame")
    box.Size = UDim2.new(1, 0, 0, 60)
    box.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    box.Parent = parent

    local label = InstanceNew("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 20)
    label.Position = UDim2.new(0, 5, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.Parent = box

    local val = InstanceNew("TextLabel")
    val.Size = UDim2.new(1, -10, 0, 25)
    val.Position = UDim2.new(0, 5, 0, 25)
    val.BackgroundTransparency = 1
    val.Text = "0"
    val.TextColor3 = Color3.fromRGB(255, 255, 255)
    val.Font = Enum.Font.GothamBold
    val.TextSize = 18
    val.RichText = true
    val.Parent = box

    local bar = InstanceNew("Frame")
    bar.Size = UDim2.new(0, 0, 0, 4)
    bar.Position = UDim2.new(0, 0, 1, -4)
    bar.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    bar.BorderSizePixel = 0
    bar.Parent = box

    return box, val, bar
end

function NAstatsUI.createStatCommand(props)
end

local windowRegistry = {}

local cmd = {
    commands = {}
}

function cmd.add(aliases, info, callback, needsArg)
    local commandData = {
        aliases = aliases,
        info = info,
        callback = callback,
        needsArg = needsArg
    }

    for _, alias in pairs(aliases) do
        cmd.commands[Lower(alias)] = commandData
    end
end

local UIInitialized = false

local Rayfield
do
    local urls = {
        "https://raw.githubusercontent.com/sirius-menu/rayfield/main/source.lua",
        "https://sirius.menu/rayfield",
    }
    for _, url in ipairs(urls) do
        local ok, result = pcall(function()
            return loadstring(game:HttpGet(url, true))()
        end)
        if ok and result then
            Rayfield = result
            break
        end
    end
    if not Rayfield then
        warn("NXx Hub: no se pudo cargar Rayfield. Verifica tu conexion o ejecutor.")
        return
    end
end

function notify(text, kind)
    local title = "NXx Hub"
    if kind == "success" then
        title = "✅ NXx Hub"
    elseif kind == "error" then
        title = "⛔ NXx Hub"
    elseif kind == "warn" or kind == "warning" then
        title = "⚠️ NXx Hub"
    end
    pcall(function()
        Rayfield:Notify({
            Title = title,
            Content = tostring(text),
            Duration = 3,
        })
    end)
end

local Window = Rayfield:CreateWindow({
    Name = "NXx Hub",
    Icon = 0,
    LoadingTitle = "NXx Hub",
    LoadingSubtitle = "v1.0  ·  17/06/2026",
    Theme = "Dark",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "NXxHub",
        FileName = "NXx_Config"
    }
})

local _currentTab = nil

local function _ensureTab()
    if not _currentTab then
        _currentTab = Window:CreateTab("NXx", 4483362458)
    end
    return _currentTab
end

local function createSection(name)
    _currentTab = Window:CreateTab(tostring(name), 4483362458)
    return _currentTab
end

local function createToggle(name, callback)
    local tab = _ensureTab()
    local toggle = tab:CreateToggle({
        Name = tostring(name),
        CurrentValue = false,
        Callback = function(v) pcall(callback, v) end,
    })
    return {
        _rayfield = toggle,
        Set = function(v)
            pcall(function() toggle:Set(v) end)
        end,
    }
end

local function createSlider(name, min, max, default, callback)
    local tab = _ensureTab()
    local slider = tab:CreateSlider({
        Name = tostring(name),
        Range = { min, max },
        Increment = 1,
        CurrentValue = default,
        Callback = function(v) pcall(callback, v) end,
    })
    return {
        _rayfield = slider,
        Set = function(v)
            pcall(function() slider:Set(v) end)
        end,
    }
end

local function createButton(name, callback)
    local tab = _ensureTab()
    return tab:CreateButton({
        Name = tostring(name),
        Callback = function() pcall(callback) end,
    })
end

local function createTextBox(name, callback)
    local tab = _ensureTab()
    return tab:CreateInput({
        Name = tostring(name),
        PlaceholderText = tostring(name),
        RemoveTextAfterFocusLost = false,
        Callback = function(text) pcall(callback, text) end,
    })
end

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function _getRayfieldGui()
    local ok, gui = pcall(function()
        local parent = (gethui and gethui()) or game:GetService("CoreGui")
        return parent:FindFirstChild("Rayfield")
    end)
    if ok then return gui end
    return nil
end

local _uiVisible = true
local function openUI()
    local gui = _getRayfieldGui()
    if gui then _uiVisible = true; gui.Enabled = true end
end
local function closeUI()
    local gui = _getRayfieldGui()
    if gui then _uiVisible = false; gui.Enabled = false end
end
local function toggleUI()
    local gui = _getRayfieldGui()
    if gui then
        _uiVisible = not _uiVisible
        gui.Enabled = _uiVisible
    end
end

task.delay(0.5, function()
    NAmanage.SeedNpcCandidates()
end)

local Modules = {}

Modules.Speed = {
    Toggle = function(enabled)
        State.Speed = enabled
        local char = LocalPlayer.Character
        if not char then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end

        humanoid.WalkSpeed = enabled and State.SpeedValue or 16

        if enabled then
            local mt = getrawmetatable and getrawmetatable(game)
            if mt and mt.__index and setreadonly and newcclosure then
                local oldIndex = mt.__index
                setreadonly(mt, false)
                mt.__index = newcclosure(function(self, key)
                    if self == humanoid and key == "WalkSpeed" then
                        return 16
                    end
                    return oldIndex(self, key)
                end)
                setreadonly(mt, true)
            end
        end

        notify(enabled and "Speed activado: " .. State.SpeedValue or "Speed desactivado", enabled and "success" or "info")
    end,
    Set = function(v)
        State.SpeedValue = v
        if State.Speed then
            local char = LocalPlayer.Character
            if char then
                local h = char:FindFirstChildOfClass("Humanoid")
                if h then h.WalkSpeed = v end
            end
        end
    end
}

Modules.Noclip = {
    Toggle = function(enabled)
        State.Noclip = enabled

        if State.Connections.Noclip then
            State.Connections.Noclip:Disconnect()
            State.Connections.Noclip = nil
        end

        if enabled then
            State.Connections.Noclip = RunService.Stepped:Connect(function()
                if not State.Noclip then return end
                local char = LocalPlayer.Character
                if not char then return end

                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end)
            notify("Noclip activado", "success")
        else
            local char = LocalPlayer.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
            notify("Noclip desactivado", "info")
        end
    end
}

Modules.Fly = {
    Toggle = function(enabled)
        State.Fly = enabled
        local char = LocalPlayer.Character
        if not char then return end

        if State.Connections.Fly then
            State.Connections.Fly:Disconnect()
            State.Connections.Fly = nil
        end

        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then
                v:Destroy()
            end
        end

        if not enabled then
            local hrp = getRoot(char)
            local hum = getHumanoid(char)
            if hrp then
                hrp.Velocity = Vector3.new(0, 0, 0)
            end
            if hum then
                hum.PlatformStand = false
            end
            notify("Fly desactivado", "info")
            return
        end

        local hrp = getRoot(char)
        local hum = getHumanoid(char)
        if not hrp or not hum then return end

        local bg = Instance.new("BodyGyro")
        bg.Name = randomString(8)
        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bg.P = 10000
        bg.Parent = hrp

        local bv = Instance.new("BodyVelocity")
        bv.Name = randomString(8)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Parent = hrp

        State.Connections.Fly = RunService.Heartbeat:Connect(function()
            if not State.Fly then return end

            char = LocalPlayer.Character
            hrp = getRoot(char)
            hum = getHumanoid(char)
            if not hrp or not hum then return end

            if not (bv and bv.Parent) then
                bv = Instance.new("BodyVelocity")
                bv.Name = randomString(8)
                bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bv.Parent = hrp
            end
            if not (bg and bg.Parent) then
                bg = Instance.new("BodyGyro")
                bg.Name = randomString(8)
                bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                bg.P = 10000
                bg.Parent = hrp
            end

            local cam = workspace.CurrentCamera
            local moveDir = Vector3.new(0, 0, 0)

            if isMobile and ControlModule then
                local touchMove = ControlModule:GetMoveVector()
                moveDir = cam.CFrame:VectorToWorldSpace(touchMove)
            else
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveDir = moveDir + cam.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveDir = moveDir - cam.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveDir = moveDir + cam.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveDir = moveDir - cam.CFrame.RightVector
                end
            end

            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end

            if moveDir.Magnitude > 0 then
                bv.Velocity = moveDir.Unit * State.FlyValue
                bg.CFrame = CFrame.new(hrp.Position, hrp.Position + moveDir)
            else
                bv.Velocity = Vector3.new(0, 0, 0)
                bg.CFrame = cam.CFrame
            end

            hum.PlatformStand = true
        end)

        notify("Fly activado (WASD/QE/Space/Shift)", "success")
    end,
    Set = function(v)
        State.FlyValue = v
    end
}

Modules.CFrameFly = {
    Toggle = function(enabled)
        State.CFrameFly = enabled
        local char = LocalPlayer.Character
        if not char then return end

        if State.Connections.CFrameFly then
            State.Connections.CFrameFly:Disconnect()
            State.Connections.CFrameFly = nil
        end

        if not enabled then
            local hrp = getRoot(char)
            local hum = getHumanoid(char)
            if hrp then
                hrp.Anchored = false
            end
            if hum then
                hum.PlatformStand = false
                hum.Sit = false
            end
            notify("CFrameFly desactivado", "info")
            return
        end

        local hrp = getRoot(char)
        local hum = getHumanoid(char)
        if not hrp then return end

        State.Connections.CFrameFly = RunService.Heartbeat:Connect(function()
            if not State.CFrameFly then return end

            char = LocalPlayer.Character
            hrp = getRoot(char)
            hum = getHumanoid(char)
            if not hrp or not hum then return end

            local moveDir = hum.MoveDirection

            if moveDir.Magnitude > 0 then
                local newPos = hrp.CFrame.Position + (moveDir * State.CFrameFlySpeed * 0.1)
                hrp.CFrame = CFrame.new(newPos)
            end

            hum.PlatformStand = true
            hum.Sit = false
        end)

        notify("CFrameFly activado (Bypass Anti-Cheat)", "success")
    end,
    Set = function(v)
        State.CFrameFlySpeed = v
    end
}


Modules.WalkFling = {
    Toggle = function(enabled, speed)
        speed = tonumber(speed) or 10000

        if not enabled then
            State.WalkFling = false
            NAlib.disconnect("walkflinger")

            local char = LocalPlayer.Character
            if char then
                local hum = getHumanoid(char)
                if hum then
                    hum.PlatformStand = false
                    hum.AutoRotate = true
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
            end
            notify("WalkFling desactivado", "info")
            return
        end

        State.WalkFling = true

        local char = LocalPlayer.Character
        local hrp = getRoot(char)
        local hum = getHumanoid(char)

        if not hrp or not hum then
            notify("Personaje no cargado", "error")
            return
        end

        hum.PlatformStand = true
        hum.AutoRotate = false

        NAlib.connect("walkflinger", RunService.Heartbeat:Connect(function()
            if not State.WalkFling then return end

            local char = LocalPlayer.Character
            local hrp = getRoot(char)
            if not hrp then return end

            local vel = hrp.AssemblyLinearVelocity
            hrp.AssemblyLinearVelocity = Vector3.new(
                vel.X * 0.1,
                math.clamp(vel.Y, -speed, speed),
                vel.Z * 0.1
            )
        end))

        notify("WalkFling activado", "success")
    end
}

Modules.God = {
    Toggle = function(enabled)
        State.God = enabled
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end

        if State.Connections.God then
            State.Connections.God:Disconnect()
            State.Connections.God = nil
        end

        if enabled then
            local maxHealth = hum.MaxHealth

            State.Connections.God = hum.HealthChanged:Connect(function()
                if State.God and hum.Health < maxHealth then
                    hum.Health = maxHealth
                end
            end)

            hum.Health = maxHealth

            notify("God Mode activado", "success")
        else
            notify("God Mode desactivado", "info")
        end
    end
}

Modules.ESP = {
    Clear = function()
        for _, v in pairs(CoreGui:GetChildren()) do
            if v.Name:sub(-7) == "_NXxESP" then pcall(function() v:Destroy() end) end
        end
        if State.Connections.ESPPlayerAdded then State.Connections.ESPPlayerAdded:Disconnect() State.Connections.ESPPlayerAdded = nil end
        if State.Connections.ESPPlayerRemoving then State.Connections.ESPPlayerRemoving:Disconnect() State.Connections.ESPPlayerRemoving = nil end
        for _, data in pairs(State.ESPObjects) do
            if data.conn then data.conn:Disconnect() end
            if data.addedConn then data.addedConn:Disconnect() end
            if data.teamConn then data.teamConn:Disconnect() end
        end
        State.ESPObjects = {}
    end,
    Create = function(player, teamMode)
        if player == LocalPlayer then return end
        -- destroy old folder
        local oldFolder = CoreGui:FindFirstChild(player.Name .. "_NXxESP")
        if oldFolder then pcall(function() oldFolder:Destroy() end) end
        -- disconnect old render loop but keep addedConn/teamConn
        local existing = State.ESPObjects[player] or {}
        if existing.conn then existing.conn:Disconnect() existing.conn = nil end
        State.ESPObjects[player] = existing

        -- setup lifecycle conns once per player
        if not existing.addedConn then
            existing.addedConn = player.CharacterAdded:Connect(function()
                task.wait(0.5)
                if State.ESP then Modules.ESP.Create(player, State.ESPTeam) end
            end)
        end
        if not existing.teamConn then
            existing.teamConn = player:GetPropertyChangedSignal("TeamColor"):Connect(function()
                if State.ESP then Modules.ESP.Create(player, State.ESPTeam) end
            end)
        end

        task.spawn(function()
            local tries = 0
            while tries < 20 and not (player.Character and getRoot(player.Character) and player.Character:FindFirstChildOfClass("Humanoid")) do
                task.wait(0.5) tries = tries + 1
            end
            if not (player.Character and State.ESP) then return end

            local folder = Instance.new("Folder")
            folder.Name = player.Name .. "_NXxESP"
            folder.Parent = CoreGui

            local isTeam = teamMode and (player.TeamColor == LocalPlayer.TeamColor)
            local outlineColor = teamMode
                and BrickColor.new(isTeam and "Bright green" or "Bright red")
                or player.TeamColor

            for _, part in pairs(player.Character:GetChildren()) do
                if part:IsA("BasePart") then
                    local adorn = Instance.new("BoxHandleAdornment")
                    adorn.Parent = folder
                    adorn.Adornee = part
                    adorn.AlwaysOnTop = true
                    adorn.ZIndex = 10
                    adorn.Size = part.Size + Vector3.new(0.06, 0.06, 0.06)
                    adorn.Transparency = 0.35
                    adorn.Color = outlineColor
                end
            end

            local head = player.Character:FindFirstChild("Head")
            if not head then return end

            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.new(0, 160, 0, 72)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.Adornee = head
            bb.Parent = folder

            local colorBar = Instance.new("Frame")
            colorBar.Size = UDim2.new(1, 0, 0, 3)
            colorBar.BorderSizePixel = 0
            colorBar.BackgroundColor3 = player.TeamColor.Color
            colorBar.Parent = bb

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1, 0, 0, 22)
            nameLabel.Position = UDim2.new(0, 0, 0, 4)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = player.Name
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLabel.TextSize = 13
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextStrokeTransparency = 0
            nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            nameLabel.Parent = bb

            local hpLabel = Instance.new("TextLabel")
            hpLabel.Size = UDim2.new(1, 0, 0, 18)
            hpLabel.Position = UDim2.new(0, 0, 0, 28)
            hpLabel.BackgroundTransparency = 1
            hpLabel.Text = "HP: 100/100"
            hpLabel.TextColor3 = Color3.fromRGB(80, 255, 80)
            hpLabel.TextSize = 11
            hpLabel.Font = Enum.Font.Gotham
            hpLabel.TextStrokeTransparency = 0
            hpLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            hpLabel.Parent = bb

            local distLabel = Instance.new("TextLabel")
            distLabel.Size = UDim2.new(1, 0, 0, 18)
            distLabel.Position = UDim2.new(0, 0, 0, 50)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = "0m"
            distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
            distLabel.TextSize = 10
            distLabel.Font = Enum.Font.Gotham
            distLabel.TextStrokeTransparency = 0
            distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            distLabel.Parent = bb

            local loopConn
            loopConn = RunService.RenderStepped:Connect(function()
                if not folder.Parent then loopConn:Disconnect() return end
                local myChar = LocalPlayer.Character
                local theirChar = player.Character
                if myChar and theirChar then
                    local myHrp = getRoot(myChar)
                    local theirHrp = getRoot(theirChar)
                    if myHrp and theirHrp then
                        distLabel.Text = math.floor((myHrp.Position - theirHrp.Position).Magnitude) .. "m"
                    end
                end
                local hum = theirChar and getHumanoid(theirChar)
                if hum then
                    local hp = math.floor(hum.Health)
                    local maxHp = math.max(math.floor(hum.MaxHealth), 1)
                    hpLabel.Text = "HP: " .. hp .. "/" .. maxHp
                    local ratio = hp / maxHp
                    hpLabel.TextColor3 = Color3.fromRGB(math.floor(255*(1-ratio)), math.floor(255*ratio), 0)
                end
                colorBar.BackgroundColor3 = player.TeamColor.Color
                if State.ESPTeam then
                    local bc = BrickColor.new(player.TeamColor == LocalPlayer.TeamColor and "Bright green" or "Bright red")
                    for _, adorn in pairs(folder:GetChildren()) do
                        if adorn:IsA("BoxHandleAdornment") then adorn.Color = bc end
                    end
                end
            end)

            State.ESPObjects[player] = State.ESPObjects[player] or {}
            State.ESPObjects[player].conn = loopConn
        end)
    end,
    Toggle = function(enabled)
        State.ESP = enabled
        if not enabled then
            Modules.ESP.Clear()
            notify("ESP desactivado", "info")
            return
        end

        for _, p in ipairs(Players:GetPlayers()) do
            Modules.ESP.Create(p, State.ESPTeam)
        end

        State.Connections.ESPPlayerAdded = Players.PlayerAdded:Connect(function(p)
            if State.ESP then Modules.ESP.Create(p, State.ESPTeam) end
        end)
        State.Connections.ESPPlayerRemoving = Players.PlayerRemoving:Connect(function(p)
            local folder = CoreGui:FindFirstChild(p.Name .. "_NXxESP")
            if folder then pcall(function() folder:Destroy() end) end
            local data = State.ESPObjects[p]
            if data then
                if data.conn then data.conn:Disconnect() end
                if data.addedConn then data.addedConn:Disconnect() end
                if data.teamConn then data.teamConn:Disconnect() end
                State.ESPObjects[p] = nil
            end
        end)

        notify("ESP activado — Outline/Nombre/HP/Dist/Equipo", "success")
    end
}

Modules.Aimbot = {
    Toggle = function(enabled)
        State.Aimbot = enabled
        if State.Connections.Aimbot then
            State.Connections.Aimbot:Disconnect()
            State.Connections.Aimbot = nil
        end

        if enabled then
            State.Connections.Aimbot = RunService.RenderStepped:Connect(function()
                if not State.Aimbot then return end
                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end

                local closest = nil
                local minDist = math.huge
                local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        local head = p.Character:FindFirstChild("Head")
                        local hum = p.Character:FindFirstChildOfClass("Humanoid")
                        if head and hum and hum.Health > 0 then
                            local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                            if onScreen then
                                local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                                if dist < minDist and dist < 250 then
                                    minDist = dist
                                    closest = head
                                end
                            end
                        end
                    end
                end

                if closest then
                    local target = Camera:WorldToViewportPoint(closest.Position)
                    local mouse = UserInputService:GetMouseLocation()
                    local move = (Vector2.new(target.X, target.Y) - mouse) * 0.15
                    if mousemoverel then mousemoverel(move.X, move.Y) end
                end
            end)
            notify("Aimbot activado (Click derecho)", "success")
        else
            notify("Aimbot desactivado", "info")
        end
    end
}

Modules.TPTool = {
    Toggle = function(enabled)
        if State.TPTool then
            State.TPTool:Destroy()
            State.TPTool = nil
        end

        if not enabled then
            notify("TP Tool desactivado", "info")
            return
        end

        local tool = Instance.new("Tool")
        tool.Name = "TP Tool"
        tool.RequiresHandle = false
        tool.CanBeDropped = false

        tool.Activated:Connect(function()
            local mouse = LocalPlayer:GetMouse()
            local char = LocalPlayer.Character
            local hrp = getRoot(char)

            if hrp and mouse.Hit then
                local pos = mouse.Hit.Position + Vector3.new(0, 3, 0)
                hrp.CFrame = CFrame.new(pos.X, pos.Y, pos.Z, select(4, hrp.CFrame:components()))
                breakVelocity()
                notify("Teletransportado", "success")
            end
        end)

        tool.Parent = LocalPlayer.Backpack
        State.TPTool = tool

        notify("TP Tool activado (Click para TP)", "success")
    end
}

Modules.Goto = {
    Teleport = function(targetName)
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():sub(1, #targetName) == targetName:lower() or
               p.DisplayName:lower():sub(1, #targetName) == targetName:lower() then
                target = p
                break
            end
        end

        if not target then
            notify("Jugador no encontrado", "error")
            return
        end

        if target == LocalPlayer then
            notify("No puedes teleportarte a ti mismo", "error")
            return
        end

        local char = LocalPlayer.Character
        local targetChar = target.Character
        if not char or not targetChar then
            notify("Personaje no cargado", "error")
            return
        end

        local hrp = getRoot(char)
        local targetHrp = getRoot(targetChar)
        if not hrp or not targetHrp then
            notify("HumanoidRootPart no encontrado", "error")
            return
        end

        local oldCF = hrp.CFrame
        hrp.CFrame = targetHrp.CFrame + Vector3.new(3, 1, 0)

        notify("Teletransportado a " .. target.Name, "success")
    end
}

Modules.Bring = {
    Bring = function(targetName)
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():sub(1, #targetName) == targetName:lower() or
               p.DisplayName:lower():sub(1, #targetName) == targetName:lower() then
                target = p
                break
            end
        end

        if not target then
            notify("Jugador no encontrado", "error")
            return
        end

        if target == LocalPlayer then
            notify("No puedes traerte a ti mismo", "error")
            return
        end

        local char = LocalPlayer.Character
        local targetChar = target.Character
        if not char or not targetChar then
            notify("Personaje no cargado", "error")
            return
        end

        local hrp = getRoot(char)
        local targetHrp = getRoot(targetChar)
        if not hrp or not targetHrp then
            notify("HumanoidRootPart no encontrado", "error")
            return
        end

        targetHrp.CFrame = hrp.CFrame + Vector3.new(3, 1, 0)

        notify(target.Name .. " traido a ti", "success")
    end
}

Modules.View = {
    CurrentIndex = 1,
    PlayerList = {},
    ViewGui = nil,

    UpdatePlayerList = function()
        Modules.View.PlayerList = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                table.insert(Modules.View.PlayerList, p)
            end
        end
    end,

    GetPlayerAtIndex = function(index)
        local list = Modules.View.PlayerList
        if #list == 0 then return nil end
        while index > #list do index = index - #list end
        while index < 1 do index = index + #list end
        return list[index], index
    end,

    StartView = function()
        Modules.View.UpdatePlayerList()
        if #Modules.View.PlayerList == 0 then
            notify("No hay otros jugadores", "error")
            return
        end

        Modules.View.CurrentIndex = 1
        Modules.View.CreateGui()
        Modules.View.SetViewTarget(Modules.View.PlayerList[1])
    end,

    StopView = function()
        if State.Viewing then
            State.Viewing = nil
            Camera.CameraSubject = LocalPlayer.Character
        end
        if Modules.View.ViewGui then
            Modules.View.ViewGui:Destroy()
            Modules.View.ViewGui = nil
        end
    end,

    SetViewTarget = function(player)
        if not player or not player.Character then return end
        State.Viewing = player
        Camera.CameraSubject = player.Character

        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Died:Connect(function()
                if State.Viewing == player then
                    task.wait(1)
                    Modules.View.NextPlayer()
                end
            end)
        end

        Modules.View.UpdateGui(player)
    end,

    NextPlayer = function()
        Modules.View.UpdatePlayerList()
        Modules.View.CurrentIndex = Modules.View.CurrentIndex + 1
        local player, newIndex = Modules.View.GetPlayerAtIndex(Modules.View.CurrentIndex)
        Modules.View.CurrentIndex = newIndex
        if player then
            Modules.View.SetViewTarget(player)
        end
    end,

    PrevPlayer = function()
        Modules.View.UpdatePlayerList()
        Modules.View.CurrentIndex = Modules.View.CurrentIndex - 1
        local player, newIndex = Modules.View.GetPlayerAtIndex(Modules.View.CurrentIndex)
        Modules.View.CurrentIndex = newIndex
        if player then
            Modules.View.SetViewTarget(player)
        end
    end,

    UpdateGui = function(player)
        if not Modules.View.ViewGui then return end
        local nameLabel = Modules.View.ViewGui:FindFirstChild("NameLabel", true)
        local avatarImage = Modules.View.ViewGui:FindFirstChild("AvatarImage", true)
        if nameLabel then
            nameLabel.Text = player.DisplayName .. " (@" .. player.Name .. ")"
        end
        if avatarImage then
            avatarImage.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. player.UserId .. "&width=420&height=420&format=png"
        end
    end,

    CreateGui = function()
        if Modules.View.ViewGui then Modules.View.ViewGui:Destroy() end

        local gui = Instance.new("ScreenGui")
        gui.Name = randomString(16)
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.DisplayOrder = 1000

        if gethui then
            gui.Parent = gethui()
        elseif syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = CoreGui
        else
            gui.Parent = CoreGui
        end

        Modules.View.ViewGui = gui

        local mainFrame = Instance.new("Frame")
        mainFrame.Name = "ViewFrame"
        mainFrame.Size = UDim2.new(0, 300, 0, 150)
        mainFrame.Position = UDim2.new(0.5, -150, 0, 20)
        mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        mainFrame.BorderSizePixel = 0
        mainFrame.Parent = gui

        Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(88, 101, 242)
        stroke.Thickness = 2
        stroke.Transparency = 0.4
        stroke.Parent = mainFrame

        local avatarImage = Instance.new("ImageLabel")
        avatarImage.Name = "AvatarImage"
        avatarImage.Size = UDim2.new(0, 60, 0, 60)
        avatarImage.Position = UDim2.new(0.5, -30, 0, 10)
        avatarImage.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        avatarImage.BorderSizePixel = 0
        avatarImage.Parent = mainFrame

        Instance.new("UICorner", avatarImage).CornerRadius = UDim.new(1, 0)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.Size = UDim2.new(1, -20, 0, 25)
        nameLabel.Position = UDim2.new(0, 10, 0, 75)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = "Cargando..."
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextSize = 14
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.Parent = mainFrame

        local leftBtn = Instance.new("TextButton")
        leftBtn.Name = "LeftBtn"
        leftBtn.Size = UDim2.new(0, 40, 0, 30)
        leftBtn.Position = UDim2.new(0, 20, 0, 45)
        leftBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        leftBtn.Text = "<"
        leftBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        leftBtn.TextSize = 18
        leftBtn.Font = Enum.Font.GothamBold
        leftBtn.Parent = mainFrame

        Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0, 6)

        local rightBtn = Instance.new("TextButton")
        rightBtn.Name = "RightBtn"
        rightBtn.Size = UDim2.new(0, 40, 0, 30)
        rightBtn.Position = UDim2.new(1, -60, 0, 45)
        rightBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        rightBtn.Text = ">"
        rightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        rightBtn.TextSize = 18
        rightBtn.Font = Enum.Font.GothamBold
        rightBtn.Parent = mainFrame

        Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0, 6)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Name = "CloseBtn"
        closeBtn.Size = UDim2.new(0, 25, 0, 25)
        closeBtn.Position = UDim2.new(1, -30, 0, 5)
        closeBtn.BackgroundColor3 = Color3.fromRGB(240, 71, 71)
        closeBtn.Text = "X"
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.TextSize = 14
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.Parent = mainFrame

        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

        local tpBtn = Instance.new("TextButton")
        tpBtn.Name = "TpBtn"
        tpBtn.Size = UDim2.new(0, 110, 0, 26)
        tpBtn.Position = UDim2.new(0.5, -55, 0, 112)
        tpBtn.BackgroundColor3 = Color3.fromRGB(60, 100, 220)
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Text = "TP Here"
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 13
        tpBtn.BorderSizePixel = 0
        tpBtn.Parent = mainFrame
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)

        leftBtn.MouseButton1Click:Connect(Modules.View.PrevPlayer)
        rightBtn.MouseButton1Click:Connect(Modules.View.NextPlayer)
        closeBtn.MouseButton1Click:Connect(Modules.View.StopView)
        tpBtn.MouseButton1Click:Connect(function()
            local target = State.Viewing
            if not target or not target.Character then notify("Sin target activo", "error") return end
            local tHrp = getRoot(target.Character)
            if not tHrp then return end
            local myChar = LocalPlayer.Character
            if not myChar then return end
            local dest = tHrp.CFrame * CFrame.new(0, 0, -3)
            local ok = pcall(function() myChar:PivotTo(dest) end)
            if not ok then local mHrp = getRoot(myChar); if mHrp then mHrp.CFrame = dest end end
            notify("TP a " .. target.Name, "success")
        end)

        makeDraggable(mainFrame, mainFrame)
    end,

    Toggle = function(enabled)
        if enabled then
            Modules.View.StartView()
            notify("View activado - Usa flechas para cambiar", "success")
        else
            Modules.View.StopView()
            notify("View desactivado", "info")
        end
    end
}

Modules.InfiniteJump = {
    Toggle = function(enabled)
        State.InfiniteJump = enabled

        if State.Connections.InfiniteJump then
            State.Connections.InfiniteJump:Disconnect()
            State.Connections.InfiniteJump = nil
        end

        if enabled then
            local infJumpDebounce = false
            State.Connections.InfiniteJump = UserInputService.JumpRequest:Connect(function()
                if not State.InfiniteJump then return end
                if not infJumpDebounce then
                    infJumpDebounce = true
                    local char = LocalPlayer.Character
                    if char then
                        local hum = char:FindFirstChildWhichIsA("Humanoid")
                        if hum then
                            hum:ChangeState(Enum.HumanoidStateType.Jumping)
                        end
                    end
                    task.wait()
                    infJumpDebounce = false
                end
            end)
            notify("Infinite Jump activado", "success")
        else
            notify("Infinite Jump desactivado", "info")
        end
    end
}

Modules.AntiAFK = {
    Toggle = function(enabled)
        State.AntiAFK = enabled

        if State.Connections.AntiAFK then
            State.Connections.AntiAFK:Disconnect()
            State.Connections.AntiAFK = nil
        end

        if enabled then
            local vu = VirtualUser
            State.Connections.AntiAFK = LocalPlayer.Idled:Connect(function()
                if not State.AntiAFK then return end
                vu:Button2Down(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
                task.wait(1)
                vu:Button2Up(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
            end)
            notify("Anti-AFK activado", "success")
        else
            notify("Anti-AFK desactivado", "info")
        end
    end
}

Modules.Spin = {
    Toggle = function(enabled)
        State.Spin = enabled

        if State.Connections.Spin then
            State.Connections.Spin:Disconnect()
            State.Connections.Spin = nil
        end

        local char = LocalPlayer.Character
        if not char then return end
        local hrp = getRoot(char)
        if not hrp then return end

        local spinObj = hrp:FindFirstChild("Spinning")
        if spinObj then spinObj:Destroy() end

        if enabled then
            local spin = Instance.new("BodyAngularVelocity")
            spin.Name = "Spinning"
            spin.Parent = hrp
            spin.MaxTorque = Vector3.new(0, math.huge, 0)
            spin.AngularVelocity = Vector3.new(0, 20, 0)

            State.Connections.Spin = RunService.Heartbeat:Connect(function()
                if not State.Spin then return end
                if spin and spin.Parent then
                    spin.AngularVelocity = Vector3.new(0, 50, 0)
                end
            end)
            notify("Spin activado", "success")
        else
            notify("Spin desactivado", "info")
        end
    end
}

Modules.FlyCar = {
    Toggle = function(enabled)
        State.FlyCar = enabled

        if State.Connections.FlyCar then
            State.Connections.FlyCar:Disconnect()
            State.Connections.FlyCar = nil
        end

        local char = LocalPlayer.Character
        if not char then return end

        local seat = char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").SeatPart
        if not seat then
            notify("No estas en un vehiculo", "error")
            State.FlyCar = false
            return
        end

        local vehicleModel = seat.Parent
        while vehicleModel and vehicleModel.Parent ~= Workspace do
            vehicleModel = vehicleModel.Parent
        end

        if not vehicleModel then
            notify("Vehiculo no encontrado", "error")
            State.FlyCar = false
            return
        end

        local primaryPart = vehicleModel:FindFirstChild("PrimaryPart") or vehicleModel:FindFirstChild("VehicleSeat") or vehicleModel:FindFirstChildWhichIsA("BasePart")
        if not primaryPart then
            notify("Parte principal no encontrada", "error")
            State.FlyCar = false
            return
        end

        if enabled then
            local bg = Instance.new("BodyGyro")
            bg.Name = randomString(8)
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.P = 10000
            bg.Parent = primaryPart

            local bv = Instance.new("BodyVelocity")
            bv.Name = randomString(8)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Parent = primaryPart

            State.Connections.FlyCar = RunService.Heartbeat:Connect(function()
                if not State.FlyCar then return end

                local moveDir = Vector3.new(0, 0, 0)

                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveDir = moveDir + Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveDir = moveDir - Camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveDir = moveDir + Camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveDir = moveDir - Camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    moveDir = moveDir + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveDir = moveDir - Vector3.new(0, 1, 0)
                end

                if moveDir.Magnitude > 0 then
                    bv.Velocity = moveDir.Unit * 100
                    bg.CFrame = CFrame.new(primaryPart.Position, primaryPart.Position + moveDir)
                else
                    bv.Velocity = Vector3.new(0, 0, 0)
                    bg.CFrame = Camera.CFrame
                end
            end)
            notify("FlyCar activado (WASD/Space/Shift)", "success")
        else
            for _, v in pairs(vehicleModel:GetDescendants()) do
                if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then
                    v:Destroy()
                end
            end
            notify("FlyCar desactivado", "info")
        end
    end
}

Modules.SpeedCar = {
    _bv = nil,
    SetSpeed = function(speed)
        State.SpeedCarSpeed = tonumber(speed) or 300
    end,
    Toggle = function(enabled)
        State.SpeedCar = enabled

        if State.Connections.SpeedCar then
            State.Connections.SpeedCar:Disconnect()
            State.Connections.SpeedCar = nil
        end
        if Modules.SpeedCar._bv and Modules.SpeedCar._bv.Parent then
            Modules.SpeedCar._bv:Destroy()
            Modules.SpeedCar._bv = nil
        end

        if enabled then
            State.Connections.SpeedCar = RunService.Heartbeat:Connect(function()
                if not State.SpeedCar then return end
                local char = LocalPlayer.Character
                if not char then return end

                local vehicleSeat = nil
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("VehicleSeat") and v.Occupant and v.Occupant.Parent == char then
                        vehicleSeat = v
                        break
                    end
                end

                if vehicleSeat then
                    if not Modules.SpeedCar._bv or not Modules.SpeedCar._bv.Parent then
                        local bv = Instance.new("BodyVelocity")
                        bv.Name = "NXxSpeedCar"
                        bv.MaxForce = Vector3.new(1e5, 0, 1e5)
                        bv.Parent = vehicleSeat
                        Modules.SpeedCar._bv = bv
                    end
                    Modules.SpeedCar._bv.Velocity = vehicleSeat.CFrame.LookVector * (State.SpeedCarSpeed or 300)
                else
                    if Modules.SpeedCar._bv and Modules.SpeedCar._bv.Parent then
                        Modules.SpeedCar._bv:Destroy()
                        Modules.SpeedCar._bv = nil
                    end
                end
            end)
            notify("SpeedCar v2 activado (" .. (State.SpeedCarSpeed or 300) .. ")", "success")
        else
            notify("SpeedCar desactivado", "info")
        end
    end
}

Modules.JumpPowerSpoof = {
    Toggle = function(enabled)
        State.JumpPowerSpoof = enabled

        if not enabled then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    pcall(function()
                        hum.JumpPower = 50
                        hum.JumpHeight = 7.2
                    end)
                end
            end
            notify("JumpPower Spoof desactivado", "info")
            return
        end

        if not hookmetamethod then
            notify("hookmetamethod no disponible", "error")
            return
        end

        local success, err = pcall(function()
            local mt = getrawmetatable(game)
            if not mt then
                error("No se pudo obtener metatable")
            end

            local oldIndex = mt.__index
            local oldNewIndex = mt.__newindex

            setreadonly(mt, false)

            mt.__index = newcclosure(function(self, key)
                if self:IsA("Humanoid") and key == "JumpPower" then
                    return State.JumpPowerValue or 50
                end
                if self:IsA("Humanoid") and key == "JumpHeight" then
                    return 7.2
                end
                return oldIndex(self, key)
            end)

            mt.__newindex = newcclosure(function(self, key, value)
                if self:IsA("Humanoid") and key == "JumpPower" then
                    State.JumpPowerValue = value
                    return oldNewIndex(self, key, value)
                end
                return oldNewIndex(self, key, value)
            end)

            setreadonly(mt, true)
        end)

        if not success then
            notify("Error en JumpPower Spoof: " .. tostring(err), "error")
            return
        end

        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum.JumpPower = State.JumpPowerValue or 150
                end)
            end
        end

        notify("JumpPower Spoof activado", "success")
    end,
    Set = function(v)
        State.JumpPowerValue = tonumber(v) or 150

        if State.JumpPowerSpoof then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    pcall(function()
                        hum.JumpPower = State.JumpPowerValue
                    end)
                end
            end
        end
    end
}

Modules.Server = {
    Hop = function()
        notify("Buscando servidores...", "info")
        task.spawn(function()
            local success, result = pcall(function()
                local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
                local response = game:HttpGet(url)
                return HttpService:JSONDecode(response)
            end)

            if success and result and result.data then
                local servers = {}
                for _, s in ipairs(result.data) do
                    if s.id ~= game.JobId and s.playing < s.maxPlayers then
                        table.insert(servers, s)
                    end
                end

                if #servers > 0 then
                    local target = servers[math.random(1, #servers)]
                    notify("Cambiando servidor...", "success")
                    task.wait(0.5)
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, LocalPlayer)
                else
                    notify("No hay servidores disponibles", "error")
                end
            else
                notify("Error al obtener servidores", "error")
            end
        end)
    end,
    Rejoin = function()
        notify("Reconectando...", "info")
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
}

Modules.Orbit = {
    Toggle = function(enabled, target, speed, distance)
        State.Orbit = enabled
        if target then State.OrbitTarget = target end
        if speed then State.OrbitSpeed = speed end
        if distance then State.OrbitDistance = distance end

        if State.Connections.Orbit then
            State.Connections.Orbit:Disconnect()
            State.Connections.Orbit = nil
        end

        if not enabled then
            notify("Orbit desactivado", "info")
            return
        end

        if not State.OrbitTarget then
            notify("Selecciona un jugador para orbitar", "error")
            return
        end

        local angle = 0
        State.Connections.Orbit = RunService.RenderStepped:Connect(function()
            if not State.Orbit or not State.OrbitTarget then return end
            local char = LocalPlayer.Character
            local hrp = getRoot(char)
            if not hrp then return end
            local targetChar = State.OrbitTarget.Character
            local targetHrp = getRoot(targetChar)
            if not targetHrp then return end

            angle = angle + State.OrbitSpeed * 0.05
            local pos = targetHrp.Position + Vector3.new(math.cos(angle) * State.OrbitDistance, 0, math.sin(angle) * State.OrbitDistance)
            hrp.CFrame = CFrame.new(pos, targetHrp.Position)
        end)
        notify("Orbit activado alrededor de " .. State.OrbitTarget.Name, "success")
    end
}

Modules.Hitbox = {
    Toggle = function(enabled, size)
        State.Hitbox = enabled
        if size then State.HitboxSize = size end

        if not enabled then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.Size = Vector3.new(2, 2, 1)
                        hrp.Transparency = 1
                    end
                end
            end
            notify("Hitbox desactivado", "info")
            return
        end

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.Color = Color3.fromRGB(255, 0, 0)
                end
            end
        end
        notify("Hitbox activado", "success")
    end,
    Set = function(v)
        State.HitboxSize = v
        if State.Hitbox then Modules.Hitbox.Toggle(true) end
    end
}

Modules.Chams = {
    Toggle = function(enabled)
        State.Chams = enabled

        if not enabled then
            for _, v in pairs(CoreGui:GetChildren()) do
                if v.Name:match("_CHAMS$") then v:Destroy() end
            end
            notify("Chams desactivado", "info")
            return
        end

        local function addChams(plr)
            if plr == LocalPlayer then return end
            local function apply()
                if not plr.Character then return end
                local holder = Instance.new("Folder")
                holder.Name = plr.Name .. "_CHAMS"
                holder.Parent = CoreGui
                for _, p in pairs(plr.Character:GetDescendants()) do
                    if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                        local a = Instance.new("BoxHandleAdornment")
                        a.Name = plr.Name
                        a.Parent = holder
                        a.Adornee = p
                        a.AlwaysOnTop = true
                        a.ZIndex = 10
                        a.Size = p.Size
                        a.Transparency = 0.3
                        a.Color = plr.TeamColor
                    end
                end
                plr.CharacterAdded:Connect(function()
                    if State.Chams then
                        holder:Destroy()
                        task.wait(0.5)
                        apply()
                    end
                end)
            end
            apply()
        end

        for _, plr in pairs(Players:GetPlayers()) do addChams(plr) end
        if not NAStuff._chamsPlayerAddedConn then
            NAStuff._chamsPlayerAddedConn = Players.PlayerAdded:Connect(function(plr)
                if State.Chams then addChams(plr) end
            end)
        end
        notify("Chams activado", "success")
    end
}

Modules.Dex = {
    Toggle = function()
        notify("Cargando Dex Explorer...", "info")
        local ok, err = pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
        end)
        if not ok then notify("Error cargando Dex: " .. tostring(err), "error") end
    end
}

Modules.AntiLag = {
    Toggle = function()
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsDescendantOf(LocalPlayer.Character) then
                v.Material = Enum.Material.SmoothPlastic
                if v:IsA("MeshPart") then v.TextureID = "" end
            end
            if v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
            if v:IsA("ParticleEmitter") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then v.Enabled = false end
        end
        notify("AntiLag activado", "success")
    end
}

local WP_FOLDER = "NXxHub/Waypoints"

local function _wpEnsureFolder()
    if not (makefolder and isfolder) then return false end
    local okA, hasBase = pcall(isfolder, "NXxHub")
    if not (okA and hasBase) then pcall(makefolder, "NXxHub") end
    local okB, hasWP = pcall(isfolder, WP_FOLDER)
    if not (okB and hasWP) then pcall(makefolder, WP_FOLDER) end
    local ok, res = pcall(isfolder, WP_FOLDER)
    return ok and res
end

local function _wpPath()
    return WP_FOLDER .. "/WP_" .. tostring(game.PlaceId) .. ".json"
end

local function _wpSave()
    if not (writefile and isfolder and isfile) then return end
    if not _wpEnsureFolder() then return end
    local path = _wpPath()
    if next(State.Waypoints) then
        local data = {}
        for k, cf in pairs(State.Waypoints) do
            data[k] = { Components = { cf:GetComponents() } }
        end
        pcall(writefile, path, HttpService:JSONEncode(data))
    else
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            if delfile then pcall(delfile, path)
            else pcall(writefile, path, "{}") end
        end
    end
end

local function _wpLoad()
    if not (readfile and isfile) then return end
    local path = _wpPath()
    local ok, exists = pcall(isfile, path)
    if not ok or not exists then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok2 or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if type(v) == "table" and type(v.Components) == "table" then
            local ok3, cf = pcall(function() return CFrame.new(table.unpack(v.Components)) end)
            if ok3 and typeof(cf) == "CFrame" then
                State.Waypoints[k] = cf
            end
        end
    end
end

_wpLoad()

Modules.Waypoints = {
    Add = function(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then notify("Nombre de waypoint vacio", "error") return end
        local char = LocalPlayer.Character
        local hrp = getRoot(char)
        if not hrp then notify("No se pudo guardar waypoint", "error") return end
        State.Waypoints[name] = hrp.CFrame
        _wpSave()
        notify("Waypoint '" .. name .. "' guardado", "success")
    end,
    Goto = function(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local wp = State.Waypoints[name]
        if not wp then notify("Waypoint '" .. name .. "' no encontrado", "error") return end
        local char = LocalPlayer.Character
        local hrp = getRoot(char)
        if char and hrp then
            local ok = pcall(function() char:PivotTo(wp) end)
            if not ok then hrp.CFrame = wp end
            notify("Teletransportado a '" .. name .. "'", "success")
        else
            notify("No se pudo teletransportar: sin personaje", "error")
        end
    end,
    Delete = function(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if State.Waypoints[name] then
            State.Waypoints[name] = nil
            _wpSave()
            notify("Waypoint '" .. name .. "' eliminado", "success")
        else
            notify("Waypoint '" .. name .. "' no encontrado", "error")
        end
    end,
    List = function()
        local names = {}
        for k in pairs(State.Waypoints) do table.insert(names, k) end
        table.sort(names)
        return names
    end
}

Modules.BTools = {
    Give = function()
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not bp then notify("Backpack no encontrada", "error") return end
        local char = LocalPlayer.Character
        local mouse = LocalPlayer:GetMouse()

        local function makeTool(name, texId)
            local t = Instance.new("Tool")
            t.Name = name
            t.RequiresHandle = false
            t.CanBeDropped = false
            t.TextureId = texId
            t.Parent = bp
            return t
        end

        local delTool = makeTool("BT-Delete", "rbxassetid://3012053938")
        delTool.Activated:Connect(function()
            local target = mouse.Target
            if target and char and not target:IsDescendantOf(char) then
                pcall(function() target:Destroy() end)
            end
        end)

        local cpyTool = makeTool("BT-Copy", "rbxassetid://3012053910")
        cpyTool.Activated:Connect(function()
            local target = mouse.Target
            if target and char and not target:IsDescendantOf(char) then
                pcall(function()
                    local clone = target:Clone()
                    clone.CFrame = target.CFrame * CFrame.new(0, 5, 0)
                    clone.Anchored = true
                    clone.Parent = workspace
                end)
            end
        end)

        notify("BTools dados (Delete + Copy)", "success")
    end
}

Modules.Inspect = {
    Run = function(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then notify("Escribe un nombre de jugador", "error") return end
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(name:lower(), 1, true) then target = p break end
        end
        if not target then notify("Jugador '" .. name .. "' no encontrado", "error") return end
        pcall(function()
            local GuiSvc = game:GetService("GuiService")
            GuiSvc:CloseInspectMenu()
            GuiSvc:InspectPlayerFromUserId(target.UserId)
        end)
        notify("Inspeccionando a " .. target.Name, "success")
    end
}

Modules.GrabTools = {
    _loop = false,
    Grab = function(range)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then notify("Personaje no cargado", "error") return end
        local count = 0
        for _, tool in ipairs(workspace:GetDescendants()) do
            if tool:IsA("Tool") and not tool:IsDescendantOf(LocalPlayer) then
                local grab = true
                if range then
                    local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
                    if not handle or (handle.Position - root.Position).Magnitude > range then
                        grab = false
                    end
                end
                if grab then
                    pcall(function() hum:EquipTool(tool) end)
                    count = count + 1
                end
            end
        end
        notify("GrabTools: " .. count .. " tools recogidas", count > 0 and "success" or "info")
    end,
    StartLoop = function(range)
        Modules.GrabTools._loop = true
        task.spawn(function()
            while Modules.GrabTools._loop do
                Modules.GrabTools.Grab(range)
                task.wait(1)
            end
        end)
        notify("LoopGrab activado", "success")
    end,
    StopLoop = function()
        Modules.GrabTools._loop = false
        notify("LoopGrab desactivado", "info")
    end
}

Modules.CopyTools = {
    Run = function(name)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then notify("Escribe nombre del jugador", "error") return end
        local target = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(name:lower(), 1, true) then target = p break end
        end
        if not target then notify("Jugador '" .. name .. "' no encontrado", "error") return end
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not bp then notify("Backpack no encontrada", "error") return end
        local count = 0
        local tBp = target:FindFirstChildOfClass("Backpack")
        if tBp then
            for _, tool in ipairs(tBp:GetChildren()) do
                if tool:IsA("Tool") or tool:IsA("HopperBin") then
                    tool:Clone().Parent = bp
                    count = count + 1
                end
            end
        end
        if target.Character then
            for _, tool in ipairs(target.Character:GetChildren()) do
                if tool:IsA("Tool") or tool:IsA("HopperBin") then
                    tool:Clone().Parent = bp
                    count = count + 1
                end
            end
        end
        notify("CopyTools: " .. count .. " tools de " .. target.Name, count > 0 and "success" or "info")
    end
}

Modules.ToolStorage = {
    _stored = {},
    Save = function()
        Modules.ToolStorage._stored = {}
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if bp then
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") then
                    table.insert(Modules.ToolStorage._stored, tool:Clone())
                end
            end
        end
        if LocalPlayer.Character then
            for _, tool in ipairs(LocalPlayer.Character:GetChildren()) do
                if tool:IsA("Tool") then
                    table.insert(Modules.ToolStorage._stored, tool:Clone())
                end
            end
        end
        notify("Tools guardadas: " .. #Modules.ToolStorage._stored, "success")
    end,
    Load = function()
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not bp then notify("Backpack no encontrada", "error") return end
        if #Modules.ToolStorage._stored == 0 then notify("No hay tools guardadas", "error") return end
        local count = 0
        for _, tool in ipairs(Modules.ToolStorage._stored) do
            if not bp:FindFirstChild(tool.Name) then
                tool:Clone().Parent = bp
                count = count + 1
            end
        end
        notify("Tools restauradas: " .. count, "success")
    end
}

Modules.VoidNPCs = {
    Run = function()
        local count = 0
        local playerChars = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then playerChars[p.Character] = true end
        end
        for _, hum in ipairs(workspace:GetDescendants()) do
            if hum:IsA("Humanoid") then
                local model = hum.Parent
                if not playerChars[model] then
                    pcall(function()
                        local hrp = model:FindFirstChild("HumanoidRootPart")
                            or model:FindFirstChildWhichIsA("BasePart")
                        if hrp then
                            hrp.CFrame = CFrame.new(hrp.Position.X, -10000, hrp.Position.Z)
                        end
                        hum.HipHeight = 1e9
                    end)
                    count = count + 1
                end
            end
        end
        notify("VoidNPCs: " .. count .. " NPCs enviados al void", count > 0 and "success" or "info")
    end
}

do
    local IDLE_COLOR  = Color3.fromRGB(50, 50, 50)
    local EQUIP_COLOR = Color3.fromRGB(80, 140, 220)

    local function tvMakeIcon(tool, isEquipped)
        local hasImg = tool.TextureId and tool.TextureId ~= ""
        local btn = Instance.new(hasImg and "ImageButton" or "TextButton")
        btn.Size = UDim2.new(0, 50, 0, 50)
        btn.Name = tool.Name
        btn.BackgroundColor3 = isEquipped and EQUIP_COLOR or IDLE_COLOR
        btn.AutoButtonColor = false
        btn.ZIndex = 5
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0.2, 0)
        if hasImg then
            btn.Image = tool.TextureId
        else
            btn.Text = tool.Name
            btn.TextScaled = true
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.SourceSans
        end
        return btn
    end

    local function tvSnapshot(plr)
        local snap = {}
        local bp = plr:FindFirstChildOfClass("Backpack")
        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(snap, "B:"..t.Name) end end end
        local char = plr.Character
        if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(snap, "C:"..t.Name) end end end
        table.sort(snap)
        return snap
    end

    local function tvSnapChanged(a, b)
        if #a ~= #b then return true end
        for i = 1, #a do if a[i] ~= b[i] then return true end end
        return false
    end

    local function tvRefresh(plr, container)
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("GuiButton") then child:Destroy() end
        end
        local bp = plr:FindFirstChildOfClass("Backpack")
        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then tvMakeIcon(t, false).Parent = container end end end
        local char = plr.Character
        if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then tvMakeIcon(t, true).Parent = container end end end
    end

    local _billboards = {}

    local function tvDetach(plr)
        local d = _billboards[plr]
        if not d then return end
        if d.renderConn   then d.renderConn:Disconnect() end
        if d.headConn     then d.headConn:Disconnect() end
        if d.charAddConn  then d.charAddConn:Disconnect() end
        if d.charRemConn  then d.charRemConn:Disconnect() end
        if d.bb           then pcall(function() d.bb:Destroy() end) end
        _billboards[plr] = nil
    end

    local function tvAttach(plr, data, char)
        if data.renderConn then data.renderConn:Disconnect() data.renderConn = nil end
        if data.headConn   then data.headConn:Disconnect()   data.headConn = nil   end
        if data.bb         then pcall(function() data.bb:Destroy() end) data.bb = nil end
        if not char or not plr.Parent then return end

        local head = char:FindFirstChild("Head")
        if not head then
            data.headConn = char.ChildAdded:Connect(function(child)
                if child.Name == "Head" and child:IsA("BasePart") then
                    if data.headConn then data.headConn:Disconnect() data.headConn = nil end
                    tvAttach(plr, data, char)
                end
            end)
            return
        end

        local bb = Instance.new("BillboardGui")
        bb.Name       = "NXxToolView"
        bb.Size       = UDim2.new(0, 0, 0, 0)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.Adornee    = head
        bb.AlwaysOnTop = true
        bb.LightInfluence = 0
        bb.ResetOnSpawn = false
        bb.Parent     = head

        local container = Instance.new("Frame")
        container.BackgroundTransparency = 1
        container.Size = UDim2.new(0, 0, 0, 50)
        container.AutomaticSize = Enum.AutomaticSize.X
        container.ClipsDescendants = false
        container.Parent = bb

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.SortOrder    = Enum.SortOrder.LayoutOrder
        layout.Padding      = UDim.new(0, 6)
        layout.Parent       = container

        tvRefresh(plr, container)
        local lastSnap = tvSnapshot(plr)
        data.bb = bb

        data.renderConn = RunService.RenderStepped:Connect(function()
            if not plr.Parent or not char.Parent then
                data.renderConn:Disconnect() data.renderConn = nil
                return
            end
            local cur = tvSnapshot(plr)
            if tvSnapChanged(cur, lastSnap) then
                lastSnap = cur
                tvRefresh(plr, container)
            end
            bb.Size = UDim2.new(0, container.AbsoluteSize.X, 0, container.AbsoluteSize.Y)
        end)
    end

    local function tvEnsure(plr)
        tvDetach(plr)
        local data = {}
        _billboards[plr] = data
        data.charAddConn = plr.CharacterAdded:Connect(function(char)
            tvAttach(plr, data, char)
        end)
        data.charRemConn = plr.CharacterRemoving:Connect(function()
            if data.renderConn then data.renderConn:Disconnect() data.renderConn = nil end
            if data.headConn   then data.headConn:Disconnect()   data.headConn   = nil end
            if data.bb         then pcall(function() data.bb:Destroy() end) data.bb = nil end
        end)
        tvAttach(plr, data, plr.Character)
    end

    Modules.ToolView = {
        Show = function(name)
            name = tostring(name or ""):gsub("^%s+",""):gsub("%s+$","")
            if name == "" then notify("Escribe nombre del jugador", "error") return end
            local found = 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Name:lower():find(name:lower(), 1, true) then
                    tvEnsure(p)
                    found = found + 1
                end
            end
            notify(found > 0 and ("ToolView: "..found.." jugador(es)") or "No encontrado", found > 0 and "success" or "error")
        end,
        ShowAll = function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then tvEnsure(p) end
            end
            notify("ToolView activado (todos)", "success")
        end,
        HideAll = function()
            for p in pairs(_billboards) do tvDetach(p) end
            notify("ToolView desactivado", "info")
        end,
    }
end

do
    local IDLE_COLOR  = Color3.fromRGB(50, 50, 50)
    local EQUIP_COLOR = Color3.fromRGB(80, 140, 220)
    local _gui = nil
    local _sections = {}
    local _playerAddConn = nil
    local _playerRemConn = nil

    local function tv2Disconnect(conn)
        if conn then pcall(function() conn:Disconnect() end) end
    end

    local function tv2MakeIcon(tool, isEquipped)
        local hasImg = tool.TextureId and tool.TextureId ~= ""
        local btn = Instance.new(hasImg and "ImageButton" or "TextButton")
        btn.Size = UDim2.new(0, 50, 0, 50)
        btn.Name = tool.Name
        btn.BackgroundColor3 = isEquipped and EQUIP_COLOR or IDLE_COLOR
        btn.AutoButtonColor = false
        btn.ZIndex = 10
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0.2, 0)
        if hasImg then
            btn.Image = tool.TextureId
        else
            btn.Text = tool.Name
            btn.TextScaled = true
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.Font = Enum.Font.SourceSans
        end
        return btn
    end

    local function tv2UpdateTools(plr, holder)
        for _, btn in ipairs(holder:GetChildren()) do
            if btn:IsA("GuiButton") then btn:Destroy() end
        end
        local tools = {}
        local char = plr.Character
        local bp = plr:FindFirstChildOfClass("Backpack")
        if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(tools, {t, false}) end end end
        if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(tools, {t, true}) end end end
        table.sort(tools, function(a, b) return a[1].Name:lower() < b[1].Name:lower() end)
        for _, pair in ipairs(tools) do tv2MakeIcon(pair[1], pair[2]).Parent = holder end
    end

    local function tv2RemoveSection(plr)
        local sec = _sections[plr]
        if not sec then return end
        for _, conn in pairs(sec.conns) do tv2Disconnect(conn) end
        if sec.frame then pcall(function() sec.frame:Destroy() end) end
        _sections[plr] = nil
    end

    local function tv2AddSection(plr, scroll)
        if _sections[plr] then return end

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, -10, 0, 100)
        frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        frame.BorderSizePixel = 0
        frame.ZIndex = 10
        frame.Parent = scroll
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -10, 0, 30)
        nameLabel.Position = UDim2.new(0, 8, 0, 4)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = plr.Name
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.ZIndex = 10
        nameLabel.Parent = frame

        local holder = Instance.new("ScrollingFrame")
        holder.Position = UDim2.new(0, 5, 0, 38)
        holder.Size = UDim2.new(1, -10, 0, 55)
        holder.CanvasSize = UDim2.new(0, 0, 0, 0)
        holder.ScrollBarThickness = 4
        holder.ScrollingDirection = Enum.ScrollingDirection.X
        holder.AutomaticCanvasSize = Enum.AutomaticSize.X
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.ZIndex = 10
        holder.Parent = frame

        local hLayout = Instance.new("UIListLayout")
        hLayout.Padding = UDim.new(0, 6)
        hLayout.FillDirection = Enum.FillDirection.Horizontal
        hLayout.SortOrder = Enum.SortOrder.LayoutOrder
        hLayout.Parent = holder

        tv2UpdateTools(plr, holder)

        local conns = {}

        local function connectBp(bp)
            tv2Disconnect(conns.bpAdd)
            tv2Disconnect(conns.bpRem)
            if not bp then return end
            conns.bpAdd = bp.ChildAdded:Connect(function(t)
                if t:IsA("Tool") then tv2UpdateTools(plr, holder) end
            end)
            conns.bpRem = bp.ChildRemoved:Connect(function(t)
                if t:IsA("Tool") then tv2UpdateTools(plr, holder) end
            end)
        end

        local function connectChar(char)
            tv2Disconnect(conns.charAdd)
            tv2Disconnect(conns.charRem)
            if not char then return end
            conns.charAdd = char.ChildAdded:Connect(function(t)
                if t:IsA("Tool") then tv2UpdateTools(plr, holder) end
            end)
            conns.charRem = char.ChildRemoved:Connect(function(t)
                if t:IsA("Tool") then tv2UpdateTools(plr, holder) end
            end)
        end

        conns.charAdded = plr.CharacterAdded:Connect(function(char)
            connectChar(char)
            tv2UpdateTools(plr, holder)
        end)
        conns.charRemoving = plr.CharacterRemoving:Connect(function()
            tv2Disconnect(conns.charAdd)
            tv2Disconnect(conns.charRem)
            tv2UpdateTools(plr, holder)
        end)
        conns.bpChildAdd = plr.ChildAdded:Connect(function(child)
            if child:IsA("Backpack") then
                connectBp(child)
                tv2UpdateTools(plr, holder)
            end
        end)

        connectBp(plr:FindFirstChildOfClass("Backpack"))
        connectChar(plr.Character)

        _sections[plr] = { frame = frame, holder = holder, conns = conns }
    end

    local function tv2Cleanup()
        tv2Disconnect(_playerAddConn) _playerAddConn = nil
        tv2Disconnect(_playerRemConn) _playerRemConn = nil
        for plr in pairs(_sections) do tv2RemoveSection(plr) end
        if _gui then pcall(function() _gui:Destroy() end) _gui = nil end
    end

    Modules.ToolView2 = {
        Open = function()
            if _gui then tv2Cleanup() end

            _gui = Instance.new("ScreenGui")
            _gui.Name = "NXxToolView2"
            _gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            _gui.ResetOnSpawn = false
            _gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 420, 0.58, 0)
            main.Position = UDim2.new(0.5, -210, 0.5, 0)
            main.AnchorPoint = Vector2.new(0, 0.5)
            main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            main.BorderSizePixel = 0
            main.ZIndex = 10
            main.Active = true
            main.Parent = _gui
            Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, 0, 0, 36)
            topbar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
            topbar.BorderSizePixel = 0
            topbar.ZIndex = 11
            topbar.Parent = main
            Instance.new("UICorner", topbar).CornerRadius = UDim.new(0, 8)

            local titleLabel = Instance.new("TextLabel")
            titleLabel.Text = "Tool Viewer — todos los jugadores"
            titleLabel.Size = UDim2.new(1, -80, 1, 0)
            titleLabel.Position = UDim2.new(0, 10, 0, 0)
            titleLabel.BackgroundTransparency = 1
            titleLabel.TextColor3 = Color3.new(1, 1, 1)
            titleLabel.Font = Enum.Font.GothamBold
            titleLabel.TextSize = 14
            titleLabel.TextXAlignment = Enum.TextXAlignment.Left
            titleLabel.ZIndex = 11
            titleLabel.Parent = topbar

            local minBtn = Instance.new("TextButton")
            minBtn.Size = UDim2.new(0, 28, 0, 22)
            minBtn.Position = UDim2.new(1, -64, 0.5, -11)
            minBtn.Text = "−"
            minBtn.Font = Enum.Font.GothamBold
            minBtn.TextSize = 18
            minBtn.TextColor3 = Color3.new(1, 1, 1)
            minBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
            minBtn.ZIndex = 11
            minBtn.Parent = topbar
            Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

            local closeBtn = Instance.new("TextButton")
            closeBtn.Size = UDim2.new(0, 28, 0, 22)
            closeBtn.Position = UDim2.new(1, -32, 0.5, -11)
            closeBtn.Text = "X"
            closeBtn.Font = Enum.Font.GothamBold
            closeBtn.TextSize = 13
            closeBtn.TextColor3 = Color3.new(1, 1, 1)
            closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            closeBtn.ZIndex = 11
            closeBtn.Parent = topbar
            Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

            local scroll = Instance.new("ScrollingFrame")
            scroll.Size = UDim2.new(1, 0, 1, -36)
            scroll.Position = UDim2.new(0, 0, 0, 36)
            scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            scroll.ScrollBarThickness = 6
            scroll.BackgroundTransparency = 1
            scroll.BorderSizePixel = 0
            scroll.ZIndex = 10
            scroll.Parent = main

            local listLayout = Instance.new("UIListLayout")
            listLayout.Padding = UDim.new(0, 8)
            listLayout.SortOrder = Enum.SortOrder.LayoutOrder
            listLayout.Parent = scroll

            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 5)
            pad.PaddingTop = UDim.new(0, 5)
            pad.Parent = scroll

            -- drag
            local dragging, dragStart, startPos = false, nil, nil
            topbar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    dragStart = input.Position
                    startPos = main.Position
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = input.Position - dragStart
                    main.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + delta.X,
                        startPos.Y.Scale, startPos.Y.Offset + delta.Y
                    )
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)

            local minimized = false
            minBtn.MouseButton1Click:Connect(function()
                minimized = not minimized
                scroll.Visible = not minimized
                main.Size = minimized and UDim2.new(0, 420, 0, 36) or UDim2.new(0, 420, 0.58, 0)
                minBtn.Text = minimized and "+" or "−"
            end)

            closeBtn.MouseButton1Click:Connect(function()
                Modules.ToolView2.Close()
            end)

            for _, plr in ipairs(Players:GetPlayers()) do
                tv2AddSection(plr, scroll)
            end

            _playerAddConn = Players.PlayerAdded:Connect(function(plr)
                tv2AddSection(plr, scroll)
            end)
            _playerRemConn = Players.PlayerRemoving:Connect(function(plr)
                tv2RemoveSection(plr)
            end)
        end,
        Close = function()
            tv2Cleanup()
        end,
    }
end

Modules.Scare = {
    Toggle = function(targetName)
        local target = nil
        for _, p in pairs(Players:GetPlayers()) do
            if p.Name:lower():find(targetName:lower()) then target = p break end
        end
        if not target then notify("Jugador no encontrado", "error") return end
        local tc = target.Character
        if not tc then notify("Personaje no cargado", "error") return end
        local th = getRoot(tc)
        if not th then notify("HRP no encontrado", "error") return end
        local c = LocalPlayer.Character
        local h = getRoot(c)
        if not h then return end
        local oldPos = h.CFrame
        h.CFrame = th.CFrame * CFrame.new(0, 0, -2) * CFrame.Angles(0, math.pi, 0)
        task.wait(0.3)
        h.CFrame = oldPos
        notify("Scare ejecutado en " .. target.Name, "success")
    end
}

Modules.Reset = {
    Toggle = function()
        local c = LocalPlayer.Character
        local hum = getHumanoid(c)
        if hum then hum:ChangeState(Enum.HumanoidStateType.Dead) end
        notify("Reset ejecutado", "success")
    end
}

Modules.Respawn = {
    Toggle = function()
        local c = LocalPlayer.Character
        if not c then return end

        local newModel = Instance.new("Model")
        newModel.Name = "RespawnTemp_" .. randomString(8)
        newModel.Parent = Workspace

        local oldCF = c:GetPivot()

        LocalPlayer.Character = newModel

        task.wait(0.1)

        LocalPlayer.Character = c

        task.wait(0.1)

        if c and c.Parent then
            c:PivotTo(oldCF)
        end

        newModel:Destroy()

        notify("Respawn ejecutado", "success")
    end
}

Modules.Invisible = {
    _running = false,
    _turnVisible = nil,
    Toggle = function(enabled)
        if enabled then
            if Modules.Invisible._running then return end
            local player = LocalPlayer
            local char = player.Character
            if not char then notify("Sin personaje", "error") return end
            local hrp = getRoot(char)
            if not hrp then notify("Sin HumanoidRootPart", "error") return end

            local ok = pcall(function() char.Archivable = true end)
            if not ok then notify("Invisible no soportado en este executor", "error") return end

            local clone = char:Clone()
            clone.Name = ""
            clone.Parent = Lighting

            for _, v in pairs(clone:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.Transparency = v.Name == "HumanoidRootPart" and 1 or 0.5
                end
            end

            local origCF = hrp.CFrame
            pcall(function() char:PivotTo(CFrame.new(0, math.pi * 1000000, 0)) end)
            task.wait(0.2)

            char.Parent = Lighting
            clone.Parent = workspace
            pcall(function() clone:PivotTo(origCF) end)
            local swapOk = pcall(function() player.Character = clone end)
            if not swapOk then
                clone:Destroy()
                char.Parent = workspace
                player.Character = char
                notify("Invisible no soportado (sin permisos de swap)", "error")
                return
            end

            Modules.Invisible._running = true
            State.Invisible = true

            task.spawn(function()
                task.wait(0.1)
                pcall(function()
                    local anim = clone:FindFirstChild("Animate")
                    if anim then anim.Disabled = true; anim.Disabled = false end
                end)
            end)

            local function doVisible()
                if not Modules.Invisible._running then return end
                local cf = origCF
                pcall(function() cf = clone:GetPivot() end)
                pcall(function() char:PivotTo(cf) end)
                pcall(function() clone:Destroy() end)
                char.Parent = workspace
                pcall(function() player.Character = char end)
                task.spawn(function()
                    task.wait(0.1)
                    pcall(function()
                        local anim = char:FindFirstChild("Animate")
                        if anim then anim.Disabled = true; anim.Disabled = false end
                    end)
                end)
                Modules.Invisible._running = false
                State.Invisible = false
                notify("Invisible desactivado", "info")
            end

            Modules.Invisible._turnVisible = doVisible

            local hum = clone:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.Died:Connect(function()
                    if Modules.Invisible._running then doVisible() end
                end)
            end

            notify("Invisible activado (server-side)", "success")
        else
            if Modules.Invisible._turnVisible then
                Modules.Invisible._turnVisible()
                Modules.Invisible._turnVisible = nil
            elseif State.Invisible then
                State.Invisible = false
                Modules.Invisible._running = false
                notify("Invisible desactivado", "info")
            end
        end
    end
}

Modules.NoSit = {
    Toggle = function(enabled)
        State.NoSit = enabled
        if enabled then
            local c = LocalPlayer.Character
            if c then
                local hum = getHumanoid(c)
                if hum then
                    hum.Seated:Connect(function()
                        if State.NoSit then
                            hum.Sit = false
                            hum.PlatformStand = false
                        end
                    end)
                end
            end
            notify("NoSit activado", "success")
        else
            notify("NoSit desactivado", "info")
        end
    end
}

Modules.AdonisBypass = {
    Toggle = function()
        local getgc = getgc or debug.getgc
        local hookfunction = hookfunction or detour_function
        local getrenv = getrenv
        local debugInfo = (getrenv and getrenv().debug and getrenv().debug.info) or debug.info
        local newcclosure = newcclosure or function(f) return f end
        local setthreadidentity = setthreadidentity or setidentity

        if not (getgc and hookfunction) then
            notify("Funciones de exploit no disponibles para Adonis Bypass", "error")
            return
        end

        task.spawn(function()
            local hooks = {}
            local DetectedMeth, KillMeth
            local AdonisFound = false

            for _, value in getgc(true) do
                if typeof(value) == "table" then
                    local hasDetected = typeof(rawget(value, "Detected")) == "function"
                    local hasKill = typeof(rawget(value, "Kill")) == "function"
                    local hasVars = rawget(value, "Variables") ~= nil
                    local hasProcess = rawget(value, "Process") ~= nil

                    if hasDetected or (hasKill and hasVars and hasProcess) then
                        AdonisFound = true
                        break
                    end
                end
            end

            if not AdonisFound then
                notify("Adonis no detectado en este juego", "info")
                return
            end

            for _, value in getgc(true) do
                if typeof(value) == "table" then
                    local detected = rawget(value, "Detected")
                    local kill = rawget(value, "Kill")

                    if typeof(detected) == "function" and not DetectedMeth then
                        DetectedMeth = detected
                        local oldDetected
                        oldDetected = hookfunction(DetectedMeth, function(action, info, noCrash)
                            if action ~= "_" then
                                notify("Adonis detecto: " .. tostring(action) .. " (bloqueado)", "info")
                            end
                            return true
                        end)
                        table.insert(hooks, DetectedMeth)
                    end

                    if rawget(value, "Variables") and rawget(value, "Process") and
                       typeof(kill) == "function" and not KillMeth then
                        KillMeth = kill
                        local oldKill
                        oldKill = hookfunction(KillMeth, function(func)
                            notify("Adonis intento matar funcion (bloqueado)", "info")
                        end)
                        table.insert(hooks, KillMeth)
                    end
                end
            end

            if DetectedMeth and debugInfo then
                local oldDebugInfo
                oldDebugInfo = hookfunction(debugInfo, newcclosure(function(level, options)
                    local result = oldDebugInfo(level, options)
                    if result == DetectedMeth then
                        return coroutine.yield(coroutine.running())
                    end
                    return result
                end))
            end

            local mt = getrawmetatable(game)
            if mt then
                setreadonly(mt, false)
                local oldNamecall = mt.__namecall
                mt.__namecall = newcclosure(function(self, ...)
                    local method = getnamecallmethod()
                    if method == "Kick" then
                        notify("Kick bloqueado por Adonis Bypass", "info")
                        return
                    end
                    return oldNamecall(self, ...)
                end)
                setreadonly(mt, true)
            end

            notify("Adonis Bypass activado (" .. #hooks .. " hooks aplicados)", "success")
        end)
    end
}

Modules.TFly = {
    Toggle = function(enabled)
        if NAStuff._tflyKeyConn then
            NAStuff._tflyKeyConn:Disconnect()
            NAStuff._tflyKeyConn = nil
        end
        if enabled then
            flyVariables.tflyEnabled = false
            NAStuff._tflyKeyConn = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if input.KeyCode == Enum.KeyCode[flyVariables.tflyToggleKey] then
                    flyVariables.tflyEnabled = not flyVariables.tflyEnabled
                    Modules.Fly.Toggle(flyVariables.tflyEnabled)
                end
            end)
            notify("TFly activado — Presiona " .. string.upper(flyVariables.tflyToggleKey) .. " para volar/parar", "success")
        else
            flyVariables.tflyEnabled = false
            Modules.Fly.Toggle(false)
            notify("TFly desactivado", "info")
        end
    end
}


Modules.Fling = {
    Execute = function(plr)
        local Players = game:GetService("Players")
        local LocalPlayer    = Players.LocalPlayer
        local Character      = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local Humanoid       = getPlrHum(Character)
        local RootPart       = Humanoid and Humanoid.RootPart or getRoot(Character)
        if not RootPart then return end

        local AllBool = false
        local function GetPlayer(Name)
            Name = Lower(Name)
            if Name == "all" or Name == "others" then
                AllBool = true
                return
            elseif Name == "random" then
                local list = Players:GetPlayers()
                if Discover(list, LocalPlayer) then
                    table.remove(list, Discover(list, LocalPlayer))
                end
                return list[math.random(#list)]
            end
            for _, x in next, Players:GetPlayers() do
                if x ~= LocalPlayer then
                    if Sub(Lower(x.Name), 1, #Name) == Name or Sub(Lower(x.DisplayName), 1, #Name) == Name then
                        return x
                    end
                end
            end
        end

        local OrgDestroyHeight   = workspace.FallenPartsDestroyHeight

        local function SkidFling(TargetPlayer)
            local Character = LocalPlayer.Character
            local Humanoid  = getPlrHum(Character)
            local RootPart  = Humanoid and Humanoid.RootPart or getRoot(Character)
            local TChar     = TargetPlayer.Character
            if not TChar then return end
            local THumanoid = getPlrHum(TChar)
            local TRootPart = THumanoid and THumanoid.RootPart or getRoot(TChar)
            local THead     = getHead(TChar)
            local Acc       = TChar:FindFirstChildOfClass("Accessory")
            local Handle    = Acc and Acc:FindFirstChild("Handle")
            local function targetChangedOrLost(BasePart)
                local current = TargetPlayer.Character
                return not current or current ~= TChar or not BasePart:IsDescendantOf(current)
            end

            if Character and Humanoid and RootPart then
                local flingPart = InstanceNew("Part")
                flingPart.Anchored = false
                flingPart.CanCollide = false
                flingPart.Transparency = 1
                flingPart.Size = Vector3.new(1, 1, 1)
                flingPart.CFrame = RootPart.CFrame
                flingPart.Parent = workspace

                local flingWeld = InstanceNew("WeldConstraint")
                flingWeld.Part0 = flingPart
                flingWeld.Part1 = RootPart
                flingWeld.Parent = flingPart

                local function cleanupFlingPart()
                    if flingPart then
                        flingPart:Destroy()
                        flingPart = nil
                    end
                end

                local _, rootSpeed = flingManager.GetPartVelocity(RootPart)
                if not flingManager.cFlingOldPos or rootSpeed < 50 then
                    flingManager.cFlingOldPos = NAmanage.UG_clientCFrame(RootPart) or RootPart.CFrame
                end

                if THead then
                    workspace.CurrentCamera.CameraSubject = THead
                elseif Handle then
                    workspace.CurrentCamera.CameraSubject = Handle
                elseif THumanoid and TRootPart then
                    workspace.CurrentCamera.CameraSubject = THumanoid
                end

                if not TChar:FindFirstChildWhichIsA("BasePart") then
                    cleanupFlingPart()
                    return
                end

                local function FPos(BasePart, Pos, Ang)
                    local targetCFrame = CFrame.new(BasePart.Position) * Pos * Ang
                    flingPart.CFrame = targetCFrame
                    NAmanage.UG_pivotModel(Character, targetCFrame)
                    flingManager.SetFlingVelocity(flingPart)
                end

                local function SFBasePart(BasePart)
                    local TimeToWait = 2
                    local Time       = tick()
                    local Angle      = 0
                    repeat
                        if RootPart and THumanoid then
                            local _, baseSpeed = flingManager.GetPartVelocity(BasePart)
                            if baseSpeed < 50 then
                                Angle = Angle + 100
                                FPos(BasePart, CFrame.new(0,1.5,0) + THumanoid.MoveDirection * baseSpeed/1.25, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0) + THumanoid.MoveDirection * baseSpeed/1.25, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                                FPos(BasePart, CFrame.new(2.25,1.5,-2.25) + THumanoid.MoveDirection * baseSpeed/1.25, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                                FPos(BasePart, CFrame.new(-2.25,-1.5,2.25) + THumanoid.MoveDirection * baseSpeed/1.25, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,1.5,0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle),0,0)) Wait()
                            else
                                local _, targetRootSpeed = flingManager.GetPartVelocity(TRootPart)
                                FPos(BasePart, CFrame.new(0,1.5,THumanoid.WalkSpeed), CFrame.Angles(math.rad(90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,-THumanoid.WalkSpeed), CFrame.Angles(0,0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,1.5,THumanoid.WalkSpeed), CFrame.Angles(math.rad(90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,1.5,targetRootSpeed/1.25), CFrame.Angles(math.rad(90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,-targetRootSpeed/1.25), CFrame.Angles(0,0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,1.5,targetRootSpeed/1.25), CFrame.Angles(math.rad(90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0), CFrame.Angles(math.rad(90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0), CFrame.Angles(0,0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0), CFrame.Angles(math.rad(-90),0,0)) Wait()
                                FPos(BasePart, CFrame.new(0,-1.5,0), CFrame.Angles(0,0,0)) Wait()
                            end
                        else
                            break
                        end
                    until targetChangedOrLost(BasePart)
                        or TargetPlayer.Parent ~= Players
                        or Humanoid.Health <= 0
                        or tick() > Time + TimeToWait
                end

                workspace.FallenPartsDestroyHeight = math.huge

                local BV = InstanceNew("BodyVelocity")
                BV.Parent = flingPart
                flingManager.SetMoverFlingVelocity(BV)
                BV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

                if TRootPart and THead then
                    if (TRootPart.CFrame.Position - THead.CFrame.Position).Magnitude > 5 then
                        SFBasePart(THead)
                    else
                        SFBasePart(TRootPart)
                    end
                elseif TRootPart then
                    SFBasePart(TRootPart)
                elseif THead then
                    SFBasePart(THead)
                elseif Handle then
                    SFBasePart(Handle)
                end

                BV:Destroy()
                cleanupFlingPart()
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                workspace.CurrentCamera.CameraSubject = Humanoid

                repeat
                    NAmanage.UG_setRootCFrame(RootPart, flingManager.cFlingOldPos * CFrame.new(0, .5, 0))
                    NAmanage.UG_pivotModel(Character, flingManager.cFlingOldPos * CFrame.new(0, .5, 0))
                    Humanoid:ChangeState("GettingUp")
                    for _, x in next, Character:GetChildren() do
                        if x:IsA("BasePart") then
                            flingManager.ClearPartVelocity(x)
                        end
                    end
                    Wait()
                until (RootPart.Position - flingManager.cFlingOldPos.Position).Magnitude < 25

                workspace.FallenPartsDestroyHeight = OrgDestroyHeight
            end
        end

        local targets = {}
        if plr then
            local p = GetPlayer(plr)
            if p then Insert(targets, p) end
        end

        if AllBool then
            for _, p in next, Players:GetPlayers() do
                if p ~= LocalPlayer then SkidFling(p) end
            end
        else
            for _, p in next, targets do
                SkidFling(p)
            end
        end
    end
}

Modules.Aura = {
    Toggle = function(dist)
        dist = tonumber(dist) or 20
        if not firetouchinterest then return DoNotif("firetouchinterest unsupported",2) end
        if NAStuff.auraConn then NAStuff.auraConn:Disconnect() NAStuff.auraConn=nil end
        NAlib.disconnect("aura_loop")
        if NAStuff.auraViz then NAStuff.auraViz:Destroy() NAStuff.auraViz=nil end
        NAStuff.auraViz=InstanceNew("Part")
        NAStuff.auraViz.Shape=Enum.PartType.Ball
        NAStuff.auraViz.Size=Vector3.new(dist*2,dist*2,dist*2)
        NAStuff.auraViz.Transparency=0.8
        NAStuff.auraViz.Color=Color3.fromRGB(255,0,0)
        NAStuff.auraViz.Material=Enum.Material.Neon
        NAStuff.auraViz.Anchored=true
        NAStuff.auraViz.CanCollide=false
        NAStuff.auraViz.Parent=workspace
        local function getDamagePart()
            local c=getChar() if not c then return end
            local t=c:FindFirstChildWhichIsA("Tool") if not t then return end
            for _,desc in NAmanage.qDesc(t, "TouchTransmitter") do
                local parent=desc.Parent
                if parent and parent:IsA("BasePart") then
                    return parent
                end
            end
            return t:FindFirstChild("Handle") or t:FindFirstChildWhichIsA("BasePart")
        end
        NAStuff.auraConn=NAlib.reconnect("aura_loop", RunService.RenderStepped:Connect(function()
            local damagePart=getDamagePart()
            local root=getRoot(getChar())
            if not damagePart or not root then return end
            NAStuff.auraViz.CFrame=root.CFrame
            for _,plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hum=getPlrHum(plr)
                    if hum and hum.Health>0 then
                        for _,part in plr.Character:GetChildren() do
                            if part:IsA("BasePart") and (part.Position-damagePart.Position).Magnitude<=dist then
                                firetouchinterest(damagePart,part,0)
                                Wait();
                                firetouchinterest(damagePart,part,1)
                                break
                            end
                        end
                    end
                end
            end
        end))
        DebugNotif("Aura enabled at "..dist,1.2)
    end,
    Disable = function()
        if NAStuff.auraConn then NAStuff.auraConn:Disconnect() NAStuff.auraConn=nil end
        NAlib.disconnect("aura_loop")
        if NAStuff.auraViz then NAStuff.auraViz:Destroy() NAStuff.auraViz=nil end
    end
}

Modules.NPCAura = {
    Toggle = function(enabled, dist)
        dist = tonumber(dist) or 20

        if not enabled then
            if NAStuff.npcauraConn then
                NAStuff.npcauraConn:Disconnect()
                NAStuff.npcauraConn = nil
            end
            NAlib.disconnect("npcaura_loop")
            if NAStuff.npcauraViz then
                NAStuff.npcauraViz:Destroy()
                NAStuff.npcauraViz = nil
            end
            notify("NPC Aura desactivado", "info")
            return
        end

        if not firetouchinterest then
            notify("firetouchinterest no soportado", "error")
            return
        end

        if NAStuff.npcauraViz then
            NAStuff.npcauraViz:Destroy()
        end

        NAStuff.npcauraViz = InstanceNew("Part")
        NAStuff.npcauraViz.Shape = Enum.PartType.Ball
        NAStuff.npcauraViz.Size = Vector3.new(dist * 2, dist * 2, dist * 2)
        NAStuff.npcauraViz.Transparency = 0.9
        NAStuff.npcauraViz.Color = Color3.fromRGB(255, 85, 0)
        NAStuff.npcauraViz.Material = Enum.Material.Neon
        NAStuff.npcauraViz.Anchored = true
        NAStuff.npcauraViz.CanCollide = false
        NAStuff.npcauraViz.Parent = workspace

        local function getDamagePart()
            local c = getChar()
            if not c then return nil end
            local t = c:FindFirstChildWhichIsA("Tool")
            if not t then return nil end
            for _, desc in ipairs(t:GetDescendants()) do
                if desc:IsA("TouchTransmitter") then
                    local parent = desc.Parent
                    if parent and parent:IsA("BasePart") then
                        return parent
                    end
                end
            end
            return t:FindFirstChild("Handle") or t:FindFirstChildWhichIsA("BasePart")
        end

        NAStuff.npcauraConn = RunService.Heartbeat:Connect(function()
            if not enabled then return end

            local damagePart = getDamagePart()
            local root = getRoot(getChar())

            if not damagePart or not root then
                if NAStuff.npcauraViz then
                    NAStuff.npcauraViz.Transparency = 1
                end
                return
            end

            if NAStuff.npcauraViz then
                NAStuff.npcauraViz.CFrame = root.CFrame
                NAStuff.npcauraViz.Transparency = 0.9
            end

            local now = tick()
            if now - NAStuff.npcAuraLastScan < 0.6 then return end
            NAStuff.npcAuraLastScan = now

            for npc in pairs(NAStuff.npcCandidates) do
                if npc and npc.Parent then
                    local hum = npc:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        for _, part in ipairs(npc:GetChildren()) do
                            if part:IsA("BasePart") then
                                local distance = (part.Position - damagePart.Position).Magnitude
                                if distance <= dist then
                                    pcall(function()
                                        firetouchinterest(damagePart, part, 0)
                                        task.wait()
                                        firetouchinterest(damagePart, part, 1)
                                    end)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end)

        notify("NPC Aura activado (Rango: " .. dist .. ")", "success")
    end
}

Modules.NPCSpeed = {
    Toggle = function(enabled, speed)
        speed = tonumber(speed) or 50

        if not enabled then
            State.NPCSpeed = false
            NAlib.disconnect("npcspeed_loop")
            notify("NPC Speed desactivado", "info")
            return
        end

        State.NPCSpeed = true
        State.NPCSpeedValue = speed

        NAlib.connect("npcspeed_loop", RunService.Heartbeat:Connect(function()
            if not State.NPCSpeed then return end

            local char = LocalPlayer.Character
            local hrp = getRoot(char)
            if not hrp then return end

            local now = tick()
            if now - NAStuff.npcAuraLastScan < 0.6 then return end

            for npc in pairs(NAStuff.npcCandidates) do
                if npc and npc.Parent then
                    local npcRoot = getRoot(npc)
                    local npcHum = getPlrHum(npc)

                    if npcRoot and npcHum then
                        local distance = (npcRoot.Position - hrp.Position).Magnitude
                        if distance <= 10 then
                            local pushDir = (npcRoot.Position - hrp.Position).Unit
                            npcRoot.Velocity = pushDir * State.NPCSpeedValue
                        end
                    end
                end
            end
        end))

        notify("NPC Speed activado", "success")
    end
}

Modules.Reach = {
    Execute = function(reachsize)
        reachsize = tonumber(reachsize) or 15

        local char = getChar()
        local bp = getBp()
        local Tool = char and char:FindFirstChildOfClass("Tool") or bp and bp:FindFirstChildOfClass("Tool")
        if not Tool then return end

        local partSet = {}
        for _, p in NAmanage.qDesc(Tool, "BasePart") do
            partSet[p.Name] = true
        end

        local btns = {}
        for partName in partSet do
            Insert(btns, {
                Text = partName,
                Callback = function()
                    local toolPart = Tool:FindFirstChild(partName)
                    if not toolPart then return end

                    NAmanage.cacheReachOrig(toolPart)

                    if toolPart:FindFirstChild("FunTIMES") then
                        toolPart.FunTIMES:Destroy()
                    end

                    local sb = InstanceNew("SelectionBox")
                    sb.Adornee = toolPart
                    sb.Name = "FunTIMES"
                    sb.LineThickness = 0.01
                    sb.Color3 = Color3.fromRGB(255, 0, 0)
                    sb.Transparency = 0.7
                    sb.Parent = toolPart

                    toolPart.Massless = true
                    toolPart.Size = Vector3.new(toolPart.Size.X, toolPart.Size.Y, reachsize)
                end
            })
        end

        notify("Reach applied to " .. Tool.Name .. " (" .. reachsize .. " studs)", "success")
    end
}

Modules.AntiKick = {
    Toggle = function(mode)
        local m = mode and Lower(tostring(mode)) or nil
        local function apply()
            NAmanage.AntiKick_EnsureHook()
            DebugNotif("Anti-Kick: "..(NAStuff.AntiKickMode=="error" and "Error" or "Fake Success"),2)
        end
        if m=="error" or m=="fail" then
            NAStuff.AntiKickMode = "error"
            apply()
        elseif m=="success" or m=="ok" or m=="fake" then
            NAStuff.AntiKickMode = "fakeok"
            apply()
        else
            apply()
        end
    end
}

Modules.AntiFling = {
    Toggle = function()
        NAlib.disconnect("antifling")
        NAlib.disconnect("antifling_players")

        NAStuff._afTracked = NAStuff._afTracked or {}
        NAStuff._afOrigCan = NAStuff._afOrigCan or {}
        NAStuff._afSignals = NAStuff._afSignals or {}

        local tracked = NAStuff._afTracked
        local orig = NAStuff._afOrigCan
        local sigs = NAStuff._afSignals

        local lp = Players.LocalPlayer
        if not lp then
            DebugNotif("Antifling: LocalPlayer missing")
            return
        end

        local function clearPart(p)
            if tracked[p] then
                tracked[p] = nil
            end
            if orig[p] ~= nil then
                orig[p] = nil
            end
            if sigs[p] then
                local c = sigs[p]
                sigs[p] = nil
                if c and c.Disconnect then
                    c:Disconnect()
                end
            end
        end

        local function apply(p)
            if not (p and typeof(p) == "Instance" and p:IsA("BasePart")) or tracked[p] then
                return
            end
            tracked[p] = true
            if orig[p] == nil then
                orig[p] = NAlib.isProperty(p, "CanCollide")
            end
            if not sigs[p] then
                sigs[p] = p:GetPropertyChangedSignal("CanCollide"):Connect(function()
                    if tracked[p] and NAlib.isProperty(p, "CanCollide") ~= false then
                        NAlib.setProperty(p, "CanCollide", false)
                    end
                end)
            end
            if NAlib.isProperty(p, "CanCollide") ~= false then
                NAlib.setProperty(p, "CanCollide", false)
            end
        end

        local function seedChar(char)
            if not char then
                return
            end
            for _, d in NAmanage.qDesc(char, "BasePart") do
                apply(d)
            end
            local cid = tostring(char)
            NAlib.connect("antifling_add_" .. cid, NAmanage.descAdd(char, function(inst)
                if inst:IsA("BasePart") then
                    apply(inst)
                end
            end, function(inst)
                return inst and inst:IsA("BasePart")
            end))
            NAlib.connect("antifling_rem_" .. cid, NAmanage.descRem(char, function(inst)
                if inst:IsA("BasePart") then
                    clearPart(inst)
                end
            end, function(inst)
                return inst and inst:IsA("BasePart")
            end))
        end

        local function cleanupChar(char)
            if not char then
                return
            end
            for _, d in NAmanage.qDesc(char, "Instance") do
                if tracked[d] then
                    clearPart(d)
                end
            end
        end

        local function hookOther(plr)
            if plr == lp then
                return
            end
            if plr.Character then
                seedChar(plr.Character)
            end
            local uid = tostring(plr.UserId)
            NAlib.connect("antifling_charadd_" .. uid, plr.CharacterAdded:Connect(function(char)
                seedChar(char)
            end))
            NAlib.connect("antifling_charrem_" .. uid, plr.CharacterRemoving:Connect(function(char)
                cleanupChar(char)
            end))
        end

        for _, pl in pairs(Players:GetPlayers()) do
            hookOther(pl)
        end

        NAlib.connect("antifling_playeradded", Players.PlayerAdded:Connect(hookOther))
        NAlib.connect("antifling_playerremoving", Players.PlayerRemoving:Connect(function(pl)
            if pl == lp then
                return
            end
            cleanupChar(pl.Character)
        end))

        local lastKey = nil
        local quotaPerStep = 256

        NAlib.connect("antifling_presim", RunService.PreSimulation:Connect(function()
            local t = tracked
            if not t then
                return
            end

            local quota = quotaPerStep

            local k = lastKey
            if k ~= nil and t[k] == nil then
                k = nil
            end

            while quota > 0 do
                k = next(t, k)
                if not k then
                    lastKey = nil
                    break
                end

            local p = k

            if typeof(p) == "Instance" and p:IsA("BasePart") and p.Parent then
                if NAlib.isProperty(p, "CanCollide") ~= false then
                    NAlib.setProperty(p, "CanCollide", false)
                end
                lastKey = p
            else
                clearPart(p)
                lastKey = nil
            end

            quota = quota - 1
        end
    end))

    DebugNotif("Antifling Enabled")
end
}

Modules.AntiKnockback = {
Toggle = function()
    NAlib.disconnect("antiknockback_char_add")
    NAlib.disconnect("antiknockback_char_desc")
    NAlib.disconnect("antiknockback_char_rem")
    NAlib.disconnect("antiknockback_hum_ps")
    NAlib.disconnect("antiknockback_root_cf")
    NAlib.disconnect("antiknockback_root_pos")
    NAmanage.antiKBClearState(NAStuff._antiKnockbackState)

    local state = {
        forces = {};
        objConns = {};
        deferQ = {};
        char = nil;
        root = nil;
        rootSyncPend = nil;
    }
    NAStuff._antiKnockback = true
    NAStuff._antiKnockbackState = state

    NAmanage.AntiKnockBack(getChar(), state)
    NAlib.connect("antiknockback_char_add", Players.LocalPlayer.CharacterAdded:Connect(function(char)
        if state ~= NAStuff._antiKnockbackState then
            return
        end
        NAmanage.AntiKnockBack(char, state)
    end))

    DebugNotif("AntiKnockback enabled. This may break fly.", 3)
end,
Stop = function()
    NAStuff._antiKnockback = false
    NAlib.disconnect("antiknockback_char_add")
    NAlib.disconnect("antiknockback_char_desc")
    NAlib.disconnect("antiknockback_char_rem")
    NAlib.disconnect("antiknockback_hum_ps")
    NAlib.disconnect("antiknockback_root_cf")
    NAlib.disconnect("antiknockback_root_pos")
end
}


Modules.AntiVoid = {
Toggle = function()
    NAlib.disconnect("antivoid")

    NAlib.connect("antivoid", RunService.RenderStepped:Connect(function()
        local character = getChar()
        local root = character and getRoot(character)
        if root and root.Position.Y <= -25 then
            root.Velocity = Vector3.new(root.Velocity.X, root.Velocity.Y + 250, root.Velocity.Z)
        end
    end))

    DebugNotif("AntiVoid Enabled", 3)
end,
Stop = function()
    NAlib.disconnect("antivoid")
    DebugNotif("AntiVoid Disabled", 3)
end
}

Modules.NPCESP = {
    _objects = {},
    _addConn = nil,
    _remConn = nil,
    _addNPC = function(model)
        if Modules.NPCESP._objects[model] then return end
        if Players:GetPlayerFromCharacter(model) then return end
        local hum = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end

        local bb = Instance.new("BillboardGui")
        bb.Name = "NPCESP_" .. randomString(6)
        bb.Size = UDim2.new(0, 150, 0, 60)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Parent = hrp

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0, 22)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = "[NPC] " .. model.Name
        nameLabel.TextColor3 = Color3.fromRGB(255, 140, 0)
        nameLabel.TextSize = 12
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextStrokeTransparency = 0
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Parent = bb

        local hpLabel = Instance.new("TextLabel")
        hpLabel.Size = UDim2.new(1, 0, 0, 18)
        hpLabel.Position = UDim2.new(0, 0, 0, 22)
        hpLabel.BackgroundTransparency = 1
        hpLabel.Text = "HP: 100/100"
        hpLabel.TextColor3 = Color3.fromRGB(80, 255, 80)
        hpLabel.TextSize = 11
        hpLabel.Font = Enum.Font.Gotham
        hpLabel.TextStrokeTransparency = 0
        hpLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        hpLabel.Parent = bb

        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 0, 16)
        distLabel.Position = UDim2.new(0, 0, 0, 42)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = Color3.fromRGB(220, 180, 100)
        distLabel.TextSize = 10
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextStrokeTransparency = 0
        distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        distLabel.Parent = bb

        local conn = RunService.RenderStepped:Connect(function()
            if not bb or not bb.Parent then return end
            local myHrp = getRoot(LocalPlayer.Character)
            if myHrp and hrp and hrp.Parent then
                distLabel.Text = math.floor((myHrp.Position - hrp.Position).Magnitude) .. "m"
            end
            if hum and hum.Parent then
                local hp = math.floor(hum.Health)
                local maxHp = math.max(math.floor(hum.MaxHealth), 1)
                hpLabel.Text = "HP: " .. hp .. "/" .. maxHp
                local ratio = hum.Health / maxHp
                hpLabel.TextColor3 = Color3.fromRGB(
                    math.floor(255 * (1 - ratio)),
                    math.floor(255 * ratio), 0)
            end
        end)

        Modules.NPCESP._objects[model] = {bb = bb, conn = conn}
    end,
    Clear = function()
        for _, data in pairs(Modules.NPCESP._objects) do
            if data.bb then pcall(function() data.bb:Destroy() end) end
            if data.conn then data.conn:Disconnect() end
        end
        Modules.NPCESP._objects = {}
    end,
    Toggle = function(enabled)
        if Modules.NPCESP._addConn then Modules.NPCESP._addConn:Disconnect(); Modules.NPCESP._addConn = nil end
        if Modules.NPCESP._remConn then Modules.NPCESP._remConn:Disconnect(); Modules.NPCESP._remConn = nil end
        Modules.NPCESP.Clear()

        if not enabled then
            notify("NPC ESP desactivado", "info")
            return
        end

        for _, model in ipairs(Workspace:GetDescendants()) do
            if model:IsA("Model") then
                Modules.NPCESP._addNPC(model)
            end
        end

        Modules.NPCESP._addConn = Workspace.DescendantAdded:Connect(function(inst)
            if inst:IsA("Humanoid") and inst.Parent and inst.Parent:IsA("Model") then
                task.wait(0.1)
                Modules.NPCESP._addNPC(inst.Parent)
            end
        end)

        Modules.NPCESP._remConn = Workspace.DescendantRemoving:Connect(function(inst)
            local data = Modules.NPCESP._objects[inst]
            if data then
                if data.bb then pcall(function() data.bb:Destroy() end) end
                if data.conn then data.conn:Disconnect() end
                Modules.NPCESP._objects[inst] = nil
            end
        end)

        notify("NPC ESP activado — Nombre/HP/Distancia", "success")
    end
}

Modules.XRay = {
Toggle = function(enabled)
    if enabled == NAStuff.xrayEnabled then return end
    NAStuff.xrayEnabled = enabled

    if NAStuff.xrayConnection then NAStuff.xrayConnection:Disconnect(); NAStuff.xrayConnection = nil end
    if NAStuff.xrayLoopConnection then NAStuff.xrayLoopConnection:Disconnect(); NAStuff.xrayLoopConnection = nil end

    if not enabled then
        for part, orig in pairs(NAStuff.xrayOriginalTrans) do
            if part and part.Parent then
                part.LocalTransparencyModifier = orig
            end
        end
        NAStuff.xrayOriginalTrans = {}
        notify("XRay desactivado", "info")
        return
    end

    local function isCharPart(part)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and part:IsDescendantOf(plr.Character) then return true end
        end
        return false
    end

    local function applyXRay(part)
        if not part:IsA("BasePart") then return end
        if isCharPart(part) then return end
        if NAStuff.xrayOriginalTrans[part] == nil then
            NAStuff.xrayOriginalTrans[part] = part.LocalTransparencyModifier
        end
        part.LocalTransparencyModifier = 1
    end

    for _, part in ipairs(Workspace:GetDescendants()) do
        applyXRay(part)
    end

    NAStuff.xrayConnection = Workspace.DescendantAdded:Connect(function(part)
        if not NAStuff.xrayEnabled then return end
        task.wait()
        applyXRay(part)
    end)

    -- Re-apply loop cada 0.5s (mucho más eficiente que Heartbeat)
    task.spawn(function()
        while NAStuff.xrayEnabled do
            task.wait(0.5)
            for part in pairs(NAStuff.xrayOriginalTrans) do
                if part and part.Parent then
                    if part.LocalTransparencyModifier ~= 1 then
                        part.LocalTransparencyModifier = 1
                    end
                else
                    NAStuff.xrayOriginalTrans[part] = nil
                end
            end
        end
    end)

    notify("XRay activado — paredes full transparentes", "success")
end
}

Modules.FullBright = {
Toggle = function()
    NAStuff.fullBrightEnabled = not NAStuff.fullBrightEnabled

    for _, conn in ipairs(NAStuff.fullBrightConnections) do
        if conn then conn:Disconnect() end
    end
    NAStuff.fullBrightConnections = {}

    if not NAStuff.fullBrightEnabled then
        pcall(function() if NAStuff.fullBrightOriginal.Brightness ~= nil then Lighting.Brightness = NAStuff.fullBrightOriginal.Brightness end end)
        pcall(function() if NAStuff.fullBrightOriginal.ClockTime ~= nil then Lighting.ClockTime = NAStuff.fullBrightOriginal.ClockTime end end)
        pcall(function() if NAStuff.fullBrightOriginal.FogEnd ~= nil then Lighting.FogEnd = NAStuff.fullBrightOriginal.FogEnd end end)
        pcall(function() if NAStuff.fullBrightOriginal.GlobalShadows ~= nil then Lighting.GlobalShadows = NAStuff.fullBrightOriginal.GlobalShadows end end)
        pcall(function() if NAStuff.fullBrightOriginal.Ambient ~= nil then Lighting.Ambient = NAStuff.fullBrightOriginal.Ambient end end)

        notify("FullBright desactivado", "info")
        return
    end

    pcall(function() NAStuff.fullBrightOriginal.Brightness = Lighting.Brightness end)
    pcall(function() NAStuff.fullBrightOriginal.ClockTime = Lighting.ClockTime end)
    pcall(function() NAStuff.fullBrightOriginal.FogEnd = Lighting.FogEnd end)
    pcall(function() NAStuff.fullBrightOriginal.GlobalShadows = Lighting.GlobalShadows end)
    pcall(function() NAStuff.fullBrightOriginal.Ambient = Lighting.Ambient end)

    local targetValues = {
        Brightness = 2,
        ClockTime = 14,
        FogEnd = 100000,
        GlobalShadows = false,
        Ambient = Color3.fromRGB(128, 128, 128)
    }

    local function maintainValues()
        for prop, value in pairs(targetValues) do
            pcall(function()
                if Lighting[prop] ~= value then
                    Lighting[prop] = value
                end
            end)
        end
    end

    maintainValues()

    table.insert(NAStuff.fullBrightConnections, RunService.RenderStepped:Connect(maintainValues))

    for prop, _ in pairs(targetValues) do
        local conn = Lighting:GetPropertyChangedSignal(prop):Connect(function()
            if NAStuff.fullBrightEnabled then
                maintainValues()
            end
        end)
        table.insert(NAStuff.fullBrightConnections, conn)
    end

    notify("FullBright activado", "success")
end
}


Modules.Ping = {
Toggle = function()
    local T = NAstatsUI.Theme
    NAstatsUI.createStatCommand({
        key = "Ping",
        title = "Ping",
        subtitle = "Network latency",
        position = UDim2.new(0.5, 0, 0.22, 0),
        updateFn = function()
            local rawPing = tonumber(NAmanage.GetDataPingMs and NAmanage.GetDataPingMs()) or 0
            return tostring(rawPing).." ms", rawPing
        end,
        colorFn = function(ping)
            if ping <= 50 then
                return T.Colors.Good
            end
            if ping <= 100 then
                return T.Colors.Warn
            end
            return T.Colors.Bad
        end,
    })
    notify("Ping Display Activado", "success")
end
}

Modules.FPS = {
Toggle = function()
    local T = NAstatsUI.Theme
    NAstatsUI.createStatCommand({
        key = "FPS",
        title = "FPS",
        subtitle = "Frames per second",
        position = UDim2.new(0.5, 0, 0.36, 0),
        updateFn = function()
            local fps = NAmanage.getRealFPS()
            return tostring(fps), fps
        end,
        colorFn = function(fps)
            if fps >= 55 then
                return T.Colors.Good
            end
            if fps >= 30 then
                return T.Colors.Warn
            end
            return T.Colors.Bad
        end,
    })
    notify("FPS Display Activado", "success")
end
}


Modules.FakeLag = {
Toggle = function(interval, jitter, duration)
    local FakeLagCfg = { interval = 0.05, jitter = 0.02, duration = nil }

    if type(interval) == "number" then FakeLagCfg.interval = math.max(0, interval) end
    if type(jitter) == "number" then FakeLagCfg.jitter = math.max(0, jitter) end
    if type(duration) == "number" then FakeLagCfg.duration = (duration > 0) and duration or nil end
    if State.FakeLag then return end
    State.FakeLag = true
    NAlib.disconnect("FakeLag")

    local function nextInterval()
        local b = tonumber(FakeLagCfg.interval) or 0.05
        local j = tonumber(FakeLagCfg.jitter) or 0
        if j <= 0 then return math.max(0, b) end
        return math.max(0, b + Random.new():NextNumber(-j, j))
    end

    local startTs = time()
    local state = false
    local nextFlipAt = time()

    NAlib.connect("FakeLag", RunService.Heartbeat:Connect(function()
        if not State.FakeLag then
            NAlib.disconnect("FakeLag")
            local r = getRoot(getChar())
            if r then NAlib.setProperty(r, "Anchored", false) end
            return
        end
        if FakeLagCfg.duration and (time() - startTs) > FakeLagCfg.duration then
            State.FakeLag = false
            NAlib.disconnect("FakeLag")
            local r = getRoot(getChar())
            if r then NAlib.setProperty(r, "Anchored", false) end
            return
        end
        local now = time()
        if now >= nextFlipAt then
            local r = getRoot(getChar())
            if r and r.Parent then
                state = not state
                NAlib.setProperty(r, "Anchored", state)
                nextFlipAt = now + nextInterval()
            else
                State.FakeLag = false
                NAlib.disconnect("FakeLag")
            end
        end
    end))

    notify("FakeLag Activado", "success")
end,
Disable = function()
    State.FakeLag = false
    NAlib.disconnect("FakeLag")
    local r = getRoot(getChar())
    if r then NAlib.setProperty(r, "Anchored", false) end
    notify("FakeLag Desactivado", "info")
end
}

createSection("MOVIMIENTO")

local speedToggle = createToggle("Speed", function(enabled)
Modules.Speed.Toggle(enabled)
end)

local speedSlider = createSlider("Velocidad", 16, 500, 100, function(v)
Modules.Speed.Set(v)
end)

local noclipToggle = createToggle("Noclip", function(enabled)
Modules.Noclip.Toggle(enabled)
end)

local flyToggle = createToggle("Fly (BodyVelocity)", function(enabled)
Modules.Fly.Toggle(enabled)
end)

local flySlider = createSlider("Velocidad Fly", 10, 500, 100, function(v)
Modules.Fly.Set(v)
end)

local cframeFlyToggle = createToggle("CFrameFly (Bypass)", function(enabled)
Modules.CFrameFly.Toggle(enabled)
end)

local cframeFlySlider = createSlider("Velocidad CFrame", 1, 100, 50, function(v)
Modules.CFrameFly.Set(v)
end)

local tflyToggle = createToggle("TFly (Tecla " .. string.upper(flyVariables.tflyToggleKey) .. ")", function(enabled)
Modules.TFly.Toggle(enabled)
end)

local walkflingToggle = createToggle("WalkFling", function(enabled)
if enabled then
    Modules.WalkFling.Toggle(true, 10000)
else
    Modules.WalkFling.Toggle(false)
end
end)

createSection("COMBATE")

local godToggle = createToggle("God Mode", function(enabled)
Modules.God.Toggle(enabled)
end)

local espToggle = createToggle("ESP", function(enabled)
Modules.ESP.Toggle(enabled)
end)

local espTeamToggle = createToggle("ESP Team (verde/rojo)", function(enabled)
    State.ESPTeam = enabled
    if State.ESP then
        Modules.ESP.Clear()
        for _, p in ipairs(Players:GetPlayers()) do
            Modules.ESP.Create(p, enabled)
        end
        State.Connections.ESPPlayerAdded = Players.PlayerAdded:Connect(function(p)
            if State.ESP then Modules.ESP.Create(p, State.ESPTeam) end
        end)
        State.Connections.ESPPlayerRemoving = Players.PlayerRemoving:Connect(function(p)
            local folder = CoreGui:FindFirstChild(p.Name .. "_NXxESP")
            if folder then pcall(function() folder:Destroy() end) end
            local data = State.ESPObjects[p]
            if data then
                if data.conn then data.conn:Disconnect() end
                if data.addedConn then data.addedConn:Disconnect() end
                if data.teamConn then data.teamConn:Disconnect() end
                State.ESPObjects[p] = nil
            end
        end)
    end
end)

local aimbotToggle = createToggle("Aimbot", function(enabled)
Modules.Aimbot.Toggle(enabled)
end)

local auraToggle = createToggle("Aura (Kill)", function(enabled)
if enabled then
    Modules.Aura.Toggle(20)
else
    Modules.Aura.Disable()
end
end)

local npcauraToggle = createToggle("NPC Aura", function(enabled)
Modules.NPCAura.Toggle(enabled, 20)
end)

local npcspeedToggle = createToggle("NPC Speed", function(enabled)
Modules.NPCSpeed.Toggle(enabled, 50)
end)

createTextBox("Reach Size (15 default)", function(text)
Modules.Reach.Execute(tonumber(text) or 15)
end)

createSection("PROTECCIONES")

createButton("AntiKick (activar)", function()
    Modules.AntiKick.Toggle("fake")
end)

createButton("AntiFling (activar)", function()
    Modules.AntiFling.Toggle()
end)

local antikbToggle = createToggle("AntiKnockback", function(enabled)
    if enabled then
        Modules.AntiKnockback.Toggle()
    else
        Modules.AntiKnockback.Stop()
    end
end)

local antivoidToggle = createToggle("AntiVoid", function(enabled)
    if enabled then
        Modules.AntiVoid.Toggle()
    else
        Modules.AntiVoid.Stop()
    end
end)

local fakelagToggle = createToggle("FakeLag", function(enabled)
if enabled then
    Modules.FakeLag.Toggle(0.05, 0.02, nil)
else
    Modules.FakeLag.Disable()
end
end)

createSection("VISUALES")

local xrayToggle = createToggle("XRay", function(enabled)
Modules.XRay.Toggle(enabled)
end)

local fullbrightToggle = createToggle("FullBright", function(enabled)
Modules.FullBright.Toggle()
end)

local npcespToggle = createToggle("NPC ESP", function(enabled)
if enabled then
    Modules.NPCESP.Toggle()
end
end)

createSection("TELETRANSPORTE")

local tpToolToggle = createToggle("TP Tool", function(enabled)
Modules.TPTool.Toggle(enabled)
end)

createTextBox("Nombre jugador (Goto)", function(text)
Modules.Goto.Teleport(text)
end)

createTextBox("Nombre jugador (Bring)", function(text)
Modules.Bring.Bring(text)
end)

createTextBox("Fling Player (Nombre)", function(text)
Modules.Fling.Execute(text)
end)

createSection("WAYPOINTS")

do
    local WP_NONE = "(ninguno)"
    local _wpNewName  = ""
    local _wpSelected = ""
    local _wpDropRaw  = nil
    local _wpPara     = nil

    local function _wpDropOptions()
        local names = Modules.Waypoints.List()
        return #names > 0 and names or {WP_NONE}
    end

    local function _wpUpdatePara(name)
        if not _wpPara then return end
        local cf = (name ~= "" and name ~= WP_NONE) and State.Waypoints[name] or nil
        pcall(function()
            if cf then
                _wpPara:Set({
                    Title   = name,
                    Content = "X: " .. math.floor(cf.X) .. "  Y: " .. math.floor(cf.Y) .. "  Z: " .. math.floor(cf.Z),
                })
            else
                _wpPara:Set({ Title = "Selecciona un waypoint", Content = "—" })
            end
        end)
    end

    local function _wpRefreshDrop()
        if _wpDropRaw then
            pcall(function() _wpDropRaw:Refresh(_wpDropOptions(), true) end)
        end
    end

    -- Paragraph: muestra coords del waypoint seleccionado
    pcall(function()
        _wpPara = _currentTab:CreateParagraph({
            Title   = "Selecciona un waypoint",
            Content = "—",
        })
    end)

    -- Dropdown: elige entre waypoints guardados
    pcall(function()
        _wpDropRaw = _currentTab:CreateDropdown({
            Name            = "Waypoint guardado",
            Options         = _wpDropOptions(),
            CurrentOption   = {WP_NONE},
            MultipleOptions = false,
            Callback = function(selected)
                local name = type(selected) == "table" and selected[1] or tostring(selected)
                if name == WP_NONE then name = "" end
                _wpSelected = name
                _wpUpdatePara(name)
            end,
        })
    end)

    -- Input: nombre para guardar un waypoint nuevo
    createTextBox("Nuevo waypoint (escribe nombre)", function(text)
        text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text ~= "" then _wpNewName = text end
    end)

    createButton("Guardar posicion actual", function()
        if _wpNewName == "" then
            notify("Escribe un nombre en el campo de texto", "error")
            return
        end
        Modules.Waypoints.Add(_wpNewName)
        _wpRefreshDrop()
        _wpSelected = _wpNewName
        _wpUpdatePara(_wpNewName)
    end)

    createButton("Teletransportar al seleccionado", function()
        if _wpSelected == "" then
            notify("Selecciona un waypoint del menu desplegable", "error")
            return
        end
        Modules.Waypoints.Goto(_wpSelected)
    end)

    createButton("Eliminar seleccionado", function()
        if _wpSelected == "" then
            notify("Selecciona un waypoint del menu desplegable", "error")
            return
        end
        Modules.Waypoints.Delete(_wpSelected)
        _wpSelected = ""
        _wpRefreshDrop()
        _wpUpdatePara("")
    end)
end

createSection("ESPECTAR")

local viewToggle = createToggle("View Players", function(enabled)
Modules.View.Toggle(enabled)
end)

createSection("EXTRAS")

local infJumpToggle = createToggle("Infinite Jump", function(enabled)
Modules.InfiniteJump.Toggle(enabled)
end)

local antiAFKToggle = createToggle("Anti-AFK", function(enabled)
Modules.AntiAFK.Toggle(enabled)
end)

local spinToggle = createToggle("Spin", function(enabled)
Modules.Spin.Toggle(enabled)
end)

local flyCarToggle = createToggle("FlyCar", function(enabled)
Modules.FlyCar.Toggle(enabled)
end)

local speedCarToggle = createToggle("SpeedCar v2", function(enabled)
Modules.SpeedCar.Toggle(enabled)
end)

createSlider("Velocidad SpeedCar", 50, 1000, 300, function(v)
    Modules.SpeedCar.SetSpeed(v)
end)

local jumpSpoofToggle = createToggle("JumpPower Spoof", function(enabled)
Modules.JumpPowerSpoof.Toggle(enabled)
end)

local jumpSpoofSlider = createSlider("JumpPower", 50, 500, 150, function(v)
Modules.JumpPowerSpoof.Set(v)
end)

createSection("TOOLS")

createButton("BTools (4 herramientas)", function()
    Modules.BTools.Give()
end)

createButton("SimpleSpy", function()
    notify("Cargando SimpleSpy...", "info")
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ltseverydayyou/uuuuuuu/refs/heads/main/SimpleSpyRework.luau"))()
    end)
end)

createButton("Cobalt", function()
    notify("Cargando Cobalt...", "info")
    pcall(function()
        loadstring(game:HttpGet("https://github.com/notpoiu/cobalt/releases/latest/download/Cobalt.luau"))()
    end)
end)

createButton("Server Spy", function()
    notify("Cargando Server Spy...", "info")
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ltseverydayyou/uuuuuuu/refs/heads/main/Server%20Spy.lua"))()
    end)
end)

do
    local _inspectName = ""
    createTextBox("Jugador para Inspect/Examine", function(text)
        _inspectName = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    end)
    createButton("Inspect / Examine", function()
        Modules.Inspect.Run(_inspectName)
    end)
end

createButton("Turtle Spy", function()
    notify("Cargando Turtle Spy...", "info")
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ltseverydayyou/uuuuuuu/main/Turtle%20Spy.lua"))()
    end)
end)

createButton("GrabTools", function()
    Modules.GrabTools.Grab()
end)

do
    local _grabLooping = false
    local _grabLoopToggle
    _grabLoopToggle = createToggle("LoopGrabTools", function(enabled)
        _grabLooping = enabled
        if enabled then
            Modules.GrabTools.StartLoop()
        else
            Modules.GrabTools.StopLoop()
        end
    end)
end

do
    local _copyName = ""
    createTextBox("Jugador para CopyTools", function(text)
        _copyName = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    end)
    createButton("CopyTools", function()
        Modules.CopyTools.Run(_copyName)
    end)
end

createButton("SaveTools", function()
    Modules.ToolStorage.Save()
end)

createButton("LoadTools", function()
    Modules.ToolStorage.Load()
end)

createButton("VoidNPCs", function()
    Modules.VoidNPCs.Run()
end)

do
    local _tvName = ""
    createTextBox("Jugador para ToolView", function(text)
        _tvName = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    end)
    createButton("ToolView (encima cabeza)", function()
        if _tvName ~= "" then
            Modules.ToolView.Show(_tvName)
        else
            Modules.ToolView.ShowAll()
        end
    end)
    createButton("ToolView Ocultar", function()
        Modules.ToolView.HideAll()
    end)
end

createButton("ToolView2 (panel todos)", function()
    Modules.ToolView2.Open()
end)

createSection("SERVIDOR")

createButton("Server Hop", function()
Modules.Server.Hop()
end)

createButton("Rejoin", function()
Modules.Server.Rejoin()
end)

createButton("Adonis Bypass", function()
Modules.AdonisBypass.Toggle()
end)

createSection("INFINITY YIELD")

local orbitToggleRef = nil
local orbitTargetSet = false

local orbitToggle = createToggle("Orbit", function(enabled)
if enabled then
    if not State.OrbitTarget then
        notify("Usa el textbox para seleccionar jugador primero", "error")
        orbitToggleRef.Set(false)
        return
    end
    Modules.Orbit.Toggle(true, State.OrbitTarget, 1, 5)
else
    Modules.Orbit.Toggle(false)
    State.OrbitTarget = nil
    orbitTargetSet = false
end
end)

orbitToggleRef = orbitToggle

createTextBox("Jugador para Orbit", function(text)
local target = nil
for _, p in pairs(Players:GetPlayers()) do
    if p.Name:lower():find(text:lower()) then target = p break end
end
if target then
    State.OrbitTarget = target
    orbitTargetSet = true
    notify("Target seleccionado: " .. target.Name .. ". Activa Orbit ahora.", "success")
else
    notify("Jugador no encontrado", "error")
end
end)

local hitboxToggle = createToggle("Hitbox", function(enabled)
Modules.Hitbox.Toggle(enabled, 5)
end)

local hitboxSlider = createSlider("Tamaño Hitbox", 1, 20, 5, function(v)
Modules.Hitbox.Set(v)
end)

local chamsToggle = createToggle("Chams", function(enabled)
Modules.Chams.Toggle(enabled)
end)

createButton("Dex Explorer", function()
Modules.Dex.Toggle()
end)

createButton("AntiLag", function()
Modules.AntiLag.Toggle()
end)

createButton("Ping Display", function()
    Modules.Ping.Toggle()
end)

createButton("FPS Display", function()
    Modules.FPS.Toggle()
end)

createTextBox("Jugador para Scare", function(text)
Modules.Scare.Toggle(text)
end)

createButton("Reset", function()
Modules.Reset.Toggle()
end)

createButton("Respawn", function()
Modules.Respawn.Toggle()
end)

local invisibleToggle = createToggle("Invisible", function(enabled)
Modules.Invisible.Toggle(enabled)
end)

local noSitToggle = createToggle("NoSit", function(enabled)
Modules.NoSit.Toggle(enabled)
end)

createSection("CREDITOS")

pcall(function()
    _currentTab:CreateParagraph({
        Title = "NXx Hub v3.0",
        Content = "Desarrollado por ValkorX\ngithub.com/ValkorX/Nxx-Hub\n\nUltima actualizacion: 2026-06-17\n\nFramework UI: Rayfield (sirius-menu)\nInspiracion: Infinite Yield, Nameless Admin\n\nUso bajo tu propia responsabilidad.",
    })
end)

if not isMobile then
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        toggleUI()
    end
end)
end

LocalPlayer.CharacterAdded:Connect(function(char)
task.wait(0.3)

if State.Speed then Modules.Speed.Toggle(true) end
if State.God then Modules.God.Toggle(true) end

if State.Fly then
    State.Fly = false
    flyToggle.Set(false)
end
if State.CFrameFly then
    State.CFrameFly = false
    cframeFlyToggle.Set(false)
end

if State.TPTool then
    Modules.TPTool.Toggle(true)
end

if State.NoSit then
    local hum = getHumanoid(char)
    if hum then
        hum.Seated:Connect(function()
            if State.NoSit then
                hum.Sit = false
                hum.PlatformStand = false
            end
        end)
    end
end
end)

task.delay(0.5, function()
notify("NXx Hub v3.0 cargado" .. (isMobile and " (Mobile)" or ""), "success")
end)

getgenv().NXxHub = {
Speed = Modules.Speed,
Noclip = Modules.Noclip,
Fly = Modules.Fly,
CFrameFly = Modules.CFrameFly,
God = Modules.God,
ESP = Modules.ESP,
Aimbot = Modules.Aimbot,
TPTool = Modules.TPTool,
Goto = Modules.Goto,
Bring = Modules.Bring,
View = Modules.View,
InfiniteJump = Modules.InfiniteJump,
AntiAFK = Modules.AntiAFK,
Spin = Modules.Spin,
FlyCar = Modules.FlyCar,
SpeedCar = Modules.SpeedCar,
JumpPowerSpoof = Modules.JumpPowerSpoof,
Server = Modules.Server,
Orbit = Modules.Orbit,
Hitbox = Modules.Hitbox,
Chams = Modules.Chams,
Dex = Modules.Dex,
AntiLag = Modules.AntiLag,
Waypoints = Modules.Waypoints,
Scare = Modules.Scare,
Reset = Modules.Reset,
Respawn = Modules.Respawn,
Invisible = Modules.Invisible,
NoSit = Modules.NoSit,
Notify = notify,
State = State,
Open = openUI,
Close = closeUI,
Toggle = toggleUI,
IsMobile = isMobile,
AdonisBypass = Modules.AdonisBypass,
TFly = Modules.TFly,
Fling = Modules.Fling,
Aura = Modules.Aura,
WalkFling = Modules.WalkFling,
NPCAura = Modules.NPCAura,
NPCSpeed = Modules.NPCSpeed,
Reach = Modules.Reach,
AntiKick = Modules.AntiKick,
AntiFling = Modules.AntiFling,
AntiKnockback = Modules.AntiKnockback,
AntiVoid = Modules.AntiVoid,
NPCESP = Modules.NPCESP,
XRay = Modules.XRay,
FullBright = Modules.FullBright,
Ping = Modules.Ping,
FPS = Modules.FPS,
FakeLag = Modules.FakeLag,
BTools = Modules.BTools,
Inspect = Modules.Inspect,
GrabTools = Modules.GrabTools,
CopyTools = Modules.CopyTools,
ToolStorage = Modules.ToolStorage,
VoidNPCs = Modules.VoidNPCs,
ToolView = Modules.ToolView,
ToolView2 = Modules.ToolView2
}

return NXxHub
