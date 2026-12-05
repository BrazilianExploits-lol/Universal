--[[
    BRAZILIAN EXPLOITS - ULTIMATE UNIVERSAL HUB (18 TABS / 65+ FEATURES)
    Author: NILLGHOST300
    Group: BRAZILIAN STUDIO 26 (ID: 398829152)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local GroupService = game:GetService("GroupService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local GROUP_ID = 398829152

local function SystemNotify(title, text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = tostring(title),
            Text = tostring(text),
            Duration = 4
        })
    end)
end

local function LoadWindUI()
    local urls = {
        "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/refs/heads/main/dist/main.lua"
    }
    for _, url in ipairs(urls) do
        local okReq, body = pcall(function()
            return game:HttpGet(url)
        end)
        if okReq and type(body) == "string" and #body > 100 then
            local okFn, fn = pcall(loadstring, body)
            if okFn and type(fn) == "function" then
                local okUi, ui = pcall(fn)
                if okUi and type(ui) == "table" and type(ui.CreateWindow) == "function" then
                    return ui
                end
            end
        end
    end
    return nil
end

local WindUI = LoadWindUI()
if not WindUI then
    SystemNotify("Brazilian Exploits", "Failed to load WindUI. Check your connection.")
    return
end

local function Notify(title, content)
    pcall(function()
        WindUI:Notify({
            Title = tostring(title),
            Content = tostring(content),
            Duration = 3
        })
    end)
end

local function IsUserInGroup()
    local ok, res = pcall(function()
        return LocalPlayer:IsInGroup(GROUP_ID)
    end)
    return ok and res == true
end

-- ==========================================
-- GLOBAL STATE (65+ FEATURES)
-- ==========================================
local State = {
    -- Movement
    SpeedEnabled = false,
    WalkSpeed = 32,
    JumpEnabled = false,
    JumpPower = 75,
    HipHeightEnabled = false,
    HipHeight = 2,
    InfiniteJump = false,
    BunnyHop = false,
    SpinBot = false,
    SpinSpeed = 25,
    AutoSprint = false,

    -- Pro Movement
    FlyEnabled = false,
    FlySpeed = 65,
    TPWalk = false,
    TPWalkSpeed = 45,
    Noclip = false,
    ClickTP = false,
    AntiVoid = false,
    SpiderClimb = false,
    AirWalk = false,

    -- Combat & Aimbot
    AimbotEnabled = false,
    AimbotSmooth = 0.22,
    AimbotFOV = 140,
    ShowAimFOV = true,
    AimPart = "Head",
    AimPriority = "FOV",
    AimTeamCheck = true,
    AimWallCheck = false,
    Triggerbot = false,
    HitboxEnabled = false,
    HitboxSize = 10,
    HitboxTransparency = 0.72,
    AutoClick = false,

    -- ESP & Radar
    ESPEnabled = false,
    ESPColor = Color3.fromRGB(255, 45, 85),
    RainbowESP = false,
    ESPBox = false,
    ESPCornerBox = false,
    ESPSkeleton = false,
    ESPHealthBar = true,
    ESPShowName = true,
    ESPShowDist = true,
    ESPShowHPText = true,
    ESPTracers = false,
    ESPTeamCheck = false,
    ESPTools = false,
    Radar2D = false,
    RadarScale = 0.45,
    CenterCrosshair = false,

    -- Camera & World
    FOVEnabled = false,
    FOV = 95,
    Freecam = false,
    FreecamSpeed = 60,
    ShoulderCam = false,
    Fullbright = false,
    NightVision = false,
    RedAlertTint = false,
    NoFog = false,
    TimeLock = false,
    ClockTime = 14,
    GravityEnabled = false,
    GravityValue = 196.2,
    AntiSit = false,

    -- Waypoints
    Waypoint1 = nil,
    Waypoint2 = nil,
    Waypoint3 = nil,
    Waypoint4 = nil,

    -- Players & Troll
    SelectedPlayer = nil,
    Spectating = false,
    OrbitPlayer = false,
    BehindPlayer = false,
    FlingEnabled = false,
    VoidFling = false,

    -- Farm & Auto
    AutoInteract = false,
    AutoClickDetector = false,
    AutoRespawn = false,

    -- Character & Bots
    HoverFloat = false,
    HoverHeight = 4,
    AutoWalkBot = false,
    AutoStrafeBot = false,
    RandomJumpBot = false,

    -- Server & Utils
    AntiAFK = true,
    AntiFling = false
}

-- ==========================================
-- 2D OVERLAY (FOV, CROSSHAIR, BOX, HP BAR, SKELETON, TRACERS, RADAR)
-- ==========================================
local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "BE_UltimateOverlay"
OverlayGui.ResetOnSpawn = false
OverlayGui.IgnoreGuiInset = true
pcall(function() OverlayGui.Parent = game:GetService("CoreGui") end)
if not OverlayGui.Parent then OverlayGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "AimFOVCircle"
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = OverlayGui

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = State.ESPColor
FOVStroke.Thickness = 1.6
FOVStroke.Parent = FOVCircle

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

local CrosshairDot = Instance.new("Frame")
CrosshairDot.Name = "CenterCrosshair"
CrosshairDot.Size = UDim2.fromOffset(6, 6)
CrosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
CrosshairDot.BackgroundColor3 = Color3.fromRGB(0, 255, 130)
CrosshairDot.BorderSizePixel = 0
CrosshairDot.Visible = false
CrosshairDot.Parent = OverlayGui

local CrosshairCorner = Instance.new("UICorner")
CrosshairCorner.CornerRadius = UDim.new(1, 0)
CrosshairCorner.Parent = CrosshairDot

local RadarFrame = Instance.new("Frame")
RadarFrame.Name = "Radar2DFrame"
RadarFrame.Size = UDim2.fromOffset(128, 128)
RadarFrame.Position = UDim2.new(1, -144, 0, 20)
RadarFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
RadarFrame.BackgroundTransparency = 0.25
RadarFrame.Visible = false
RadarFrame.Parent = OverlayGui

local RadarCorner = Instance.new("UICorner")
RadarCorner.CornerRadius = UDim.new(1, 0)
RadarCorner.Parent = RadarFrame

local RadarStroke = Instance.new("UIStroke")
RadarStroke.Color = State.ESPColor
RadarStroke.Thickness = 1.6
RadarStroke.Parent = RadarFrame

local RadarCenterDot = Instance.new("Frame")
RadarCenterDot.Size = UDim2.fromOffset(6, 6)
RadarCenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
RadarCenterDot.Position = UDim2.fromScale(0.5, 0.5)
RadarCenterDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
RadarCenterDot.BorderSizePixel = 0
RadarCenterDot.Parent = RadarFrame

local RadarCenterCorner = Instance.new("UICorner")
RadarCenterCorner.CornerRadius = UDim.new(1, 0)
RadarCenterCorner.Parent = RadarCenterDot

local RadarBlipsFolder = Instance.new("Folder")
RadarBlipsFolder.Name = "RadarBlips"
RadarBlipsFolder.Parent = RadarFrame

local Dynamic2DFolder = Instance.new("Folder")
Dynamic2DFolder.Name = "Dynamic2D"
Dynamic2DFolder.Parent = OverlayGui

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "BE_ESP_Holder"
pcall(function() ESPFolder.Parent = game:GetService("CoreGui") end)
if not ESPFolder.Parent then ESPFolder.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- AirWalk invisible floor part
local AirFloorPart = Instance.new("Part")
AirFloorPart.Name = "BE_AirWalkFloor"
AirFloorPart.Size = Vector3.new(8, 1, 8)
AirFloorPart.Anchored = true
AirFloorPart.Transparency = 1
AirFloorPart.CanCollide = false
AirFloorPart.Parent = Workspace

local LinePool, LineIndex = {}, 0
local function ResetLinePool()
    for i = 1, LineIndex do
        if LinePool[i] then LinePool[i].Visible = false end
    end
    LineIndex = 0
end

local function DrawLine2D(p1, p2, color, thickness)
    local diff = p2 - p1
    local len = diff.Magnitude
    if len < 1 then return end

    LineIndex += 1
    local line = LinePool[LineIndex]
    if not line then
        line = Instance.new("Frame")
        line.BorderSizePixel = 0
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Parent = Dynamic2DFolder
        LinePool[LineIndex] = line
    end

    line.BackgroundColor3 = color
    line.Size = UDim2.fromOffset(len, thickness or 1.6)
    line.Position = UDim2.fromOffset((p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5)
    line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
    line.Visible = true
end

local BoxPool, BoxIndex = {}, 0
local function ResetBoxPool()
    for i = 1, BoxIndex do
        if BoxPool[i] then BoxPool[i].Frame.Visible = false end
    end
    BoxIndex = 0
end

local function DrawBox2D(x, y, w, h, color)
    BoxIndex += 1
    local item = BoxPool[BoxIndex]
    if not item then
        local f = Instance.new("Frame")
        f.BackgroundTransparency = 1
        f.Parent = Dynamic2DFolder
        local st = Instance.new("UIStroke")
        st.Thickness = 1.6
        st.Parent = f
        item = { Frame = f, Stroke = st }
        BoxPool[BoxIndex] = item
    end

    item.Frame.Position = UDim2.fromOffset(x, y)
    item.Frame.Size = UDim2.fromOffset(w, h)
    item.Stroke.Color = color
    item.Frame.Visible = true
end

local HPBarPool, HPBarIndex = {}, 0
local function ResetHPBarPool()
    for i = 1, HPBarIndex do
        if HPBarPool[i] then HPBarPool[i].BG.Visible = false end
    end
    HPBarIndex = 0
end

local function DrawHealthBar2D(x, y, h, hpRatio)
    HPBarIndex += 1
    local item = HPBarPool[HPBarIndex]
    if not item then
        local bg = Instance.new("Frame")
        bg.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        bg.BorderSizePixel = 1
        bg.BorderColor3 = Color3.fromRGB(0, 0, 0)
        bg.Parent = Dynamic2DFolder

        local fill = Instance.new("Frame")
        fill.BorderSizePixel = 0
        fill.AnchorPoint = Vector2.new(0, 1)
        fill.Position = UDim2.new(0, 0, 1, 0)
        fill.Parent = bg

        item = { BG = bg, Fill = fill }
        HPBarPool[HPBarIndex] = item
    end

    local ratio = math.clamp(hpRatio, 0, 1)
    item.BG.Position = UDim2.fromOffset(x, y)
    item.BG.Size = UDim2.fromOffset(4, math.max(h, 6))
    item.Fill.Size = UDim2.new(1, 0, ratio, 0)
    item.Fill.BackgroundColor3 = Color3.fromHSV(ratio * 0.33, 0.95, 1)
    item.BG.Visible = true
end

local BlipPool, BlipIndex = {}, 0
local function ResetBlipPool()
    for i = 1, BlipIndex do
        if BlipPool[i] then BlipPool[i].Visible = false end
    end
    BlipIndex = 0
end

local function DrawRadarBlip(relX, relZ, color)
    BlipIndex += 1
    local blip = BlipPool[BlipIndex]
    if not blip then
        blip = Instance.new("Frame")
        blip.Size = UDim2.fromOffset(6, 6)
        blip.AnchorPoint = Vector2.new(0.5, 0.5)
        blip.BorderSizePixel = 0
        blip.Parent = RadarBlipsFolder
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = blip
        BlipPool[BlipIndex] = blip
    end

    local radius = 56
    local bx = math.clamp(relX * State.RadarScale, -radius, radius)
    local by = math.clamp(relZ * State.RadarScale, -radius, radius)
    blip.BackgroundColor3 = color
    blip.Position = UDim2.new(0.5, bx, 0.5, by)
    blip.Visible = true
end

-- ==========================================
-- ESP & RADAR LOGIC
-- ==========================================
local function ClearESP()
    for _, v in ipairs(ESPFolder:GetChildren()) do
        v:Destroy()
    end
end

local function ShouldIgnoreTeam(plr, teamCheck)
    if not teamCheck then return false end
    if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then
        return true
    end
    return false
end

local function RebuildESPVisuals()
    ClearESP()

    if State.ESPEnabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not ShouldIgnoreTeam(plr, State.ESPTeamCheck) then
                local char = plr.Character
                local head = char:FindFirstChild("Head")

                local hl = Instance.new("Highlight")
                hl.Name = plr.Name .. "_HL"
                hl.Adornee = char
                hl.FillColor = State.ESPColor
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.58
                hl.Parent = ESPFolder

                if head and (State.ESPShowName or State.ESPShowDist or State.ESPShowHPText) then
                    local bb = Instance.new("BillboardGui")
                    bb.Name = plr.Name .. "_Tag"
                    bb.Adornee = head
                    bb.Size = UDim2.new(0, 180, 0, 48)
                    bb.StudsOffset = Vector3.new(0, 2.8, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = ESPFolder

                    local lbl = Instance.new("TextLabel")
                    lbl.Name = "InfoLabel"
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.TextColor3 = State.ESPColor
                    lbl.TextStrokeTransparency = 0.15
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 12
                    lbl.TextWrapped = true
                    lbl.Text = plr.DisplayName
                    lbl.Parent = bb
                end
            end
        end
    end

    if State.ESPTools then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                if handle then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = obj
                    hl.FillColor = Color3.fromRGB(0, 230, 130)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.4
                    hl.Parent = ESPFolder
                end
            end
        end
    end
end

local function ApplyESPColor(newColor)
    State.ESPColor = newColor
    FOVStroke.Color = newColor
    RadarStroke.Color = newColor
    for _, item in ipairs(ESPFolder:GetChildren()) do
        if item:IsA("Highlight") then
            item.FillColor = newColor
        elseif item:IsA("BillboardGui") then
            local lbl = item:FindFirstChild("InfoLabel")
            if lbl then lbl.TextColor3 = newColor end
        end
    end
end

local BonesR15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" }
}

local BonesR6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" }
}

local function DrawSkeletonForCharacter(cam, char, color)
    local isR15 = char:FindFirstChild("UpperTorso") ~= nil
    local boneList = isR15 and BonesR15 or BonesR6

    for _, pair in ipairs(boneList) do
        local pA = char:FindFirstChild(pair[1])
        local pB = char:FindFirstChild(pair[2])
        if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
            local vA, onA = cam:WorldToViewportPoint(pA.Position)
            local vB, onB = cam:WorldToViewportPoint(pB.Position)
            if onA and onB and vA.Z > 0 and vB.Z > 0 then
                DrawLine2D(Vector2.new(vA.X, vA.Y), Vector2.new(vB.X, vB.Y), color, 1.6)
            end
        end
    end
end

local function DrawCornerBox2D(x, y, w, h, color)
    local cw = math.min(w * 0.25, 14)
    local ch = math.min(h * 0.25, 14)
    DrawLine2D(Vector2.new(x, y), Vector2.new(x + cw, y), color, 1.8)
    DrawLine2D(Vector2.new(x, y), Vector2.new(x, y + ch), color, 1.8)
    DrawLine2D(Vector2.new(x + w, y), Vector2.new(x + w - cw, y), color, 1.8)
    DrawLine2D(Vector2.new(x + w, y), Vector2.new(x + w, y + ch), color, 1.8)
    DrawLine2D(Vector2.new(x, y + h), Vector2.new(x + cw, y + h), color, 1.8)
    DrawLine2D(Vector2.new(x, y + h), Vector2.new(x, y + h - ch), color, 1.8)
    DrawLine2D(Vector2.new(x + w, y + h), Vector2.new(x + w - cw, y + h), color, 1.8)
    DrawLine2D(Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - ch), color, 1.8)
end

local function UpdateESPAndRadar()
    ResetLinePool()
    ResetBoxPool()
    ResetHPBarPool()
    ResetBlipPool()

    if State.RainbowESP then
        ApplyESPColor(Color3.fromHSV((tick() * 0.25) % 1, 0.9, 1))
    end

    RadarFrame.Visible = State.Radar2D
    local cam = Workspace.CurrentCamera
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not cam then return end

    CrosshairDot.Visible = State.CenterCrosshair
    if State.CenterCrosshair then
        CrosshairDot.Position = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    end

    local bottomCenter = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and not ShouldIgnoreTeam(plr, State.ESPTeamCheck) then
            local char = plr.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            local head = char:FindFirstChild("Head")

            if hum and hum.Health > 0 and (hrp or head) then
                if State.Radar2D and myHRP and hrp then
                    local offset = hrp.Position - myHRP.Position
                    DrawRadarBlip(offset.X, offset.Z, State.ESPColor)
                end

                if State.ESPEnabled then
                    local distText = ""
                    if State.ESPShowDist and myHRP and hrp then
                        distText = " [" .. math.floor((myHRP.Position - hrp.Position).Magnitude) .. "m]"
                    end

                    local hpText = ""
                    if State.ESPShowHPText and hum.MaxHealth > 0 then
                        hpText = "\nHP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                    end

                    local tag = ESPFolder:FindFirstChild(plr.Name .. "_Tag")
                    local lbl = tag and tag:FindFirstChild("InfoLabel")
                    if lbl then
                        local nomePart = State.ESPShowName and plr.DisplayName or ""
                        lbl.Text = nomePart .. distText .. hpText
                    end

                    local rootPart = hrp or head
                    local rootScreen, onScreen = cam:WorldToViewportPoint(rootPart.Position)

                    if onScreen and rootScreen.Z > 0 then
                        local topWorld = (head and head.Position + Vector3.new(0, 0.8, 0)) or (rootPart.Position + Vector3.new(0, 3, 0))
                        local botWorld = rootPart.Position - Vector3.new(0, 3.2, 0)

                        local topScr = cam:WorldToViewportPoint(topWorld)
                        local botScr = cam:WorldToViewportPoint(botWorld)

                        local boxH = math.max(math.abs(botScr.Y - topScr.Y), 12)
                        local boxW = boxH * 0.58
                        local boxX = rootScreen.X - (boxW * 0.5)
                        local boxY = topScr.Y

                        if State.ESPBox then
                          
