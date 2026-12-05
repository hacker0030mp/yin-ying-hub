local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ตั้งค่ารหัสผ่านและลิงก์สคริปต์ (ลิงก์หลัก + ลิงก์รอง)
local CORRECT_KEY = "3c910f84-6f3d-4953-b660-6398bdbfd508"
local PRIMARY_SCRIPT_URL = "https://api.jnkie.com/api/v1/luascripts/public/4e5b19a1750c6b98863e49c5e21c8ad6cd62395a2e1ca4a4017d3cc8ee9a520c/download"
local BACKUP_SCRIPT_URL = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Delta/yin%20yang/%E2%98%AF/come5/excuter/RadiusFreezeZone.lua" -- ใส่ลิงก์รองตรงนี้

-- ตั้งค่ารหัสผ่านและลิงก์สคริปต์ (ลิงก์หลัก + ลิงก์รอง)
local CORRECT_KEY = "com5"
local PRIMARY_SCRIPT_URL = "https://api.jnkie.com/api/v1/luascripts/public/4e5b19a1750c6b98863e49c5e21c8ad6cd62395a2e1ca4a4017d3cc8ee9a520c/download"
local BACKUP_SCRIPT_URL = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Delta/yin%20yang/%E2%98%AF/come5/excuter/RadiusFreezeZone.lua" -- ใส่ลิงก์รองตรงนี้

local function executeRemoteScript(url, label)
	if type(url) ~= "string" or url == "" or url:find("your%-backup%-script%.lua") then
		return false, label .. " ยังไม่ได้ตั้งค่าลิงก์จริง"
	end

	local fetchOk, sourceCode = pcall(function()
		return game:HttpGet(url)
	end)

	if not fetchOk or type(sourceCode) ~= "string" or #sourceCode == 0 then
		return false, "ดึงข้อมูลจาก" .. label .. "ไม่สำเร็จ"
	end

	local compileOk, compiledFnOrErr = pcall(loadstring, sourceCode)
	if not compileOk or type(compiledFnOrErr) ~= "function" then
		return false, "โค้ดจาก" .. label .. "มีข้อผิดพลาด: " .. tostring(compiledFnOrErr)
	end

	local runOk, runErr = pcall(compiledFnOrErr)
	if not runOk then
		return false, "รันโค้ดจาก" .. label .. "ไม่สำเร็จ: " .. tostring(runErr)
	end

	return true, "รัน" .. label .. "สำเร็จ"
end

local function runUnlockedScript()
	print("รหัสผ่านถูกต้อง! กำลังตรวจสอบและโหลดลิงก์หลัก...")

	local primarySuccess, primaryMessage = executeRemoteScript(PRIMARY_SCRIPT_URL, "ลิงก์หลัก")
	if primarySuccess then
		print(primaryMessage)
		return
	end

	warn("ลิงก์หลักใช้งานไม่ได้ (" .. tostring(primaryMessage) .. ") กำลังสลับไปรันลิงก์รอง...")

	local backupSuccess, backupMessage = executeRemoteScript(BACKUP_SCRIPT_URL, "ลิงก์รอง")
	if backupSuccess then
		print(backupMessage)
	else
		warn("ลิงก์รองก็ใช้งานไม่ได้เช่นกัน: " .. tostring(backupMessage))
	end
end

-- สร้าง ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KeySystemGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- กรอบหน้าต่างหลัก
local frame = Instance.new("Frame")
frame.Name = "KeyFrame"
frame.Size = UDim2.new(0, 340, 0, 200)
frame.Position = UDim2.new(0.5, -170, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = frame

-- หัวข้อ
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -24, 0, 36)
titleLabel.Position = UDim2.new(0, 12, 0, 12)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "ระบบยืนยันรหัสผ่าน (Key System)"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = frame

-- ช่องกรอกรหัสผ่าน
local keyInput = Instance.new("TextBox")
keyInput.Name = "KeyInput"
keyInput.Size = UDim2.new(1, -32, 0, 42)
keyInput.Position = UDim2.new(0, 16, 0, 58)
keyInput.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
keyInput.PlaceholderText = "กรอกรหัสผ่านที่นี่..."
keyInput.PlaceholderColor3 = Color3.fromRGB(160, 165, 175)
keyInput.Text = ""
keyInput.ClearTextOnFocus = false
keyInput.TextSize = 15
keyInput.Font = Enum.Font.Gotham
keyInput.Parent = frame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 8)
inputCorner.Parent = keyInput

-- ข้อความแจ้งเตือน
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(1, -32, 0, 24)
statusLabel.Position = UDim2.new(0, 16, 0, 106)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
statusLabel.TextSize = 14
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.Parent = frame

-- ปุ่มยืนยันรหัสผ่าน
local submitButton = Instance.new("TextButton")
submitButton.Name = "SubmitButton"
submitButton.Size = UDim2.new(1, -32, 0, 40)
submitButton.Position = UDim2.new(0, 16, 0, 138)
submitButton.BackgroundColor3 = Color3.fromRGB(0, 170, 127)
submitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
submitButton.Text = "ยืนยันรหัสผ่าน"
submitButton.TextSize = 16
submitButton.Font = Enum.Font.GothamBold
submitButton.Parent = frame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = submitButton

-- ฟังก์ชันตรวจสอบรหัสผ่าน
local function checkKey()
	local enteredKey = keyInput.Text

	if enteredKey == CORRECT_KEY then
		statusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
		statusLabel.Text = "รหัสผ่านถูกต้อง!"
		task.wait(0.5)
		screenGui:Destroy()
		runUnlockedScript()
	else
		statusLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
		statusLabel.Text = "คุณไม่ถูก"
	end
end

submitButton.MouseButton1Click:Connect(checkKey)

keyInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		checkKey()
	end
end)
