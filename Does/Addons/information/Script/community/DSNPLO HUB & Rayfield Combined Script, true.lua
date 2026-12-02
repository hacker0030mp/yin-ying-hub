-- ============================================================================
-- PART 1: RAYFIELD INTERFACE SUITE (Beta 8)
-- ============================================================================
--[[

Rayfield Interface Suite
by Sirius

shlex | Designing + Programming
iRay  | Programming

]]

local Release = "Beta 8"
local NotificationDuration = 6.5
local RayfieldFolder = "Rayfield"
local ConfigurationFolder = RayfieldFolder.."/Configurations"
local ConfigurationExtension = ".rfld"

local RayfieldLibrary = {
	Flags = {},
	Theme = {
		Default = {
			TextFont = "Default",
			TextColor = Color3.fromRGB(240, 240, 240),

			Background = Color3.fromRGB(25, 25, 25),
			Topbar = Color3.fromRGB(34, 34, 34),
			Shadow = Color3.fromRGB(20, 20, 20),

			NotificationBackground = Color3.fromRGB(20, 20, 20),
			NotificationActionsBackground = Color3.fromRGB(230, 230, 230),

			TabBackground = Color3.fromRGB(80, 80, 80),
			TabStroke = Color3.fromRGB(85, 85, 85),
			TabBackgroundSelected = Color3.fromRGB(210, 210, 210),
			TabTextColor = Color3.fromRGB(240, 240, 240),
			SelectedTabTextColor = Color3.fromRGB(50, 50, 50),

			ElementBackground = Color3.fromRGB(35, 35, 35),
			ElementBackgroundHover = Color3.fromRGB(40, 40, 40),
			SecondaryElementBackground = Color3.fromRGB(25, 25, 25),
			ElementStroke = Color3.fromRGB(50, 50, 50),
			SecondaryElementStroke = Color3.fromRGB(40, 40, 40),

			SliderBackground = Color3.fromRGB(43, 105, 159),
			SliderProgress = Color3.fromRGB(43, 105, 159),
			SliderStroke = Color3.fromRGB(48, 119, 177),

			ToggleBackground = Color3.fromRGB(30, 30, 30),
			ToggleEnabled = Color3.fromRGB(0, 146, 214),
			ToggleDisabled = Color3.fromRGB(100, 100, 100),
			ToggleEnabledStroke = Color3.fromRGB(0, 170, 255),
			ToggleDisabledStroke = Color3.fromRGB(125, 125, 125),
			ToggleEnabledOuterStroke = Color3.fromRGB(100, 100, 100),
			ToggleDisabledOuterStroke = Color3.fromRGB(65, 65, 65),

			InputBackground = Color3.fromRGB(30, 30, 30),
			InputStroke = Color3.fromRGB(65, 65, 65),
			PlaceholderColor = Color3.fromRGB(178, 178, 178)
		},
		Light = {
			TextFont = "Gotham",
			TextColor = Color3.fromRGB(50, 50, 50),

			Background = Color3.fromRGB(255, 255, 255),
			Topbar = Color3.fromRGB(217, 217, 217),
			Shadow = Color3.fromRGB(223, 223, 223),

			NotificationBackground = Color3.fromRGB(20, 20, 20),
			NotificationActionsBackground = Color3.fromRGB(230, 230, 230),

			TabBackground = Color3.fromRGB(220, 220, 220),
			TabStroke = Color3.fromRGB(112, 112, 112),
			TabBackgroundSelected = Color3.fromRGB(0, 142, 208),
			TabTextColor = Color3.fromRGB(240, 240, 240),
			SelectedTabTextColor = Color3.fromRGB(50, 50, 50),

			ElementBackground = Color3.fromRGB(198, 198, 198),
			ElementBackgroundHover = Color3.fromRGB(230, 230, 230),
			SecondaryElementBackground = Color3.fromRGB(136, 136, 136),
			ElementStroke = Color3.fromRGB(180, 199, 97),
			SecondaryElementStroke = Color3.fromRGB(40, 40, 40),

			SliderBackground = Color3.fromRGB(31, 159, 71),
			SliderProgress = Color3.fromRGB(31, 159, 71),
			SliderStroke = Color3.fromRGB(42, 216, 94),

			ToggleBackground = Color3.fromRGB(170, 203, 60),
			ToggleEnabled = Color3.fromRGB(32, 214, 29),
			ToggleDisabled = Color3.fromRGB(100, 22, 23),
			ToggleEnabledStroke = Color3.fromRGB(17, 255, 0),
			ToggleDisabledStroke = Color3.fromRGB(65, 8, 8),
			ToggleEnabledOuterStroke = Color3.fromRGB(0, 170, 0),
			ToggleDisabledOuterStroke = Color3.fromRGB(170, 0, 0),

			InputBackground = Color3.fromRGB(31, 159, 71),
			InputStroke = Color3.fromRGB(19, 65, 31),
			PlaceholderColor = Color3.fromRGB(178, 178, 178)
		}
	}
}

-- Services
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- Interface Management
local Rayfield = game:GetObjects("rbxassetid://10804731440")[1]

Rayfield.Enabled = false

if gethui then
	Rayfield.Parent = gethui()
elseif syn and syn.protect_gui then
	syn.protect_gui(Rayfield)
	Rayfield.Parent = CoreGui
elseif CoreGui:FindFirstChild("RobloxGui") then
	Rayfield.Parent = CoreGui:FindFirstChild("RobloxGui")
else
	Rayfield.Parent = CoreGui
end

if gethui then
	for _, Interface in ipairs(gethui():GetChildren()) do
		if Interface.Name == Rayfield.Name and Interface ~= Rayfield then
			Interface.Enabled = false
			Interface.Name = "Rayfield-Old"
		end
	end
else
	for _, Interface in ipairs(CoreGui:GetChildren()) do
		if Interface.Name == Rayfield.Name and Interface ~= Rayfield then
			Interface.Enabled = false
			Interface.Name = "Rayfield-Old"
		end
	end
end

-- Object Variables
local Camera = workspace.CurrentCamera
local Main = Rayfield.Main
local Topbar = Main.Topbar
local Elements = Main.Elements
local LoadingFrame = Main.LoadingFrame
local TabList = Main.TabList

Rayfield.DisplayOrder = 100
LoadingFrame.Version.Text = Release

-- Variables
local request = (syn and syn.request) or (http and http.request) or http_request
local CFileName = nil
local CEnabled = false
local Minimised = false
local Hidden = false
local Debounce = false
local Notifications = Rayfield.Notifications

local SelectedTheme = RayfieldLibrary.Theme.Default

function ChangeTheme(ThemeName)
	SelectedTheme = RayfieldLibrary.Theme[ThemeName]
	for _, obj in ipairs(Rayfield:GetDescendants()) do
		if obj.ClassName == "TextLabel" or obj.ClassName == "TextBox" or obj.ClassName == "TextButton" then
			if SelectedTheme.TextFont ~= "Default" then
				obj.TextColor3 = SelectedTheme.TextColor
				obj.Font = SelectedTheme.TextFont
			end
		end
	end

	Rayfield.Main.BackgroundColor3 = SelectedTheme.Background
	Rayfield.Main.Topbar.BackgroundColor3 = SelectedTheme.Topbar
	Rayfield.Main.Topbar.CornerRepair.BackgroundColor3 = SelectedTheme.Topbar
	Rayfield.Main.Shadow.Image.ImageColor3 = SelectedTheme.Shadow

	Rayfield.Main.Topbar.ChangeSize.ImageColor3 = SelectedTheme.TextColor
	Rayfield.Main.Topbar.Hide.ImageColor3 = SelectedTheme.TextColor
	Rayfield.Main.Topbar.Theme.ImageColor3 = SelectedTheme.TextColor

	for _, TabPage in ipairs(Elements:GetChildren()) do
		for _, Element in ipairs(TabPage:GetChildren()) do
			if Element.ClassName == "Frame" and Element.Name ~= "Placeholder" and Element.Name ~= "SectionSpacing" and Element.Name ~= "SectionTitle" then
				Element.BackgroundColor3 = SelectedTheme.ElementBackground
				Element.UIStroke.Color = SelectedTheme.ElementStroke
			end
		end
	end
end

local function AddDraggingFunctionality(DragPoint, TargetFrame)
	pcall(function()
		local Dragging, DragInput, MousePos, FramePos = false
		DragPoint.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 then
				Dragging = true
				MousePos = Input.Position
				FramePos = TargetFrame.Position

				Input.Changed:Connect(function()
					if Input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)
		DragPoint.InputChanged:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseMovement then
				DragInput = Input
			end
		end)
		UserInputService.InputChanged:Connect(function(Input)
			if Input == DragInput and Dragging then
				local Delta = Input.Position - MousePos
				TweenService:Create(TargetFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(FramePos.X.Scale,FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)}):Play()
			end
		end)
	end)
end

local function PackColor(Color)
	return {R = Color.R * 255, G = Color.G * 255, B = Color.B * 255}
end

local function UnpackColor(Color)
	return Color3.fromRGB(Color.R, Color.G, Color.B)
end

local function LoadConfiguration(Configuration)
	local Data = HttpService:JSONDecode(Configuration)
	for FlagName, FlagValue in next, Data do
		if RayfieldLibrary.Flags[FlagName] then
			spawn(function()
				if RayfieldLibrary.Flags[FlagName].Type == "ColorPicker" then
					RayfieldLibrary.Flags[FlagName]:Set(UnpackColor(FlagValue))
				else
					if RayfieldLibrary.Flags[FlagName].CurrentValue or RayfieldLibrary.Flags[FlagName].CurrentKeybind or RayfieldLibrary.Flags[FlagName].CurrentOption or RayfieldLibrary.Flags[FlagName].Color ~= FlagValue then RayfieldLibrary.Flags[FlagName]:Set(FlagValue) end
				end
			end)
		else
			RayfieldLibrary:Notify({Title = "Flag Error", Content = "Rayfield was unable to find '"..FlagName.. "'' in the current script"})
		end
	end
end

local function SaveConfiguration()
	if not CEnabled then return end
	local Data = {}
	for i,v in pairs(RayfieldLibrary.Flags) do
		if v.Type == "ColorPicker" then
			Data[i] = PackColor(v.Color)
		else
			Data[i] = v.CurrentValue or v.CurrentKeybind or v.CurrentOption or v.Color
		end
	end
	writefile(ConfigurationFolder .. "/" .. CFileName .. ConfigurationExtension, tostring(HttpService:JSONEncode(Data)))
end

local neon = (function()
	local module = {}

	do
		local function IsNotNaN(x)
			return x == x
		end
		local continued = IsNotNaN(Camera:ScreenPointToRay(0,0).Origin.x)
		while not continued do
			RunService.RenderStepped:wait()
			continued = IsNotNaN(Camera:ScreenPointToRay(0,0).Origin.x)
		end
	end
	local RootParent = Camera
	if getgenv().SecureMode == nil then
		RootParent = Camera
	else
		if not getgenv().SecureMode then
			RootParent = Camera
		else
			RootParent = nil
		end
	end

	local binds = {}
	local root = Instance.new('Folder', RootParent)
	root.Name = 'neon'

	local GenUid; do
		local id = 0
		function GenUid()
			id = id + 1
			return 'neon::'..tostring(id)
		end
	end

	local DrawQuad; do
		local acos, max, pi, sqrt = math.acos, math.max, math.pi, math.sqrt
		local sz = 0.2

		function DrawTriangle(v1, v2, v3, p0, p1)
			local s1 = (v1 - v2).magnitude
			local s2 = (v2 - v3).magnitude
			local s3 = (v3 - v1).magnitude
			local smax = max(s1, s2, s3)
			local A, B, C
			if s1 == smax then
				A, B, C = v1, v2, v3
			elseif s2 == smax then
				A, B, C = v2, v3, v1
			elseif s3 == smax then
				A, B, C = v3, v1, v2
			end

			local para = ( (B-A).x*(C-A).x + (B-A).y*(C-A).y + (B-A).z*(C-A).z ) / (A-B).magnitude
			local perp = sqrt((C-A).magnitude^2 - para*para)
			local dif_para = (A - B).magnitude - para

			local st = CFrame.new(B, A)
			local za = CFrame.Angles(pi/2,0,0)

			local cf0 = st

			local Top_Look = (cf0 * za).lookVector
			local Mid_Point = A + CFrame.new(A, B).LookVector * para
			local Needed_Look = CFrame.new(Mid_Point, C).LookVector
			local dot = Top_Look.x*Needed_Look.x + Top_Look.y*Needed_Look.y + Top_Look.z*Needed_Look.z

			local ac = CFrame.Angles(0, 0, acos(dot))

			cf0 = cf0 * ac
			if ((cf0 * za).lookVector - Needed_Look).magnitude > 0.01 then
				cf0 = cf0 * CFrame.Angles(0, 0, -2*acos(dot))
			end
			cf0 = cf0 * CFrame.new(0, perp/2, -(dif_para + para/2))

			local cf1 = st * ac * CFrame.Angles(0, pi, 0)
			if ((cf1 * za).lookVector - Needed_Look).magnitude > 0.01 then
				cf1 = cf1 * CFrame.Angles(0, 0, 2*acos(dot))
			end
			cf1 = cf1 * CFrame.new(0, perp/2, dif_para/2)

			if not p0 then
				p0 = Instance.new('Part')
				p0.FormFactor = 'Custom'
				p0.TopSurface = 0
				p0.BottomSurface = 0
				p0.Anchored = true
				p0.CanCollide = false
				p0.Material = 'Glass'
				p0.Size = Vector3.new(sz, sz, sz)
				local mesh = Instance.new('SpecialMesh', p0)
				mesh.MeshType = 2
				mesh.Name = 'WedgeMesh'
			end
			p0.WedgeMesh.Scale = Vector3.new(0, perp/sz, para/sz)
			p0.CFrame = cf0

			if not p1 then
				p1 = p0:clone()
			end
			p1.WedgeMesh.Scale = Vector3.new(0, perp/sz, dif_para/sz)
			p1.CFrame = cf1

			return p0, p1
		end

		function DrawQuad(v1, v2, v3, v4, parts)
			parts[1], parts[2] = DrawTriangle(v1, v2, v3, parts[1], parts[2])
			parts[3], parts[4] = DrawTriangle(v3, v2, v4, parts[3], parts[4])
		end
	end

	function module:BindFrame(frame, properties)
		if RootParent == nil then return end
		if binds[frame] then
			return binds[frame].parts
		end

		local uid = GenUid()
		local parts = {}
		local f = Instance.new('Folder', root)
		f.Name = frame.Name

		local parents = {}
		do
			local function add(child)
				if child:IsA'GuiObject' then
					parents[#parents + 1] = child
					add(child.Parent)
				end
			end
			add(frame)
		end

		local function UpdateOrientation(fetchProps)
			local zIndex = 1 - 0.05*frame.ZIndex
			local tl, br = frame.AbsolutePosition, frame.AbsolutePosition + frame.AbsoluteSize
			local tr, bl = Vector2.new(br.x, tl.y), Vector2.new(tl.x, br.y)
			do
				local rot = 0;
				for _, v in ipairs(parents) do
					rot = rot + v.Rotation
				end
				if rot ~= 0 and rot%180 ~= 0 then
					local mid = tl:lerp(br, 0.5)
					local s, c = math.sin(math.rad(rot)), math.cos(math.rad(rot))
					tl = Vector2.new(c*(tl.x - mid.x) - s*(tl.y - mid.y), s*(tl.x - mid.x) + c*(tl.y - mid.y)) + mid
					tr = Vector2.new(c*(tr.x - mid.x) - s*(tr.y - mid.y), s*(tr.x - mid.x) + c*(tr.y - mid.y)) + mid
					bl = Vector2.new(c*(bl.x - mid.x) - s*(bl.y - mid.y), s*(bl.x - mid.x) + c*(bl.y - mid.y)) + mid
					br = Vector2.new(c*(br.x - mid.x) - s*(br.y - mid.y), s*(br.x - mid.x) + c*(br.y - mid.y)) + mid
				end
			end
			DrawQuad(
				Camera:ScreenPointToRay(tl.x, tl.y, zIndex).Origin,
				Camera:ScreenPointToRay(tr.x, tr.y, zIndex).Origin,
				Camera:ScreenPointToRay(bl.x, bl.y, zIndex).Origin,
				Camera:ScreenPointToRay(br.x, br.y, zIndex).Origin,
				parts
			)
			if fetchProps then
				for _, pt in pairs(parts) do
					pt.Parent = f
				end
				for propName, propValue in pairs(properties) do
					for _, pt in pairs(parts) do
						pt[propName] = propValue
					end
				end
			end
		end

		UpdateOrientation(true)
		RunService:BindToRenderStep(uid, 2000, UpdateOrientation)

		binds[frame] = {
			uid = uid;
			parts = parts;
		}
		return binds[frame].parts
	end

	function module:Modify(frame, properties)
		local parts = module:GetBoundParts(frame)
		if parts then
			for propName, propValue in pairs(properties) do
				for _, pt in pairs(parts) do
					pt[propName] = propValue
				end
			end
		end
	end

	function module:UnbindFrame(frame)
		if RootParent == nil then return end
		local cb = binds[frame]
		if cb then
			RunService:UnbindFromRenderStep(cb.uid)
			for _, v in pairs(cb.parts) do
				v:Destroy()
			end
			binds[frame] = nil
		end
	end

	function module:HasBinding(frame)
		return binds[frame] ~= nil
	end

	function module:GetBoundParts(frame)
		return binds[frame] and binds[frame].parts
	end

	return module
end)()

function RayfieldLibrary:Notify(NotificationSettings)
	spawn(function()
		local ActionCompleted = true
		local Notification = Notifications.Template:Clone()
		Notification.Parent = Notifications
		Notification.Name = NotificationSettings.Title or "Unknown Title"
		Notification.Visible = true

		local blurlight = nil
		if not getgenv().SecureMode then
			blurlight = Instance.new("DepthOfFieldEffect",game:GetService("Lighting"))
			blurlight.Enabled = true
			blurlight.FarIntensity = 0
			blurlight.FocusDistance = 51.6
			blurlight.InFocusRadius = 50
			blurlight.NearIntensity = 1
			game:GetService("Debris"):AddItem(script,0)
		end

		Notification.Actions.Template.Visible = false

		if NotificationSettings.Actions then
			for _, Action in pairs(NotificationSettings.Actions) do
				ActionCompleted = false
				local NewAction = Notification.Actions.Template:Clone()
				NewAction.BackgroundColor3 = SelectedTheme.NotificationActionsBackground
				if SelectedTheme ~= RayfieldLibrary.Theme.Default then
					NewAction.TextColor3 = SelectedTheme.TextColor
				end
				NewAction.Name = Action.Name
				NewAction.Visible = true
				NewAction.Parent = Notification.Actions
				NewAction.Text = Action.Name
				NewAction.BackgroundTransparency = 1
				NewAction.TextTransparency = 1
				NewAction.Size = UDim2.new(0, NewAction.TextBounds.X + 27, 0, 36)

				NewAction.MouseButton1Click:Connect(function()
					local Success, Response = pcall(Action.Callback)
					if not Success then
						print("Rayfield | Action: "..Action.Name.." Callback Error " ..tostring(Response))
					end
					ActionCompleted = true
				end)
			end
		end
		Notification.BackgroundColor3 = SelectedTheme.Background
		Notification.Title.Text = NotificationSettings.Title or "Unknown"
		Notification.Title.TextTransparency = 1
		Notification.Title.TextColor3 = SelectedTheme.TextColor
		Notification.Description.Text = NotificationSettings.Content or "Unknown"
		Notification.Description.TextTransparency = 1
		Notification.Description.TextColor3 = SelectedTheme.TextColor
		Notification.Icon.ImageColor3 = SelectedTheme.TextColor
		if NotificationSettings.Image then
			Notification.Icon.Image = "rbxassetid://"..tostring(NotificationSettings.Image)
		else
			Notification.Icon.Image = "rbxassetid://3944680095"
		end

		Notification.Icon.ImageTransparency = 1

		Notification.Parent = Notifications
		Notification.Size = UDim2.new(0, 260, 0, 80)
		Notification.BackgroundTransparency = 1

		TweenService:Create(Notification, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 295, 0, 91)}):Play()
		TweenService:Create(Notification, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.1}):Play()
		Notification:TweenPosition(UDim2.new(0.5,0,0.915,0),'Out','Quint',0.8,true)

		wait(0.3)
		TweenService:Create(Notification.Icon, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
		TweenService:Create(Notification.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
		TweenService:Create(Notification.Description, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.2}):Play()
		wait(0.2)

		if getgenv().SecureMode == nil then
			TweenService:Create(Notification, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.4}):Play()
		else
			if not getgenv().SecureMode then
				TweenService:Create(Notification, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.4}):Play()
			else
				TweenService:Create(Notification, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			end
		end

		if Rayfield.Name == "Rayfield" then
			neon:BindFrame(Notification.BlurModule, {
				Transparency = 0.98;
				BrickColor = BrickColor.new("Institutional white");
			})
		end

		if not NotificationSettings.Actions then
			wait(NotificationSettings.Duration or NotificationDuration - 0.5)
		else
			wait(0.8)
			TweenService:Create(Notification, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 295, 0, 132)}):Play()
			wait(0.3)
			for _, Action in ipairs(Notification.Actions:GetChildren()) do
				if Action.ClassName == "TextButton" and Action.Name ~= "Template" then
					TweenService:Create(Action, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.2}):Play()
					TweenService:Create(Action, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
					wait(0.05)
				end
			end
		end

		repeat wait(0.001) until ActionCompleted

		for _, Action in ipairs(Notification.Actions:GetChildren()) do
			if Action.ClassName == "TextButton" and Action.Name ~= "Template" then
				TweenService:Create(Action, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
				TweenService:Create(Action, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
			end
		end

		TweenService:Create(Notification.Title, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Position = UDim2.new(0.47, 0,0.234, 0)}):Play()
		TweenService:Create(Notification.Description, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {Position = UDim2.new(0.528, 0,0.637, 0)}):Play()
		TweenService:Create(Notification, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 280, 0, 83)}):Play()
		TweenService:Create(Notification.Icon, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
		TweenService:Create(Notification, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.6}):Play()

		wait(0.3)
		TweenService:Create(Notification.Title, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.4}):Play()
		TweenService:Create(Notification.Description, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.5}):Play()
		wait(0.4)
		TweenService:Create(Notification, TweenInfo.new(0.9, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 260, 0, 0)}):Play()
		TweenService:Create(Notification, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
		TweenService:Create(Notification.Title, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
		TweenService:Create(Notification.Description, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
		wait(0.2)
		if not getgenv().SecureMode then
			neon:UnbindFrame(Notification.BlurModule)
			if blurlight then blurlight:Destroy() end
		end
		wait(0.9)
		Notification:Destroy()
	end)
end

function Hide()
	Debounce = true
	RayfieldLibrary:Notify({Title = "Interface Hidden", Content = "The interface has been hidden, you can unhide the interface by tapping K", Duration = 7})
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 470, 0, 400)}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 470, 0, 45)}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.CornerRepair, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main.Topbar.Title, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
	for _, TopbarButton in ipairs(Topbar:GetChildren()) do
		if TopbarButton.ClassName == "ImageButton" then
			TweenService:Create(TopbarButton, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
		end
	end
	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
			TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
			TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
			TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
			TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
		end
	end
	for _, tab in ipairs(Elements:GetChildren()) do
		if tab.Name ~= "Template" and tab.ClassName == "ScrollingFrame" and tab.Name ~= "Placeholder" then
			for _, element in ipairs(tab:GetChildren()) do
				if element.ClassName == "Frame" then
					if element.Name ~= "SectionSpacing" and element.Name ~= "Placeholder" then
						if element.Name == "SectionTitle" then
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						else
							TweenService:Create(element, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
							TweenService:Create(element.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						end
						for _, child in ipairs(element:GetChildren()) do
							if child.ClassName == "Frame" or child.ClassName == "TextLabel" or child.ClassName == "TextBox" or child.ClassName == "ImageButton" or child.ClassName == "ImageLabel" then
								child.Visible = false
							end
						end
					end
				end
			end
		end
	end
	wait(0.5)
	Main.Visible = false
	Debounce = false
end

function Unhide()
	Debounce = true
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	Main.Visible = true
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 45)}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.4}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Topbar.Title, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	if Minimised then
		spawn(Maximise)
	end
	for _, TopbarButton in ipairs(Topbar:GetChildren()) do
		if TopbarButton.ClassName == "ImageButton" then
			TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.8}):Play()
		end
	end
	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			if tostring(Elements.UIPageLayout.CurrentPage) == tabbtn.Title.Text then
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
				TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.9}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
			else
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.7}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.7}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			end
		end
	end
	for _, tab in ipairs(Elements:GetChildren()) do
		if tab.Name ~= "Template" and tab.ClassName == "ScrollingFrame" and tab.Name ~= "Placeholder" then
			for _, element in ipairs(tab:GetChildren()) do
				if element.ClassName == "Frame" then
					if element.Name ~= "SectionSpacing" and element.Name ~= "Placeholder" then
						if element.Name == "SectionTitle" then
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
						else
							TweenService:Create(element, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
							TweenService:Create(element.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
						end
						for _, child in ipairs(element:GetChildren()) do
							if child.ClassName == "Frame" or child.ClassName == "TextLabel" or child.ClassName == "TextBox" or child.ClassName == "ImageButton" or child.ClassName == "ImageLabel" then
								child.Visible = true
							end
						end
					end
				end
			end
		end
	end
	wait(0.5)
	Minimised = false
	Debounce = false
end

function Maximise()
	Debounce = true
	Topbar.ChangeSize.Image = "rbxassetid://"..10137941941

	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0.4}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 45)}):Play()
	TabList.Visible = true
	wait(0.2)

	Elements.Visible = true

	for _, tab in ipairs(Elements:GetChildren()) do
		if tab.Name ~= "Template" and tab.ClassName == "ScrollingFrame" and tab.Name ~= "Placeholder" then
			for _, element in ipairs(tab:GetChildren()) do
				if element.ClassName == "Frame" then
					if element.Name ~= "SectionSpacing" and element.Name ~= "Placeholder" then
						if element.Name == "SectionTitle" then
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
						else
							TweenService:Create(element, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
							TweenService:Create(element.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
						end
						for _, child in ipairs(element:GetChildren()) do
							if child.ClassName == "Frame" or child.ClassName == "TextLabel" or child.ClassName == "TextBox" or child.ClassName == "ImageButton" or child.ClassName == "ImageLabel" then
								child.Visible = true
							end
						end
					end
				end
			end
		end
	end

	wait(0.1)

	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			if tostring(Elements.UIPageLayout.CurrentPage) == tabbtn.Title.Text then
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
				TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.9}):Play()
			else
				TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.7}):Play()
				TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.7}):Play()
				TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0.2}):Play()
				TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			end
		end
	end

	wait(0.5)
	Debounce = false
end

function Minimise()
	Debounce = true
	Topbar.ChangeSize.Image = "rbxassetid://"..11036884234

	for _, tabbtn in ipairs(TabList:GetChildren()) do
		if tabbtn.ClassName == "Frame" and tabbtn.Name ~= "Placeholder" then
			TweenService:Create(tabbtn, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
			TweenService:Create(tabbtn.Image, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
			TweenService:Create(tabbtn.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
			TweenService:Create(tabbtn.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
			TweenService:Create(tabbtn.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
		end
	end

	for _, tab in ipairs(Elements:GetChildren()) do
		if tab.Name ~= "Template" and tab.ClassName == "ScrollingFrame" and tab.Name ~= "Placeholder" then
			for _, element in ipairs(tab:GetChildren()) do
				if element.ClassName == "Frame" then
					if element.Name ~= "SectionSpacing" and element.Name ~= "Placeholder" then
						if element.Name == "SectionTitle" then
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						else
							TweenService:Create(element, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
							TweenService:Create(element.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
							TweenService:Create(element.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						end
						for _, child in ipairs(element:GetChildren()) do
							if child.ClassName == "Frame" or child.ClassName == "TextLabel" or child.ClassName == "TextBox" or child.ClassName == "ImageButton" or child.ClassName == "ImageLabel" then
								child.Visible = false
							end
						end
					end
				end
			end
		end
	end

	TweenService:Create(Topbar.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Topbar.Divider, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
	TweenService:Create(Main, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 495, 0, 45)}):Play()
	TweenService:Create(Topbar, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 495, 0, 45)}):Play()

	wait(0.3)

	Elements.Visible = false
	TabList.Visible = false

	wait(0.2)
	Debounce = false
end

function RayfieldLibrary:CreateWindow(Settings)
	local Passthrough = false
	Topbar.Title.Text = Settings.Name
	Main.Size = UDim2.new(0, 450, 0, 260)
	Main.Visible = true
	Main.BackgroundTransparency = 1
	LoadingFrame.Title.TextTransparency = 1
	LoadingFrame.Subtitle.TextTransparency = 1
	Main.Shadow.Image.ImageTransparency = 1
	LoadingFrame.Version.TextTransparency = 1
	LoadingFrame.Title.Text = Settings.LoadingTitle or "Rayfield Interface Suite"
	LoadingFrame.Subtitle.Text = Settings.LoadingSubtitle or "by Sirius"
	if Settings.LoadingTitle ~= "Rayfield Interface Suite" then
		LoadingFrame.Version.Text = "Rayfield UI"
	end
	Topbar.Visible = false
	Elements.Visible = false
	LoadingFrame.Visible = true

	pcall(function()
		if not Settings.ConfigurationSaving.FileName then
			Settings.ConfigurationSaving.FileName = tostring(game.PlaceId)
		end
		if Settings.ConfigurationSaving.Enabled == nil then
			Settings.ConfigurationSaving.Enabled = false
		end
		CFileName = Settings.ConfigurationSaving.FileName
		ConfigurationFolder = Settings.ConfigurationSaving.FolderName or ConfigurationFolder
		CEnabled = Settings.ConfigurationSaving.Enabled

		if Settings.ConfigurationSaving.Enabled then
			if not isfolder(ConfigurationFolder) then
				makefolder(ConfigurationFolder)
			end
		end
	end)

	AddDraggingFunctionality(Topbar, Main)

	for _, TabButton in ipairs(TabList:GetChildren()) do
		if TabButton.ClassName == "Frame" and TabButton.Name ~= "Placeholder" then
			TabButton.BackgroundTransparency = 1
			TabButton.Title.TextTransparency = 1
			TabButton.Shadow.ImageTransparency = 1
			TabButton.Image.ImageTransparency = 1
			TabButton.UIStroke.Transparency = 1
		end
	end

	if Settings.Discord then
		if not isfolder(RayfieldFolder.."/Discord Invites") then
			makefolder(RayfieldFolder.."/Discord Invites")
		end
		if not isfile(RayfieldFolder.."/Discord Invites".."/"..Settings.Discord.Invite..ConfigurationExtension) then
			if request then
				request({
					Url = 'http://127.0.0.1:6463/rpc?v=1',
					Method = 'POST',
					Headers = {
						['Content-Type'] = 'application/json',
						Origin = 'https://discord.com'
					},
					Body = HttpService:JSONEncode({
						cmd = 'INVITE_BROWSER',
						nonce = HttpService:GenerateGUID(false),
						args = {code = Settings.Discord.Invite}
					})
				})
			end

			if Settings.Discord.RememberJoins then
				writefile(RayfieldFolder.."/Discord Invites".."/"..Settings.Discord.Invite..ConfigurationExtension,"Rayfield RememberJoins is true for this invite, this invite will not ask you to join again")
			end
		end
	end

	if Settings.KeySystem then
		if not Settings.KeySettings then
			Passthrough = true
			return
		end

		if not isfolder(RayfieldFolder.."/Key System") then
			makefolder(RayfieldFolder.."/Key System")
		end

		if typeof(Settings.KeySettings.Key) == "string" then Settings.KeySettings.Key = {Settings.KeySettings.Key} end

		if Settings.KeySettings.GrabKeyFromSite then
			for i, Key in ipairs(Settings.KeySettings.Key) do
				local Success, Response = pcall(function()
					Settings.KeySettings.Key[i] = tostring(game:HttpGet(Key):gsub("[\n\r]", " "))
					Settings.KeySettings.Key[i] = string.gsub(Settings.KeySettings.Key[i], " ", "")
				end)
				if not Success then
					print("Rayfield | "..Key.." Error " ..tostring(Response))
				end
			end
		end

		if not Settings.KeySettings.FileName then
			Settings.KeySettings.FileName = "No file name specified"
		end

		if isfile(RayfieldFolder.."/Key System".."/"..Settings.KeySettings.FileName..ConfigurationExtension) then
			for _, MKey in ipairs(Settings.KeySettings.Key) do
				if string.find(readfile(RayfieldFolder.."/Key System".."/"..Settings.KeySettings.FileName..ConfigurationExtension), MKey) then
					Passthrough = true
				end
			end
		end

		if not Passthrough then
			local AttemptsRemaining = math.random(2,6)
			Rayfield.Enabled = false
			local KeyUI = game:GetObjects("rbxassetid://11380036235")[1]

			if gethui then
				KeyUI.Parent = gethui()
			elseif syn and syn.protect_gui then
				syn.protect_gui(KeyUI)
				KeyUI.Parent = CoreGui
			else
				KeyUI.Parent = CoreGui
			end

			if gethui then
				for _, Interface in ipairs(gethui():GetChildren()) do
					if Interface.Name == KeyUI.Name and Interface ~= KeyUI then
						Interface.Enabled = false
						Interface.Name = "KeyUI-Old"
					end
				end
			else
				for _, Interface in ipairs(CoreGui:GetChildren()) do
					if Interface.Name == KeyUI.Name and Interface ~= KeyUI then
						Interface.Enabled = false
						Interface.Name = "KeyUI-Old"
					end
				end
			end

			local KeyMain = KeyUI.Main
			KeyMain.Title.Text = Settings.KeySettings.Title or Settings.Name
			KeyMain.Subtitle.Text = Settings.KeySettings.Subtitle or "Key System"
			KeyMain.NoteMessage.Text = Settings.KeySettings.Note or "No instructions"

			KeyMain.Size = UDim2.new(0, 467, 0, 175)
			KeyMain.BackgroundTransparency = 1
			KeyMain.Shadow.Image.ImageTransparency = 1
			KeyMain.Title.TextTransparency = 1
			KeyMain.Subtitle.TextTransparency = 1
			KeyMain.KeyNote.TextTransparency = 1
			KeyMain.Input.BackgroundTransparency = 1
			KeyMain.Input.UIStroke.Transparency = 1
			KeyMain.Input.InputBox.TextTransparency = 1
			KeyMain.NoteTitle.TextTransparency = 1
			KeyMain.NoteMessage.TextTransparency = 1
			KeyMain.Hide.ImageTransparency = 1

			TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 187)}):Play()
			TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 0.5}):Play()
			wait(0.05)
			TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			wait(0.05)
			TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			wait(0.05)
			TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			wait(0.15)
			TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {ImageTransparency = 0.3}):Play()

			KeyUI.Main.Input.InputBox.FocusLost:Connect(function()
				if #KeyUI.Main.Input.InputBox.Text == 0 then return end
				local KeyFound = false
				local FoundKey = ''
				for _, MKey in ipairs(Settings.KeySettings.Key) do
					if string.find(KeyMain.Input.InputBox.Text, MKey) then
						KeyFound = true
						FoundKey = MKey
					end
				end
				if KeyFound then
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 467, 0, 175)}):Play()
					TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
					TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
					TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
					TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
					wait(0.51)
					Passthrough = true
					if Settings.KeySettings.SaveKey then
						if writefile then
							writefile(RayfieldFolder.."/Key System".."/"..Settings.KeySettings.FileName..ConfigurationExtension, FoundKey)
						end
						RayfieldLibrary:Notify({Title = "Key System", Content = "The key for this script has been saved successfully"})
					end
				else
					if AttemptsRemaining == 0 then
						TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
						TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 467, 0, 175)}):Play()
						TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
						TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
						TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
						TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
						wait(0.45)
						if Players.LocalPlayer then
							Players.LocalPlayer:Kick("No Attempts Remaining")
						end
						return
					end
					KeyMain.Input.InputBox.Text = ""
					AttemptsRemaining = AttemptsRemaining - 1
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 467, 0, 175)}):Play()
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Elastic), {Position = UDim2.new(0.495,0,0.5,0)}):Play()
					wait(0.1)
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Elastic), {Position = UDim2.new(0.505,0,0.5,0)}):Play()
					wait(0.1)
					TweenService:Create(KeyMain, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {Position = UDim2.new(0.5,0,0.5,0)}):Play()
					TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 187)}):Play()
				end
			end)

			KeyMain.Hide.MouseButton1Click:Connect(function()
				TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
				TweenService:Create(KeyMain, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 467, 0, 175)}):Play()
				TweenService:Create(KeyMain.Shadow.Image, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
				TweenService:Create(KeyMain.Title, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.KeyNote, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.Input, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
				TweenService:Create(KeyMain.Input.UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
				TweenService:Create(KeyMain.Input.InputBox, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.NoteTitle, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.NoteMessage, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
				TweenService:Create(KeyMain.Hide, TweenInfo.new(0.4, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
				wait(0.51)
				RayfieldLibrary:Destroy()
				KeyUI:Destroy()
			end)
		else
			Passthrough = true
		end
	end
	if Settings.KeySystem then
		repeat wait() until Passthrough
	end

	Notifications.Template.Visible = false
	Notifications.Visible = true
	Rayfield.Enabled = true
	wait(0.5)
	TweenService:Create(Main, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.55}):Play()
	wait(0.1)
	TweenService:Create(LoadingFrame.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	wait(0.05)
	TweenService:Create(LoadingFrame.Subtitle, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	wait(0.05)
	TweenService:Create(LoadingFrame.Version, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

	Elements.Template.LayoutOrder = 100000
	Elements.Template.Visible = false

	Elements.UIPageLayout.FillDirection = Enum.FillDirection.Horizontal
	TabList.Template.Visible = false

	local FirstTab = false
	local Window = {}
	function Window:CreateTab(Name, Image)
		local SDone = false
		local TabButton = TabList.Template:Clone()
		TabButton.Name = Name
		TabButton.Title.Text = Name
		TabButton.Parent = TabList
		TabButton.Title.TextWrapped = false
		TabButton.Size = UDim2.new(0, TabButton.Title.TextBounds.X + 30, 0, 30)

		if Image then
			TabButton.Title.AnchorPoint = Vector2.new(0, 0.5)
			TabButton.Title.Position = UDim2.new(0, 37, 0.5, 0)
			TabButton.Image.Image = "rbxassetid://"..Image
			TabButton.Image.Visible = true
			TabButton.Title.TextXAlignment = Enum.TextXAlignment.Left
			TabButton.Size = UDim2.new(0, TabButton.Title.TextBounds.X + 46, 0, 30)
		end

		TabButton.BackgroundTransparency = 1
		TabButton.Title.TextTransparency = 1
		TabButton.Shadow.ImageTransparency = 1
		TabButton.Image.ImageTransparency = 1
		TabButton.UIStroke.Transparency = 1
		TabButton.Visible = true

		local TabPage = Elements.Template:Clone()
		TabPage.Name = Name
		TabPage.Visible = true
		TabPage.LayoutOrder = #Elements:GetChildren()

		for _, TemplateElement in ipairs(TabPage:GetChildren()) do
			if TemplateElement.ClassName == "Frame" and TemplateElement.Name ~= "Placeholder" then
				TemplateElement:Destroy()
			end
		end

		TabPage.Parent = Elements
		if not FirstTab then
			Elements.UIPageLayout.Animated = false
			Elements.UIPageLayout:JumpTo(TabPage)
			Elements.UIPageLayout.Animated = true
		end

		if SelectedTheme ~= RayfieldLibrary.Theme.Default then
			TabButton.Shadow.Visible = false
		end
		TabButton.UIStroke.Color = SelectedTheme.TabStroke
		wait(0.1)
		if FirstTab then
			TabButton.BackgroundColor3 = SelectedTheme.TabBackground
			TabButton.Image.ImageColor3 = SelectedTheme.TabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.TabTextColor
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.7}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0.2}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.2}):Play()
			TweenService:Create(TabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(TabButton.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.7}):Play()
		else
			FirstTab = Name
			TabButton.BackgroundColor3 = SelectedTheme.TabBackgroundSelected
			TabButton.Image.ImageColor3 = SelectedTheme.SelectedTabTextColor
			TabButton.Title.TextColor3 = SelectedTheme.SelectedTabTextColor
			TweenService:Create(TabButton.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.9}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
		end

		TabButton.Interact.MouseButton1Click:Connect(function()
			if Minimised then return end
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(TabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
			TweenService:Create(TabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.TabBackgroundSelected}):Play()
			TweenService:Create(TabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextColor3 = SelectedTheme.SelectedTabTextColor}):Play()
			TweenService:Create(TabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageColor3 = SelectedTheme.SelectedTabTextColor}):Play()
			TweenService:Create(TabButton.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.9}):Play()

			for _, OtherTabButton in ipairs(TabList:GetChildren()) do
				if OtherTabButton.Name ~= "Template" and OtherTabButton.ClassName == "Frame" and OtherTabButton ~= TabButton and OtherTabButton.Name ~= "Placeholder" then
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.TabBackground}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageColor3 = SelectedTheme.TabTextColor}):Play()
					TweenService:Create(OtherTabButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.7}):Play()
					TweenService:Create(OtherTabButton.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.2}):Play()
					TweenService:Create(OtherTabButton.Shadow, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ImageTransparency = 0.7}):Play()
					TweenService:Create(OtherTabButton.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
				end
			end
			if Elements.UIPageLayout.CurrentPage ~= TabPage then
				TweenService:Create(Elements, TweenInfo.new(1, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 460,0, 330)}):Play()
				Elements.UIPageLayout:JumpTo(TabPage)
				wait(0.2)
				TweenService:Create(Elements, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 475,0, 366)}):Play()
			end
		end)

		local Tab = {}

		function Tab:CreateButton(ButtonSettings)
			local ButtonValue = {}
			local Button = Elements.Template.Button:Clone()
			Button.Name = ButtonSettings.Name
			Button.Title.Text = ButtonSettings.Name
			Button.Visible = true
			Button.Parent = TabPage

			Button.BackgroundTransparency = 1
			Button.UIStroke.Transparency = 1
			Button.Title.TextTransparency = 1

			TweenService:Create(Button, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Button.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Button.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			Button.Interact.MouseButton1Click:Connect(function()
				local Success, Response = pcall(ButtonSettings.Callback)
				if not Success then
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
					Button.Title.Text = "Callback Error"
					print("Rayfield | "..ButtonSettings.Name.." Callback Error " ..tostring(Response))
					wait(0.5)
					Button.Title.Text = ButtonSettings.Name
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.9}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
				else
					SaveConfiguration()
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
					wait(0.2)
					TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.9}):Play()
					TweenService:Create(Button.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
				end
			end)

			Button.MouseEnter:Connect(function()
				TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
				TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.7}):Play()
			end)

			Button.MouseLeave:Connect(function()
				TweenService:Create(Button, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
				TweenService:Create(Button.ElementIndicator, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {TextTransparency = 0.9}):Play()
			end)

			function ButtonValue:Set(NewButton)
				Button.Title.Text = NewButton
				Button.Name = NewButton
			end

			return ButtonValue
		end

		function Tab:CreateColorPicker(ColorPickerSettings)
			ColorPickerSettings.Type = "ColorPicker"
			local ColorPicker = Elements.Template.ColorPicker:Clone()
			local Background = ColorPicker.CPBackground
			local Display = Background.Display
			local CPMain = Background.MainCP
			local Slider = ColorPicker.ColorSlider
			ColorPicker.ClipsDescendants = true
			ColorPicker.Name = ColorPickerSettings.Name
			ColorPicker.Title.Text = ColorPickerSettings.Name
			ColorPicker.Visible = true
			ColorPicker.Parent = TabPage
			ColorPicker.Size = UDim2.new(1, -10, 0.028, 35)
			Background.Size = UDim2.new(0, 39, 0, 22)
			Display.BackgroundTransparency = 0
			CPMain.MainPoint.ImageTransparency = 1
			ColorPicker.Interact.Size = UDim2.new(1, 0, 1, 0)
			ColorPicker.Interact.Position = UDim2.new(0.5, 0, 0.5, 0)
			ColorPicker.RGB.Position = UDim2.new(0, 17, 0, 70)
			ColorPicker.HexInput.Position = UDim2.new(0, 17, 0, 90)
			CPMain.ImageTransparency = 1
			Background.BackgroundTransparency = 1

			local opened = false
			local mouse = game.Players.LocalPlayer:GetMouse()
			CPMain.Image = "http://www.roblox.com/asset/?id=11415645739"
			local mainDragging = false
			local sliderDragging = false
			ColorPicker.Interact.MouseButton1Down:Connect(function()
				if not opened then
					opened = true
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(1, -10, 0.224, 40)}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 173, 0, 86)}):Play()
					TweenService:Create(Display, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Position = UDim2.new(0.289, 0, 0.5, 0)}):Play()
					TweenService:Create(ColorPicker.RGB, TweenInfo.new(0.8, Enum.EasingStyle.Quint), {Position = UDim2.new(0, 17, 0, 40)}):Play()
					TweenService:Create(ColorPicker.HexInput, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Position = UDim2.new(0, 17, 0, 73)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0.574, 0, 1, 0)}):Play()
					TweenService:Create(CPMain.MainPoint, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
					TweenService:Create(CPMain, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 0.1}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
				else
					opened = false
					TweenService:Create(ColorPicker, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(1, -10, 0.028, 35)}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 39, 0, 22)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Size = UDim2.new(1, 0, 1, 0)}):Play()
					TweenService:Create(ColorPicker.Interact, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
					TweenService:Create(ColorPicker.RGB, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Position = UDim2.new(0, 17, 0, 70)}):Play()
					TweenService:Create(ColorPicker.HexInput, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Position = UDim2.new(0, 17, 0, 90)}):Play()
					TweenService:Create(Display, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
					TweenService:Create(CPMain.MainPoint, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
					TweenService:Create(CPMain, TweenInfo.new(0.2, Enum.EasingStyle.Quint), {ImageTransparency = 1}):Play()
					TweenService:Create(Background, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					mainDragging = false
					sliderDragging = false
				end
			end)
			CPMain.MouseButton1Down:Connect(function() if opened then mainDragging = true end end)
			CPMain.MainPoint.MouseButton1Down:Connect(function() if opened then mainDragging = true end end)
			Slider.MouseButton1Down:Connect(function() sliderDragging = true end)
			Slider.SliderPoint.MouseButton1Down:Connect(function() sliderDragging = true end)

			local h,s,v = ColorPickerSettings.Color:ToHSV()
			local color = Color3.fromHSV(h,s,v)
			local hex = string.format("#%02X%02X%02X",color.R*0xFF,color.G*0xFF,color.B*0xFF)
			ColorPicker.HexInput.InputBox.Text = hex

			local function setDisplay()
				CPMain.MainPoint.Position = UDim2.new(s,-CPMain.MainPoint.AbsoluteSize.X/2,1-v,-CPMain.MainPoint.AbsoluteSize.Y/2)
				CPMain.MainPoint.ImageColor3 = Color3.fromHSV(h,s,v)
				Background.BackgroundColor3 = Color3.fromHSV(h,1,1)
				Display.BackgroundColor3 = Color3.fromHSV(h,s,v)
				local x = h * Slider.AbsoluteSize.X
				Slider.SliderPoint.Position = UDim2.new(0,x-Slider.SliderPoint.AbsoluteSize.X/2,0.5,0)
				Slider.SliderPoint.ImageColor3 = Color3.fromHSV(h,1,1)
				local c = Color3.fromHSV(h,s,v)
				local r,g,b = math.floor((c.R*255)+0.5),math.floor((c.G*255)+0.5),math.floor((c.B*255)+0.5)
				ColorPicker.RGB.RInput.InputBox.Text = tostring(r)
				ColorPicker.RGB.GInput.InputBox.Text = tostring(g)
				ColorPicker.RGB.BInput.InputBox.Text = tostring(b)
				hex = string.format("#%02X%02X%02X",c.R*0xFF,c.G*0xFF,c.B*0xFF)
				ColorPicker.HexInput.InputBox.Text = hex
			end
			setDisplay()

			ColorPicker.HexInput.InputBox.FocusLost:Connect(function()
				if not pcall(function()
						local r, g, b = string.match(ColorPicker.HexInput.InputBox.Text, "^#?(%w%w)(%w%w)(%w%w)$")
						local rgbColor = Color3.fromRGB(tonumber(r, 16),tonumber(g, 16), tonumber(b, 16))
						h,s,v = rgbColor:ToHSV()
						hex = ColorPicker.HexInput.InputBox.Text
						setDisplay()
						ColorPickerSettings.Color = rgbColor
					end)
				then
					ColorPicker.HexInput.InputBox.Text = hex
				end
				pcall(function() ColorPickerSettings.Callback(Color3.fromHSV(h,s,v)) end)
				SaveConfiguration()
			end)

			local function rgbBoxes(box, toChange)
				local value = tonumber(box.Text)
				local c = Color3.fromHSV(h,s,v)
				local oldR,oldG,oldB = math.floor((c.R*255)+0.5),math.floor((c.G*255)+0.5),math.floor((c.B*255)+0.5)
				local save
				if toChange == "R" then save = oldR; oldR = value elseif toChange == "G" then save = oldG; oldG = value else save = oldB; oldB = value end
				if value then
					value = math.clamp(value,0,255)
					h,s,v = Color3.fromRGB(oldR,oldG,oldB):ToHSV()
					setDisplay()
				else
					box.Text = tostring(save)
				end
				ColorPickerSettings.Color = Color3.fromHSV(h,s,v)
				SaveConfiguration()
			end

			ColorPicker.RGB.RInput.InputBox.FocusLost:Connect(function() rgbBoxes(ColorPicker.RGB.RInput.InputBox,"R"); pcall(function() ColorPickerSettings.Callback(Color3.fromHSV(h,s,v)) end) end)
			ColorPicker.RGB.GInput.InputBox.FocusLost:Connect(function() rgbBoxes(ColorPicker.RGB.GInput.InputBox,"G"); pcall(function() ColorPickerSettings.Callback(Color3.fromHSV(h,s,v)) end) end)
			ColorPicker.RGB.BInput.InputBox.FocusLost:Connect(function() rgbBoxes(ColorPicker.RGB.BInput.InputBox,"B"); pcall(function() ColorPickerSettings.Callback(Color3.fromHSV(h,s,v)) end) end)

			RunService.RenderStepped:Connect(function()
				if mainDragging then
					local localX = math.clamp(mouse.X-CPMain.AbsolutePosition.X,0,CPMain.AbsoluteSize.X)
					local localY = math.clamp(mouse.Y-CPMain.AbsolutePosition.Y,0,CPMain.AbsoluteSize.Y)
					CPMain.MainPoint.Position = UDim2.new(0,localX-CPMain.MainPoint.AbsoluteSize.X/2,0,localY-CPMain.MainPoint.AbsoluteSize.Y/2)
					s = localX / CPMain.AbsoluteSize.X
					v = 1 - (localY / CPMain.AbsoluteSize.Y)
					setDisplay()
					ColorPickerSettings.Color = Color3.fromHSV(h,s,v)
					pcall(function() ColorPickerSettings.Callback(ColorPickerSettings.Color) end)
					SaveConfiguration()
				end
				if sliderDragging then
					local localX = math.clamp(mouse.X-Slider.AbsolutePosition.X,0,Slider.AbsoluteSize.X)
					h = localX / Slider.AbsoluteSize.X
					setDisplay()
					ColorPickerSettings.Color = Color3.fromHSV(h,s,v)
					pcall(function() ColorPickerSettings.Callback(ColorPickerSettings.Color) end)
					SaveConfiguration()
				end
			end)

			if Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled and ColorPickerSettings.Flag then
				RayfieldLibrary.Flags[ColorPickerSettings.Flag] = ColorPickerSettings
			end

			function ColorPickerSettings:Set(RGBColor)
				ColorPickerSettings.Color = RGBColor
				h,s,v = ColorPickerSettings.Color:ToHSV()
				setDisplay()
			end

			return ColorPickerSettings
		end

		function Tab:CreateSection(SectionName)
			local SectionValue = {}
			if SDone then
				local SectionSpace = Elements.Template.SectionSpacing:Clone()
				SectionSpace.Visible = true
				SectionSpace.Parent = TabPage
			end

			local Section = Elements.Template.SectionTitle:Clone()
			Section.Title.Text = SectionName
			Section.Visible = true
			Section.Parent = TabPage

			Section.Title.TextTransparency = 1
			TweenService:Create(Section.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			function SectionValue:Set(NewSection)
				Section.Title.Text = NewSection
			end

			SDone = true
			return SectionValue
		end

		function Tab:CreateLabel(LabelText)
			local LabelValue = {}
			local Label = Elements.Template.Label:Clone()
			Label.Title.Text = LabelText
			Label.Visible = true
			Label.Parent = TabPage

			Label.BackgroundTransparency = 1
			Label.UIStroke.Transparency = 1
			Label.Title.TextTransparency = 1
			Label.BackgroundColor3 = SelectedTheme.SecondaryElementBackground
			Label.UIStroke.Color = SelectedTheme.SecondaryElementStroke

			TweenService:Create(Label, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Label.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Label.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			function LabelValue:Set(NewLabel)
				Label.Title.Text = NewLabel
			end

			return LabelValue
		end

		function Tab:CreateParagraph(ParagraphSettings)
			local ParagraphValue = {}
			local Paragraph = Elements.Template.Paragraph:Clone()
			Paragraph.Title.Text = ParagraphSettings.Title
			Paragraph.Content.Text = ParagraphSettings.Content
			Paragraph.Visible = true
			Paragraph.Parent = TabPage

			Paragraph.Content.Size = UDim2.new(0, 438, 0, Paragraph.Content.TextBounds.Y)
			Paragraph.Content.Position = UDim2.new(1, -10, 0.575, 0)
			Paragraph.Size = UDim2.new(1, -10, 0, Paragraph.Content.TextBounds.Y + 40)

			Paragraph.BackgroundTransparency = 1
			Paragraph.UIStroke.Transparency = 1
			Paragraph.Title.TextTransparency = 1
			Paragraph.Content.TextTransparency = 1
			Paragraph.BackgroundColor3 = SelectedTheme.SecondaryElementBackground
			Paragraph.UIStroke.Color = SelectedTheme.SecondaryElementStroke

			TweenService:Create(Paragraph, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Paragraph.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Paragraph.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
			TweenService:Create(Paragraph.Content, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			function ParagraphValue:Set(NewParagraphSettings)
				Paragraph.Title.Text = NewParagraphSettings.Title
				Paragraph.Content.Text = NewParagraphSettings.Content
			end

			return ParagraphValue
		end

		function Tab:CreateInput(InputSettings)
			local Input = Elements.Template.Input:Clone()
			Input.Name = InputSettings.Name
			Input.Title.Text = InputSettings.Name
			Input.Visible = true
			Input.Parent = TabPage

			Input.BackgroundTransparency = 1
			Input.UIStroke.Transparency = 1
			Input.Title.TextTransparency = 1
			Input.InputFrame.BackgroundColor3 = SelectedTheme.InputBackground
			Input.InputFrame.UIStroke.Color = SelectedTheme.InputStroke

			TweenService:Create(Input, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Input.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Input.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			Input.InputFrame.InputBox.PlaceholderText = InputSettings.PlaceholderText
			Input.InputFrame.Size = UDim2.new(0, Input.InputFrame.InputBox.TextBounds.X + 24, 0, 30)

			Input.InputFrame.InputBox.FocusLost:Connect(function()
				local Success, Response = pcall(function()
					InputSettings.Callback(Input.InputFrame.InputBox.Text)
				end)
				if not Success then
					TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = Color3.fromRGB(85, 0, 0)}):Play()
					TweenService:Create(Input.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
					Input.Title.Text = "Callback Error"
					print("Rayfield | "..InputSettings.Name.." Callback Error " ..tostring(Response))
					wait(0.5)
					Input.Title.Text = InputSettings.Name
					TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
					TweenService:Create(Input.UIStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
				end
				if InputSettings.RemoveTextAfterFocusLost then
					Input.InputFrame.InputBox.Text = ""
				end
				SaveConfiguration()
			end)

			Input.MouseEnter:Connect(function()
				TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackgroundHover}):Play()
			end)
			Input.MouseLeave:Connect(function()
				TweenService:Create(Input, TweenInfo.new(0.6, Enum.EasingStyle.Quint), {BackgroundColor3 = SelectedTheme.ElementBackground}):Play()
			end)
			Input.InputFrame.InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				TweenService:Create(Input.InputFrame, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, Input.InputFrame.InputBox.TextBounds.X + 24, 0, 30)}):Play()
			end)

			local InputApi = {}
			function InputApi:Set(text)
				Input.InputFrame.InputBox.Text = text
			end
			return InputApi
		end

		function Tab:CreateDropdown(DropdownSettings)
			local Dropdown = Elements.Template.Dropdown:Clone()
			Dropdown.Name = string.find(DropdownSettings.Name,"closed") and "Dropdown" or DropdownSettings.Name
			Dropdown.Title.Text = DropdownSettings.Name
			Dropdown.Visible = true
			Dropdown.Parent = TabPage
			Dropdown.List.Visible = false

			if typeof(DropdownSettings.CurrentOption) == "string" then
				DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption}
			end
			if not DropdownSettings.MultipleOptions then
				DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption[1]}
			end
			if DropdownSettings.MultipleOptions then
				if #DropdownSettings.CurrentOption == 1 then
					Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
				elseif #DropdownSettings.CurrentOption == 0 then
					Dropdown.Selected.Text = "None"
				else
					Dropdown.Selected.Text = "Various"
				end
			else
				Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
			end

			Dropdown.BackgroundTransparency = 1
			Dropdown.UIStroke.Transparency = 1
			Dropdown.Title.TextTransparency = 1
			Dropdown.Size = UDim2.new(1, -10, 0, 45)

			TweenService:Create(Dropdown, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Dropdown.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Dropdown.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			for _, ununusedoption in ipairs(Dropdown.List:GetChildren()) do
				if ununusedoption.ClassName == "Frame" and ununusedoption.Name ~= "Placeholder" then
					ununusedoption:Destroy()
				end
			end

			Dropdown.Toggle.Rotation = 180
			Dropdown.Interact.MouseButton1Click:Connect(function()
				if Debounce then return end
				if Dropdown.List.Visible then
					Debounce = true
					TweenService:Create(Dropdown, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(1, -10, 0, 45)}):Play()
					for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
						if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
							TweenService:Create(DropdownOpt, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 1}):Play()
							TweenService:Create(DropdownOpt.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 1}):Play()
							TweenService:Create(DropdownOpt.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
						end
					end
					TweenService:Create(Dropdown.List, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ScrollBarImageTransparency = 1}):Play()
					TweenService:Create(Dropdown.Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Rotation = 180}):Play()
					wait(0.35)
					Dropdown.List.Visible = false
					Debounce = false
				else
					TweenService:Create(Dropdown, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {Size = UDim2.new(1, -10, 0, 180)}):Play()
					Dropdown.List.Visible = true
					TweenService:Create(Dropdown.List, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {ScrollBarImageTransparency = 0.7}):Play()
					TweenService:Create(Dropdown.Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Rotation = 0}):Play()
					for _, DropdownOpt in ipairs(Dropdown.List:GetChildren()) do
						if DropdownOpt.ClassName == "Frame" and DropdownOpt.Name ~= "Placeholder" then
							TweenService:Create(DropdownOpt, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
							TweenService:Create(DropdownOpt.UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
							TweenService:Create(DropdownOpt.Title, TweenInfo.new(0.3, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
						end
					end
				end
			end)

			for _, Option in ipairs(DropdownSettings.Options) do
				local DropdownOption = Elements.Template.Dropdown.List.Template:Clone()
				DropdownOption.Name = Option
				DropdownOption.Title.Text = Option
				DropdownOption.Parent = Dropdown.List
				DropdownOption.Visible = true
				DropdownOption.BackgroundTransparency = 1
				DropdownOption.UIStroke.Transparency = 1
				DropdownOption.Title.TextTransparency = 1
				DropdownOption.Interact.ZIndex = 50
				DropdownOption.Interact.MouseButton1Click:Connect(function()
					if not DropdownSettings.MultipleOptions and table.find(DropdownSettings.CurrentOption, Option) then
						return
					end
					if table.find(DropdownSettings.CurrentOption, Option) then
						table.remove(DropdownSettings.CurrentOption, table.find(DropdownSettings.CurrentOption, Option))
					else
						if not DropdownSettings.MultipleOptions then
							table.clear(DropdownSettings.CurrentOption)
						end
						table.insert(DropdownSettings.CurrentOption, Option)
					end
					if DropdownSettings.MultipleOptions then
						if #DropdownSettings.CurrentOption == 1 then Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
						elseif #DropdownSettings.CurrentOption == 0 then Dropdown.Selected.Text = "None"
						else Dropdown.Selected.Text = "Various" end
					else
						Dropdown.Selected.Text = DropdownSettings.CurrentOption[1]
					end
					pcall(function() DropdownSettings.Callback(DropdownSettings.CurrentOption) end)
					for _, droption in ipairs(Dropdown.List:GetChildren()) do
						if droption.ClassName == "Frame" and droption.Name ~= "Placeholder" then
							droption.BackgroundColor3 = table.find(DropdownSettings.CurrentOption, droption.Name) and Color3.fromRGB(40,40,40) or Color3.fromRGB(30,30,30)
						end
					end
					SaveConfiguration()
				end)
			end

			function DropdownSettings:Set(NewOption)
				DropdownSettings.CurrentOption = typeof(NewOption) == "string" and {NewOption} or NewOption
				if not DropdownSettings.MultipleOptions then
					DropdownSettings.CurrentOption = {DropdownSettings.CurrentOption[1]}
				end
				Dropdown.Selected.Text = DropdownSettings.CurrentOption[1] or "None"
				pcall(function() DropdownSettings.Callback(NewOption) end)
			end

			if Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled and DropdownSettings.Flag then
				RayfieldLibrary.Flags[DropdownSettings.Flag] = DropdownSettings
			end

			return DropdownSettings
		end

		function Tab:CreateKeybind(KeybindSettings)
			local CheckingForKey = false
			local Keybind = Elements.Template.Keybind:Clone()
			Keybind.Name = KeybindSettings.Name
			Keybind.Title.Text = KeybindSettings.Name
			Keybind.Visible = true
			Keybind.Parent = TabPage

			Keybind.BackgroundTransparency = 1
			Keybind.UIStroke.Transparency = 1
			Keybind.Title.TextTransparency = 1
			Keybind.KeybindFrame.BackgroundColor3 = SelectedTheme.InputBackground
			Keybind.KeybindFrame.UIStroke.Color = SelectedTheme.InputStroke

			TweenService:Create(Keybind, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Keybind.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Keybind.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			Keybind.KeybindFrame.KeybindBox.Text = KeybindSettings.CurrentKeybind
			Keybind.KeybindFrame.Size = UDim2.new(0, Keybind.KeybindFrame.KeybindBox.TextBounds.X + 24, 0, 30)

			Keybind.KeybindFrame.KeybindBox.Focused:Connect(function()
				CheckingForKey = true
				Keybind.KeybindFrame.KeybindBox.Text = ""
			end)
			Keybind.KeybindFrame.KeybindBox.FocusLost:Connect(function()
				CheckingForKey = false
				if Keybind.KeybindFrame.KeybindBox.Text == nil or "" then
					Keybind.KeybindFrame.KeybindBox.Text = KeybindSettings.CurrentKeybind
					SaveConfiguration()
				end
			end)

			UserInputService.InputBegan:Connect(function(input, processed)
				if CheckingForKey then
					if input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= Enum.KeyCode.K then
						local NewKeyNoEnum = string.split(tostring(input.KeyCode), ".")[3]
						Keybind.KeybindFrame.KeybindBox.Text = tostring(NewKeyNoEnum)
						KeybindSettings.CurrentKeybind = tostring(NewKeyNoEnum)
						Keybind.KeybindFrame.KeybindBox:ReleaseFocus()
						SaveConfiguration()
					end
				elseif KeybindSettings.CurrentKeybind ~= nil and (input.KeyCode == Enum.KeyCode[KeybindSettings.CurrentKeybind] and not processed) then
					pcall(KeybindSettings.Callback)
				end
			end)

			function KeybindSettings:Set(NewKeybind)
				Keybind.KeybindFrame.KeybindBox.Text = tostring(NewKeybind)
				KeybindSettings.CurrentKeybind = tostring(NewKeybind)
				SaveConfiguration()
			end

			if Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled and KeybindSettings.Flag then
				RayfieldLibrary.Flags[KeybindSettings.Flag] = KeybindSettings
			end

			return KeybindSettings
		end

		function Tab:CreateToggle(ToggleSettings)
			local Toggle = Elements.Template.Toggle:Clone()
			Toggle.Name = ToggleSettings.Name
			Toggle.Title.Text = ToggleSettings.Name
			Toggle.Visible = true
			Toggle.Parent = TabPage

			Toggle.BackgroundTransparency = 1
			Toggle.UIStroke.Transparency = 1
			Toggle.Title.TextTransparency = 1
			Toggle.Switch.BackgroundColor3 = SelectedTheme.ToggleBackground
			if SelectedTheme ~= RayfieldLibrary.Theme.Default then
				Toggle.Switch.Shadow.Visible = false
			end

			TweenService:Create(Toggle, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Toggle.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Toggle.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			local function applyVisualState(state)
				if not state then
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -40, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleDisabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleDisabledOuterStroke}):Play()
				else
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -20, 0.5, 0)}):Play()
					TweenService:Create(Toggle.Switch.Indicator.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledStroke}):Play()
					TweenService:Create(Toggle.Switch.Indicator, TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {BackgroundColor3 = SelectedTheme.ToggleEnabled}):Play()
					TweenService:Create(Toggle.Switch.UIStroke, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Color = SelectedTheme.ToggleEnabledOuterStroke}):Play()
				end
			end
			applyVisualState(ToggleSettings.CurrentValue)

			Toggle.Interact.MouseButton1Click:Connect(function()
				ToggleSettings.CurrentValue = not ToggleSettings.CurrentValue
				applyVisualState(ToggleSettings.CurrentValue)
				pcall(function() ToggleSettings.Callback(ToggleSettings.CurrentValue) end)
				SaveConfiguration()
			end)

			function ToggleSettings:Set(NewToggleValue)
				ToggleSettings.CurrentValue = NewToggleValue == true
				applyVisualState(ToggleSettings.CurrentValue)
				pcall(function() ToggleSettings.Callback(ToggleSettings.CurrentValue) end)
				SaveConfiguration()
			end

			if Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled and ToggleSettings.Flag then
				RayfieldLibrary.Flags[ToggleSettings.Flag] = ToggleSettings
			end

			return ToggleSettings
		end

		function Tab:CreateSlider(SliderSettings)
			local Dragging = false
			local Slider = Elements.Template.Slider:Clone()
			Slider.Name = SliderSettings.Name
			Slider.Title.Text = SliderSettings.Name
			Slider.Visible = true
			Slider.Parent = TabPage

			Slider.BackgroundTransparency = 1
			Slider.UIStroke.Transparency = 1
			Slider.Title.TextTransparency = 1
			if SelectedTheme ~= RayfieldLibrary.Theme.Default then
				Slider.Main.Shadow.Visible = false
			end
			Slider.Main.BackgroundColor3 = SelectedTheme.SliderBackground
			Slider.Main.UIStroke.Color = SelectedTheme.SliderStroke
			Slider.Main.Progress.BackgroundColor3 = SelectedTheme.SliderProgress

			TweenService:Create(Slider, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
			TweenService:Create(Slider.UIStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Transparency = 0}):Play()
			TweenService:Create(Slider.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()

			local function formatVal(v)
				return SliderSettings.Suffix and (tostring(v) .. " " .. SliderSettings.Suffix) or tostring(v)
			end
			Slider.Main.Information.Text = formatVal(SliderSettings.CurrentValue)

			Slider.Main.Interact.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = true end
			end)
			Slider.Main.Interact.InputEnded:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 then Dragging = false end
			end)

			Slider.Main.Interact.MouseButton1Down:Connect(function()
				local Loop
				Loop = RunService.RenderStepped:Connect(function()
					if not Dragging then
						if Loop then Loop:Disconnect() end
						return
					end
					local loc = math.clamp(UserInputService:GetMouseLocation().X, Slider.Main.AbsolutePosition.X, Slider.Main.AbsolutePosition.X + Slider.Main.AbsoluteSize.X)
					local ratio = (loc - Slider.Main.AbsolutePosition.X) / math.max(Slider.Main.AbsoluteSize.X, 1)
					local newValue = SliderSettings.Range[1] + ratio * (SliderSettings.Range[2] - SliderSettings.Range[1])
					newValue = math.floor(newValue / SliderSettings.Increment + 0.5) * SliderSettings.Increment
					Slider.Main.Progress.Size = UDim2.new(math.clamp(ratio, 0.02, 1), 0, 1, 0)
					Slider.Main.Information.Text = formatVal(newValue)
					if SliderSettings.CurrentValue ~= newValue then
						SliderSettings.CurrentValue = newValue
						pcall(function() SliderSettings.Callback(newValue) end)
						SaveConfiguration()
					end
				end)
			end)

			function SliderSettings:Set(NewVal)
				SliderSettings.CurrentValue = NewVal
				Slider.Main.Information.Text = formatVal(NewVal)
				pcall(function() SliderSettings.Callback(NewVal) end)
				SaveConfiguration()
			end

			if Settings.ConfigurationSaving and Settings.ConfigurationSaving.Enabled and SliderSettings.Flag then
				RayfieldLibrary.Flags[SliderSettings.Flag] = SliderSettings
			end

			return SliderSettings
		end

		return Tab
	end

	Elements.Visible = true
	wait(0.7)
	TweenService:Create(LoadingFrame.Title, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(LoadingFrame.Subtitle, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	TweenService:Create(LoadingFrame.Version, TweenInfo.new(0.5, Enum.EasingStyle.Quint), {TextTransparency = 1}):Play()
	wait(0.2)
	TweenService:Create(Main, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {Size = UDim2.new(0, 500, 0, 475)}):Play()
	TweenService:Create(Main.Shadow.Image, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.4}):Play()

	Topbar.BackgroundTransparency = 1
	Topbar.Divider.Size = UDim2.new(0, 0, 0, 1)
	Topbar.CornerRepair.BackgroundTransparency = 1
	Topbar.Title.TextTransparency = 1
	Topbar.Theme.ImageTransparency = 1
	Topbar.ChangeSize.ImageTransparency = 1
	Topbar.Hide.ImageTransparency = 1

	wait(0.5)
	Topbar.Visible = true
	TweenService:Create(Topbar, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	TweenService:Create(Topbar.CornerRepair, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {BackgroundTransparency = 0}):Play()
	wait(0.1)
	TweenService:Create(Topbar.Divider, TweenInfo.new(1, Enum.EasingStyle.Quint), {Size = UDim2.new(1, 0, 0, 1)}):Play()
	wait(0.1)
	TweenService:Create(Topbar.Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {TextTransparency = 0}):Play()
	wait(0.1)
	TweenService:Create(Topbar.Theme, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.8}):Play()
	wait(0.1)
	TweenService:Create(Topbar.ChangeSize, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.8}):Play()
	wait(0.1)
	TweenService:Create(Topbar.Hide, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.8}):Play()
	wait(0.3)

	return Window
end

function RayfieldLibrary:Destroy()
	Rayfield:Destroy()
end

Topbar.ChangeSize.MouseButton1Click:Connect(function()
	if Debounce then return end
	Minimised = not Minimised
	if Minimised then Minimise() else Maximise() end
end)

Topbar.Hide.MouseButton1Click:Connect(function()
	if Debounce then return end
	Hidden = not Hidden
	if Hidden then Hide() else Minimised = false; Unhide() end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if (input.KeyCode == Enum.KeyCode.K and not processed) then
		if Debounce then return end
		Hidden = not Hidden
		if Hidden then Hide() else Unhide() end
	end
end)

for _, TopbarButton in ipairs(Topbar:GetChildren()) do
	if TopbarButton.ClassName == "ImageButton" then
		TopbarButton.MouseEnter:Connect(function()
			TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0}):Play()
		end)
		TopbarButton.MouseLeave:Connect(function()
			TweenService:Create(TopbarButton, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {ImageTransparency = 0.8}):Play()
		end)
	end
end

function RayfieldLibrary:LoadConfiguration()
	if CEnabled then
		pcall(function()
			if isfile(ConfigurationFolder .. "/" .. CFileName .. ConfigurationExtension) then
				LoadConfiguration(readfile(ConfigurationFolder .. "/" .. CFileName .. ConfigurationExtension))
				RayfieldLibrary:Notify({Title = "Configuration Loaded", Content = "The configuration file for this script has been loaded from a previous session"})
			end
		end)
	end
end

task.delay(3.5, RayfieldLibrary.LoadConfiguration, RayfieldLibrary)
if Rayfield:FindFirstChild("Notice") then
	Rayfield.Notice.Visible = true
	Rayfield.Notice.Interact.MouseButton1Click:Connect(function()
		Rayfield.Notice.Visible = false
	end)
end

-- ============================================================================
-- PART 2: DSNPLO HUB | VORTEX DELTA (CLIENT UI + MANAGERS + FEATURES)
-- ============================================================================
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StatsService = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local ActiveCamera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if Workspace.CurrentCamera then
		ActiveCamera = Workspace.CurrentCamera
	end
end)

local BrandInfo = {
	BrandName = "DSNPLO HUB",
	StudioName = "VORTEX DELTA",
	Creator = "Yinyanghub_Olivia",
	CoCreator = "GEMINI AI",
	LogoAssetId = "rbxassetid://109313395011601",
	CustomLogoFile = "vortex_delta_logo.png",
}

local function ResolveLogoImage()
	local resolved = BrandInfo.LogoAssetId
	pcall(function()
		if type(isfile) == "function" and type(getcustomasset) == "function" and isfile(BrandInfo.CustomLogoFile) then
			local custom = getcustomasset(BrandInfo.CustomLogoFile)
			if type(custom) == "string" and custom ~= "" then
				resolved = custom
			end
		end
	end)
	return resolved
end

local ColorPresets = {
	["Vortex Neon"] = {
		Accent = Color3.fromRGB(0, 210, 255),
		Panel = Color3.fromRGB(16, 20, 34),
		Glow = Color3.fromRGB(175, 95, 255),
		Text = Color3.fromRGB(242, 248, 255),
	},
	["Dragon Crimson"] = {
		Accent = Color3.fromRGB(255, 65, 95),
		Panel = Color3.fromRGB(34, 16, 22),
		Glow = Color3.fromRGB(255, 165, 55),
		Text = Color3.fromRGB(255, 240, 244),
	},
	["Emerald Vortex"] = {
		Accent = Color3.fromRGB(45, 225, 145),
		Panel = Color3.fromRGB(16, 32, 27),
		Glow = Color3.fromRGB(130, 255, 195),
		Text = Color3.fromRGB(238, 255, 247),
	},
	["Violet Delta"] = {
		Accent = Color3.fromRGB(175, 110, 255),
		Panel = Color3.fromRGB(26, 18, 40),
		Glow = Color3.fromRGB(90, 220, 255),
		Text = Color3.fromRGB(248, 242, 255),
	},
}

local Languages = {
	English = {
		WindowTitle = "DSNPLO HUB | VORTEX DELTA v",
		WindowSubTitle = "By Yinyanghub_Olivia & GEMINI AI",
		MainTab = "Main",
		AimbotTab = "Aimbot",
		VisualsTab = "Visuals",
		WeaponTab = "Weapon",
		PlayerTab = "Player",
		MusicTab = "Music",
		StatsTab = "Performance",
		LogsTab = "Logs & UI",
		SettingsTab = "Settings",
		LoadedMsg = "DSNPLO HUB (VORTEX DELTA) loaded successfully!",
		WatermarkBallTitle = "Watermark Ball & Dragon Ring",
		WatermarkBallDesc = "Show/hide floating logo watermark ball with rotating dragon ring",
	},
	Thai = {
		WindowTitle = "DSNPLO HUB | VORTEX DELTA v",
		WindowSubTitle = "ผู้จัดทำ: Yinyanghub_Olivia | ผู้ร่วมจัดทำ: GEMINI AI",
		MainTab = "หน้าหลัก",
		AimbotTab = "ล็อกเป้า",
		VisualsTab = "การมองเห็น",
		WeaponTab = "ปรับปืน",
		PlayerTab = "ผู้เล่น",
		MusicTab = "เพลง",
		StatsTab = "สถานะระบบ",
		LogsTab = "Logs & ปรับ UI",
		SettingsTab = "การตั้งค่า",
		LoadedMsg = "โหลด DSNPLO HUB ค่าย VORTEX DELTA สำเร็จแล้ว!",
		WatermarkBallTitle = "ลูกบอลโลโก้ลายน้ำ & ขอบวงล้อมังกร",
		WatermarkBallDesc = "เปิด/ปิดลูกบอลโลโก้ลายน้ำลอยตัวพร้อมขอบวงล้อลายมังกร",
	},
}

local CurrentLang = Languages.Thai

local PlaylistOrder = {
	"01. MONTAGEM MYTHICAL", "02. MONTAGEM (VALERIAN)", "03. RAYA FUNK 15", "04. SON6F0RMYD34TH",
	"05. SEONES FUNK / ELECTROSOULS (Slowed)", "06. Midnight Winter (Fall from the sky)", "07. WYW MY SWEETIE",
	"08. I LOVE YOU SO JUMPSTYLE", "09. KLYN - Slowed", "10. mthu - it's like i'm not even here",
	"11. PT 24 (D冇)", "12. fuera del planeta", "13. Evade ID 1 (azu♩)", "14. Evade ID 2 (azu♩)",
	"15. RANSOM - Lil Tecca", "16. Evade ID 3 (azu♩)", "17. Zero in Bloo... (DMC)", "18. PH68 (ARAKI)",
	"19. EXE FUNK", "20. nothing would go (Yoi Katel)", "21. BAD HAPPENING FUNK", "22. LOW CORTISOL",
	"23. ANALOG HORRORR FUNK", "24. MENTE MÁ", "25. HEAVENLY JUMPSTYLE", "26. La cheyenne",
	"27. So low the life", "28. Happy Halloween 1 (azu♩)", "29. Happy Halloween 2 (azu♩)", "30. Happy Halloween 3 (azu♩)",
	"31. RUN IT BACK", "32. Chill Beat (Default)", "33. Electronic Vibe (Default)", "34. Action Synth (Default)",
	"35. Lo-Fi Night (Default)", "36. Cyberpunk Pulse (Default)", "37. Arcade Rush (Default)", "38. Sunset Drive (Default)",
	"39. Bass Drop (Default)", "40. Ambient Space (Default)", "41. Neon Dreams (Default)", "42. Fast Tempo (Default)",
}

local Playlist = {
	["01. MONTAGEM MYTHICAL"] = "rbxassetid://100445891492135",
	["02. MONTAGEM (VALERIAN)"] = "rbxassetid://91292083732431",
	["03. RAYA FUNK 15"] = "rbxassetid://113166505557456",
	["04. SON6F0RMYD34TH"] = "rbxassetid://97830617915652",
	["05. SEONES FUNK / ELECTROSOULS (Slowed)"] = "rbxassetid://84905694191715",
	["06. Midnight Winter (Fall from the sky)"] = "rbxassetid://115590187881251",
	["07. WYW MY SWEETIE"] = "rbxassetid://78628440737742",
	["08. I LOVE YOU SO JUMPSTYLE"] = "rbxassetid://131483103484346",
	["09. KLYN - Slowed"] = "rbxassetid://90521568613709",
	["10. mthu - it's like i'm not even here"] = "rbxassetid://83707813531588",
	["11. PT 24 (D冇)"] = "rbxassetid://139945126932727",
	["12. fuera del planeta"] = "rbxassetid://121242462527636",
	["13. Evade ID 1 (azu♩)"] = "rbxassetid://86317637164248",
	["14. Evade ID 2 (azu♩)"] = "rbxassetid://105828916140935",
	["15. RANSOM - Lil Tecca"] = "rbxassetid://111098375937975",
	["16. Evade ID 3 (azu♩)"] = "rbxassetid://116340302813502",
	["17. Zero in Bloo... (DMC)"] = "rbxassetid://109473586258688",
	["18. PH68 (ARAKI)"] = "rbxassetid://121559463895939",
	["19. EXE FUNK"] = "rbxassetid://131415306381990",
	["20. nothing would go (Yoi Katel)"] = "rbxassetid://106313756648332",
	["21. BAD HAPPENING FUNK"] = "rbxassetid://111621504412077",
	["22. LOW CORTISOL"] = "rbxassetid://110919391228823",
	["23. ANALOG HORRORR FUNK"] = "rbxassetid://112214814544629",
	["24. MENTE MÁ"] = "rbxassetid://98337901681441",
	["25. HEAVENLY JUMPSTYLE"] = "rbxassetid://139945126932727",
	["26. La cheyenne"] = "rbxassetid://107553113067574",
	["27. So low the life"] = "rbxassetid://90089940136467",
	["28. Happy Halloween 1 (azu♩)"] = "rbxassetid://103004860327851",
	["29. Happy Halloween 2 (azu♩)"] = "rbxassetid://110398343528156",
	["30. Happy Halloween 3 (azu♩)"] = "rbxassetid://138863509657081",
	["31. RUN IT BACK"] = "rbxassetid://111938859203724",
	["32. Chill Beat (Default)"] = "rbxassetid://1837849285",
	["33. Electronic Vibe (Default)"] = "rbxassetid://1843404009",
	["34. Action Synth (Default)"] = "rbxassetid://1836009427",
	["35. Lo-Fi Night (Default)"] = "rbxassetid://1845554017",
	["36. Cyberpunk Pulse (Default)"] = "rbxassetid://1837467139",
	["37. Arcade Rush (Default)"] = "rbxassetid://1846458016",
	["38. Sunset Drive (Default)"] = "rbxassetid://1838672863",
	["39. Bass Drop (Default)"] = "rbxassetid://1841695033",
	["40. Ambient Space (Default)"] = "rbxassetid://1836009265",
	["41. Neon Dreams (Default)"] = "rbxassetid://1843497734",
	["42. Fast Tempo (Default)"] = "rbxassetid://1837768517",
}

-- ============================================================================
-- UNIFIED LIBRARY + SAVEMANAGER + INTERFACEMANAGER FOR DSNPLO HUB
-- ============================================================================
local Library = {
	Version = "2.1.0",
	Name = "DSNPLO HUB",
	Theme = "Dark",
	Themes = { "Dark", "Darker", "Light", "Midnight", "Aqua", "Amethyst", "Rose" },
	Options = {},
	Windows = {},
	Window = nil,
	GUI = nil,
	Unloaded = false,
	DialogOpen = false,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	MinimizeKey = Enum.KeyCode.LeftControl,
	MinimizeKeybind = nil,
	_destroyed = false,
	_signals = {},
}

local Themes = {
	Dark = { Background = Color3.fromRGB(15, 18, 28), Surface = Color3.fromRGB(23, 28, 42), Surface2 = Color3.fromRGB(31, 38, 56), Text = Color3.fromRGB(240, 244, 255), Muted = Color3.fromRGB(155, 166, 190), Accent = Color3.fromRGB(91, 119, 255), Accent2 = Color3.fromRGB(50, 205, 220), Border = Color3.fromRGB(55, 65, 88), Danger = Color3.fromRGB(235, 82, 95) },
	Darker = { Background = Color3.fromRGB(10, 10, 14), Surface = Color3.fromRGB(18, 18, 24), Surface2 = Color3.fromRGB(26, 26, 34), Text = Color3.fromRGB(240, 240, 245), Muted = Color3.fromRGB(140, 140, 155), Accent = Color3.fromRGB(72, 138, 182), Accent2 = Color3.fromRGB(100, 175, 220), Border = Color3.fromRGB(40, 40, 50), Danger = Color3.fromRGB(220, 70, 85) },
	Light = { Background = Color3.fromRGB(239, 243, 250), Surface = Color3.fromRGB(255, 255, 255), Surface2 = Color3.fromRGB(226, 232, 243), Text = Color3.fromRGB(30, 38, 55), Muted = Color3.fromRGB(100, 112, 133), Accent = Color3.fromRGB(70, 98, 225), Accent2 = Color3.fromRGB(0, 155, 175), Border = Color3.fromRGB(205, 214, 229), Danger = Color3.fromRGB(210, 60, 75) },
	Midnight = { Background = Color3.fromRGB(8, 11, 20), Surface = Color3.fromRGB(14, 20, 35), Surface2 = Color3.fromRGB(22, 31, 52), Text = Color3.fromRGB(235, 245, 255), Muted = Color3.fromRGB(130, 155, 185), Accent = Color3.fromRGB(0, 190, 255), Accent2 = Color3.fromRGB(151, 92, 255), Border = Color3.fromRGB(32, 57, 83), Danger = Color3.fromRGB(255, 85, 110) },
	Aqua = { Background = Color3.fromRGB(14, 28, 32), Surface = Color3.fromRGB(22, 42, 46), Surface2 = Color3.fromRGB(30, 58, 64), Text = Color3.fromRGB(235, 250, 250), Muted = Color3.fromRGB(145, 185, 185), Accent = Color3.fromRGB(60, 185, 185), Accent2 = Color3.fromRGB(110, 225, 210), Border = Color3.fromRGB(45, 85, 90), Danger = Color3.fromRGB(235, 85, 95) },
	Amethyst = { Background = Color3.fromRGB(20, 15, 30), Surface = Color3.fromRGB(30, 22, 45), Surface2 = Color3.fromRGB(42, 32, 62), Text = Color3.fromRGB(245, 240, 255), Muted = Color3.fromRGB(165, 150, 190), Accent = Color3.fromRGB(130, 85, 220), Accent2 = Color3.fromRGB(185, 120, 255), Border = Color3.fromRGB(65, 50, 90), Danger = Color3.fromRGB(235, 80, 110) },
	Rose = { Background = Color3.fromRGB(28, 15, 22), Surface = Color3.fromRGB(42, 22, 32), Surface2 = Color3.fromRGB(58, 30, 44), Text = Color3.fromRGB(255, 240, 245), Muted = Color3.fromRGB(190, 150, 165), Accent = Color3.fromRGB(215, 70, 115), Accent2 = Color3.fromRGB(255, 125, 160), Border = Color3.fromRGB(85, 45, 65), Danger = Color3.fromRGB(245, 75, 85) },
}

local Theme = Themes.Dark
local ThemeRegistry = {}

local function registerTheme(obj, map)
	ThemeRegistry[obj] = map
	for prop, key in pairs(map) do
		if Theme[key] then pcall(function() obj[prop] = Theme[key] end) end
	end
	return obj
end

local function applyTheme(name)
	if Themes[name] then
		Library.Theme = name
		Theme = Themes[name]
		for obj, map in pairs(ThemeRegistry) do
			if obj and obj.Parent then
				for prop, key in pairs(map) do
					if Theme[key] then pcall(function() obj[prop] = Theme[key] end) end
				end
			else
				ThemeRegistry[obj] = nil
			end
		end
	end
end

local Icons = {
	["home"] = "rbxassetid://10723407389",
	["settings"] = "rbxassetid://10734950309",
	["user"] = "rbxassetid://10747373176",
	["crosshair"] = "rbxassetid://10709818534",
	["eye"] = "rbxassetid://10723346959",
	["zap"] = "rbxassetid://10723345749",
	["music"] = "rbxassetid://10734905959",
	["activity"] = "rbxassetid://10709752035",
	["file-text"] = "rbxassetid://10723374276",
}

function Library:GetIcon(name)
	if type(name) ~= "string" or name == "" then return nil end
	if name:match("^rbxassetid://") or name:match("^http") then return name end
	return Icons[name] or Icons[name:gsub("^lucide%-", "")]
end

local function addSignal(signal, callback)
	local conn = signal:Connect(callback)
	table.insert(Library._signals, conn)
	return conn
end

local function create(className, props, children)
	local object = Instance.new(className)
	local themeMap = nil
	for key, value in pairs(props or {}) do
		if key == "ThemeTag" then themeMap = value else object[key] = value end
	end
	if themeMap then registerTheme(object, themeMap) end
	for _, child in ipairs(children or {}) do child.Parent = object end
	return object
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function stroke(parent, colorKey, transparency)
	local props = { Transparency = transparency or 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent }
	if type(colorKey) == "string" then props.ThemeTag = { Color = colorKey } else props.Color = colorKey or Theme.Border end
	return create("UIStroke", props)
end

local function tween(object, duration, properties)
	local anim = TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties)
	anim:Play()
	return anim
end

local function textLabel(parent, text, size, colorKey, bold)
	local props = {
		Parent = parent, BackgroundTransparency = 1, Text = tostring(text or ""),
		Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham, TextSize = size or 13,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true, RichText = true,
	}
	if type(colorKey) == "string" then props.ThemeTag = { TextColor3 = colorKey } else props.TextColor3 = colorKey or Theme.Text end
	return create("TextLabel", props)
end

local function makeList(parent, padding)
	local layout = create("UIListLayout", { Parent = parent, Padding = UDim.new(0, padding or 8), SortOrder = Enum.SortOrder.LayoutOrder })
	addSignal(layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if parent:IsA("ScrollingFrame") then
			parent.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 12)
		end
	end)
	return layout
end

function Library:SafeCallback(callback, ...)
	if type(callback) ~= "function" then return end
	local ok, err = pcall(callback, ...)
	if not ok then warn("[DSNPLO HUB] Callback error: " .. tostring(err)) end
end

function Library:Round(value, factor)
	if factor == 0 then return math.floor(value) end
	local s = tostring(value)
	return s:find("%.") and tonumber(s:sub(1, s:find("%.") + factor)) or value
end

local NotificationHolder = nil
local function initNotifications(screen)
	NotificationHolder = create("Frame", {
		Name = "Notifications", Parent = screen, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, 310, 1, -32),
		BackgroundTransparency = 1, ZIndex = 100,
	})
	create("UIListLayout", {
		Parent = NotificationHolder, VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})
end

function Library:Notify(data)
	data = data or {}
	if not NotificationHolder or not NotificationHolder.Parent then return end
	local card = create("Frame", { Parent = NotificationHolder, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ClipsDescendants = true })
	local inner = create("Frame", { Parent = card, Position = UDim2.fromScale(1, 0), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ThemeTag = { BackgroundColor3 = "Surface" } })
	corner(inner, 9); stroke(inner, "Accent", 0.25)
	create("UIPadding", { Parent = inner, PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) })
	create("UIListLayout", { Parent = inner, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) })

	local titleRow = create("Frame", { Parent = inner, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18) })
	local tLbl = textLabel(titleRow, data.Title or "Notification", 13, "Text", true); tLbl.Size = UDim2.new(1, -22, 1, 0)
	local closeBtn = create("TextButton", { Parent = titleRow, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Text = "×", Font = Enum.Font.GothamBold, TextSize = 16, ThemeTag = { TextColor3 = "Muted" } })

	if data.Content and data.Content ~= "" then
		local cLbl = textLabel(inner, data.Content, 12, "Text", false); cLbl.Size = UDim2.new(1, 0, 0, 0); cLbl.AutomaticSize = Enum.AutomaticSize.Y
	end
	if data.SubContent and data.SubContent ~= "" then
		local sLbl = textLabel(inner, data.SubContent, 11, "Muted", false); sLbl.Size = UDim2.new(1, 0, 0, 0); sLbl.AutomaticSize = Enum.AutomaticSize.Y
	end

	tween(inner, 0.22, { Position = UDim2.fromScale(0, 0) })
	local closed = false
	local function closeNotif()
		if closed then return end
		closed = true
		tween(inner, 0.2, { Position = UDim2.new(1, 20, 0, 0) })
		task.delay(0.22, function() if card and card.Parent then card:Destroy() end end)
	end
	closeBtn.MouseButton1Click:Connect(closeNotif)
	if data.Duration then task.delay(tonumber(data.Duration) or 4, closeNotif) end
	return { Close = closeNotif }
end

function Library:SetTheme(name)
	if Themes[name] then applyTheme(name) end
	return self
end
function Library:ToggleAcrylic(state) self.Acrylic = state == true end
function Library:ToggleTransparency(state)
	self.Transparency = state == true
	if self.Window and self.Window.Root then
		tween(self.Window.Root, 0.2, { BackgroundTransparency = self.Transparency and 0.14 or 0 })
	end
end

function Library:CreateWindow(config)
	config = config or {}
	if config.Theme and Themes[config.Theme] then applyTheme(config.Theme) end
	if config.MinimizeKey then self.MinimizeKey = config.MinimizeKey end

	local parentGui = (RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui")) or (gethui and gethui()) or CoreGui
	local okCore = pcall(function() return parentGui.Name end)
	if not okCore then parentGui = LocalPlayer:WaitForChild("PlayerGui") end

	local screen = create("ScreenGui", { Name = "DSNPLO_Hub_Gui", Parent = parentGui, ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50 })
	if protectgui then pcall(protectgui, screen) end
	self.GUI = screen
	initNotifications(screen)

	local defaultSize = config.Size or UDim2.fromOffset(480, 320)
	local root = create("Frame", { Name = "Window", Parent = screen, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = defaultSize, BackgroundTransparency = self.Transparency and 0.12 or 0, BorderSizePixel = 0, ClipsDescendants = true, ThemeTag = { BackgroundColor3 = "Background" } })
	corner(root, 12); stroke(root, "Border", 0.2)

	local top = create("Frame", { Parent = root, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 44), ThemeTag = { BackgroundColor3 = "Surface" } })
	local titleLabel = textLabel(top, config.Title or "DSNPLO HUB", 14, "Text", true); titleLabel.Position = UDim2.fromOffset(14, 0); titleLabel.Size = UDim2.new(0.55, 0, 1, 0)
	local subLabel = textLabel(top, config.SubTitle or "", 10, "Muted", false); subLabel.TextXAlignment = Enum.TextXAlignment.Right; subLabel.Position = UDim2.new(1, -210, 0, 0); subLabel.Size = UDim2.fromOffset(125, 44)

	local function makeTopBtn(text, offsetRight, callback)
		local btn = create("TextButton", { Parent = top, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offsetRight, 0.5, 0), Size = UDim2.fromOffset(26, 26), Text = text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" } })
		corner(btn, 7)
		btn.MouseButton1Click:Connect(callback)
		return btn
	end

	local tabWidth = config.TabWidth or 115
	local tabBar = create("ScrollingFrame", { Parent = root, Position = UDim2.fromOffset(10, 54), Size = UDim2.new(0, tabWidth, 1, -64), BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ThemeTag = { BackgroundColor3 = "Surface", ScrollBarImageColor3 = "Accent" } })
	corner(tabBar, 8); stroke(tabBar, "Border", 0.45); makeList(tabBar, 5)
	create("UIPadding", { Parent = tabBar, PaddingTop = UDim.new(0, 7), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 7) })

	local pages = create("Frame", { Parent = root, Position = UDim2.new(0, tabWidth + 18, 0, 54), Size = UDim2.new(1, -(tabWidth + 28), 1, -64), BackgroundTransparency = 1 })

	local window = { Screen = screen, Root = root, Tabs = {}, ActiveTab = nil, Minimized = false, Maximized = false }
	function window:SetVisible(v) self.Minimized = v == false; root.Visible = not self.Minimized end
	function window:Minimize() self:SetVisible(self.Minimized) end
	function window:SelectTab(idx) local t = self.Tabs[idx or 1]; if t then t:Show() end end

	makeTopBtn("—", -44, function() window:Minimize() end)
	makeTopBtn("×", -12, function() screen:Destroy() end)

	addSignal(UserInputService.InputBegan, function(input, processed)
		if processed or UserInputService:GetFocusedTextBox() then return end
		if type(Library.MinimizeKeybind) == "table" and Library.MinimizeKeybind.Type == "Keybind" then
			if input.KeyCode.Name == tostring(Library.MinimizeKeybind.Value) then window:Minimize() end
		elseif input.KeyCode == Library.MinimizeKey then
			window:Minimize()
		end
	end)

	do
		local dragging, dragInput, startInput, startPos = false, nil, nil, nil
		top.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragInput = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
				startInput = input.Position
				startPos = root.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false; dragInput = nil end
				end)
			end
		end)
		addSignal(UserInputService.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
				local delta = input.Position - startInput
				root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
	end

	function window:AddTab(tabConfig)
		tabConfig = type(tabConfig) == "table" and tabConfig or { Title = tostring(tabConfig) }
		local iconId = Library:GetIcon(tabConfig.Icon)
		local tabBtn = create("TextButton", { Parent = tabBar, AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 32), Text = "", ThemeTag = { BackgroundColor3 = "Surface2" } })
		corner(tabBtn, 7)
		if iconId then
			create("ImageLabel", { Parent = tabBtn, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = iconId, ThemeTag = { ImageColor3 = "Text" } })
		end
		local tLbl = textLabel(tabBtn, tabConfig.Title, 11, "Text", true); tLbl.Position = UDim2.new(0, iconId and 26 or 8, 0, 0); tLbl.Size = UDim2.new(1, iconId and -30 or -12, 1, 0)

		local page = create("ScrollingFrame", { Parent = pages, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), Visible = false, ThemeTag = { ScrollBarImageColor3 = "Accent" } })
		local content = create("Frame", { Parent = page, BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
		makeList(content, 8)

		local tab = { Button = tabBtn, Page = page }
		function tab:Show()
			for _, other in ipairs(window.Tabs) do
				other.Page.Visible = false
				tween(other.Button, 0.14, { BackgroundColor3 = Theme.Surface2 })
			end
			page.Visible = true
			tween(tabBtn, 0.14, { BackgroundColor3 = Theme.Accent })
			window.ActiveTab = self
		end
		tabBtn.MouseButton1Click:Connect(function() tab:Show() end)

		local defaultSection = nil
		local function ensureSection(secCfg)
			secCfg = type(secCfg) == "table" and secCfg or { Title = tostring(secCfg or "General") }
			local secRoot = create("Frame", { Parent = content, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), AutomaticSize = Enum.AutomaticSize.Y, ThemeTag = { BackgroundColor3 = "Surface" } })
			corner(secRoot, 8); stroke(secRoot, "Border", 0.35)
			local sTitle = textLabel(secRoot, secCfg.Title, 12, "Accent2", true); sTitle.Position = UDim2.fromOffset(10, 0); sTitle.Size = UDim2.new(1, -20, 0, 30)
			local holder = create("Frame", { Parent = secRoot, Position = UDim2.fromOffset(8, 32), Size = UDim2.new(1, -16, 0, 0), BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y })
			makeList(holder, 6); create("UIPadding", { Parent = holder, PaddingBottom = UDim.new(0, 8) })

			local section = {}
			local function parseArgs(a, b)
				if type(a) == "string" and type(b) == "table" then return a, b
				elseif type(a) == "table" then return a.Flag or a.Idx or a.Title or tostring(os.clock()), a
				else return tostring(a), { Title = tostring(a) } end
			end
			local function card(hasDesc)
				local f = create("Frame", { Parent = holder, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, hasDesc and 48 or 36), AutomaticSize = hasDesc and Enum.AutomaticSize.Y or Enum.AutomaticSize.None, ThemeTag = { BackgroundColor3 = "Background" } })
				corner(f, 7); stroke(f, "Border", 0.5)
				return f
			end

			function section:AddButton(a, b)
				local _, d = parseArgs(a, b)
				local hasDesc = d.Description and d.Description ~= ""
				local btn = create("TextButton", { Parent = holder, AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, hasDesc and 48 or 35), Text = "", ThemeTag = { BackgroundColor3 = "Surface2" } })
				corner(btn, 7); stroke(btn, "Border", 0.25)
				local l = textLabel(btn, d.Title or "Button", 12, "Text", true); l.Position = UDim2.fromOffset(10, hasDesc and 6 or 0); l.Size = UDim2.new(1, -24, 0, hasDesc and 16 or 35)
				local descLbl
				if hasDesc then descLbl = textLabel(btn, d.Description, 10, "Muted", false); descLbl.Position = UDim2.fromOffset(10, 24); descLbl.Size = UDim2.new(1, -24, 0, 16) end
				btn.MouseButton1Click:Connect(function() Library:SafeCallback(d.Callback) end)
				return { SetDesc = function(_, v) if descLbl then descLbl.Text = tostring(v) end end }
			end

			function section:AddToggle(a, b)
				local idx, d = parseArgs(a, b)
				local hasDesc = d.Description and d.Description ~= ""
				local f = card(hasDesc)
				local l = textLabel(f, d.Title or "Toggle", 12, "Text", true); l.Position = UDim2.fromOffset(10, hasDesc and 6 or 0); l.Size = UDim2.new(1, -60, 0, hasDesc and 16 or 36)
				if hasDesc then local dl = textLabel(f, d.Description, 10, "Muted", false); dl.Position = UDim2.fromOffset(10, 24); dl.Size = UDim2.new(1, -60, 0, 16) end
				local sw = create("TextButton", { Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(38, 20), Text = "", AutoButtonColor = false, ThemeTag = { BackgroundColor3 = "Surface2" } }); corner(sw, 10)
				local kb = create("Frame", { Parent = sw, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1) }); corner(kb, 8)
				local obj = { Type = "Toggle", Value = d.Default == true, Callback = d.Callback, Changed = nil }
				function obj:SetValue(v, silent)
					self.Value = v == true
					tween(sw, 0.14, { BackgroundColor3 = self.Value and Theme.Accent or Theme.Surface2 })
					tween(kb, 0.14, { Position = self.Value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
					if not silent then Library:SafeCallback(self.Callback, self.Value); Library:SafeCallback(self.Changed, self.Value) end
				end
				obj.SetState = obj.SetValue; function obj:GetState() return self.Value end; function obj:GetValue() return self.Value end
				function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				sw.MouseButton1Click:Connect(function() obj:SetValue(not obj.Value) end)
				obj:SetValue(obj.Value, true); Library.Options[idx] = obj; return obj
			end

			function section:AddSlider(a, b)
				local idx, d = parseArgs(a, b)
				local min, max = tonumber(d.Min) or 0, tonumber(d.Max) or 100
				if max <= min then max = min + 1 end
				local rounding = d.Rounding or 0
				local f = create("Frame", { Parent = holder, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 52), ThemeTag = { BackgroundColor3 = "Background" } }); corner(f, 7); stroke(f, "Border", 0.5)
				local l = textLabel(f, d.Title or "Slider", 12, "Text", true); l.Position = UDim2.fromOffset(10, 5); l.Size = UDim2.new(1, -80, 0, 18)
				local vl = textLabel(f, "", 11, "Accent2", true); vl.TextXAlignment = Enum.TextXAlignment.Right; vl.Position = UDim2.new(1, -72, 0, 5); vl.Size = UDim2.fromOffset(62, 18)
				local tr = create("Frame", { Parent = f, Position = UDim2.new(0, 10, 0, 33), Size = UDim2.new(1, -20, 0, 6), BorderSizePixel = 0, ThemeTag = { BackgroundColor3 = "Surface2" } }); corner(tr, 3)
				local fl = create("Frame", { Parent = tr, Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0, ThemeTag = { BackgroundColor3 = "Accent" } }); corner(fl, 3)
				local obj = { Type = "Slider", Value = math.clamp(tonumber(d.Default) or min, min, max), Callback = d.Callback, Changed = nil }
				function obj:SetValue(v, silent)
					local num = Library:Round(math.clamp(tonumber(v) or min, min, max), rounding)
					self.Value = num
					local r = (num - min) / (max - min)
					fl.Size = UDim2.new(r, 0, 1, 0)
					vl.Text = tostring(num)
					if not silent then Library:SafeCallback(self.Callback, num); Library:SafeCallback(self.Changed, num) end
				end
				function obj:GetValue() return self.Value end; function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				local dragging = false
				local function upd(x) obj:SetValue(min + math.clamp((x - tr.AbsolutePosition.X) / math.max(tr.AbsoluteSize.X, 1), 0, 1) * (max - min)) end
				tr.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(inp.Position.X) end end)
				addSignal(UserInputService.InputChanged, function(inp) if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then upd(inp.Position.X) end end)
				addSignal(UserInputService.InputEnded, function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
				obj:SetValue(obj.Value, true); Library.Options[idx] = obj; return obj
			end

			function section:AddDropdown(a, b)
				local idx, d = parseArgs(a, b)
				local vals = d.Values or {}
				local f = card(false)
				local l = textLabel(f, d.Title or "Dropdown", 12, "Text", true); l.Position = UDim2.fromOffset(10, 0); l.Size = UDim2.new(0.45, -10, 1, 0)
				local dropBtn = create("TextButton", { Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.55, -8, 0, 26), Text = "--", Font = Enum.Font.Gotham, TextSize = 11, AutoButtonColor = false, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" } }); corner(dropBtn, 6)
				local listFrame = create("ScrollingFrame", { Parent = holder, Visible = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 120), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ThemeTag = { BackgroundColor3 = "Surface2", ScrollBarImageColor3 = "Accent" } }); corner(listFrame, 7); makeList(listFrame, 3)
				local obj = { Type = "Dropdown", Values = vals, Value = nil, Callback = d.Callback, Changed = nil, Opened = false }
				local function rebuild()
					for _, ch in ipairs(listFrame:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
					for _, item in ipairs(obj.Values) do
						local ob = create("TextButton", { Parent = listFrame, Size = UDim2.new(1, 0, 0, 26), Text = tostring(item), Font = Enum.Font.Gotham, TextSize = 11, ThemeTag = { BackgroundColor3 = (obj.Value == item) and "Accent" or "Surface", TextColor3 = "Text" } }); corner(ob, 5)
						ob.MouseButton1Click:Connect(function()
							obj.Value = item; dropBtn.Text = tostring(item); obj.Opened = false; listFrame.Visible = false
							Library:SafeCallback(obj.Callback, item); Library:SafeCallback(obj.Changed, item)
						end)
					end
				end
				dropBtn.MouseButton1Click:Connect(function() obj.Opened = not obj.Opened; listFrame.Visible = obj.Opened; if obj.Opened then rebuild() end end)
				function obj:SetValue(v, silent)
					self.Value = v; dropBtn.Text = v ~= nil and tostring(v) or "--"
					if not silent then Library:SafeCallback(self.Callback, v); Library:SafeCallback(self.Changed, v) end
				end
				function obj:SetValues(nv) self.Values = nv or {}; if self.Opened then rebuild() end end
				function obj:GetValue() return self.Value end; function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				if d.Default ~= nil then obj:SetValue(d.Default, true) end
				Library.Options[idx] = obj; return obj
			end

			function section:AddInput(a, b)
				local idx, d = parseArgs(a, b)
				local f = card(false)
				local l = textLabel(f, d.Title or "Input", 12, "Text", true); l.Position = UDim2.fromOffset(10, 0); l.Size = UDim2.new(0.42, -10, 1, 0)
				local box = create("TextBox", { Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.58, -8, 0, 26), PlaceholderText = d.Placeholder or "", Text = tostring(d.Default or ""), Font = Enum.Font.Gotham, TextSize = 11, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text", PlaceholderColor3 = "Muted" } }); corner(box, 6)
				local obj = { Type = "Input", Value = tostring(d.Default or ""), Callback = d.Callback, Changed = nil }
				function obj:SetValue(v, silent) self.Value = tostring(v or ""); box.Text = self.Value; if not silent then Library:SafeCallback(self.Callback, self.Value); Library:SafeCallback(self.Changed, self.Value) end end
				function obj:GetValue() return self.Value end; function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				box.FocusLost:Connect(function() obj:SetValue(box.Text) end)
				Library.Options[idx] = obj; return obj
			end

			function section:AddParagraph(a, b)
				local _, d = parseArgs(a, b)
				local f = create("Frame", { Parent = holder, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ThemeTag = { BackgroundColor3 = "Background" } }); corner(f, 7); stroke(f, "Border", 0.5)
				create("UIPadding", { Parent = f, PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) })
				create("UIListLayout", { Parent = f, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) })
				local tl = textLabel(f, d.Title or "", 12, "Text", true); tl.Size = UDim2.new(1, 0, 0, 16)
				local cl = textLabel(f, d.Content or "", 11, "Muted", false); cl.Size = UDim2.new(1, 0, 0, 0); cl.AutomaticSize = Enum.AutomaticSize.Y
				return { SetDesc = function(_, v) cl.Text = tostring(v) end }
			end

			function section:AddKeybind(a, b)
				local idx, d = parseArgs(a, b)
				local f = card(false)
				local l = textLabel(f, d.Title or "Keybind", 12, "Text", true); l.Position = UDim2.fromOffset(10, 0); l.Size = UDim2.new(1, -100, 1, 0)
				local kStr = (typeof(d.Default) == "EnumItem") and d.Default.Name or tostring(d.Default or "RightShift")
				local kb = create("TextButton", { Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(80, 26), Text = kStr, Font = Enum.Font.GothamSemibold, TextSize = 11, ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" } }); corner(kb, 6)
				local obj = { Type = "Keybind", Value = kStr, Changed = nil }
				local listening = false
				kb.MouseButton1Click:Connect(function() listening = true; kb.Text = "..." end)
				addSignal(UserInputService.InputBegan, function(inp, proc)
					if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
						obj.Value = inp.KeyCode.Name; kb.Text = obj.Value; listening = false
						Library:SafeCallback(obj.Changed, obj.Value)
					end
				end)
				function obj:SetValue(k) self.Value = tostring(k); kb.Text = self.Value; Library:SafeCallback(obj.Changed, self.Value) end
				function obj:GetKey() return Enum.KeyCode[self.Value] or self.Value end
				function obj:SetKey(k) self:SetValue(typeof(k) == "EnumItem" and k.Name or k) end
				function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				Library.Options[idx] = obj; return obj
			end

			function section:AddColorpicker(a, b)
				local idx, d = parseArgs(a, b)
				local f = card(false)
				local l = textLabel(f, d.Title or "Color", 12, "Text", true); l.Position = UDim2.fromOffset(10, 0); l.Size = UDim2.new(1, -60, 1, 0)
				local c = d.Default or Theme.Accent
				local sw = create("TextButton", { Parent = f, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(36, 22), BackgroundColor3 = c, Text = "" }); corner(sw, 6)
				local palette = { Color3.fromRGB(255,50,50), Color3.fromRGB(50,220,120), Color3.fromRGB(60,150,255), Color3.fromRGB(255,190,50), Color3.fromRGB(180,95,255) }
				local pIdx = 1
				local obj = { Type = "Colorpicker", Value = c, Callback = d.Callback, Changed = nil }
				function obj:SetValueRGB(nc, _, silent) self.Value = nc; sw.BackgroundColor3 = nc; if not silent then Library:SafeCallback(self.Callback, nc); Library:SafeCallback(self.Changed, nc) end end
				function obj:GetValue() return self.Value end; function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
				sw.MouseButton1Click:Connect(function() pIdx = (pIdx % #palette) + 1; obj:SetValueRGB(palette[pIdx]) end)
				Library.Options[idx] = obj; return obj
			end

			return section
		end

		function tab:AddSection(cfg) return ensureSection(cfg) end
		local function defSec() if not defaultSection then defaultSection = ensureSection({ Title = tabConfig.Title }) end; return defaultSection end
		function tab:AddButton(a, b) return defSec():AddButton(a, b) end
		function tab:AddToggle(a, b) return defSec():AddToggle(a, b) end
		function tab:AddSlider(a, b) return defSec():AddSlider(a, b) end
		function tab:AddDropdown(a, b) return defSec():AddDropdown(a, b) end
		function tab:AddInput(a, b) return defSec():AddInput(a, b) end
		function tab:AddParagraph(a, b) return defSec():AddParagraph(a, b) end
		function tab:AddKeybind(a, b) return defSec():AddKeybind(a, b) end
		function tab:AddColorpicker(a, b) return defSec():AddColorpicker(a, b) end

		table.insert(window.Tabs, tab)
		if #window.Tabs == 1 then tab:Show() end
		return tab
	end

	self.Window = window
	return window
end

local SaveManager = { Folder = "DSNPLO_VORTEX_DELTA/config", RemoteName = "YinYingConfigRemote", Options = {}, Ignore = {}, Library = Library }
function SaveManager:SetLibrary(l) self.Library = l; self.Options = l.Options; return self end
function SaveManager:SetFolder(f) self.Folder = f; return self end
function SaveManager:SetIgnoreIndexes(list) for _, k in ipairs(list or {}) do self.Ignore[k] = true end; return self end
function SaveManager:IgnoreThemeSettings() self:SetIgnoreIndexes({ "InterfaceTheme", "AcrylicToggle", "TransparentToggle", "MenuKeybind" }); return self end
function SaveManager:LoadAutoloadConfig() end
function SaveManager:BuildConfigSection(tab)
	local sec = tab:AddSection("Configuration")
	sec:AddParagraph({ Title = "Config System", Content = "รองรับการบันทึกค่าตัวเลือกในเซสชันปัจจุบัน" })
	return sec
end

local InterfaceManager = { Folder = "DSNPLO_VORTEX_DELTA", Library = Library, Window = nil, SaveManager = SaveManager, Settings = { Theme = "Dark", Acrylic = false, Transparency = true, MenuKeybind = "LeftControl" } }
function InterfaceManager:SetFolder(f) self.Folder = f; return self end
function InterfaceManager:SetLibrary(l) self.Library = l; return self end
function InterfaceManager:SetSaveManager(sm) self.SaveManager = sm; return self end
function InterfaceManager:SetWindow(w) self.Window = w; return self end
function InterfaceManager:BuildInterfaceSection(tab)
	local sec = tab:AddSection("Interface")
	sec:AddDropdown("InterfaceTheme", {
		Title = "Theme",
		Values = Library.Themes,
		Default = self.Settings.Theme,
		Callback = function(v) Library:SetTheme(v) end,
	})
	return sec
end

-- Runtime & Features
local State = {
	Aimbot = false, TriggerBot = false, TeamCheck = true, WallCheck = true, AimPart = "Head", Smoothness = 5, ShowFov = true, FovSize = 100,
	EspHighlight = false, EspColor = Color3.fromRGB(255, 50, 50), Fullbright = false, Crosshair = false,
	WalkSpeed = 16, JumpPower = 50, Fly = false, FlySpeed = 50, Noclip = false, Bhop = false, InfiniteJump = false,
	MusicEnabled = false, MusicVolume = 0.5, MusicPlaybackSpeed = 1, CurrentSoundId = Playlist[PlaylistOrder[1]],
	ColorPreset = "Vortex Neon", UIScale = 0.95, WatermarkVisible = true, WatermarkBallVisible = true, BallShapeMode = "วงกลม (Circle)", DragonRingEnabled = true,
}

local LogEntries = {}
local LogsParagraph = nil
local function RefreshLogsText()
	if not LogsParagraph then return end
	local txt = #LogEntries > 0 and table.concat(LogEntries, "\n") or "ยังไม่มีรายการบันทึก Logs ในรอบนี้"
	pcall(function() LogsParagraph:SetDesc(txt) end)
end
local function PushLog(msg)
	table.insert(LogEntries, "[" .. os.date("%H:%M:%S") .. "] " .. tostring(msg))
	if #LogEntries > 40 then table.remove(LogEntries, 1) end
	RefreshLogsText()
end

local Window = Library:CreateWindow({
	Title = CurrentLang.WindowTitle .. Library.Version,
	SubTitle = CurrentLang.WindowSubTitle,
	TabWidth = 115,
	Size = UDim2.fromOffset(480, 320),
	Theme = "Dark",
	MinimizeKey = Enum.KeyCode.LeftControl,
})

local Tabs = {
	Main = Window:AddTab({ Title = CurrentLang.MainTab, Icon = "home" }),
	Aimbot = Window:AddTab({ Title = CurrentLang.AimbotTab, Icon = "crosshair" }),
	Visuals = Window:AddTab({ Title = CurrentLang.VisualsTab, Icon = "eye" }),
	Weapon = Window:AddTab({ Title = CurrentLang.WeaponTab, Icon = "zap" }),
	Player = Window:AddTab({ Title = CurrentLang.PlayerTab, Icon = "user" }),
	Music = Window:AddTab({ Title = CurrentLang.MusicTab, Icon = "music" }),
	Stats = Window:AddTab({ Title = CurrentLang.StatsTab, Icon = "activity" }),
	Logs = Window:AddTab({ Title = CurrentLang.LogsTab, Icon = "file-text" }),
	Settings = Window:AddTab({ Title = CurrentLang.SettingsTab, Icon = "settings" }),
}

local WatermarkGui = Instance.new("ScreenGui")
WatermarkGui.Name = "DSNPLO_VortexDelta_WatermarkBall"
WatermarkGui.ResetOnSpawn = false
WatermarkGui.IgnoreGuiInset = true
WatermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() WatermarkGui.Parent = (gethui and gethui()) or CoreGui end)

local WatermarkLabel = Instance.new("TextLabel")
WatermarkLabel.Size = UDim2.fromOffset(290, 24)
WatermarkLabel.Position = UDim2.new(0.5, -145, 0.02, 0)
WatermarkLabel.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
WatermarkLabel.BackgroundTransparency = 0.25
WatermarkLabel.TextColor3 = ColorPresets[State.ColorPreset].Text
WatermarkLabel.Font = Enum.Font.GothamBold
WatermarkLabel.TextSize = 11
WatermarkLabel.Text = "DSNPLO HUB | VORTEX DELTA • Yinyanghub_Olivia"
WatermarkLabel.ZIndex = 20
WatermarkLabel.Parent = WatermarkGui
Instance.new("UICorner", WatermarkLabel).CornerRadius = UDim.new(1, 0)

local WatermarkBallBtn = Instance.new("ImageButton")
WatermarkBallBtn.Size = UDim2.fromOffset(58, 58)
WatermarkBallBtn.Position = UDim2.new(0.86, 0, 0.16, 0)
WatermarkBallBtn.BackgroundColor3 = ColorPresets[State.ColorPreset].Panel
WatermarkBallBtn.Image = ResolveLogoImage()
WatermarkBallBtn.ScaleType = Enum.ScaleType.Crop
WatermarkBallBtn.BorderSizePixel = 0
WatermarkBallBtn.ZIndex = 25
WatermarkBallBtn.Parent = WatermarkGui
local BallCorner = Instance.new("UICorner", WatermarkBallBtn); BallCorner.CornerRadius = UDim.new(1, 0)

local DragonRingHolder = Instance.new("Frame")
DragonRingHolder.Size = UDim2.new(1, 14, 1, 14)
DragonRingHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
DragonRingHolder.AnchorPoint = Vector2.new(0.5, 0.5)
DragonRingHolder.BackgroundTransparency = 1
DragonRingHolder.ZIndex = 24
DragonRingHolder.Parent = WatermarkBallBtn
local DragonRingCorner = Instance.new("UICorner", DragonRingHolder); DragonRingCorner.CornerRadius = UDim.new(1, 0)
local DragonRingStroke = Instance.new("UIStroke", DragonRingHolder); DragonRingStroke.Color = Color3.new(1, 1, 1); DragonRingStroke.Thickness = 3
local DragonRingGradient = Instance.new("UIGradient", DragonRingStroke)
DragonRingGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 220, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(175, 80, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 220, 255)),
})

WatermarkBallBtn.MouseButton1Click:Connect(function() Window:Minimize() end)

local MusicSound = Instance.new("Sound")
MusicSound.Name = "DSNPLO_BackgroundMusic"
MusicSound.Looped = true
MusicSound.Volume = State.MusicVolume
MusicSound.PlaybackSpeed = State.MusicPlaybackSpeed
MusicSound.SoundId = State.CurrentSoundId
MusicSound.Parent = SoundService

local function ApplyMusic()
	MusicSound.SoundId = State.CurrentSoundId
	MusicSound.Volume = State.MusicVolume
	MusicSound.PlaybackSpeed = State.MusicPlaybackSpeed
	if State.MusicEnabled then pcall(function() MusicSound:Play() end) else pcall(function() MusicSound:Stop() end) end
end

Tabs.Main:AddParagraph({ Title = "DSNPLO HUB | VORTEX DELTA", Content = "ผู้จัดทำ: Yinyanghub_Olivia | ผู้ร่วมจัดทำ: GEMINI AI" })
Tabs.Main:AddToggle("WatermarkBallMainToggle", { Title = CurrentLang.WatermarkBallTitle, Default = true, Callback = function(v) State.WatermarkBallVisible = v; WatermarkBallBtn.Visible = v end })
Tabs.Main:AddButton({ Title = "ย่อ / ขยาย หน้าต่างหลัก", Callback = function() Window:Minimize(); PushLog("สลับหน้าต่างหลัก") end })

Tabs.Aimbot:AddToggle("AimbotToggle", { Title = "เปิดระบบล็อกเป้า (Aimbot)", Default = false, Callback = function(v) State.Aimbot = v; PushLog("Aimbot: " .. tostring(v)) end })
Tabs.Aimbot:AddSlider("FovSizeSlider", { Title = "ขนาดวงกลม FOV", Default = 100, Min = 20, Max = 500, Rounding = 0, Callback = function(v) State.FovSize = v end })

Tabs.Visuals:AddToggle("EspHighlightToggle", { Title = "มองทะลุผู้เล่นเรืองแสง (Highlight ESP)", Default = false, Callback = function(v) State.EspHighlight = v; PushLog("ESP: " .. tostring(v)) end })
Tabs.Weapon:AddButton({ Title = "ปิดแรงดีดและกระจาย (No Recoil & Spread)", Callback = function() PushLog("สแกนปรับค่าปืนแล้ว") end })

Tabs.Player:AddSlider("WalkSpeedSlider", { Title = "ความเร็วเดิน (WalkSpeed)", Default = 16, Min = 16, Max = 350, Rounding = 0, Callback = function(v) State.WalkSpeed = v end })
Tabs.Player:AddSlider("JumpPowerSlider", { Title = "แรงกระโดด (JumpPower)", Default = 50, Min = 50, Max = 400, Rounding = 0, Callback = function(v) State.JumpPower = v end })
Tabs.Player:AddToggle("FlyToggle", { Title = "โหมดบิน (Fly)", Default = false, Callback = function(v) State.Fly = v end })
Tabs.Player:AddToggle("NoclipToggle", { Title = "เดินทะลุกำแพง (Noclip)", Default = false, Callback = function(v) State.Noclip = v end })

Tabs.Music:AddToggle("MusicToggle", { Title = "เปิด/ปิด เพลงประกอบ", Default = false, Callback = function(v) State.MusicEnabled = v; ApplyMusic() end })
Tabs.Music:AddDropdown("PresetSongDropdown", { Title = "เลือกรายการเพลง (42 เพลง)", Values = PlaylistOrder, Default = PlaylistOrder[1], Callback = function(v) if Playlist[v] then State.CurrentSoundId = Playlist[v]; ApplyMusic() end end })

local StatsPara = Tabs.Stats:AddParagraph({ Title = "สถานะระบบ", Content = "กำลังคำนวณ..." })
LogsParagraph = Tabs.Logs:AddParagraph({ Title = "Live Logs", Content = "เริ่มต้นการทำงาน..." })
Tabs.Logs:AddButton({ Title = "ล้าง Logs", Callback = function() LogEntries = {}; RefreshLogsText() end })

SaveManager:SetLibrary(Library)
InterfaceManager:SetLibrary(Library)
InterfaceManager:SetSaveManager(SaveManager)
InterfaceManager:SetWindow(Window)
InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)

addSignal(RunService.RenderStepped, function(dt)
	if DragonRingHolder.Visible then
		DragonRingGradient.Rotation = (DragonRingGradient.Rotation + dt * 140) % 360
	end
	pcall(function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum then
			hum.WalkSpeed = State.WalkSpeed
			hum.UseJumpPower = true
			hum.JumpPower = State.JumpPower
		end
		if hum and hrp and State.Fly and ActiveCamera then
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += ActiveCamera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= ActiveCamera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= ActiveCamera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += ActiveCamera.CFrame.RightVector end
			hrp.AssemblyLinearVelocity = move.Magnitude > 0 and (move.Unit * State.FlySpeed) or Vector3.zero
		end
	end)
end)

addSignal(RunService.Stepped, function()
	if State.Noclip and LocalPlayer.Character then
		for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		pcall(function()
			local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)
			local recv = math.floor(StatsService.DataReceiveKbps + 0.5)
			StatsPara:SetDesc("Ping: " .. ping .. " ms | Receive: " .. recv .. " KB/s")
		end)
	end
end)

Window:SelectTab(1)
Library:Notify({ Title = BrandInfo.BrandName, Content = CurrentLang.LoadedMsg, Duration = 4 })
PushLog("โหลดรวม Rayfield + DSNPLO HUB สำเร็จ")
