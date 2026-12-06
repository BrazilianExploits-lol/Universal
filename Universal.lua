--[[
    BRAZILIAN EXPLOITS - UNIVERSAL HUB
    Author: NILLGHOST300 | Group: 398829152
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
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

local function InGroup()
	local ok, res = pcall(function() return LocalPlayer:IsInGroup(GROUP_ID) end)
	return ok and res == true
end

local S = {
	Speed = false, WalkSpeed = 32, Jump = false, JumpPower = 75, InfJump = false,
	Fly = false, FlySpeed = 65, Noclip = false, ClickTP = false,
	Aimbot = false, AimSmooth = 0.22, AimFOV = 140, ShowFOV = true, AimPart = "Head", TeamCheck = true,
	Hitbox = false, HitboxSize = 10,
	ESP = false, ESPColor = Color3.fromRGB(255, 45, 85), SavedColor = Color3.fromRGB(255, 45, 85),
	Rainbow = false, RainbowSpeed = 0.9, RainbowSpread = 0.16,
	ESPBox = false, ESPSkel = false, ESPHP = true,
	ESPName = true, ESPDist = true, ESPTracers = false, ESPTeam = false,
	Target = nil, Fling = false, AFK = true
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "BE_HubGUI"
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

local function RainbowAt(off)
	return Color3.fromHSV(((os.clock() * S.RainbowSpeed) + (off or 0)) % 1, 1, 1)
end

local function ColorFor(idx)
	if S.Rainbow then return RainbowAt((idx or 0) * S.RainbowSpread) end
	return S.ESPColor
end

local function SameTeam(plr, chk)
	return chk and LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team
end

local function RebuildESP()
	ESPFolder:ClearAllChildren()
	if not S.ESP then return end
	local idx = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and not SameTeam(p, S.ESPTeam) then
			idx += 1
			local col = ColorFor(idx)
			local hl = Instance.new("Highlight")
			hl.Adornee = p.Character
			hl.FillColor = col
			hl.OutlineColor = S.Rainbow and RainbowAt(idx * S.RainbowSpread + 0.5) or Color3.new(1, 1, 1)
			hl.FillTransparency = 0.5
			hl.Parent = ESPFolder

			local head = p.Character:FindFirstChild("Head")
			if head and (S.ESPName or S.ESPDist) then
				local bb = Instance.new("BillboardGui")
				bb.Adornee = head
				bb.Size = UDim2.fromOffset(170, 32)
				bb.StudsOffset = Vector3.new(0, 2.6, 0)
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
				lbl.Parent = bb
			end
		end
	end
end

local function ApplyESPColor(col, save)
	S.ESPColor = col
	if save then S.SavedColor = col end
	FOVStroke.Color = col
	local idx = 0
	for _, it in ipairs(ESPFolder:GetChildren()) do
		if it:IsA("Highlight") then
			idx += 1
			it.FillColor = S.Rainbow and RainbowAt(idx * S.RainbowSpread) or col
			it.OutlineColor = S.Rainbow and RainbowAt(idx * S.RainbowSpread + 0.5) or Color3.new(1, 1, 1)
		elseif it:IsA("BillboardGui") and it:FindFirstChild("Txt") then
			it.Txt.TextColor3 = S.Rainbow and RainbowAt(idx * S.RainbowSpread) or col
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
	if S.Rainbow then
		S.ESPColor = RainbowAt(0)
		FOVStroke.Color = S.ESPColor
	end

	local cam = Workspace.CurrentCamera
	local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not cam then return end
	local bot = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)

	local idx = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and not SameTeam(p, S.ESPTeam) then
			idx += 1
			local col = ColorFor(idx)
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
					if S.ESPHP and hum.MaxHealth > 0 then HPBar2D(x - 7, tY, h, hum.Health / hum.MaxHealth) end
					if S.ESPSkel then DrawSkel(cam, ch, col) end
					if S.ESPTracers then Line2D(bot, Vector2.new(sp.X, bY), col, 1.5) end
				end
			end
		end
	end

	local tIdx = 0
	for _, it in ipairs(ESPFolder:GetChildren()) do
		if it:IsA("Highlight") then
			tIdx += 1
			if S.Rainbow then
				it.FillColor = RainbowAt(tIdx * S.RainbowSpread)
				it.OutlineColor = RainbowAt(tIdx * S.RainbowSpread + 0.5)
			end
		elseif it:IsA("BillboardGui") and it.Adornee then
			local ch = it.Adornee.Parent
			local p = ch and Players:GetPlayerFromCharacter(ch)
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local lbl = it:FindFirstChild("Txt")
			if p and lbl then
				lbl.TextColor3 = ColorFor(tIdx)
				local dStr = (S.ESPDist and myHRP and hrp) and (" [" .. math.floor((myHRP.Position - hrp.Position).Magnitude) .. "m]") or ""
				lbl.Text = (S.ESPName and p.DisplayName or "") .. dStr
			end
		end
	end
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
					if d <= maxD then maxD = d best = part end
				end
			end
		end
	end
	return best
end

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
	if S.Hitbox then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and not SameTeam(p, S.TeamCheck) then
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then pcall(function() hrp.Size = Vector3.one * S.HitboxSize hrp.Transparency = 0.7 hrp.CanCollide = false end) end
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

RunService.Stepped:Connect(function()
	local ch = LocalPlayer.Character
	if ch and (S.Noclip or S.Fling) then
		for _, pt in ipairs(ch:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = false end end
	end
end)

RunService.RenderStepped:Connect(function()
	local ch = LocalPlayer.Character
	local hum, hrp, cam = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart"), Workspace.CurrentCamera
	if hum then
		if S.Speed then hum.WalkSpeed = S.WalkSpeed end
		if S.Jump then hum.UseJumpPower = true hum.JumpPower = S.JumpPower end
	end
	if S.Fling and hrp then
		hrp.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		local tHRP = S.Target and S.Target.Character and S.Target.Character:FindFirstChild("HumanoidRootPart")
		if tHRP then hrp.CFrame = tHRP.CFrame end
	end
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
	StepESP()
	StepCombat()
end)

local Window = WindUI:CreateWindow({ Title = "BRAZILIAN EXPLOITS", Author = "NILLGHOST300", Theme = "Dark", Size = UDim2.fromOffset(520, 440) })
local Built = false

local function BuildHub()
	if Built then return end
	Built = true

	local mTab = Window:Tab({ Title = "Movement", Icon = "zap" })
	mTab:Toggle({ Title = "WalkSpeed", Value = false, Callback = function(v) S.Speed = v end })
	mTab:Slider({ Title = "Speed", Min = 16, Max = 250, Default = 32, Rounding = 0, Callback = function(v) S.WalkSpeed = v end })
	mTab:Toggle({ Title = "JumpPower", Value = false, Callback = function(v) S.Jump = v end })
	mTab:Slider({ Title = "Jump", Min = 50, Max = 300, Default = 75, Rounding = 0, Callback = function(v) S.JumpPower = v end })
	mTab:Toggle({ Title = "Infinite Jump", Value = false, Callback = function(v) S.InfJump = v end })
	mTab:Toggle({ Title = "Fly (Mobile/PC)", Value = false, Callback = SetFly })
	mTab:Slider({ Title = "Fly Speed", Min = 20, Max = 250, Default = 65, Rounding = 0, Callback = function(v) S.FlySpeed = v end })
	mTab:Toggle({ Title = "Noclip", Value = false, Callback = function(v) S.Noclip = v end })
	mTab:Toggle({ Title = "Click TP", Value = false, Callback = function(v) S.ClickTP = v end })

	local cTab = Window:Tab({ Title = "Combat", Icon = "crosshair" })
	cTab:Toggle({ Title = "Aimbot", Value = false, Callback = function(v) S.Aimbot = v end })
	cTab:Dropdown({ Title = "Target Part", Values = { "Head", "HumanoidRootPart" }, Callback = function(v) S.AimPart = tostring(v) end })
	cTab:Slider({ Title = "Smoothness", Min = 0.05, Max = 1, Default = 0.22, Rounding = 2, Callback = function(v) S.AimSmooth = v end })
	cTab:Slider({ Title = "FOV Radius", Min = 40, Max = 350, Default = 140, Rounding = 0, Callback = function(v) S.AimFOV = v end })
	cTab:Toggle({ Title = "Show FOV", Value = true, Callback = function(v) S.ShowFOV = v end })
	cTab:Toggle({ Title = "Team Check", Value = true, Callback = function(v) S.TeamCheck = v end })
	cTab:Toggle({ Title = "Hitbox Expander", Value = false, Callback = function(v) S.Hitbox = v end })
	cTab:Slider({ Title = "Hitbox Size", Min = 4, Max = 30, Default = 10, Rounding = 0, Callback = function(v) S.HitboxSize = v end })

	local eTab = Window:Tab({ Title = "ESP", Icon = "scan" })
	eTab:Toggle({ Title = "ESP Players", Value = false, Callback = function(v) S.ESP = v RebuildESP() if not v then ResetPools() end end })
	eTab:Toggle({ Title = "Rainbow ESP", Value = false, Callback = function(v) S.Rainbow = v if not v then ApplyESPColor(S.SavedColor, false) end end })
	eTab:Slider({ Title = "Rainbow Speed", Min = 0.1, Max = 3.0, Default = 0.9, Rounding = 2, Callback = function(v) S.RainbowSpeed = v end })
	eTab:Toggle({ Title = "Skeleton", Value = false, Callback = function(v) S.ESPSkel = v end })
	eTab:Toggle({ Title = "Health Bar", Value = true, Callback = function(v) S.ESPHP = v end })
	eTab:Toggle({ Title = "2D Box", Value = false, Callback = function(v) S.ESPBox = v end })
	eTab:Toggle({ Title = "Name", Value = true, Callback = function(v) S.ESPName = v RebuildESP() end })
	eTab:Toggle({ Title = "Distance", Value = true, Callback = function(v) S.ESPDist = v RebuildESP() end })
	eTab:Toggle({ Title = "Tracers", Value = false, Callback = function(v) S.ESPTracers = v end })
	eTab:Toggle({ Title = "Team Check", Value = false, Callback = function(v) S.ESPTeam = v RebuildESP() end })
	eTab:Dropdown({
		Title = "ESP Color", Values = { "Red", "Cyan", "Green", "Purple", "White" },
		Callback = function(c)
			local m = { Red = Color3.fromRGB(255,45,85), Cyan = Color3.fromRGB(0,230,255), Green = Color3.fromRGB(0,255,110), Purple = Color3.fromRGB(175,65,255), White = Color3.new(1,1,1) }
			if m[c] then ApplyESPColor(m[c], true) end
		end
	})

	local pTab = Window:Tab({ Title = "Players & Misc", Icon = "users" })
	local function PlrList()
		local t = {}
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(t, p.Name) end end
		return #t > 0 and t or { "None" }
	end
	pTab:Dropdown({ Title = "Target Player", Values = PlrList(), Callback = function(v) S.Target = Players:FindFirstChild(tostring(v)) end })
	pTab:Button({ Title = "TP to Player", Callback = function() local a, b = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"), S.Target and S.Target.Character and S.Target.Character:FindFirstChild("HumanoidRootPart") if a and b then a.CFrame = b.CFrame * CFrame.new(0, 0, 3) end end })
	pTab:Toggle({ Title = "Fling Player", Value = false, Callback = function(v) S.Fling = v end })
	pTab:Toggle({ Title = "Anti-AFK", Value = true, Callback = function(v) S.AFK = v end })
	pTab:Button({ Title = "Rejoin", Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end })
	pTab:Button({
		Title = "Server Hop",
		Callback = function()
			local ok, d = pcall(function() return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end)
			if ok and d and d.data then
				for _, s in ipairs(d.data) do
					if s.id ~= game.JobId and s.playing < s.maxPlayers then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) return end
				end
			end
		end
	})
end

if InGroup() then
	BuildHub()
else
	local uTab = Window:Tab({ Title = "Unlock", Icon = "lock" })
	uTab:Button({
		Title = "Unlock all features",
		Icon = "unlock",
		Callback = function()
			local ok, res = pcall(function() return GroupService:PromptJoinAsync(GROUP_ID) end)
			if ok and (res == Enum.GroupMembershipStatus.Joined or res == Enum.GroupMembershipStatus.AlreadyMember) then BuildHub() end
		end
	})
	task.spawn(function()
		local ok, res = pcall(function() return GroupService:PromptJoinAsync(GROUP_ID) end)
		if ok and (res == Enum.GroupMembershipStatus.Joined or res == Enum.GroupMembershipStatus.AlreadyMember) then BuildHub() end
	end)
end
