-- ==========================================
-- DSNPLO HUB - Standalone Key System (1 Key)
-- Studio: VORTEX DELTA
-- Creator: Yinyanghub_Olivia | Co-Creator: GEMINI AI
-- ==========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ตั้งค่าคีย์หลักเพียง 1 คีย์ และลิงก์สคริปต์หลัก (Raw URL)
local SINGLE_KEY = "DSNPLO-VORTEX-DELTA-KEY"
local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/main/Yin-ying-hub/Com/ALL%20script/Mana/10/DSNPLO%20HUB_ALL-MAP"
local LOGO_IMAGE_ID = "rbxassetid://109313395011601"

local function loadMainScript()
	local ok, result = pcall(function()
		return loadstring(game:HttpGet(MAIN_SCRIPT_URL))()
	end)
	if not ok then
		warn("[DSNPLO HUB] โหลดสคริปต์หลักไม่สำเร็จ: " .. tostring(result))
	end
end

local parentGui = CoreGui
pcall(function()
	if gethui then
		parentGui = gethui()
	end
end)

-- ล้าง GUI เก่าหากมีการรันซ้ำ
local oldGui = parentGui:FindFirstChild("DSNPLO_KeySystem_UI")
if oldGui then
	oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DSNPLO_KeySystem_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(330, 210)
MainFrame.Position = UDim2.new(0.5, -165, 0.5, -105)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", MainFrame)
stroke.Color = Color3.fromRGB(0, 195, 255)
stroke.Thickness = 1.8

local LogoImg = Instance.new("ImageLabel")
LogoImg.Size = UDim2.fromOffset(38, 38)
LogoImg.Position = UDim2.fromOffset(12, 12)
LogoImg.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
LogoImg.BorderSizePixel = 0
LogoImg.Image = LOGO_IMAGE_ID
LogoImg.Parent = MainFrame
Instance.new("UICorner", LogoImg).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -64, 0, 22)
TitleLabel.Position = UDim2.fromOffset(58, 12)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "DSNPLO HUB | KEY SYSTEM"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = MainFrame

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(1, -64, 0, 18)
SubLabel.Position = UDim2.fromOffset(58, 33)
SubLabel.BackgroundTransparency = 1
SubLabel.Text = "VORTEX DELTA • Yinyanghub_Olivia & GEMINI AI"
SubLabel.TextColor3 = Color3.fromRGB(130, 215, 255)
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextSize = 10
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.Parent = MainFrame

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -24, 0, 36)
KeyBox.Position = UDim2.fromOffset(12, 66)
KeyBox.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
KeyBox.Text = ""
KeyBox.PlaceholderText = "กรอกคีย์ (Key: DSNPLO-VORTEX-DELTA-KEY)"
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.PlaceholderColor3 = Color3.fromRGB(140, 148, 170)
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 12
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = MainFrame
Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 8)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 20)
StatusLabel.Position = UDim2.fromOffset(12, 108)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "สถานะ: รอตรวจสอบคีย์"
StatusLabel.TextColor3 = Color3.fromRGB(255, 205, 80)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

local SubmitBtn = Instance.new("TextButton")
SubmitBtn.Size = UDim2.new(1, -24, 0, 38)
SubmitBtn.Position = UDim2.fromOffset(12, 136)
SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 155, 255)
SubmitBtn.Text = "ยืนยันคีย์และโหลดสคริปต์หลัก"
SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SubmitBtn.Font = Enum.Font.GothamBold
SubmitBtn.TextSize = 12
SubmitBtn.Parent = MainFrame
Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 8)

local HintLabel = Instance.new("TextLabel")
HintLabel.Size = UDim2.new(1, -24, 0, 18)
HintLabel.Position = UDim2.fromOffset(12, 180)
HintLabel.BackgroundTransparency = 1
HintLabel.Text = "คีย์ปัจจุบัน: " .. SINGLE_KEY
HintLabel.TextColor3 = Color3.fromRGB(150, 160, 185)
HintLabel.Font = Enum.Font.Gotham
HintLabel.TextSize = 10
HintLabel.Parent = MainFrame

SubmitBtn.MouseButton1Click:Connect(function()
	local entered = tostring(KeyBox.Text):gsub("^%s+", ""):gsub("%s+$", "")
	if entered == SINGLE_KEY then
		StatusLabel.Text = "สถานะ: คีย์ถูกต้อง! กำลังโหลดสคริปต์หลัก..."
		StatusLabel.TextColor3 = Color3.fromRGB(80, 255, 155)
		task.wait(0.35)
		ScreenGui:Destroy()
		loadMainScript()
	else
		StatusLabel.Text = "สถานะ: คีย์ไม่ถูกต้อง ลองใหม่อีกครั้ง"
		StatusLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
		local origPos = MainFrame.Position
		TweenService:Create(MainFrame, TweenInfo.new(0.06), {Position = origPos + UDim2.fromOffset(6, 0)}):Play()
		task.wait(0.06)
		TweenService:Create(MainFrame, TweenInfo.new(0.06), {Position = origPos - UDim2.fromOffset(6, 0)}):Play()
		task.wait(0.06)
		TweenService:Create(MainFrame, TweenInfo.new(0.06), {Position = origPos}):Play()
	end
end)
