--[[ BRAZILIAN EXPLOITS | NILLGHOST300 | Group: 398829152 ]]
local Players, RunService, UIS, WS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("Workspace")
local GroupSvc, TpSvc, HttpSvc, VU = game:GetService("GroupService"), game:GetService("TeleportService"), game:GetService("HttpService"), game:GetService("VirtualUser")
local LP, GID = Players.LocalPlayer, 398829152

local function GetUI()
	for _, u in ipairs({"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua", "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"}) do
		local ok, src = pcall(game.HttpGet, game, u)
		if ok and type(src) == "string" and #src > 100 then
			local fn = loadstring(src)
			local ui = type(fn) == "function" and fn()
			if type(ui) == "table" and ui.CreateWindow then return ui end
		end
	end
end
local WindUI = GetUI()
if not WindUI then return end

local function InGroup()
	local ok, r = pcall(function() return LP:IsInGroup(GID) end)
	return ok and r == true
end

local S = {
	Spd=false, SpdV=32, Jmp=false, JmpV=75, InfJmp=false, Fly=false, FlyV=65, Noclip=false, ClickTP=false,
	Aim=false, Smooth=0.22, FOV=140, ShowFOV=true, Part="Head", Team=true,
	HB=false, HBSize=10, HBVis=0.7, HBTeam=true,
	ESP=false, Col=Color3.fromRGB(255,45,85), Saved=Color3.fromRGB(255,45,85), Rainbow=false, RSpd=0.9,
	Box=false, Skel=false, HP=true, Name=true, Dist=true, Tracers=false, ESPTeam=false, Target=nil, Fling=false, AFK=true
}

local Gui = Instance.new("ScreenGui")
Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset = "BE_Hub", false, true
pcall(function() Gui.Parent = game:GetService("CoreGui") end)
if not Gui.Parent then Gui.Parent = LP:WaitForChild("PlayerGui") end

local FOVC = Instance.new("Frame", Gui)
FOVC.AnchorPoint, FOVC.BackgroundTransparency, FOVC.Visible = Vector2.new(0.5,0.5), 1, false
local FOVSt = Instance.new("UIStroke", FOVC); FOVSt.Color, FOVSt.Thickness = S.Col, 1.6
Instance.new("UICorner", FOVC).CornerRadius = UDim.new(1,0)

local PoolF, ESPF = Instance.new("Folder", Gui), Instance.new("Folder", Gui)
local Lines, Boxes, Bars, LI, BI, HI = {}, {}, {}, 0, 0, 0

local function ClrPool()
	for i=1,LI do Lines[i].Visible=false end; for i=1,BI do Boxes[i].F.Visible=false end; for i=1,HI do Bars[i].BG.Visible=false end
	LI, BI, HI = 0, 0, 0
end

local function Line(a,b,c,t)
	local d = b-a; if d.Magnitude < 1 then return end; LI += 1
	local f = Lines[LI] or Instance.new("Frame", PoolF); Lines[LI] = f
	f.BorderSizePixel, f.AnchorPoint, f.BackgroundColor3 = 0, Vector2.new(0.5,0.5), c
	f.Size, f.Position, f.Rotation, f.Visible = UDim2.fromOffset(d.Magnitude, t or 1.5), UDim2.fromOffset((a.X+b.X)*0.5,(a.Y+b.Y)*0.5), math.deg(math.atan2(d.Y,d.X)), true
end

local function Box(x,y,w,h,c)
	BI += 1; local it = Boxes[BI]
	if not it then local f=Instance.new("Frame",PoolF); f.BackgroundTransparency=1; it={F=f,S=Instance.new("UIStroke",f)}; it.S.Thickness=1.5; Boxes[BI]=it end
	it.F.Position, it.F.Size, it.S.Color, it.F.Visible = UDim2.fromOffset(x,y), UDim2.fromOffset(w,h), c, true
end

local function HPBar(x,y,h,r)
	HI += 1; local it = Bars[HI]
	if not it then
		local bg=Instance.new("Frame",PoolF); bg.BackgroundColor3,bg.BorderSizePixel=Color3.fromRGB(15,15,15),0
		local fl=Instance.new("Frame",bg); fl.BorderSizePixel,fl.AnchorPoint,fl.Position=0,Vector2.new(0,1),UDim2.new(0,0,1,0)
		it={BG=bg,FL=fl}; Bars[HI]=it
	end
	r = math.clamp(r,0,1); it.BG.Position, it.BG.Size = UDim2.fromOffset(x,y), UDim2.fromOffset(4,math.max(h,6))
	it.FL.Size, it.FL.BackgroundColor3, it.BG.Visible = UDim2.new(1,0,r,0), Color3.fromHSV(r*0.33,1,1), true
end

local function Rb(o) return Color3.fromHSV(((os.clock()*S.RSpd)+(o or 0))%1, 1, 1) end
local function PCol(i) return S.Rainbow and Rb((i or 0)*0.16) or S.Col end
local function SameT(p,c) return c and LP.Team and p.Team and LP.Team==p.Team end

local function RebuildESP()
	ESPF:ClearAllChildren(); if not S.ESP then return end
	local i = 0
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character and not SameT(p,S.ESPTeam) then
			i += 1; local c = PCol(i)
			local hl = Instance.new("Highlight", ESPF); hl.Adornee, hl.FillColor, hl.OutlineColor, hl.FillTransparency = p.Character, c, S.Rainbow and Rb(i*0.16+0.5) or Color3.new(1,1,1), 0.5
			local hd = p.Character:FindFirstChild("Head")
			if hd and (S.Name or S.Dist) then
				local bb = Instance.new("BillboardGui", ESPF); bb.Adornee, bb.Size, bb.StudsOffset, bb.AlwaysOnTop = hd, UDim2.fromOffset(170,30), Vector3.new(0,2.6,0), true
				local l = Instance.new("TextLabel", bb); l.Name, l.Size, l.BackgroundTransparency, l.TextColor3, l.TextStrokeTransparency, l.Font, l.TextSize = "T", UDim2.fromScale(1,1), 1, c, 0.15, Enum.Font.GothamBold, 12
			end
		end
	end
end

local function SetCol(c, save)
	S.Col = c; if save then S.Saved = c end; FOVSt.Color = c
	local i = 0
	for _,it in ipairs(ESPF:GetChildren()) do
		if it:IsA("Highlight") then i+=1; it.FillColor = S.Rainbow and Rb(i*0.16) or c; it.OutlineColor = S.Rainbow and Rb(i*0.16+0.5) or Color3.new(1,1,1)
		elseif it:IsA("BillboardGui") and it:FindFirstChild("T") then it.T.TextColor3 = S.Rainbow and Rb(i*0.16) or c end
	end
end

local B15 = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"}}
local B6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local function DrawSkel(cam,ch,c)
	for _,b in ipairs(ch:FindFirstChild("UpperTorso") and B15 or B6) do
		local a,d = ch:FindFirstChild(b[1]), ch:FindFirstChild(b[2])
		if a and d then
			local sa,oa = cam:WorldToViewportPoint(a.Position); local sd,od = cam:WorldToViewportPoint(d.Position)
			if oa and od and sa.Z>0 and sd.Z>0 then Line(Vector2.new(sa.X,sa.Y), Vector2.new(sd.X,sd.Y), c, 1.5) end
		end
	end
end

local function StepESP()
	ClrPool(); if not S.ESP then return end
	if S.Rainbow then S.Col = Rb(0); FOVSt.Color = S.Col end
	local cam = WS.CurrentCamera; local mHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not cam then return end
	local bot, i = Vector2.new(cam.ViewportSize.X*0.5, cam.ViewportSize.Y), 0
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and p.Character and not SameT(p,S.ESPTeam) then
			i += 1; local c, ch = PCol(i), p.Character
			local hrp, hum, hd = ch:FindFirstChild("HumanoidRootPart"), ch:FindFirstChildOfClass("Humanoid"), ch:FindFirstChild("Head")
			if hum and hum.Health>0 and (hrp or hd) then
				local r = hrp or hd; local sp, on = cam:WorldToViewportPoint(r.Position)
				if on and sp.Z>0 then
					local ty = cam:WorldToViewportPoint((hd and hd.Position+Vector3.new(0,0.8,0)) or (r.Position+Vector3.new(0,3,0))).Y
					local by = cam:WorldToViewportPoint(r.Position-Vector3.new(0,3.2,0)).Y
					local h = math.max(math.abs(by-ty),12); local w = h*0.58; local x = sp.X-w*0.5
					if S.Box then Box(x,ty,w,h,c) end; if S.HP and hum.MaxHealth>0 then HPBar(x-7,ty,h,hum.Health/hum.MaxHealth) end
					if S.Skel then DrawSkel(cam,ch,c) end; if S.Tracers then Line(bot,Vector2.new(sp.X,by),c,1.5) end
				end
			end
		end
	end
	local ti = 0
	for _,it in ipairs(ESPF:GetChildren()) do
		if it:IsA("Highlight") then ti+=1; if S.Rainbow then it.FillColor=Rb(ti*0.16); it.OutlineColor=Rb(ti*0.16+0.5) end
		elseif it:IsA("BillboardGui") and it:FindFirstChild("T") then
			local ch = it.Adornee and it.Adornee.Parent; local p = ch and Players:GetPlayerFromCharacter(ch); local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if p then it.T.TextColor3 = PCol(ti); it.T.Text = (S.Name and p.DisplayName or "")..((S.Dist and mHRP and hrp) and (" ["..math.floor((mHRP.Position-hrp.Position).Magnitude).."m]") or "") end
		end
	end
end

local function BestT(cam)
	local ctr, best, md = Vector2.new(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5), nil, S.FOV
	for _,p in ipairs(Players:GetPlayers()) do
		if p~=LP and not SameT(p,S.Team) then
			local ch = p.Character; local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local pt = ch and (ch:FindFirstChild(S.Part) or ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
			if hum and hum.Health>0 and pt then
				local sp, on = cam:WorldToViewportPoint(pt.Position)
				if on and sp.Z>0 then local d = (Vector2.new(sp.X,sp.Y)-ctr).Magnitude; if d<=md then md, best = d, pt end end
			end
		end
	end
	return best
end

local function StepCombat()
	local cam = WS.CurrentCamera; if not cam then return end
	FOVC.Visible = S.Aim and S.ShowFOV
	if FOVC.Visible then FOVC.Size, FOVC.Position = UDim2.fromOffset(S.FOV*2,S.FOV*2), UDim2.fromOffset(cam.ViewportSize.X*0.5,cam.ViewportSize.Y*0.5) end
	if S.Aim then local t = BestT(cam); if t then cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position,t.Position), math.clamp(S.Smooth,0.03,1)) end end
	if S.HB then
		for _,p in ipairs(Players:GetPlayers()) do
			if p~=LP and not SameT(p,S.HBTeam) then
				local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if hrp then pcall(function() hrp.Size, hrp.Transparency, hrp.CanCollide = Vector3.one*S.HBSize, S.HBVis, false end) end
			end
		end
	end
end

LP.Idled:Connect(function() if S.AFK then pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end) end end)
UIS.JumpRequest:Connect(function() if S.InfJmp then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end)
local M = LP:GetMouse()
M.Button1Down:Connect(function() if S.ClickTP and M.Hit then local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if h then h.CFrame = CFrame.new(M.Hit.Position+Vector3.new(0,3,0)) end end end)

local FBV, FBG
local function SetFly(v)
	S.Fly = v; if FBV then FBV:Destroy(); FBV=nil end; if FBG then FBG:Destroy(); FBG=nil end
	local ch = LP.Character; local hrp, hum = ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
	if not v or not hrp or not hum then if hum then hum.PlatformStand=false end return end
	hum.PlatformStand = true; FBV = Instance.new("BodyVelocity",hrp); FBV.MaxForce = Vector3.one*9e9
	FBG = Instance.new("BodyGyro",hrp); FBG.MaxTorque, FBG.P = Vector3.one*9e9, 9e4
end

RunService.Stepped:Connect(function()
	local ch = LP.Character
	if ch and (S.Noclip or S.Fling) then for _,pt in ipairs(ch:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide=false end end end
end)

RunService.RenderStepped:Connect(function()
	local ch = LP.Character; local hum, hrp, cam = ch and ch:FindFirstChildOfClass("Humanoid"), ch and ch:FindFirstChild("HumanoidRootPart"), WS.CurrentCamera
	if hum then if S.Spd then hum.WalkSpeed=S.SpdV end; if S.Jmp then hum.UseJumpPower=true; hum.JumpPower=S.JmpV end end
	if S.Fling and hrp then hrp.AssemblyAngularVelocity = Vector3.new(0,9999,0); local t = S.Target and S.Target.Character and S.Target.Character:FindFirstChild("HumanoidRootPart"); if t then hrp.CFrame=t.CFrame end end
	if S.Fly and FBV and FBG and hrp and hum and cam then
		local md = hum.MoveDirection
		if md.Magnitude>0 then
			local cf = cam.CFrame; local ff, rf = Vector3.new(cf.LookVector.X,0,cf.LookVector.Z).Unit, Vector3.new(cf.RightVector.X,0,cf.RightVector.Z).Unit
			FBV.Velocity = (cf.LookVector*md:Dot(ff) + cf.RightVector*md:Dot(rf))*S.FlyV
		else FBV.Velocity = Vector3.zero end
		FBG.CFrame = cam.CFrame
	end
	StepESP(); StepCombat()
end)

local Win = WindUI:CreateWindow({ Title="BRAZILIAN EXPLOITS", Author="NILLGHOST300", Theme="Dark", Size=UDim2.fromOffset(520,440) })
local Built = false

local function Build()
	if Built then return end; Built = true
	local m = Win:Tab({Title="Movement",Icon="zap"})
	m:Toggle({Title="WalkSpeed",Value=false,Callback=function(v) S.Spd=v end}); m:Slider({Title="Speed",Min=16,Max=250,Default=32,Rounding=0,Callback=function(v) S.SpdV=v end})
	m:Toggle({Title="JumpPower",Value=false,Callback=function(v) S.Jmp=v end}); m:Slider({Title="Jump",Min=50,Max=300,Default=75,Rounding=0,Callback=function(v) S.JmpV=v end})
	m:Toggle({Title="Infinite Jump",Value=false,Callback=function(v) S.InfJmp=v end}); m:Toggle({Title="Fly",Value=false,Callback=SetFly}); m:Slider({Title="Fly Speed",Min=20,Max=250,Default=65,Rounding=0,Callback=function(v) S.FlyV=v end})
	m:Toggle({Title="Noclip",Value=false,Callback=function(v) S.Noclip=v end}); m:Toggle({Title="Click TP",Value=false,Callback=function(v) S.ClickTP=v end})

	local c = Win:Tab({Title="Combat",Icon="crosshair"})
	c:Toggle({Title="Aimbot",Value=false,Callback=function(v) S.Aim=v end}); c:Dropdown({Title="Part",Values={"Head","HumanoidRootPart"},Callback=function(v) S.Part=tostring(v) end})
	c:Slider({Title="Smoothness",Min=0.05,Max=1,Default=0.22,Rounding=2,Callback=function(v) S.Smooth=v end}); c:Slider({Title="FOV",Min=40,Max=350,Default=140,Rounding=0,Callback=function(v) S.FOV=v end})
	c:Toggle({Title="Show FOV",Value=true,Callback=function(v) S.ShowFOV=v end}); c:Toggle({Title="Team Check",Value=true,Callback=function(v) S.Team=v end})

	local hb = Win:Tab({Title="Hitbox",Icon="box"})
	hb:Toggle({Title="Hitbox Expander",Value=false,Callback=function(v) S.HB=v end}); hb:Slider({Title="Size",Min=4,Max=30,Default=10,Rounding=0,Callback=function(v) S.HBSize=v end})
	hb:Slider({Title="Transparency",Min=0,Max=1,Default=0.7,Rounding=2,Callback=function(v) S.HBVis=v end}); hb:Toggle({Title="Team Check",Value=true,Callback=function(v) S.HBTeam=v end})

	local e = Win:Tab({Title="ESP",Icon="scan"})
	e:Toggle({Title="ESP Players",Value=false,Callback=function(v) S.ESP=v; RebuildESP(); if not v then ClrPool() end end})
	e:Toggle({Title="Rainbow ESP",Value=false,Callback=function(v) S.Rainbow=v; if not v then SetCol(S.Saved,false) end end})
	e:Slider({Title="Rainbow Speed",Min=0.1,Max=3,Default=0.9,Rounding=2,Callback=function(v) S.RSpd=v end})
	e:Toggle({Title="Skeleton",Value=false,Callback=function(v) S.Skel=v end}); e:Toggle({Title="Health Bar",Value=true,Callback=function(v) S.HP=v end}); e:Toggle({Title="2D Box",Value=false,Callback=function(v) S.Box=v end})
	e:Toggle({Title="Name",Value=true,Callback=function(v) S.Name=v; RebuildESP() end}); e:Toggle({Title="Distance",Value=true,Callback=function(v) S.Dist=v; RebuildESP() end})
	e:Toggle({Title="Tracers",Value=false,Callback=function(v) S.Tracers=v end}); e:Toggle({Title="Team Check",Value=false,Callback=function(v) S.ESPTeam=v; RebuildESP() end})
	e:Dropdown({Title="Color",Values={"Red","Cyan","Green","Purple","White"},Callback=function(k)
		local map={Red=Color3.fromRGB(255,45,85),Cyan=Color3.fromRGB(0,230,255),Green=Color3.fromRGB(0,255,110),Purple=Color3.fromRGB(175,65,255),White=Color3.new(1,1,1)}
		if map[k] then SetCol(map[k],true) end
	end})

	local p = Win:Tab({Title="Players & Misc",Icon="users"})
	local function PList() local t={}; for _,pl in ipairs(Players:GetPlayers()) do if pl~=LP then table.insert(t,pl.Name) end end; return #t>0 and t or {"None"} end
	p:Dropdown({Title="Player",Values=PList(),Callback=function(v) S.Target=Players:FindFirstChild(tostring(v)) end})
	p:Button({Title="TP Player",Callback=function() local a,b=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"), S.Target and S.Target.Character and S.Target.Character:FindFirstChild("HumanoidRootPart"); if a and b then a.CFrame=b.CFrame*CFrame.new(0,0,3) end end})
	p:Toggle({Title="Fling",Value=false,Callback=function(v) S.Fling=v end}); p:Toggle({Title="Anti-AFK",Value=true,Callback=function(v) S.AFK=v end})
	p:Button({Title="Rejoin",Callback=function() TpSvc:TeleportToPlaceInstance(game.PlaceId,game.JobId,LP) end})
	p:Button({Title="Server Hop",Callback=function()
		local ok,d = pcall(function() return HttpSvc:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Asc&limit=100")) end)
		if ok and d and d.data then for _,s in ipairs(d.data) do if s.id~=game.JobId and s.playing<s.maxPlayers then TpSvc:TeleportToPlaceInstance(game.PlaceId,s.id,LP); return end end end
	end})
end

if InGroup() then Build() else
	local u = Win:Tab({Title="Unlock",Icon="lock"})
	local function TryUnlock()
		local ok,r = pcall(function() return GroupSvc:PromptJoinAsync(GID) end)
		if ok and (r==Enum.GroupMembershipStatus.Joined or r==Enum.GroupMembershipStatus.AlreadyMember) then Build() end
	end
	u:Button({Title="Unlock all features",Icon="unlock",Callback=TryUnlock})
	task.spawn(TryUnlock)
end
