local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ตั้งค่าคีย์และลิงก์สคริปต์
local VALID_KEY = "DSNPLO-VORTEX-DELTA"
local SCRIPTS = {
	V1 = {
		Name = "DSNPLO HUB V1",
		Url = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Does/Addons/information/Script/community/DSNPLO%20HUB%20%26%20Rayfield%20Combined%20Script%2C%20true.lua"
	},
	V2 = {
		Name = "DSNPLO HUB V2",
		Url = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Does/Addons/information/Script/community/DSNPLO%20HUB%20Script.txt"
	}
}

local SelectedVersion = "V1" -- ค่าเริ่มต้นเป็น V1

-- ลบ UI เก่าหากมีการรันซ้ำ
local TargetParent = (gethui and gethui()) or CoreGui
pcall(function()
	if TargetParent:FindFirstChild("DSNPLO_KeySystem") then
		TargetParent:FindFirstChild("DSNPLO_KeySystem"):Destroy()
	end
end)

-- สร้าง ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DSNPLO_KeySystem"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = TargetParent

-- กรอบหลัก (Main Frame)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 380, 0, 265)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -132)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 72, 92)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

-- หัวข้อด้านบน
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -20, 0, 36)
TitleLabel.Position = UDim2.new(0, 10, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "DSNPLO HUB - KEY SYSTEM"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 17
TitleLabel.Parent = MainFrame

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, -20, 0, 20)
SubTitle.Position = UDim2.new(0, 10, 0, 38)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "เลือกเวอร์ชันที่ต้องการและกรอกคีย์เพื่อเข้าใช้งาน"
SubTitle.TextColor3 = Color3.fromRGB(165, 172, 190)
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 12
SubTitle.Parent = MainFrame

-- ปุ่มเลือกเวอร์ชัน V1 / V2
local SelectContainer = Instance.new("Frame")
SelectContainer.Size = UDim2.new(1, -32, 0, 38)
SelectContainer.Position = UDim2.new(0, 16, 0, 68)
SelectContainer.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
SelectContainer.BorderSizePixel = 0
SelectContainer.Parent = MainFrame

local SelectCorner = Instance.new("UICorner")
SelectCorner.CornerRadius = UDim.new(0, 8)
SelectCorner.Parent = SelectContainer

local V1Button = Instance.new("TextButton")
V1Button.Size = UDim2.new(0.5, -4, 1, -6)
V1Button.Position = UDim2.new(0, 3, 0, 3)
V1Button.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
V1Button.Text = "DSNPLO HUB V1"
V1Button.TextColor3 = Color3.fromRGB(255, 255, 255)
V1Button.Font = Enum.Font.GothamBold
V1Button.TextSize = 12
V1Button.Parent = SelectContainer
Instance.new("UICorner", V1Button).CornerRadius = UDim.new(0, 6)

local V2Button = Instance.new("TextButton")
V2Button.Size = UDim2.new(0.5, -4, 1, -6)
V2Button.Position = UDim2.new(0.5, 1, 0, 3)
V2Button.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
V2Button.Text = "DSNPLO HUB V2"
V2Button.TextColor3 = Color3.fromRGB(170, 175, 190)
V2Button.Font = Enum.Font.GothamBold
V2Button.TextSize = 12
V2Button.Parent = SelectContainer
Instance.new("UICorner", V2Button).CornerRadius = UDim.new(0, 6)

-- ช่องกรอกคีย์ (Key TextBox)
local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -32, 0, 40)
KeyBox.Position = UDim2.new(0, 16, 0, 118)
KeyBox.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
KeyBox.PlaceholderText = "กรอกคีย์ที่นี่ (เช่น DSNPLO-VORTEX-DELTA)"
KeyBox.PlaceholderColor3 = Color3.fromRGB(120, 126, 145)
KeyBox.Text = ""
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.Font = Enum.Font.GothamMedium
KeyBox.TextSize = 13
KeyBox.ClearTextOnFocus = false
KeyBox.Parent = MainFrame

Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 8)
local KeyStroke = Instance.new("UIStroke")
KeyStroke.Color = Color3.fromRGB(55, 62, 80)
KeyStroke.Thickness = 1
KeyStroke.Parent = KeyBox

-- แถบสถานะ
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -32, 0, 20)
StatusLabel.Position = UDim2.new(0, 16, 0, 163)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "เวอร์ชันที่เลือก: DSNPLO HUB V1"
StatusLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.Parent = MainFrame

-- ปุ่มยืนยันคีย์ (Submit) และปุ่มคัดลอกคีย์ (Copy Key)
local SubmitBtn = Instance.new("TextButton")
SubmitBtn.Size = UDim2.new(0.58, -20, 0, 38)
SubmitBtn.Position = UDim2.new(0, 16, 0, 192)
SubmitBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
SubmitBtn.Text = "ยืนยันคีย์ & รันสคริปต์"
SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SubmitBtn.Font = Enum.Font.GothamBold
SubmitBtn.TextSize = 13
SubmitBtn.Parent = MainFrame
Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 8)

local CopyKeyBtn = Instance.new("TextButton")
CopyKeyBtn.Size = UDim2.new(0.42, -16, 0, 38)
CopyKeyBtn.Position = UDim2.new(0.58, 4, 0, 192)
CopyKeyBtn.BackgroundColor3 = Color3.fromRGB(50, 56, 72)
CopyKeyBtn.Text = "คัดลอกคีย์"
CopyKeyBtn.TextColor3 = Color3.fromRGB(230, 235, 245)
CopyKeyBtn.Font = Enum.Font.GothamBold
CopyKeyBtn.TextSize = 13
CopyKeyBtn.Parent = MainFrame
Instance.new("UICorner", CopyKeyBtn).CornerRadius = UDim.new(0, 8)

-- ฟังก์ชันสลับเวอร์ชัน
local function SetVersion(ver)
	SelectedVersion = ver
	if ver == "V1" then
		V1Button.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
		V1Button.TextColor3 = Color3.fromRGB(255, 255, 255)
		V2Button.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
		V2Button.TextColor3 = Color3.fromRGB(170, 175, 190)
	else
		V2Button.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
		V2Button.TextColor3 = Color3.fromRGB(255, 255, 255)
		V1Button.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
		V1Button.TextColor3 = Color3.fromRGB(170, 175, 190)
	end
	StatusLabel.TextColor3 = Color3.fromRGB(120, 200, 255)
	StatusLabel.Text = "เวอร์ชันที่เลือก: " .. SCRIPTS[ver].Name
end

V1Button.MouseButton1Click:Connect(function()
	SetVersion("V1")
end)

V2Button.MouseButton1Click:Connect(function()
	SetVersion("V2")
end)

CopyKeyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(VALID_KEY)
		StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
		StatusLabel.Text = "คัดลอกคีย์เรียบร้อยแล้ว: " .. VALID_KEY
	else
		StatusLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
		StatusLabel.Text = "คีย์คือ: " .. VALID_KEY
	end
end)

SubmitBtn.MouseButton1Click:Connect(function()
	local inputKey = KeyBox.Text:gsub("^%s*(.-)%s*$", "%1") -- ตัดช่องว่างหัวท้าย

	if inputKey == VALID_KEY then
		StatusLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
		StatusLabel.Text = "คีย์ถูกต้อง! กำลังโหลด " .. SCRIPTS[SelectedVersion].Name .. "..."

		local chosenUrl = SCRIPTS[SelectedVersion].Url
		task.delay(0.5, function()
			ScreenGui:Destroy()
			local success, err = pcall(function()
				loadstring(game:HttpGet(chosenUrl))()
			end)
			if not success then
				warn("[DSNPLO HUB] โหลดสคริปต์ไม่สำเร็จ: " .. tostring(err))
			end
		end)
	else
		StatusLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
		StatusLabel.Text = "คีย์ไม่ถูกต้อง! กรุณาตรวจสอบอีกครั้ง"
	end
end)
