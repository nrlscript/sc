--[[ Anti AFK All Games - nrlscript.com
     Universal anti-idle-kick. Works in ANY Roblox game — hooks LocalPlayer.Idled and
     resets the engine idle timer via VirtualUser (capture controller + a null right-click).
     Non-intrusive: no movement, no visible input, no game-specific dependency.
     Simple ON/OFF. RightShift hides/shows the panel. ]]

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local VU=game:GetService("VirtualUser")
local Tw=game:GetService("TweenService")
local LP=Players.LocalPlayer

-- GUI parent: gethui() hides the UI from game scripts; fall back sensibly.
local PARENT=LP:WaitForChild("PlayerGui")
pcall(function()if gethui then local h=gethui();if h then PARENT=h end end end)

-- Re-inject safe: nuke any previous panel across likely parents.
do local roots={PARENT,LP:FindFirstChildOfClass("PlayerGui")}
	pcall(function()roots[#roots+1]=game:GetService("CoreGui")end)
	for _,r in ipairs(roots)do if r then for _,g in ipairs(r:GetChildren())do
		if g.Name=="NRL_AntiAFK"then pcall(function()g:Destroy()end)end
	end end end end

-- Theme
local T={W=Color3.fromRGB(17,18,22),TB=Color3.fromRGB(23,24,30),C=Color3.fromRGB(32,34,42),
	B=Color3.fromRGB(52,54,66),TX=Color3.fromRGB(232,234,240),ST=Color3.fromRGB(138,142,154),
	ON=Color3.fromRGB(64,206,122),OFF=Color3.fromRGB(214,74,84)}
local Fb=Font.fromEnum(Enum.Font.GothamBold)
local F=Font.fromEnum(Enum.Font.Gotham)
local function N(cl,pr,ch)local i=Instance.new(cl);for k,v in pairs(pr or{})do i[k]=v end;for _,c in ipairs(ch or{})do c.Parent=i end;return i end
local function CR(r)return N("UICorner",{CornerRadius=UDim.new(0,r or 8)})end
local function SK(c,t)return N("UIStroke",{Color=c or T.B,Thickness=t or 1,Transparency=0.15})end
local LOGO="rbxassetid://124947058155926"

local SG=N("ScreenGui",{Name="NRL_AntiAFK",Parent=PARENT,ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=9999})
pcall(function()if syn and syn.protect_gui then syn.protect_gui(SG)elseif protectgui then protectgui(SG)end end)

local Win=N("Frame",{Name="Win",Parent=SG,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,246,0,138),BackgroundColor3=T.W,BorderSizePixel=0,Active=true},{CR(12),SK(T.B,1)})
-- auto-scale kecil di layar mungil / mobile
local WS=N("UIScale",{Parent=Win})
local function fit()local cam=workspace.CurrentCamera;local vp=(cam and cam.ViewportSize)or Vector2.new(800,600);local s=math.min((vp.X-16)/246,(vp.Y-16)/138,1);if UIS.TouchEnabled then s=s*0.9 end;WS.Scale=math.clamp(s,0.4,1)end;fit()
pcall(function()workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(fit)end)

-- Top bar
local TB=N("Frame",{Parent=Win,Size=UDim2.new(1,0,0,38),BackgroundColor3=T.TB,BorderSizePixel=0},{CR(12)})
N("Frame",{Parent=TB,Size=UDim2.new(1,0,0,12),Position=UDim2.new(0,0,1,-12),BackgroundColor3=T.TB,BorderSizePixel=0})
N("ImageLabel",{Parent=TB,Size=UDim2.new(0,22,0,22),Position=UDim2.new(0,9,0.5,-11),BackgroundTransparency=1,Image=LOGO,ScaleType=Enum.ScaleType.Fit},{CR(6)})
N("TextLabel",{Parent=TB,Size=UDim2.new(1,-96,0,15),Position=UDim2.new(0,38,0,5),BackgroundTransparency=1,FontFace=Fb,Text="Anti AFK Roblox Games",TextColor3=T.TX,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})
N("TextLabel",{Parent=TB,Size=UDim2.new(1,-96,0,12),Position=UDim2.new(0,38,0,20),BackgroundTransparency=1,FontFace=F,Text="nrlscript.com",TextColor3=T.ST,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left})
local MB=N("TextButton",{Parent=TB,Size=UDim2.new(0,20,0,20),Position=UDim2.new(1,-48,0.5,-10),BackgroundColor3=T.C,Text="\226\128\147",FontFace=Fb,TextSize=15,TextColor3=T.ST,AutoButtonColor=false},{CR(7)})
local CB=N("TextButton",{Parent=TB,Size=UDim2.new(0,20,0,20),Position=UDim2.new(1,-24,0.5,-10),BackgroundColor3=T.C,Text="x",FontFace=Fb,TextSize=13,TextColor3=T.ST,AutoButtonColor=false},{CR(7)})

-- Body: status + toggle
local Status=N("TextLabel",{Parent=Win,Size=UDim2.new(1,-28,0,18),Position=UDim2.new(0,14,0,46),BackgroundTransparency=1,FontFace=Fb,Text="DISABLED",TextColor3=T.OFF,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left})
local Sub=N("TextLabel",{Parent=Win,Size=UDim2.new(1,-28,0,14),Position=UDim2.new(0,14,0,65),BackgroundTransparency=1,FontFace=F,Text="Idle-kick protection is off",TextColor3=T.ST,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left})

local Row=N("Frame",{Parent=Win,Size=UDim2.new(1,-28,0,40),Position=UDim2.new(0,14,0,88),BackgroundColor3=T.C,BorderSizePixel=0},{CR(9),SK(T.B,1)})
N("TextLabel",{Parent=Row,Size=UDim2.new(1,-72,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,FontFace=Fb,Text="Anti AFK",TextColor3=T.TX,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left})
local Pill=N("Frame",{Parent=Row,Size=UDim2.new(0,46,0,24),Position=UDim2.new(1,-56,0.5,-12),BackgroundColor3=T.OFF,BorderSizePixel=0},{CR(12)})
local Knob=N("Frame",{Parent=Pill,Size=UDim2.new(0,18,0,18),Position=UDim2.new(0,3,0.5,-9),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},{CR(9)})
local Hit=N("TextButton",{Parent=Row,Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false})

-- Minimize bubble (floating ball): logo + status ring, drag to move, tap to restore
local Bub=N("Frame",{Name="Bub",Parent=SG,AnchorPoint=Vector2.new(0.5,0.5),Size=UDim2.new(0,46,0,46),Position=UDim2.new(0,40,0,140),BackgroundColor3=T.TB,BorderSizePixel=0,Visible=false,Active=true},{CR(23),SK(T.OFF,2)})
N("ImageLabel",{Parent=Bub,Size=UDim2.new(0,30,0,30),Position=UDim2.new(0.5,-15,0.5,-15),BackgroundTransparency=1,Image=LOGO,ScaleType=Enum.ScaleType.Fit})
local BubBtn=N("TextButton",{Parent=Bub,Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false})

-- ============== ANTI-AFK CORE ==============
-- LocalPlayer.Idled fires right before Roblox's ~20-min idle kick. Capturing the
-- controller + a null right-click resets the engine idle timer. This is the universal,
-- game-agnostic method — nothing game-specific, no visible/disruptive input.
local afkConn=nil
local resets,lastReset=0,0
local function enableAFK()
	if afkConn then return end
	afkConn=LP.Idled:Connect(function()
		pcall(function()VU:CaptureController();VU:ClickButton2(Vector2.new())end)
		resets=resets+1;lastReset=os.time()
	end)
end
local function disableAFK()
	if afkConn then afkConn:Disconnect();afkConn=nil end
end

local KOFF,KON=UDim2.new(0,3,0.5,-9),UDim2.new(1,-21,0.5,-9)
local BubStroke=Bub:FindFirstChildOfClass("UIStroke")
local on=false
local function render()
	Tw:Create(Pill,TweenInfo.new(0.16),{BackgroundColor3=on and T.ON or T.OFF}):Play()
	Tw:Create(Knob,TweenInfo.new(0.16,Enum.EasingStyle.Quad),{Position=on and KON or KOFF}):Play()
	if BubStroke then BubStroke.Color=on and T.ON or T.OFF end -- ring bubble ikut status
	Status.Text=on and"ENABLED"or"DISABLED";Status.TextColor3=on and T.ON or T.OFF
end
local function setOn(v)
	on=v
	if on then enableAFK()else disableAFK()end
	render()
end
Hit.MouseButton1Click:Connect(function()setOn(not on)end)
render()

-- live status line: shows it's alive + how many idle resets fired
task.spawn(function()
	while SG.Parent do
		if on then
			if resets>0 then
				local ago=os.time()-lastReset
				Sub.Text=string.format("Protected · %d reset%s · last %ds ago",resets,resets==1 and""or"s",ago)
			else
				Sub.Text="Protected · waiting for idle trigger"
			end
		else
			Sub.Text="Idle-kick protection is off"
		end
		task.wait(1)
	end
end)

-- Drag
do local ds={on=false,st=nil,p=nil,inp=nil}
	local function bind(h)
		h.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then ds.on=true;ds.st=i.Position;ds.p=Win.Position;if i.UserInputType==Enum.UserInputType.Touch then ds.inp=i end;i.Changed:Connect(function()if i.UserInputState==Enum.UserInputState.End then ds.on=false end end)end end)
		h.InputChanged:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseMovement then ds.inp=i end end)
	end
	bind(TB)
	UIS.InputChanged:Connect(function(i)if ds.on and ds.inp and i==ds.inp and ds.st then local d=i.Position-ds.st;Win.Position=UDim2.new(ds.p.X.Scale,ds.p.X.Offset+d.X,ds.p.Y.Scale,ds.p.Y.Offset+d.Y)end end)
end

-- Minimize <-> bubble. minimized = tampil bubble; hidden = RightShift sembunyiin dua-duanya.
local minimized,hidden=false,false
local function apply()
	Win.Visible=(not minimized)and(not hidden)
	Bub.Visible=minimized and(not hidden)
end
MB.MouseButton1Click:Connect(function()minimized=true;apply()end)
-- Bubble: geser buat mindahin, tap (tanpa geser) buat balikin panel. moved>4px = geser, bukan tap.
do local dg,st,sp,inp,moved=false,nil,nil,nil,false
	BubBtn.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
		dg=true;moved=false;st=i.Position;sp=Bub.Position;if i.UserInputType==Enum.UserInputType.Touch then inp=i end
		i.Changed:Connect(function()if i.UserInputState==Enum.UserInputState.End then dg=false;if not moved then minimized=false;apply()end end end)
	end end)
	BubBtn.InputChanged:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseMovement then inp=i end end)
	UIS.InputChanged:Connect(function(i)if dg and st and(i==inp or i.UserInputType==Enum.UserInputType.MouseMovement)then
		local d=i.Position-st;if d.Magnitude>4 then moved=true end
		Bub.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y)
	end end)
end

-- RightShift = sembunyi/tampil (hormatin state minimize)
UIS.InputBegan:Connect(function(i,gp)if not gp and i.KeyCode==Enum.KeyCode.RightShift then hidden=not hidden;apply()end end)

-- Close = fully tear down (stop the hook, remove UI)
CB.MouseButton1Click:Connect(function()
	disableAFK()
	pcall(function()SG:Destroy()end)
end)

-- keep the hook alive across respawns (LocalPlayer persists, but re-assert to be safe)
LP.CharacterAdded:Connect(function()if on then task.wait(0.5);enableAFK()end end)

print("[Anti AFK All Games] loaded — nrlscript.com | RightShift toggles the panel")
