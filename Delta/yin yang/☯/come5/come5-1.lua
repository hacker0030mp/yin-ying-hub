local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ตั้งค่ารหัสผ่านสำหรับลิงก์รองและลิงก์สคริปต์
local BACKUP_REQUIRED_KEY = "come5"

local PRIMARY_SCRIPT_URL = "https://api.jnkie.com/api/v1/luascripts/public/4e5b19a1750c6b98863e49c5e21c8ad6cd62395a2e1ca4a4017d3cc8ee9a520c/download"
local BACKUP_SCRIPT_URL = "https://raw.githubusercontent.com/hacker0030mp/yin-ying-hub/refs/heads/main/Delta/yin%20yang/%E2%98%AF/come5/excuter/RadiusFreezeZone.lua"

local function fetchAndCompile(url, label)
	if type(url) ~= "string" or url == "" or url:find("your%-backup%-script%.lua") then
		return nil, label .. " ยังไม่ได้ตั้งค่าลิงก์จริง"
	end

	local fetchOk, sourceCode = pcall(function()
		return game:HttpGet(url)
	end)

	if not fetchOk or type(sourceCode) ~= "string" or #sourceCode == 0 then
		return nil, "ดึงข้อมูลจาก" .. label .. "ไม่สำเร็จ"
	end

	local compileOk, compiledFnOrErr = pcall(loadstring, sourceCode)
	if not compileOk or type(compiledFnOrErr) ~= "function" then
		return nil, "โค้ดจาก" .. label .. "มีข้อผิดพลาด: " .. tostring(compiledFnOrErr)
	end

	return compiledFnOrErr, nil
end

-- ตรวจสอบลิงก์หลักก่อนว่าจะใช้ได้ไหม
local primaryFn, primaryErr = fetchAndCompile(PRIMARY_SCRIPT_URL, "ลิงก์หลัก")
local useBackup = (primaryFn == nil)
local backupFn, backupErr = nil, nil

if useBackup then
	warn("ลิงก์หลักใช้งานไม่ได้ (" .. tostring(primaryErr) .. ") ต้องใช้คีย์ '" .. BACKUP_REQUIRED_KEY .. "' เพื่อเปิดลิงก์รอง")
	backupFn, backupErr = fetchAndCompile(BACKUP_SCRIPT_URL, "ลิงก์รอง")
end

local function runUnlockedScript(enteredKey)
	if not useBackup and primaryFn then
		print("รหัสผ่านผ่านเงื่อนไข! กำลังรันลิงก์หลัก...")
		local runOk, runErr = pcall(primaryFn)
		if runOk then
			print("รันลิงก์หลักสำเร็จ")
			return
		end
		warn("รันลิงก์หลักไม่สำเร็จ: " .. tostring(runErr) .. " กำลังสลับไปลิงก์รอง...")
		if not backupFn then
			backupFn, backupErr = fetchAndCompile(BACKUP_SCRIPT_URL, "ลิงก์รอง")
		end
		if enteredKey ~= BACKUP_REQUIRED_KEY then
			warn("ลิงก์รองต้องใช้รหัสผ่าน '" .. BACKUP_REQUIRED_KEY .. "' เท่านั้น")
			return
		end
	end

	if backupFn then
		print("รหัสผ่านถูกต้อง! กำลังรันลิงก์รอง...")
		local runOk, runErr = pcall(backupFn)
		if runOk then
			print("รันลิงก์รองสำเร็จ")
		else
			warn("รันลิงก์รองไม่สำเร็จ: " .. tostring(runErr))
		end
	else
		warn("ลิงก์รองก็ใช้งานไม่ได้เช่นกัน: " .. tostring(backupErr))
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
keyInput.PlaceholderText = if useBackup then "กรอกรหัสผ่านสำหรับลิงก์รอง..." else "กรอกรหัสผ่านหรือเว้นว่างได้เลย..."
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

	-- ถ้าลิงก์หลักใช้งานได้: ใส่คีย์อะไรก็ได้ หรือเว้นว่างก็ได้
	-- ถ้าลิงก์หลักใช้งานไม่ได้ (ต้องใช้ลิงก์รอง): ต้องกรอกเป็น come5 เท่านั้น
	local isValid = (not useBackup) or (enteredKey == BACKUP_REQUIRED_KEY)

	if isValid then
		statusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
		statusLabel.Text = "รหัสผ่านถูกต้อง!"
		task.wait(0.5)
		screenGui:Destroy()
		runUnlockedScript(enteredKey)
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
	
