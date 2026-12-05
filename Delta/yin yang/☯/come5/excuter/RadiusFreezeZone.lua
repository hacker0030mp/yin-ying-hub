-- สคริปต์แช่แข็งวัตถุตามรัศมีรอบตัว + วงกลมสีขาวแสดงขอบเขต (0 - 200) - Delta Executor
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if game.CoreGui:FindFirstChild("RadiusFreezeRingGui") then
    game.CoreGui.RadiusFreezeRingGui:Destroy()
end
if Workspace:FindFirstChild("WhiteRadiusRingFolder") then
    Workspace.WhiteRadiusRingFolder:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local CloseBtn = Instance.new("TextButton")
local ToggleBtn = Instance.new("TextButton")
local RingToggleBtn = Instance.new("TextButton")
local InfoLabel = Instance.new("TextLabel")
local SliderTrack = Instance.new("Frame")
local SliderFill = Instance.new("Frame")
local SliderKnob = Instance.new("TextButton")
local Preset109Btn = Instance.new("TextButton")
local Preset200Btn = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")

ScreenGui.Name = "RadiusFreezeRingGui"
ScreenGui.Parent = game.CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
MainFrame.Position = UDim2.new(0.26, 0, 0.20, 0)
MainFrame.Size = UDim2.new(0, 295, 0, 265)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 9)

Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(13, 14, 19)
Title.Size = UDim2.new(1, 0, 0, 34)
Title.Font = Enum.Font.GothamBold
Title.Text = "  โซนแช่แข็งตามรัศมี (0 - 200)"
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 9)

CloseBtn.Parent = Title
CloseBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 55)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 13
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- ค่าเริ่มต้น = 0, ช่วงกลางสูงสุด = 109, สูงสุดจริง ๆ = 200
local MIN_RADIUS = 0
local MID_MAX_RADIUS = 109
local MAX_RADIUS = 200
local currentRadius = 0
local freezeEnabled = false
local showRingAlways = true
local draggingSlider = false

-- แสดงทั้ง รัศมี และ ความกว้าง (เส้นผ่านศูนย์กลาง = รัศมี * 2)
InfoLabel.Parent = MainFrame
InfoLabel.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
InfoLabel.Position = UDim2.new(0.05, 0, 0, 42)
InfoLabel.Size = UDim2.new(0.9, 0, 0, 28)
InfoLabel.Font = Enum.Font.GothamBold
InfoLabel.Text = "รัศมี: 0  |  ความกว้าง: 0  (กลางสูงสุด 109 / สูงสุด 200)"
InfoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
InfoLabel.TextSize = 11
Instance.new("UICorner", InfoLabel).CornerRadius = UDim.new(0, 6)

-- แถบเลื่อน (Slider)
SliderTrack.Parent = MainFrame
SliderTrack.BackgroundColor3 = Color3.fromRGB(40, 44, 56)
SliderTrack.Position = UDim2.new(0.05, 0, 0, 78)
SliderTrack.Size = UDim2.new(0.9, 0, 0, 14)
Instance.new("UICorner", SliderTrack).CornerRadius = UDim.new(1, 0)

SliderFill.Parent = SliderTrack
SliderFill.BackgroundColor3 = Color3.fromRGB(220, 235, 255)
SliderFill.Size = UDim2.new(0, 0, 1, 0)
Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

SliderKnob.Parent = SliderTrack
SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SliderKnob.Position = UDim2.new(0, -10, 0.5, -10)
SliderKnob.Size = UDim2.new(0, 20, 0, 20)
SliderKnob.Text = ""
Instance.new("UICorner", SliderKnob).CornerRadius = UDim2.new(1, 0)

-- ==========================================
-- สร้างวงกลมสีขาวแสดงขอบเขตรัศมีรอบตัว (36 ส่วนต่อวง)
-- ==========================================
local RingFolder = Instance.new("Folder")
RingFolder.Name = "WhiteRadiusRingFolder"
RingFolder.Parent = Workspace

local SEGMENTS = 36
local ringParts = {}

for i = 1, SEGMENTS do
    local seg = Instance.new("Part")
    seg.Name = "RadiusCircleSegment_" .. i
    seg.Anchored = true
    seg.CanCollide = false
    seg.CastShadow = false
    seg.Material = Enum.Material.Neon
    seg.Color = Color3.fromRGB(255, 255, 255)
    seg.Transparency = 0.15
    seg.Size = Vector3.new(0.6, 0.35, 2)
    seg.Parent = RingFolder
    table.insert(ringParts, seg)
end

-- ป้ายลอยบอก รัศมี และ ความกว้าง ตรงขอบวงกลมด้านหน้า
local BadgePart = Instance.new("Part")
BadgePart.Name = "RadiusDimensionPart"
BadgePart.Anchored = true
BadgePart.CanCollide = false
BadgePart.CastShadow = false
BadgePart.Transparency = 1
BadgePart.Size = Vector3.new(1, 1, 1)
BadgePart.Parent = RingFolder

local Billboard = Instance.new("BillboardGui")
Billboard.Parent = BadgePart
Billboard.Size = UDim2.new(0, 210, 0, 42)
Billboard.StudsOffset = Vector3.new(0, 3.5, 0)
Billboard.AlwaysOnTop = true

local BadgeText = Instance.new("TextLabel")
BadgeText.Parent = Billboard
BadgeText.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
BadgeText.BackgroundTransparency = 0.2
BadgeText.Size = UDim2.new(1, 0, 1, 0)
BadgeText.Font = Enum.Font.GothamBold
BadgeText.Text = "รัศมี: 0 | ความกว้าง: 0"
BadgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
BadgeText.TextSize = 13
Instance.new("UICorner", BadgeText).CornerRadius = UDim.new(0, 6)

local function updateWhiteCircleVisual()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local width = currentRadius * 2

    InfoLabel.Text = "รัศมี: " .. tostring(currentRadius) .. "  |  ความกว้าง: " .. tostring(width) .. "  (สูงสุดกลาง 109 / เต็ม 200)"
    BadgeText.Text = "รัศมี: " .. tostring(currentRadius) .. "  |  ความกว้าง: " .. tostring(width)

    if not root or not showRingAlways or currentRadius <= 0 then
        for _, seg in ipairs(ringParts) do
            seg.Transparency = 1
        end
        BadgePart.Transparency = 1
        Billboard.Enabled = false
        return
    end

    Billboard.Enabled = true
    local basePos = root.Position - Vector3.new(0, 2.5, 0)
    local circumference = 2 * math.pi * currentRadius
    local arcLength = math.max(1.2, (circumference / SEGMENTS) * 0.92)
    local ringColor = freezeEnabled and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(235, 242, 255)

    for i, seg in ipairs(ringParts) do
        local angle1 = ((i - 1) / SEGMENTS) * math.pi * 2
        local angle2 = (i / SEGMENTS) * math.pi * 2
        local midAngle = (angle1 + angle2) * 0.5

        local x = basePos.X + math.cos(midAngle) * currentRadius
        local z = basePos.Z + math.sin(midAngle) * currentRadius
        local pos = Vector3.new(x, basePos.Y, z)

        -- วางแท่งตามแนวเส้นรอบวงกลม
        local tangentX = -math.sin(midAngle)
        local tangentZ = math.cos(midAngle)
        local lookAtPos = pos + Vector3.new(tangentX, 0, tangentZ)

        seg.Size = Vector3.new(0.7, 0.35, arcLength)
        seg.Color = ringColor
        seg.Transparency = freezeEnabled and 0.05 or 0.25
        seg.CFrame = CFrame.lookAt(pos, lookAtPos)
    end

    -- วางป้ายบอกค่าไว้ตรงขอบวงกลมด้านหน้าตัวละคร
    local frontPos = basePos + Vector3.new(0, 0, -currentRadius)
    BadgePart.Position = frontPos
end

local function setRadiusValue(val)
    val = math.clamp(math.floor(val + 0.5), MIN_RADIUS, MAX_RADIUS)
    currentRadius = val
    local ratio = (currentRadius - MIN_RADIUS) / (MAX_RADIUS - MIN_RADIUS)
    SliderFill.Size = UDim2.new(ratio, 0, 1, 0)
    SliderKnob.Position = UDim2.new(ratio, -10, 0.5, -10)
    updateWhiteCircleVisual()
end

local function updateSliderFromInput(inputPositionX)
    local trackPos = SliderTrack.AbsolutePosition.X
    local trackSize = SliderTrack.AbsoluteSize.X
    if trackSize <= 0 then return end
    local alpha = math.clamp((inputPositionX - trackPos) / trackSize, 0, 1)
    setRadiusValue(MIN_RADIUS + alpha * (MAX_RADIUS - MIN_RADIUS))
end

SliderKnob.MouseButton1Down:Connect(function()
    draggingSlider = true
end)

SliderTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        updateSliderFromInput(input.Position.X)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSliderFromInput(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
    end
end)

-- ปุ่มลัด 109 (กลางสูงสุด) และ 200 (สูงสุดจริง)
Preset109Btn.Parent = MainFrame
Preset109Btn.BackgroundColor3 = Color3.fromRGB(48, 72, 108)
Preset109Btn.Position = UDim2.new(0.05, 0, 0, 102)
Preset109Btn.Size = UDim2.new(0.43, 0, 0, 28)
Preset109Btn.Font = Enum.Font.GothamBold
Preset109Btn.Text = "กลางสูงสุด: 109"
Preset109Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
Preset109Btn.TextSize = 11
Instance.new("UICorner", Preset109Btn).CornerRadius = UDim2.new(0, 6)

Preset200Btn.Parent = MainFrame
Preset200Btn.BackgroundColor3 = Color3.fromRGB(108, 62, 128)
Preset200Btn.Position = UDim2.new(0.52, 0, 0, 102)
Preset200Btn.Size = UDim2.new(0.43, 0, 0, 28)
Preset200Btn.Font = Enum.Font.GothamBold
Preset200Btn.Text = "สูงสุดจริง: 200"
Preset200Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
Preset200Btn.TextSize = 11
Instance.new("UICorner", Preset200Btn).CornerRadius = UDim.new(0, 6)

Preset109Btn.MouseButton1Click:Connect(function()
    setRadiusValue(109)
end)

Preset200Btn.MouseButton1Click:Connect(function()
    setRadiusValue(200)
end)

-- ปุ่มเปิด/ปิดโหมดแช่แข็ง
ToggleBtn.Parent = MainFrame
ToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 139, 87)
ToggleBtn.Position = UDim2.new(0.05, 0, 0, 138)
ToggleBtn.Size = UDim2.new(0.43, 0, 0, 36)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "แช่แข็ง: ปิด"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 12
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

-- ปุ่มแสดงวงกลมขาวตลอดเวลา (ค่าเริ่มต้นเปิดไว้ทั้งตอนใช้และไม่ใช้)
RingToggleBtn.Parent = MainFrame
RingToggleBtn.BackgroundColor3 = Color3.fromRGB(75, 85, 105)
RingToggleBtn.Position = UDim2.new(0.52, 0, 0, 138)
RingToggleBtn.Size = UDim2.new(0.43, 0, 0, 36)
RingToggleBtn.Font = Enum.Font.GothamBold
RingToggleBtn.Text = "วงกลมขาว: เปิด"
RingToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RingToggleBtn.TextSize = 12
Instance.new("UICorner", RingToggleBtn).CornerRadius = UDim.new(0, 6)

StatusLabel.Parent = MainFrame
StatusLabel.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
StatusLabel.Position = UDim2.new(0.05, 0, 0, 184)
StatusLabel.Size = UDim2.new(0.9, 0, 0, 68)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "สถานะ: พร้อมใช้งาน | วงกลมสีขาวแสดงขอบเขตรัศมีและความกว้างตลอดเวลา"
StatusLabel.TextColor3 = Color3.fromRGB(185, 225, 255)
StatusLabel.TextSize = 11
StatusLabel.TextWrapped = true
Instance.new("UICorner", StatusLabel).CornerRadius = UDim.new(0, 6)

RingToggleBtn.MouseButton1Click:Connect(function()
    showRingAlways = not showRingAlways
    RingToggleBtn.Text = showRingAlways and "วงกลมขาว: เปิด" or "วงกลมขาว: ปิด"
    RingToggleBtn.BackgroundColor3 = showRingAlways and Color3.fromRGB(75, 85, 105) or Color3.fromRGB(45, 45, 50)
    updateWhiteCircleVisual()
end)

-- ระบบแช่แข็งเฉพาะวัตถุที่อยู่ในรัศมีรอบตัว
local frozenMap = {}

local function isPlayerCharacterPart(part)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and part:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

local function isFreezableCandidate(part)
    if not part:IsA("BasePart") then return false end
    if part:IsDescendantOf(RingFolder) then return false end
    if isPlayerCharacterPart(part) then return false end
    local maxDim = math.max(part.Size.X, part.Size.Y, part.Size.Z)
    if maxDim > 60 then return false end
    return true
end

local function unfreezePart(part)
    local saved = frozenMap[part]
    if saved and part and part.Parent then
        pcall(function()
            part.Anchored = false
            part.AssemblyLinearVelocity = saved.LinVel
            part.AssemblyAngularVelocity = saved.AngVel
        end)
    end
    frozenMap[part] = nil
end

local function unfreezeAll()
    for part in pairs(frozenMap) do
        unfreezePart(part)
    end
    frozenMap = {}
end

ToggleBtn.MouseButton1Click:Connect(function()
    freezeEnabled = not freezeEnabled
    if freezeEnabled then
        ToggleBtn.Text = "แช่แข็ง: เปิด"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(195, 60, 65)
        StatusLabel.Text = "สถานะ: เปิดแช่แข็งในรัศมี " .. tostring(currentRadius) .. " (ความกว้าง " .. tostring(currentRadius * 2) .. ")"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 195, 130)
    else
        ToggleBtn.Text = "แช่แข็ง: ปิด"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 139, 87)
        unfreezeAll()
        StatusLabel.Text = "สถานะ: ปิดแช่แข็งแล้ว (วงกลมสีขาวยังแสดงขอบเขตอยู่)"
        StatusLabel.TextColor3 = Color3.fromRGB(140, 240, 175)
    end
    updateWhiteCircleVisual()
end)

-- อัปเดตวงกลมสีขาวทุกเฟรมให้ตามตำแหน่งตัวละครทันที
RunService.RenderStepped:Connect(function()
    updateWhiteCircleVisual()
end)

-- ตรวจสอบระยะแบบ Real-time: อยู่ในรัศมี -> แช่แข็ง | อยู่นอกรัศมี -> ปล่อยเคลื่อนที่ตามปกติ
local lastCheck = 0
RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - lastCheck < 0.12 then return end
    lastCheck = now

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not freezeEnabled or not root then
        return
    end

    local centerPos = root.Position
    local frozenCount = 0

    for part in pairs(frozenMap) do
        if not part or not part.Parent then
            frozenMap[part] = nil
        else
            local dist = (part.Position - centerPos).Magnitude
            if dist > currentRadius then
                unfreezePart(part)
            else
                if not part.Anchored then
                    part.Anchored = true
                end
                frozenCount += 1
            end
        end
    end

    if currentRadius > 0 then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if isFreezableCandidate(obj) and not obj.Anchored and not frozenMap[obj] then
                local dist = (obj.Position - centerPos).Magnitude
                if dist <= currentRadius then
                    frozenMap[obj] = {
                        LinVel = obj.AssemblyLinearVelocity,
                        AngVel = obj.AssemblyAngularVelocity
                    }
                    obj.Anchored = true
                    frozenCount += 1
                end
            end
        end
    end

    StatusLabel.Text = "สถานะ: รัศมี " .. tostring(currentRadius) .. " | ความกว้าง " .. tostring(currentRadius * 2) .. " | แช่แข็งอยู่ " .. tostring(frozenCount) .. " ชิ้น"
    StatusLabel.TextColor3 = Color3.fromRGB(185, 225, 255)
end)

CloseBtn.MouseButton1Click:Connect(function()
    freezeEnabled = false
    unfreezeAll()
    if RingFolder then RingFolder:Destroy() end
    ScreenGui:Destroy()
end)

setRadiusValue(0)
