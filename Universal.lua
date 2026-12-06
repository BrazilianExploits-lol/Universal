--[[
    BRAZILIAN EXPLOITS - UNIVERSAL HUB
    Author: NILLGHOST300 | Group: 398829152
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local GroupService = game:GetService("GroupService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local GROUP_ID = 398829152

local function LoadWindUI()
	local urls = {
		"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
		"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
	}
	for _, u in ipairs(urls) do
		local ok, raw = pcall(game.HttpGet, game, u)
		if ok and type(raw) == "string" and #raw > 100 then
			local fn = loadstring(raw)
			if type(fn) == "function" then
				local ui = fn()
				if type(ui) == "table" and ui.CreateWindow then return ui end
			end
		end
	end
end

local WindUI = LoadWindUI()
if not WindUI then return end

local function Notify(title, content)
	pcall(function()
		WindUI:Notify({ Title = tostring(title), Content = tostring(content), Duration = 3 })
	end)
end

local function InGroup()
	local ok, res = pcall(function() return LocalPlayer:IsInGroup(GROUP_ID) end)
	return ok and res == true
end

local S = {
	Speed = false, WalkSpeed = 32, Jump = false, JumpPower = 75, InfJump = false, BHop = false, Spin = false, SpinSpeed = 25,
	Fly = false, FlySpeed = 65, TPWalk = false, TPWalkSpeed = 45, Noclip = false, ClickTP = false, AntiVoid = false,
	Aimbot = false, AimSmooth = 0.22, AimFOV = 140, ShowFOV = true, AimPart = "Head", TeamCheck = true, WallCheck = false,
	Trigger = false, Hitbox = false, HitboxSize = 10, AutoClick = false,
	ESP = false, ESPColor = Color3.fromRGB(255, 45, 85), SavedColor = Color3.fromRGB(255, 45, 85),
	RainbowESP = false, RainbowSpeed = 0.75, RainbowSpread = 0.14,
	ESPBox = false, ESPSkel = false, ESPHPBar = true,
	ESPName = true, ESPDist = true, ESPHPText = true, ESPTracers = false, ESPTeam = false, ESPTools = false,
	FOVOn = false, FOV = 95, Fullbright = false, NoFog = false,
	WP1 = nil, WP2 = nil, Target = nil, Spectate = false, Orbit = false, Fling = false,
	AFK = true, AntiFling = false, AutoPrompt = false
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "BE_Overlay"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
pcall(function() Gui.Parent = game:GetService("CoreGui") end)
if not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local FOVCircle = Instance.new("Frame")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = false
FOVCircle.Parent = Gui
local FOVStroke = Instance.new("UIStroke")
FOVStroke.Color = S.ESPColor
FOVStroke.Thickness = 1.6
FOVStroke.Parent = FOVCircle
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)

local PoolFolder = Instance.new("Folder", Gui)
local ESPFolder = Instance.new("Folder", Gui)

local Lines, LIdx = {}, 0
local Boxes, BIdx = {}, 0
local Bars, HIdx = {}, 0

local function ResetPools()
	for i = 1, LIdx do Lines[i].Visible = false end
	for i = 1, BIdx do Boxes[i].F.Visible = false end
	for i = 1, HIdx do Bars[i].BG.Visible = false end
	LIdx, BIdx, HIdx = 0, 0, 0
end

local function Line2D(a, b, col, th)
	local d = b - a
	if d.Magnitude < 1 then return end
	LIdx += 1
	local f = Lines[LIdx]
	if not f then
		f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Parent = PoolFolder
		Lines[LIdx] = f
	end
	f.BackgroundColor3 = col
	f.Size = UDim2.fromOffset(d.Magnitude, th or 1.5)
	f.Position = UDim2.fromOffset((a.X + b.X) * 0.5, (a.Y + b.Y) * 0.5)
	f.Rotation = math.deg(math.atan2(d.Y, d.X))
	f.Visible = true
end

local function Box2D(x, y, w, h, col)
	BIdx += 1
	local it = Boxes[BIdx]
	if not it then
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Parent = PoolFolder
		local st = Instance.new("UIStroke")
		st.Thickness = 1.5
		st.Parent = f
		it = { F = f, S = st }
		Boxes[BIdx] = it
	end
	it.F.Position = UDim2.fromOffset(x, y)
	it.F.Size = UDim2.fromOffset(w, h)
	it.S.Color = col
	it.F.Visible = true
end

local function HPBar2D(x, y, h, ratio)
	HIdx += 1
	local it = Bars[HIdx]
	if not it then
		local bg = Instance.new("Frame")
		bg.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		bg.BorderSizePixel = 0
		bg.Parent = PoolFolder
		local fl = Instance.new("Frame")
		fl.BorderSizePixel = 0
		fl.AnchorPoint = Vector2.new(0, 1)
		fl.Position = UDim2.new(0, 0, 1, 0)
		fl.Parent = bg
		it = { BG = bg, FL = fl }
		Bars[HIdx] = it
	end
	local r = math.clamp(ratio, 0, 1)
	it.BG.Position = UDim2.fromOffset(x, y)
	it.BG.Size = UDim2.fromOffset(4, math.max(h, 6))
	it.FL.Size = UDim2.new(1, 0, r, 0)
	it.FL.BackgroundColor3 = Color3.fromHSV(r * 0.33, 1, 1)
	it.BG.Visible = true
end

local function GetRainbowColor(offset)
	local hue = ((os.clock() * (S.RainbowSpeed or 0.75)) + (offset or 0)) % 1
	return Color3.fromHSV(hue, 1, 1)
end

local function GetTargetColor(idx)
	if S.RainbowESP then
		return GetRainbowColor((idx or 0) * (S.RainbowSpread or 0.14))
	end
	return S.ESPColor
end

local function SameTeam(plr, chk)
	return chk and LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team
end

local function RebuildESP()
	ESPFolder:ClearAllChildren()
	if S.ESP then
		local idx = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character and not SameTeam(p, S.ESPTeam) then
				idx += 1
				local col = GetTargetColor(idx)

				local hl = Instance.new("Highlight")
				hl.Adornee = p.Character
				hl.FillColor = col
				hl.OutlineColor = S.RainbowESP and GetRainbowColor(idx * 0.14 + 0.5) or Color3.new(1, 1, 1)
				hl.FillTransparency = 0.55
				hl.Parent = ESPFolder

				local head = p.Character:FindFirstChild("Head")
				if head and (S.ESPName or S.ESPDist or S.ESPHPText) then
					local bb = Instance.new("BillboardGui")
					bb.Adornee = head
					bb.Size = UDim2.fromOffset(170, 42)
					bb.StudsOffset = Vector3.new(0, 2.7, 0)
					bb.AlwaysOnTop = true
					bb.Parent = ESPFolder

					local lbl = Instance.new("TextLabel")
					lbl.Name = "Txt"
					lbl.Size = UDim2.fromScale(1, 1)
					lbl.BackgroundTransparency = 1
					lbl.TextColor3 = col
					lbl.TextStrokeTransparency = 0.15
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 12
					lbl.TextWrapped = true
					lbl.Parent = bb
				end
			end
		end
	end
	if S.ESPTools then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("Tool") and not Players:GetPlayerFromCharacter(obj.Parent) then
				local hl = Instance.new("Highlight")
				hl.Adornee = obj
				hl.FillColor = Color3.fromRGB(0, 255, 130)
				hl.FillTransparency = 0.45
				hl.Parent = ESPFolder
			end
		end
	end
end

local function SetESPColor(col, saveAsDefault)
	S.ESPColor = col
	if saveAsDefault then
		S.SavedColor = col
	end
	FOVStroke.Color = col
	local idx = 0
	for _, it in ipairs(ESPFolder:GetChildren()) do
		if it:IsA("Highlight") and it.FillColor ~= Color3.fromRGB(0, 255, 130) then
			idx += 1
			it.FillColor = S.RainbowESP and GetRainbowColor(idx * (S.RainbowSpread or 0.14)) or col
			it.OutlineColor = S.RainbowESP and GetRainbowColor(idx * (S.RainbowSpread or 0.14) + 0.5) or Color3.new(1, 1, 1)
		elseif it:IsA("BillboardGui") and it:FindFirstChild("Txt") then
			it.Txt.TextColor3 = S.RainbowESP and GetRainbowColor(idx * (S.RainbowSpread or 0.14)) or col
		end
	end
end

local function UpdateRainbowESP()
	if not S.RainbowESP then return end
	local baseCol = GetRainbowColor(0)
	S.ESPColor = baseCol
	FOVStroke.Color = baseCol

	local idx = 0
	for _, it in ipairs(ESPFolder:GetChildren()) do
		if it:IsA("Highlight") and it.FillColor ~= Color3.fromRGB(0, 255, 130) then
			idx += 1
			local off = idx * (S.RainbowSpread or 0.14)
			it.FillColor = GetRainbowColor(off)
			it.OutlineColor = GetRainbowColor(off + 0.5)
		elseif it:IsA("BillboardGui") and it:FindFirstChild("Txt") then
			it.Txt.TextColor3 = GetRainbowColor(idx * (S.RainbowSpread or 0.14))
		end
	end
end

local Bones15 = {
	{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},
	{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},
	{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"}
}
local Bones6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local function DrawSkel(cam, char, col)
	local list = char:FindFirstChild("UpperTorso") and Bones15 or Bones6
	for _, b in ipairs(list) do
		local a, c = char:FindFirstChild(b[1]), char:FindFirstChild(b[2])
		if a and c then
			local sa, oa = cam:WorldToViewportPoint(a.Position)
			local sc, oc = cam:WorldToViewportPoint(c.Position)
			if oa and oc and sa.Z > 0 and sc.Z > 0 then
				Line2D(Vector2.new(sa.X, sa.Y), Vector2.new(sc.X, sc.Y), col, 1.5)
			end
		end
	end
end

local function StepESP()
	ResetPools()
	if not S.ESP then return end
	local cam = Workspace.CurrentCamera
	local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not cam then return end
	local bot = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)

	local idx = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and not SameTeam(p, S.ESPTeam) then
			idx += 1
			local col = GetTargetColor(idx)
			local ch = p.Character
			local hrp, hum, head = ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChildOfClass("Humanoid"), ch:FindFirstChild("Head")
			if hum and hum.Health > 0 and (hrp or head) then
				local root = hrp or head
				local sp, on = cam:WorldToViewportPoint(root.Position)
				if on and sp.Z > 0 then
					local tY = cam:WorldToViewportPoint((head and head.Position + Vector3.new(0, 0.8, 0)) or (root.Position + Vector3.new(0, 3, 0))).Y
					local bY = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0)).Y
					local h = math.max(math.abs(bY - tY), 12)
					local w = h * 0.58
					local x = sp.X - w * 0.5
					if S.ESPBox then Box2D(x, tY, w, h, col) end
					if S.ESPHPBar and hum.MaxHealth > 0 then HPBar2D(x - 7, tY, h, hum.Health / hum.MaxHealth) end
					if S.ESPSkel then DrawSkel(cam, ch, col) end
					if S.ESPTracers then Line2D(bot, Vector2.new(sp.X, bY), col, 1.5) end
				end
			end
		end
	end
	for _, bb in ipairs(ESPFolder:GetChildren()) do
		if bb:IsA("BillboardGui") and bb.Adornee then
			local ch = bb.Adornee.Parent
			local p = ch and Players:GetPlayerFromCharacter(ch)
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local lbl = bb:FindFirstChild("Txt")
			if p and hum and lbl then
				local dStr = (S.ESPDist and myHRP and hrp) and (" [" .. math.floor((myHRP.Position - hrp.Position).Magnitude) .. "m]") or ""
				local hStr = (S.ESPHPText and hum.MaxHealth > 0) and ("\nHP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)) or ""
				lbl.Text = (S.ESPName and p.DisplayName or "") .. dStr .. hStr
			end
		end
	end
end

local function Visible(cam, part, ch)
	if not S.WallCheck then return true end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { LocalPlayer.Character, ch }
	return Workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, rp) == nil
end

local function BestTarget(cam)
	local ctr = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local best, maxD = nil, S.AimFOV
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and not SameTeam(p, S.TeamCheck) then
			local ch = p.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local part = ch and (ch:FindFirstChild(S.AimPart) or ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
			if hum and hum.Health > 0 and part then
				local sp, on = cam:WorldToViewportPoint(part.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - ctr).Magnitude
					if d <= maxD and Visible(cam, part, ch) then
						maxD = d
						best = part
					end
				end
			end
		end
	end
	return best
end

local LastTrig = 0
local function StepCombat()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	FOVCircle.Visible = S.Aimbot and S.ShowFOV
	if FOVCircle.Visible then
		FOVCircle.Size = UDim2.fromOffset(S.AimFOV * 2, S.AimFOV * 2)
		FOVCircle.Position = UDim2.fromOffset(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	end
	if S.Aimbot then
		local t = BestTarget(cam)
		if t then cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, t.Position), math.clamp(S.AimSmooth, 0.03, 1)) end
	end
	if S.Trigger and (tick() - LastTrig) > 0.12 then
		local ray = cam:ViewportPointToRay(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { LocalPlayer.Character }
		local res = Workspace:Raycast(ray.Origin, ray.Direction * 500, rp)
		local pl = res and res.Instance and Players:GetPlayerFromCharacter(res.Instance:FindFirstAncestorOfClass("Model"))
		if pl and pl ~= LocalPlayer and not SameTeam(pl, S.TeamCheck) then
			LastTrig = tick()
			pcall(function()
				if mouse1click then mouse1click() else
					local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
					if tool then tool:Activate() end
				end
			end)
		end
	end
	if S.Hitbox then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and not SameTeam(p, S.TeamCheck) then
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then pcall(function() hrp.Size = Vector3.one * S.HitboxSize hrp.Transparency = 0.7 hrp.Material = Enum.Material.Neon hrp.CanCollide = false end) end
			end
		end
	end
end

LocalPlayer.Idled:Connect(function()
	if S.AFK then pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end
end)

UserInputService.JumpRequest:Connect(function()
	if S.InfJump then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

local Mouse = LocalPlayer:GetMouse()
Mouse.Button1Down:Connect(function()
	if S.ClickTP and Mouse.Hit then
		local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
	end
end)

local FlyBV, FlyBG
local function SetFly(v)
	S.Fly = v
	if FlyBV then FlyBV:Destroy() FlyBV = nil end
	if FlyBG then FlyBG:Destroy() FlyBG = nil end
	local ch = LocalPlayer.Character
	local hrp, hum = ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
	if not v or not hrp or not hum then if hum then hum.PlatformStand = false end return end
	hum.PlatformStand = true
	FlyBV = Instance.new("BodyVelocity", hrp)
	FlyBV.MaxForce = Vector3.one * 9e9
	FlyBG = Instance.new("BodyGyro", hrp)
	FlyBG.MaxTorque = Vector3.one * 9e9
	FlyBG.P = 9e4
end

local Ang = 0
RunService.Stepped:Connect(function()
	local ch = LocalPlayer.Character
	if not ch then return end
	if S.Noclip or S.Fling then
		for _, pt in ipairs(ch:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = false end end
	end
	if S.AntiFling then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Character then
				for _, pt in ipairs(p.Character:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = false end end
			end
		end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	local ch = LocalPlayer.Character
	local hum, hrp, cam = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart"), Workspace.CurrentCamera
	if hum then
		if S.Speed then hum.WalkSpeed = S.WalkSpeed end
		if S.Jump then hum.UseJumpPower = true hum.JumpPower = S.JumpPower end
		if S.BHop and hum.MoveDirection.Magnitude > 0 and hum.FloorMaterial ~= Enum.Material.Air then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		if S.TPWalk and hrp and hum.MoveDirection.Magnitude > 0 then hrp.CFrame += hum.MoveDirection.Unit * S.TPWalkSpeed * dt end
	end
	if S.Spin and hrp then hrp.CFrame *= CFrame.Angles(0, math.rad(S.SpinSpeed * 12) * dt, 0) end
	if S.AntiVoid and hrp and hrp.Position.Y < -120 then hrp.CFrame = CFrame.new(hrp.Position.X, 60, hrp.Position.Z) hrp.AssemblyLinearVelocity = Vector3.zero end
	if S.Orbit and hrp and S.Target and S.Target.Character then
		local tHRP = S.Target.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then Ang += dt * 4 hrp.CFrame = CFrame.lookAt(tHRP.Position + Vector3.new(math.cos(Ang) * 6, 1.5, math.sin(Ang) * 6), tHRP.Position) end
	end
	if S.Fling and hrp then
		hrp.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		local tHRP = S.Target and S.Target.Character and S.Target.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then hrp.CFrame = tHRP.CFrame end
	end
	if cam and S.FOVOn then cam.FieldOfView = S.FOV end
	if S.Fullbright then Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.GlobalShadows = false end
	if S.NoFog then Lighting.FogEnd = 100000 end
	if S.Fly and FlyBV and FlyBG and hrp and hum and cam then
		local md = hum.MoveDirection
		if md.Magnitude > 0 then
			local cf = cam.CFrame
			local ff = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
			local rf = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
			FlyBV.Velocity = (cf.LookVector * md:Dot(ff) + cf.RightVector * md:Dot(rf)) * S.FlySpeed
		else
			FlyBV.Velocity = Vector3.zero
		end
		FlyBG.CFrame = cam.CFrame
	end
	UpdateRainbowESP()
	StepESP()
	StepCombat()
end)

local Window = WindUI:CreateWindow({ Title = "BRAZILIAN EXPLOITS", Author = "NILLGHOST300", Theme = "Dark", Size = UDim2.fromOffset(540, 460) })
local Loaded = false

local function BuildHub()
	if Loaded then return end
	Loaded = true

	local t1 = Window:Tab({ Title = "Movement", Icon = "zap" })
	t1:Toggle({ Title = "WalkSpeed", Value = false, Callback = function(v) S.Speed = v end })
	t1:Slider({ Title = "Speed", Min = 16, Max = 250, Default = 32, Rounding = 0, Callback = function(v) S.WalkSpeed = v end })
	t1:Toggle({ Title = "JumpPower", Value = false, Callback = function(v) S.Jump = v end })
	t1:Slider({ Title = "Jump", Min = 50, Max = 300, Default = 75, Rounding = 0, Callback = function(v) S.JumpPower = v end })
	t1:Toggle({ Title = "Infinite Jump", Value = false, Callback = function(v) S.InfJump = v end })
	t1:Toggle({ Title = "Bunny Hop", Value = false, Callback = function(v) S.BHop = v end })
	t1:Toggle({ Title = "SpinBot", Value = false, Callback = function(v) S.Spin = v end })

	local t2 = Window:Tab({ Title = "Pro Movement", Icon = "feather" })
	t2:Toggle({ Title = "Fly (Mobile/PC)", Value = false, Callback = SetFly })
	t2:Slider({ Title = "Fly Speed", Min = 20, Max = 250, Default = 65, Rounding = 0, Callback = function(v) S.FlySpeed = v end })
	t2:Toggle({ Title = "TPWalk", Value = false, Callback = function(v) S.TPWalk = v end })
	t2:Toggle({ Title = "Noclip", Value = false, Callback = function(v) S.Noclip = v end })
	t2:Toggle({ Title = "Click TP", Value = false, Callback = function(v) S.ClickTP = v end })
	t2:Toggle({ Title = "Anti-Void", Value = false, Callback = function(v) S.AntiVoid = v end })

	local t3 = Window:Tab({ Title = "Aimbot", Icon = "crosshair" })
	t3:Toggle({ Title = "Aimbot", Value = false, Callback = function(v) S.Aimbot = v end })
	t3:Dropdown({ Title = "Target Part", Values = { "Head", "HumanoidRootPart" }, Callback = function(v) S.AimPart = tostring(v) end })
	t3:Slider({ Title = "Smoothness", Min = 0.05, Max = 1, Default = 0.22, Rounding = 2, Ca
