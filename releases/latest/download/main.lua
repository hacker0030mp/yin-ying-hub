--[[
    YIN-YING HUB UI Library (Unified Edition)
    Version: 2.0.0
    Runtime: Roblox Luau (Studio & Live Client compatible)

    Combines:
    - YIN-YING HUB's clean, responsive mobile/desktop layout, themes (Dark, Light, Midnight),
      and intuitive API (GetState, SetState, GetKey, SetKey, SetOptions, etc.)
    - Fluent UI's rich features: Lucide Icons, acrylic/glass effects, RGB/HSV + Hex Colorpicker,
      Multi-select & Searchable Dropdowns, Modal Dialogs, Acrylic Notifications, Minimize Keybind,
      and global Options registry (`Library.Options[idx]`) for seamless SaveManager integration.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "YIN-YING HUB must be required by a client LocalScript")

local Library = {
    Version = "2.0.0",
    Name = "YIN-YING HUB",
    Theme = "Dark",
    Themes = { "Dark", "Darker", "Light", "Midnight", "Aqua", "Amethyst", "Rose" },
    Options = {},
    Windows = {},
    OpenFrames = {},
    Window = nil,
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

-- ============================================================================
-- THEMES (Combined YIN-YING HUB & Fluent Palettes)
-- ============================================================================
local Themes = {
    Dark = {
        Background = Color3.fromRGB(15, 18, 28),
        Surface = Color3.fromRGB(23, 28, 42),
        Surface2 = Color3.fromRGB(31, 38, 56),
        Text = Color3.fromRGB(240, 244, 255),
        Muted = Color3.fromRGB(155, 166, 190),
        Accent = Color3.fromRGB(91, 119, 255),
        Accent2 = Color3.fromRGB(50, 205, 220),
        Border = Color3.fromRGB(55, 65, 88),
        Danger = Color3.fromRGB(235, 82, 95),
    },
    Darker = {
        Background = Color3.fromRGB(10, 10, 14),
        Surface = Color3.fromRGB(18, 18, 24),
        Surface2 = Color3.fromRGB(26, 26, 34),
        Text = Color3.fromRGB(240, 240, 245),
        Muted = Color3.fromRGB(140, 140, 155),
        Accent = Color3.fromRGB(72, 138, 182),
        Accent2 = Color3.fromRGB(100, 175, 220),
        Border = Color3.fromRGB(40, 40, 50),
        Danger = Color3.fromRGB(220, 70, 85),
    },
    Light = {
        Background = Color3.fromRGB(239, 243, 250),
        Surface = Color3.fromRGB(255, 255, 255),
        Surface2 = Color3.fromRGB(226, 232, 243),
        Text = Color3.fromRGB(30, 38, 55),
        Muted = Color3.fromRGB(100, 112, 133),
        Accent = Color3.fromRGB(70, 98, 225),
        Accent2 = Color3.fromRGB(0, 155, 175),
        Border = Color3.fromRGB(205, 214, 229),
        Danger = Color3.fromRGB(210, 60, 75),
    },
    Midnight = {
        Background = Color3.fromRGB(8, 11, 20),
        Surface = Color3.fromRGB(14, 20, 35),
        Surface2 = Color3.fromRGB(22, 31, 52),
        Text = Color3.fromRGB(235, 245, 255),
        Muted = Color3.fromRGB(130, 155, 185),
        Accent = Color3.fromRGB(0, 190, 255),
        Accent2 = Color3.fromRGB(151, 92, 255),
        Border = Color3.fromRGB(32, 57, 83),
        Danger = Color3.fromRGB(255, 85, 110),
    },
    Aqua = {
        Background = Color3.fromRGB(14, 28, 32),
        Surface = Color3.fromRGB(22, 42, 46),
        Surface2 = Color3.fromRGB(30, 58, 64),
        Text = Color3.fromRGB(235, 250, 250),
        Muted = Color3.fromRGB(145, 185, 185),
        Accent = Color3.fromRGB(60, 185, 185),
        Accent2 = Color3.fromRGB(110, 225, 210),
        Border = Color3.fromRGB(45, 85, 90),
        Danger = Color3.fromRGB(235, 85, 95),
    },
    Amethyst = {
        Background = Color3.fromRGB(20, 15, 30),
        Surface = Color3.fromRGB(30, 22, 45),
        Surface2 = Color3.fromRGB(42, 32, 62),
        Text = Color3.fromRGB(245, 240, 255),
        Muted = Color3.fromRGB(165, 150, 190),
        Accent = Color3.fromRGB(130, 85, 220),
        Accent2 = Color3.fromRGB(185, 120, 255),
        Border = Color3.fromRGB(65, 50, 90),
        Danger = Color3.fromRGB(235, 80, 110),
    },
    Rose = {
        Background = Color3.fromRGB(28, 15, 22),
        Surface = Color3.fromRGB(42, 22, 32),
        Surface2 = Color3.fromRGB(58, 30, 44),
        Text = Color3.fromRGB(255, 240, 245),
        Muted = Color3.fromRGB(190, 150, 165),
        Accent = Color3.fromRGB(215, 70, 115),
        Accent2 = Color3.fromRGB(255, 125, 160),
        Border = Color3.fromRGB(85, 45, 65),
        Danger = Color3.fromRGB(245, 75, 85),
    },
}

local Theme = Themes.Dark
local ThemeRegistry = {}

local function registerTheme(obj, map)
    ThemeRegistry[obj] = map
    for prop, key in pairs(map) do
        if Theme[key] then
            obj[prop] = Theme[key]
        end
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
                    if Theme[key] then
                        obj[prop] = Theme[key]
                    end
                end
            else
                ThemeRegistry[obj] = nil
            end
        end
    end
end

-- ============================================================================
-- LUCIDE ICONS (Popular Subset from Fluent)
-- ============================================================================
local Icons = {
    ["lucide-home"] = "rbxassetid://10723407389",
    ["lucide-settings"] = "rbxassetid://10734950309",
    ["lucide-settings-2"] = "rbxassetid://10734950020",
    ["lucide-user"] = "rbxassetid://10747373176",
    ["lucide-users"] = "rbxassetid://10747373426",
    ["lucide-shield"] = "rbxassetid://10734951847",
    ["lucide-sword"] = "rbxassetid://10734975486",
    ["lucide-swords"] = "rbxassetid://10734975692",
    ["lucide-crosshair"] = "rbxassetid://10709818534",
    ["lucide-eye"] = "rbxassetid://10723346959",
    ["lucide-zap"] = "rbxassetid://10723345749",
    ["lucide-flame"] = "rbxassetid://10723376114",
    ["lucide-star"] = "rbxassetid://10734966248",
    ["lucide-heart"] = "rbxassetid://10723406885",
    ["lucide-package"] = "rbxassetid://10734909540",
    ["lucide-folder"] = "rbxassetid://10723387563",
    ["lucide-file"] = "rbxassetid://10723374641",
    ["lucide-save"] = "rbxassetid://10734941499",
    ["lucide-trash"] = "rbxassetid://10747362393",
    ["lucide-search"] = "rbxassetid://10734943674",
    ["lucide-sliders"] = "rbxassetid://10734963400",
    ["lucide-terminal"] = "rbxassetid://10734982144",
    ["lucide-code"] = "rbxassetid://10709810463",
    ["lucide-globe"] = "rbxassetid://10723404337",
    ["lucide-map"] = "rbxassetid://10734886202",
    ["lucide-compass"] = "rbxassetid://10709811445",
    ["lucide-bell"] = "rbxassetid://10709775704",
    ["lucide-info"] = "rbxassetid://10723415903",
    ["lucide-alert-circle"] = "rbxassetid://10709752996",
    ["lucide-check"] = "rbxassetid://10709790644",
    ["lucide-x"] = "rbxassetid://10747384394",
    ["lucide-chevron-down"] = "rbxassetid://10709790948",
    ["lucide-chevron-right"] = "rbxassetid://10709791437",
    ["lucide-palette"] = "rbxassetid://10734910430",
    ["lucide-keyboard"] = "rbxassetid://10723416765",
    ["lucide-gamepad-2"] = "rbxassetid://10723395215",
    ["lucide-trophy"] = "rbxassetid://10747363809",
    ["lucide-coins"] = "rbxassetid://10709811110",
    ["lucide-lock"] = "rbxassetid://10723434711",
    ["lucide-unlock"] = "rbxassetid://10747366027",
}

function Library:GetIcon(name)
    if type(name) ~= "string" or name == "" then return nil end
    if name:match("^rbxassetid://") or name:match("^http") then
        return name
    end
    return Icons["lucide-" .. name] or Icons[name]
end

-- ============================================================================
-- UTILITIES & HELPERS
-- ============================================================================
local function addSignal(signal, callback)
    local conn = signal:Connect(callback)
    table.insert(Library._signals, conn)
    return conn
end

local function create(className, props, children)
    local object = Instance.new(className)
    local themeMap = nil
    for key, value in pairs(props or {}) do
        if key == "ThemeTag" then
            themeMap = value
        else
            object[key] = value
        end
    end
    if themeMap then
        registerTheme(object, themeMap)
    end
    for _, child in ipairs(children or {}) do
        child.Parent = object
    end
    return object
end

local function corner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent,
    })
end

local function stroke(parent, colorKey, transparency)
    local props = {
        Transparency = transparency or 0.4,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    }
    if type(colorKey) == "string" then
        props.ThemeTag = { Color = colorKey }
    else
        props.Color = colorKey or Theme.Border
    end
    return create("UIStroke", props)
end

local function tween(object, duration, properties)
    local info = TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

local function textLabel(parent, text, size, colorKey, bold)
    local props = {
        Parent = parent,
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
        RichText = true,
    }
    if type(colorKey) == "string" then
        props.ThemeTag = { TextColor3 = colorKey }
    else
        props.TextColor3 = colorKey or Theme.Text
    end
    return create("TextLabel", props)
end

local function makeList(parent, padding)
    local layout = create("UIListLayout", {
        Parent = parent,
        Padding = UDim.new(0, padding or 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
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
    if not ok then
        local _, idx = tostring(err):find(":%d+: ")
        local msg = idx and tostring(err):sub(idx + 1) or tostring(err)
        warn("[YIN-YING HUB] Callback error: " .. msg)
        self:Notify({
            Title = "Interface",
            Content = "Callback error",
            SubContent = msg,
            Duration = 5,
        })
    end
end

function Library:Round(value, factor)
    if factor == 0 then return math.floor(value) end
    local s = tostring(value)
    return s:find("%.") and tonumber(s:sub(1, s:find("%.") + factor)) or value
end

-- ============================================================================
-- ACRYLIC / GLASS EFFECT (Optional Studio-safe DepthOfField + Glass Tint)
-- ============================================================================
local AcrylicEffect = nil
local DisabledDOFs = {}

local function setAcrylicEnabled(enabled)
    Library.Acrylic = enabled
    if enabled then
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("DepthOfFieldEffect") and v ~= AcrylicEffect then
                DisabledDOFs[v] = v.Enabled
                v.Enabled = false
            end
        end
        if not AcrylicEffect then
            AcrylicEffect = Instance.new("DepthOfFieldEffect")
            AcrylicEffect.Name = "YinYingAcrylicDOF"
            AcrylicEffect.FarIntensity = 0
            AcrylicEffect.InFocusRadius = 0.1
            AcrylicEffect.NearIntensity = 0.85
        end
        AcrylicEffect.Parent = Lighting
    else
        if AcrylicEffect then
            AcrylicEffect.Parent = nil
        end
        for dof, prev in pairs(DisabledDOFs) do
            if dof and dof.Parent then
                dof.Enabled = prev
            end
        end
        table.clear(DisabledDOFs)
    end
end

-- ============================================================================
-- NOTIFICATION STACK (Supports Title, Content, SubContent, Duration)
-- ============================================================================
local NotificationHolder = nil

local function initNotifications(screen)
    NotificationHolder = create("Frame", {
        Name = "Notifications",
        Parent = screen,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, 310, 1, -32),
        BackgroundTransparency = 1,
        ZIndex = 100,
    })
    create("UIListLayout", {
        Parent = NotificationHolder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
    })
end

function Library:Notify(data)
    data = data or {}
    if not NotificationHolder or not NotificationHolder.Parent then return end

    local hasSub = data.SubContent and data.SubContent ~= ""
    local card = create("Frame", {
        Parent = NotificationHolder,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
    })

    local inner = create("Frame", {
        Parent = card,
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ThemeTag = { BackgroundColor3 = "Surface" },
    })
    corner(inner, 9)
    stroke(inner, "Accent", 0.25)

    local pad = create("UIPadding", {
        Parent = inner,
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    })

    local list = create("UIListLayout", {
        Parent = inner,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
    })

    local titleRow = create("Frame", {
        Parent = inner,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
    })

    local titleLabel = textLabel(titleRow, data.Title or "Notification", 13, "Text", true)
    titleLabel.Size = UDim2.new(1, -22, 1, 0)

    local closeBtn = create("TextButton", {
        Parent = titleRow,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        Text = "×",
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        ThemeTag = { TextColor3 = "Muted" },
    })

    if data.Content and data.Content ~= "" then
        local contentLabel = textLabel(inner, data.Content, 12, "Text", false)
        contentLabel.Size = UDim2.new(1, 0, 0, 0)
        contentLabel.AutomaticSize = Enum.AutomaticSize.Y
    end

    if hasSub then
        local subLabel = textLabel(inner, data.SubContent, 11, "Muted", false)
        subLabel.Size = UDim2.new(1, 0, 0, 0)
        subLabel.AutomaticSize = Enum.AutomaticSize.Y
    end

    tween(inner, 0.22, { Position = UDim2.fromScale(0, 0) })

    local closed = false
    local function closeNotif()
        if closed then return end
        closed = true
        tween(inner, 0.2, { Position = UDim2.new(1, 20, 0, 0) })
        task.wait(0.22)
        if card and card.Parent then card:Destroy() end
    end

    closeBtn.MouseButton1Click:Connect(closeNotif)
    if data.Duration then
        task.delay(tonumber(data.Duration) or 4, closeNotif)
    end

    return { Close = closeNotif }
end

-- ============================================================================
-- LIBRARY CONTROLS (Theme, Transparency, Acrylic, Destroy)
-- ============================================================================
function Library:SetTheme(name)
    assert(Themes[name], "Unknown theme: " .. tostring(name))
    applyTheme(name)
    return self
end

function Library:ToggleAcrylic(state)
    if self.UseAcrylic then
        setAcrylicEnabled(state == true)
    end
end

function Library:ToggleTransparency(state)
    self.Transparency = state == true
    if self.Window and self.Window.Root then
        tween(self.Window.Root, 0.2, { BackgroundTransparency = self.Transparency and 0.14 or 0 })
    end
end

function Library:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    self.Unloaded = true
    setAcrylicEnabled(false)
    for i = #self._signals, 1, -1 do
        local conn = table.remove(self._signals, i)
        pcall(function() conn:Disconnect() end)
    end
    if self.Window then
        self.Window:Destroy()
    end
    if self.GUI then
        self.GUI:Destroy()
    end
end

-- ============================================================================
-- WINDOW CREATION
-- ============================================================================
function Library:CreateWindow(config)
    assert(not self._destroyed, "Library has been destroyed")
    config = config or {}
    assert(type(config.Title) == "string" and config.Title ~= "", "CreateWindow requires Title")
    if self.Window then
        warn("[YIN-YING HUB] Only one window per library instance is supported.")
        return self.Window
    end

    if config.Theme and Themes[config.Theme] then
        applyTheme(config.Theme)
    end
    if config.MinimizeKey then
        self.MinimizeKey = config.MinimizeKey
    end
    if config.Acrylic then
        self.UseAcrylic = true
        setAcrylicEnabled(true)
    end

    local parentGui = (RunService:IsStudio() and LocalPlayer:WaitForChild("PlayerGui"))
        or (gethui and gethui())
        or game:GetService("CoreGui")

    -- Fallback if CoreGui is restricted in live game client
    local okCore = pcall(function() return parentGui.Name end)
    if not okCore then
        parentGui = LocalPlayer:WaitForChild("PlayerGui")
    end

    local screen = create("ScreenGui", {
        Name = "YinYingHub_" .. tostring(math.floor(os.clock() * 1000)),
        Parent = parentGui,
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 50,
    })
    if protectgui then pcall(protectgui, screen) end
    self.GUI = screen
    initNotifications(screen)

    local defaultSize = config.Size or UDim2.fromOffset(640, 440)
    local root = create("Frame", {
        Name = "Window",
        Parent = screen,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = defaultSize,
        BackgroundTransparency = self.Transparency and 0.12 or 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ThemeTag = { BackgroundColor3 = "Background" },
    })
    corner(root, 12)
    stroke(root, "Border", 0.2)

    -- Subtle glass noise/gradient overlay (Fluent style)
    create("UIGradient", {
        Parent = root,
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 0.08),
        }),
    })

    -- Top Bar
    local top = create("Frame", {
        Parent = root,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 46),
        ThemeTag = { BackgroundColor3 = "Surface" },
    })
    create("Frame", {
        Parent = top,
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 0.5,
        ThemeTag = { BackgroundColor3 = "Border" },
    })

    local titleLabel = textLabel(top, config.Title, 15, "Text", true)
    titleLabel.Position = UDim2.fromOffset(16, 0)
    titleLabel.Size = UDim2.new(0.5, 0, 1, 0)

    local subLabel = textLabel(top, config.SubTitle or "YIN-YING HUB", 11, "Muted", false)
    subLabel.TextXAlignment = Enum.TextXAlignment.Right
    subLabel.Position = UDim2.new(1, -245, 0, 0)
    subLabel.Size = UDim2.fromOffset(130, 46)

    local function makeTopBtn(text, offsetRight, callback)
        local btn = create("TextButton", {
            Parent = top,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offsetRight, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            Text = text,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            AutoButtonColor = false,
            ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
        })
        corner(btn, 7)
        btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.Accent }) end)
        btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.Surface2 }) end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    -- Navigation Sidebar
    local tabWidth = config.TabWidth or 150
    local tabBar = create("ScrollingFrame", {
        Parent = root,
        Position = UDim2.fromOffset(10, 56),
        Size = UDim2.new(0, tabWidth, 1, -66),
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ThemeTag = { BackgroundColor3 = "Surface", ScrollBarImageColor3 = "Accent" },
    })
    corner(tabBar, 8)
    stroke(tabBar, "Border", 0.45)
    makeList(tabBar, 5)
    create("UIPadding", {
        Parent = tabBar,
        PaddingTop = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 8),
    })

    -- Content Area
    local pages = create("Frame", {
        Parent = root,
        Position = UDim2.new(0, tabWidth + 20, 0, 56),
        Size = UDim2.new(1, -(tabWidth + 30), 1, -66),
        BackgroundTransparency = 1,
    })

    local window = {
        Screen = screen,
        Root = root,
        Tabs = {},
        ActiveTab = nil,
        Minimized = false,
        Maximized = false,
        _notifiedMinimize = false,
        _destroyed = false,
    }

    -- Fluent-style Modal Dialog Support
    function window:Dialog(dialogConfig)
        dialogConfig = dialogConfig or {}
        Library.DialogOpen = true

        local overlay = create("TextButton", {
            Parent = root,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 50,
        })
        corner(overlay, 12)
        tween(overlay, 0.18, { BackgroundTransparency = 0.45 })

        local box = create("Frame", {
            Parent = overlay,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(320, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 51,
            ThemeTag = { BackgroundColor3 = "Surface" },
        })
        corner(box, 10)
        stroke(box, "Accent", 0.25)
        create("UIPadding", {
            Parent = box,
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 16),
            PaddingRight = UDim.new(0, 16),
        })
        create("UIListLayout", {
            Parent = box,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
        })

        local dTitle = textLabel(box, dialogConfig.Title or "Dialog", 16, "Text", true)
        dTitle.Size = UDim2.new(1, 0, 0, 22)
        dTitle.ZIndex = 52

        local dBody = textLabel(box, dialogConfig.Content or "", 13, "Muted", false)
        dBody.Size = UDim2.new(1, 0, 0, 0)
        dBody.AutomaticSize = Enum.AutomaticSize.Y
        dBody.ZIndex = 52

        local btnRow = create("Frame", {
            Parent = box,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 34),
            ZIndex = 52,
        })
        local buttons = dialogConfig.Buttons or { { Title = "OK" } }
        create("UIListLayout", {
            Parent = btnRow,
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 8),
        })

        local function closeDialog()
            Library.DialogOpen = false
            if overlay and overlay.Parent then overlay:Destroy() end
        end

        for _, btnData in ipairs(buttons) do
            local b = create("TextButton", {
                Parent = btnRow,
                Size = UDim2.new(1 / #buttons, -((#buttons - 1) * 8) / #buttons, 1, 0),
                Text = btnData.Title or "Button",
                Font = Enum.Font.GothamSemibold,
                TextSize = 13,
                AutoButtonColor = false,
                ZIndex = 53,
                ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
            })
            corner(b, 7)
            stroke(b, "Border", 0.3)
            b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = Theme.Accent }) end)
            b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = Theme.Surface2 }) end)
            b.MouseButton1Click:Connect(function()
                Library:SafeCallback(btnData.Callback)
                closeDialog()
            end)
        end
    end

    function window:Notify(data)
        return Library:Notify(data)
    end

    function window:SetVisible(value)
        self.Minimized = value == false
        root.Visible = not self.Minimized
    end

    function window:Minimize()
        self:SetVisible(self.Minimized)
        if self.Minimized and not self._notifiedMinimize then
            self._notifiedMinimize = true
            local keyName = (type(Library.MinimizeKeybind) == "table" and Library.MinimizeKeybind.Value)
                or Library.MinimizeKey.Name
            Library:Notify({
                Title = "Interface",
                Content = "Press " .. tostring(keyName) .. " to toggle the interface.",
                Duration = 5,
            })
        end
    end

    function window:Maximize(state)
        self.Maximized = (state ~= nil) and state or (not self.Maximized)
        local camera = workspace.CurrentCamera
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        if self.Maximized then
            root.Position = UDim2.fromScale(0.5, 0.5)
            tween(root, 0.2, { Size = UDim2.fromOffset(vp.X - 24, vp.Y - 48) })
        else
            tween(root, 0.2, { Size = defaultSize })
        end
    end

    function window:SelectTab(index)
        local target = self.Tabs[index or 1]
        if target then target:Show() end
    end

    function window:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        if self.Screen then self.Screen:Destroy() end
        Library.Window = nil
    end

    -- Top bar buttons: Minimize (-), Maximize (□), Close (× with Fluent confirmation dialog)
    makeTopBtn("—", -78, function() window:Minimize() end)
    makeTopBtn("□", -44, function() window:Maximize() end)
    makeTopBtn("×", -10, function()
        window:Dialog({
            Title = "Close",
            Content = "Are you sure you want to unload the interface?",
            Buttons = {
                { Title = "Yes", Callback = function() Library:Destroy() end },
                { Title = "No" },
            },
        })
    end)

    -- Minimize Keybind Listener
    addSignal(UserInputService.InputBegan, function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then return end
        if type(Library.MinimizeKeybind) == "table" and Library.MinimizeKeybind.Type == "Keybind" then
            if input.KeyCode.Name == tostring(Library.MinimizeKeybind.Value) then
                window:Minimize()
            end
        elseif input.KeyCode == Library.MinimizeKey then
            window:Minimize()
        end
    end)

    -- ========================================================================
    -- TAB & SECTION BUILDERS (Supports both Fluent & YIN-YING HUB signatures)
    -- ========================================================================
    function window:AddTab(tabConfig)
        tabConfig = type(tabConfig) == "table" and tabConfig or { Title = tostring(tabConfig) }
        assert(type(tabConfig.Title) == "string", "AddTab requires Title")

        local iconId = Library:GetIcon(tabConfig.Icon)
        local tabBtn = create("TextButton", {
            Parent = tabBar,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 34),
            Text = "",
            ThemeTag = { BackgroundColor3 = "Surface2" },
        })
        corner(tabBtn, 7)

        if iconId then
            create("ImageLabel", {
                Parent = tabBtn,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 9, 0.5, 0),
                Size = UDim2.fromOffset(15, 15),
                BackgroundTransparency = 1,
                Image = iconId,
                ThemeTag = { ImageColor3 = "Text" },
            })
        end

        local tabLabel = textLabel(tabBtn, tabConfig.Title, 12, "Text", true)
        tabLabel.Position = UDim2.new(0, iconId and 30 or 10, 0, 0)
        tabLabel.Size = UDim2.new(1, iconId and -36 or -16, 1, 0)

        local page = create("ScrollingFrame", {
            Parent = pages,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            CanvasSize = UDim2.new(),
            Visible = false,
            ThemeTag = { ScrollBarImageColor3 = "Accent" },
        })
        local content = create("Frame", {
            Parent = page,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -8, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
        })
        makeList(content, 10)

        local tab = { Button = tabBtn, Page = page, Sections = {} }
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

        -- Supports both `tab:AddSection("Title")` and `tab:AddSection({ Title = "Title" })`
        function tab:AddSection(sectionConfig)
            sectionConfig = type(sectionConfig) == "table" and sectionConfig or { Title = tostring(sectionConfig or "Section") }

            local sectionRoot = create("Frame", {
                Parent = content,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 42),
                AutomaticSize = Enum.AutomaticSize.Y,
                ThemeTag = { BackgroundColor3 = "Surface" },
            })
            corner(sectionRoot, 8)
            stroke(sectionRoot, "Border", 0.35)

            local secTitle = textLabel(sectionRoot, sectionConfig.Title or "Section", 13, "Accent2", true)
            secTitle.Position = UDim2.fromOffset(12, 0)
            secTitle.Size = UDim2.new(1, -24, 0, 34)

            local elementHolder = create("Frame", {
                Parent = sectionRoot,
                Position = UDim2.fromOffset(10, 36),
                Size = UDim2.new(1, -20, 0, 0),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
            })
            makeList(elementHolder, 7)
            create("UIPadding", { Parent = elementHolder, PaddingBottom = UDim.new(0, 10) })

            local section = { Root = sectionRoot, Content = elementHolder }

            -- Helper to normalize Fluent's `(idx, data)` vs YIN-YING's `(data)` argument styles
            local function parseArgs(a, b)
                if type(a) == "string" and type(b) == "table" then
                    return a, b
                elseif type(a) == "table" then
                    return a.Flag or a.Idx or a.Title or tostring(os.clock()), a
                else
                    return tostring(a), { Title = tostring(a) }
                end
            end

            local function createCard(hasDesc)
                local frame = create("Frame", {
                    Parent = elementHolder,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, hasDesc and 52 or 40),
                    AutomaticSize = hasDesc and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
                    ThemeTag = { BackgroundColor3 = "Background" },
                })
                corner(frame, 7)
                stroke(frame, "Border", 0.5)
                return frame
            end

            -- ----------------------------------------------------------------
            -- BUTTON
            -- ----------------------------------------------------------------
            function section:AddButton(a, b)
                local _, data = parseArgs(a, b)
                local hasDesc = data.Description and data.Description ~= ""
                local btn = create("TextButton", {
                    Parent = elementHolder,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, hasDesc and 52 or 38),
                    Text = "",
                    ThemeTag = { BackgroundColor3 = "Surface2" },
                })
                corner(btn, 7)
                stroke(btn, "Border", 0.25)

                local tLbl = textLabel(btn, data.Title or "Button", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, hasDesc and 7 or 0)
                tLbl.Size = UDim2.new(1, -34, 0, hasDesc and 18 or 38)

                local dLbl
                if hasDesc then
                    dLbl = textLabel(btn, data.Description, 11, "Muted", false)
                    dLbl.Position = UDim2.fromOffset(12, 26)
                    dLbl.Size = UDim2.new(1, -34, 0, 18)
                end

                create("ImageLabel", {
                    Parent = btn,
                    Image = "rbxassetid://10709791437",
                    Size = UDim2.fromOffset(16, 16),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    BackgroundTransparency = 1,
                    ThemeTag = { ImageColor3 = "Muted" },
                })

                btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.Accent }) end)
                btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundColor3 = Theme.Surface2 }) end)
                btn.MouseButton1Click:Connect(function() Library:SafeCallback(data.Callback) end)

                return {
                    Instance = btn,
                    SetTitle = function(_, v) tLbl.Text = tostring(v) end,
                    SetDesc = function(_, v)
                        if dLbl then dLbl.Text = tostring(v) end
                    end,
                }
            end

            -- ----------------------------------------------------------------
            -- TOGGLE
            -- ----------------------------------------------------------------
            function section:AddToggle(a, b)
                local idx, data = parseArgs(a, b)
                local hasDesc = data.Description and data.Description ~= ""
                local frame = createCard(hasDesc)

                local tLbl = textLabel(frame, data.Title or "Toggle", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, hasDesc and 7 or 0)
                tLbl.Size = UDim2.new(1, -68, 0, hasDesc and 18 or 40)

                local dLbl
                if hasDesc then
                    dLbl = textLabel(frame, data.Description, 11, "Muted", false)
                    dLbl.Position = UDim2.fromOffset(12, 26)
                    dLbl.Size = UDim2.new(1, -68, 0, 18)
                end

                local switch = create("TextButton", {
                    Parent = frame,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -12, 0.5, 0),
                    Size = UDim2.fromOffset(42, 22),
                    Text = "",
                    AutoButtonColor = false,
                    ThemeTag = { BackgroundColor3 = "Surface2" },
                })
                corner(switch, 11)

                local knob = create("Frame", {
                    Parent = switch,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                })
                corner(knob, 8)

                local obj = {
                    Type = "Toggle",
                    Value = data.Default == true,
                    Callback = data.Callback,
                    Changed = nil,
                    Instance = frame,
                }

                function obj:SetValue(val, silent)
                    self.Value = val == true
                    tween(switch, 0.14, { BackgroundColor3 = self.Value and Theme.Accent or Theme.Surface2 })
                    tween(knob, 0.14, { Position = self.Value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })
                    if not silent then
                        Library:SafeCallback(self.Callback, self.Value)
                        Library:SafeCallback(self.Changed, self.Value)
                    end
                end
                obj.SetState = obj.SetValue
                function obj:GetState() return self.Value end
                function obj:GetValue() return self.Value end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:SetDesc(v) if dLbl then dLbl.Text = tostring(v) end end
                function obj:Destroy() frame:Destroy(); Library.Options[idx] = nil end

                switch.MouseButton1Click:Connect(function() obj:SetValue(not obj.Value) end)
                obj:SetValue(obj.Value, true)
                Library.Options[idx] = obj
                return obj
            end

            -- ----------------------------------------------------------------
            -- SLIDER
            -- ----------------------------------------------------------------
            function section:AddSlider(a, b)
                local idx, data = parseArgs(a, b)
                local min = tonumber(data.Min) or 0
                local max = tonumber(data.Max) or 100
                if max <= min then max = min + 1 end
                local rounding = data.Rounding
                local step = data.Step and math.max(tonumber(data.Step), 0.000001)
                    or (rounding and (10 ^ -rounding) or 1)

                local frame = create("Frame", {
                    Parent = elementHolder,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 58),
                    ThemeTag = { BackgroundColor3 = "Background" },
                })
                corner(frame, 7)
                stroke(frame, "Border", 0.5)

                local tLbl = textLabel(frame, data.Title or "Slider", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, 6)
                tLbl.Size = UDim2.new(1, -90, 0, 20)

                local valLbl = textLabel(frame, "", 12, "Accent2", true)
                valLbl.TextXAlignment = Enum.TextXAlignment.Right
                valLbl.Position = UDim2.new(1, -82, 0, 6)
                valLbl.Size = UDim2.fromOffset(70, 20)

                local track = create("Frame", {
                    Parent = frame,
                    Position = UDim2.new(0, 12, 0, 38),
                    Size = UDim2.new(1, -24, 0, 6),
                    BorderSizePixel = 0,
                    ThemeTag = { BackgroundColor3 = "Surface2" },
                })
                corner(track, 3)

                local fill = create("Frame", {
                    Parent = track,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    ThemeTag = { BackgroundColor3 = "Accent" },
                })
                corner(fill, 3)

                local knob = create("Frame", {
                    Parent = track,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    ThemeTag = { BackgroundColor3 = "Text" },
                })
                corner(knob, 8)

                local obj = {
                    Type = "Slider",
                    Value = math.clamp(tonumber(data.Default) or min, min, max),
                    Min = min,
                    Max = max,
                    Callback = data.Callback,
                    Changed = nil,
                    Instance = frame,
                }

                function obj:SetValue(v, silent)
                    local num = math.clamp(tonumber(v) or min, min, max)
                    if rounding ~= nil then
                        num = Library:Round(num, rounding)
                    else
                        num = math.clamp(min + math.floor((num - min) / step + 0.5) * step, min, max)
                    end
                    self.Value = num
                    local ratio = (num - min) / (max - min)
                    fill.Size = UDim2.new(ratio, 0, 1, 0)
                    knob.Position = UDim2.new(ratio, 0, 0.5, 0)
                    valLbl.Text = tostring(num)
                    if not silent then
                        Library:SafeCallback(self.Callback, num)
                        Library:SafeCallback(self.Changed, num)
                    end
                end
                function obj:GetValue() return self.Value end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:Destroy() frame:Destroy(); Library.Options[idx] = nil end

                local dragging = false
                local activeTouch = nil
                local function updateFromX(x)
                    local w = math.max(track.AbsoluteSize.X, 1)
                    local alpha = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
                    obj:SetValue(min + alpha * (max - min))
                end

                local function beginDrag(input)
                    if input.UserInputType == Enum.UserInputType.Touch then
                        activeTouch = input
                        dragging = true
                        updateFromX(input.Position.X)
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = true
                        updateFromX(input.Position.X)
                    end
                end
                track.InputBegan:Connect(beginDrag)
                knob.InputBegan:Connect(beginDrag)

                addSignal(UserInputService.InputChanged, function(input)
                    if not dragging then return end
                    if input.UserInputType == Enum.UserInputType.MouseMovement or input == activeTouch then
                        updateFromX(input.Position.X)
                    end
                end)
                addSignal(UserInputService.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input == activeTouch then
                        dragging = false
                        activeTouch = nil
                    end
                end)

                obj:SetValue(obj.Value, true)
                Library.Options[idx] = obj
                return obj
            end

            -- ----------------------------------------------------------------
            -- DROPDOWN (Supports Single, Multi, AllowNull, Values/Options)
            -- ----------------------------------------------------------------
            function section:AddDropdown(a, b)
                local idx, data = parseArgs(a, b)
                local values = data.Values or data.Options or {}
                local isMulti = data.Multi == true

                local frame = createCard(false)
                local tLbl = textLabel(frame, data.Title or "Dropdown", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, 0)
                tLbl.Size = UDim2.new(0.45, -12, 1, 0)

                local dropBtn = create("TextButton", {
                    Parent = frame,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.new(0.55, -10, 0, 28),
                    Text = "",
                    AutoButtonColor = false,
                    ThemeTag = { BackgroundColor3 = "Surface2" },
                })
                corner(dropBtn, 6)
                stroke(dropBtn, "Border", 0.35)

                local displayLbl = textLabel(dropBtn, "--", 12, "Text", false)
                displayLbl.Position = UDim2.fromOffset(8, 0)
                displayLbl.Size = UDim2.new(1, -26, 1, 0)
                displayLbl.TextTruncate = Enum.TextTruncate.AtEnd

                create("ImageLabel", {
                    Parent = dropBtn,
                    Image = "rbxassetid://10709790948",
                    Size = UDim2.fromOffset(14, 14),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -6, 0.5, 0),
                    BackgroundTransparency = 1,
                    ThemeTag = { ImageColor3 = "Muted" },
                })

                local listContainer = create("ScrollingFrame", {
                    Parent = elementHolder,
                    Visible = false,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 0),
                    CanvasSize = UDim2.new(),
                    ScrollBarThickness = 3,
                    ThemeTag = { BackgroundColor3 = "Surface2", ScrollBarImageColor3 = "Accent" },
                })
                corner(listContainer, 7)
                stroke(listContainer, "Border", 0.3)
                local listLayout = makeList(listContainer, 3)
                create("UIPadding", {
                    Parent = listContainer,
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 4),
                })

                local obj = {
                    Type = "Dropdown",
                    Values = values,
                    Multi = isMulti,
                    Value = isMulti and {} or nil,
                    Callback = data.Callback,
                    Changed = nil,
                    Opened = false,
                    Instance = frame,
                }

                local function updateDisplay()
                    if isMulti then
                        local selected = {}
                        for _, v in ipairs(obj.Values) do
                            if obj.Value[v] then table.insert(selected, tostring(v)) end
                        end
                        displayLbl.Text = #selected > 0 and table.concat(selected, ", ") or "--"
                    else
                        displayLbl.Text = obj.Value ~= nil and tostring(obj.Value) or "--"
                    end
                end

                local function rebuildList()
                    for _, child in ipairs(listContainer:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end
                    for _, item in ipairs(obj.Values) do
                        local isSelected = isMulti and (obj.Value[item] == true) or (obj.Value == item)
                        local optBtn = create("TextButton", {
                            Parent = listContainer,
                            Size = UDim2.new(1, 0, 0, 28),
                            Text = "  " .. tostring(item),
                            TextXAlignment = Enum.TextXAlignment.Left,
                            Font = isSelected and Enum.Font.GothamSemibold or Enum.Font.Gotham,
                            TextSize = 12,
                            AutoButtonColor = false,
                            ThemeTag = {
                                BackgroundColor3 = isSelected and "Accent" or "Surface",
                                TextColor3 = "Text",
                            },
                        })
                        corner(optBtn, 5)
                        optBtn.MouseButton1Click:Connect(function()
                            if isMulti then
                                obj.Value[item] = not obj.Value[item] or nil
                                rebuildList()
                                updateDisplay()
                                Library:SafeCallback(obj.Callback, obj.Value)
                                Library:SafeCallback(obj.Changed, obj.Value)
                            else
                                if obj.Value == item and data.AllowNull then
                                    obj.Value = nil
                                else
                                    obj.Value = item
                                end
                                obj.Opened = false
                                listContainer.Visible = false
                                rebuildList()
                                updateDisplay()
                                Library:SafeCallback(obj.Callback, obj.Value)
                                Library:SafeCallback(obj.Changed, obj.Value)
                            end
                        end)
                    end
                    local count = math.min(#obj.Values, 6)
                    listContainer.Size = UDim2.new(1, 0, 0, count > 0 and (count * 31 + 8) or 0)
                end

                dropBtn.MouseButton1Click:Connect(function()
                    obj.Opened = not obj.Opened
                    listContainer.Visible = obj.Opened
                    if obj.Opened then rebuildList() end
                end)

                function obj:SetValue(val, silent)
                    if isMulti and type(val) == "table" then
                        local newMap = {}
                        for k, v in pairs(val) do
                            if type(k) == "string" and v == true then
                                newMap[k] = true
                            elseif type(v) == "string" then
                                newMap[v] = true
                            end
                        end
                        self.Value = newMap
                    else
                        self.Value = val
                    end
                    rebuildList()
                    updateDisplay()
                    if not silent then
                        Library:SafeCallback(self.Callback, self.Value)
                        Library:SafeCallback(self.Changed, self.Value)
                    end
                end

                function obj:SetValues(newList)
                    self.Values = newList or {}
                    rebuildList()
                    updateDisplay()
                end
                obj.SetOptions = obj.SetValues
                function obj:GetValue() return self.Value end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:Destroy()
                    frame:Destroy()
                    listContainer:Destroy()
                    Library.Options[idx] = nil
                end

                if data.Default ~= nil then
                    obj:SetValue(data.Default, true)
                else
                    updateDisplay()
                end

                Library.Options[idx] = obj
                return obj
            end

            -- ----------------------------------------------------------------
            -- INPUT
            -- ----------------------------------------------------------------
            function section:AddInput(a, b)
                local idx, data = parseArgs(a, b)
                local frame = createCard(false)

                local tLbl = textLabel(frame, data.Title or "Input", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, 0)
                tLbl.Size = UDim2.new(0.4, -12, 1, 0)

                local box = create("TextBox", {
                    Parent = frame,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.new(0.6, -10, 0, 28),
                    PlaceholderText = data.Placeholder or "Enter text...",
                    Text = tostring(data.Default or ""),
                    ClearTextOnFocus = false,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    ThemeTag = {
                        BackgroundColor3 = "Surface2",
                        TextColor3 = "Text",
                        PlaceholderColor3 = "Muted",
                    },
                })
                corner(box, 6)
                stroke(box, "Border", 0.35)
                create("UIPadding", { Parent = box, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })

                local obj = {
                    Type = "Input",
                    Value = tostring(data.Default or ""),
                    Callback = data.Callback,
                    Changed = nil,
                    Instance = frame,
                }

                function obj:SetValue(val, silent)
                    local str = tostring(val or "")
                    if data.MaxLength and #str > data.MaxLength then
                        str = str:sub(1, data.MaxLength)
                    end
                    if data.Numeric and not tonumber(str) and #str > 0 then
                        str = self.Value
                    end
                    self.Value = str
                    box.Text = str
                    if not silent then
                        Library:SafeCallback(self.Callback, str)
                        Library:SafeCallback(self.Changed, str)
                    end
                end
                function obj:GetValue() return self.Value end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:Destroy() frame:Destroy(); Library.Options[idx] = nil end

                if data.Finished then
                    box.FocusLost:Connect(function(enter)
                        if enter then obj:SetValue(box.Text) end
                    end)
                else
                    box:GetPropertyChangedSignal("Text"):Connect(function()
                        obj:SetValue(box.Text)
                    end)
                end

                Library.Options[idx] = obj
                return obj
            end

            -- ----------------------------------------------------------------
            -- PARAGRAPH
            -- ----------------------------------------------------------------
            function section:AddParagraph(a, b)
                local _, data = parseArgs(a, b)
                local frame = create("Frame", {
                    Parent = elementHolder,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    ThemeTag = { BackgroundColor3 = "Background" },
                })
                corner(frame, 7)
                stroke(frame, "Border", 0.5)
                create("UIPadding", {
                    Parent = frame,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                })
                create("UIListLayout", {
                    Parent = frame,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4),
                })

                local tLbl = textLabel(frame, data.Title or "Paragraph", 13, "Text", true)
                tLbl.Size = UDim2.new(1, 0, 0, 18)

                local cLbl = textLabel(frame, data.Content or "", 12, "Muted", false)
                cLbl.Size = UDim2.new(1, 0, 0, 0)
                cLbl.AutomaticSize = Enum.AutomaticSize.Y

                return {
                    Instance = frame,
                    SetTitle = function(_, v) tLbl.Text = tostring(v) end,
                    SetDesc = function(_, v) cLbl.Text = tostring(v) end,
                    SetContent = function(_, v) cLbl.Text = tostring(v) end,
                }
            end

            -- ----------------------------------------------------------------
            -- KEYBIND (Supports Toggle, Hold, Always + GetKey/SetKey)
            -- ----------------------------------------------------------------
            function section:AddKeybind(a, b)
                local idx, data = parseArgs(a, b)
                local frame = createCard(false)

                local tLbl = textLabel(frame, data.Title or "Keybind", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, 0)
                tLbl.Size = UDim2.new(1, -110, 1, 0)

                local defaultKey = data.Default or Enum.KeyCode.RightShift
                local keyStr = (typeof(defaultKey) == "EnumItem") and defaultKey.Name or tostring(defaultKey)

                local keyBtn = create("TextButton", {
                    Parent = frame,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(86, 28),
                    Text = keyStr,
                    Font = Enum.Font.GothamSemibold,
                    TextSize = 12,
                    AutoButtonColor = false,
                    ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
                })
                corner(keyBtn, 6)
                stroke(keyBtn, "Border", 0.35)

                local obj = {
                    Type = "Keybind",
                    Value = keyStr,
                    Mode = data.Mode or "Toggle",
                    Toggled = false,
                    Callback = data.Callback,
                    ChangedCallback = data.ChangedCallback,
                    Changed = nil,
                    Instance = frame,
                }

                local binding = false
                keyBtn.MouseButton1Click:Connect(function()
                    binding = true
                    keyBtn.Text = "..."
                end)

                addSignal(UserInputService.InputBegan, function(input, processed)
                    if binding then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            obj:SetValue(input.KeyCode.Name)
                            binding = false
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                            obj:SetValue("MouseLeft")
                            binding = false
                        elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                            obj:SetValue("MouseRight")
                            binding = false
                        end
                        return
                    end

                    if processed or UserInputService:GetFocusedTextBox() then return end
                    local matched = (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == obj.Value)
                        or (obj.Value == "MouseLeft" and input.UserInputType == Enum.UserInputType.MouseButton1)
                        or (obj.Value == "MouseRight" and input.UserInputType == Enum.UserInputType.MouseButton2)

                    if matched and obj.Mode == "Toggle" then
                        obj.Toggled = not obj.Toggled
                        Library:SafeCallback(obj.Callback, obj.Toggled)
                    end
                end)

                function obj:GetState()
                    if UserInputService:GetFocusedTextBox() and self.Mode ~= "Always" then return false end
                    if self.Mode == "Always" then return true end
                    if self.Mode == "Hold" then
                        if self.Value == "MouseLeft" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
                        if self.Value == "MouseRight" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
                        local ok, kc = pcall(function() return Enum.KeyCode[self.Value] end)
                        return ok and UserInputService:IsKeyDown(kc) or false
                    end
                    return self.Toggled
                end

                function obj:SetValue(key, mode)
                    if typeof(key) == "EnumItem" then key = key.Name end
                    self.Value = tostring(key or self.Value)
                    if mode then self.Mode = mode end
                    keyBtn.Text = self.Value
                    Library:SafeCallback(self.ChangedCallback, self.Value)
                    Library:SafeCallback(self.Changed, self.Value)
                end

                function obj:GetKey()
                    local ok, kc = pcall(function() return Enum.KeyCode[self.Value] end)
                    return ok and kc or self.Value
                end
                function obj:SetKey(k) self:SetValue(k) end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:Destroy() frame:Destroy(); Library.Options[idx] = nil end

                Library.Options[idx] = obj
                return obj
            end

            -- ----------------------------------------------------------------
            -- COLORPICKER (Interactive Hex / RGB Modal Dialog + Palette)
            -- ----------------------------------------------------------------
            function section:AddColorpicker(a, b)
                local idx, data = parseArgs(a, b)
                local frame = createCard(false)

                local tLbl = textLabel(frame, data.Title or "Colorpicker", 13, "Text", true)
                tLbl.Position = UDim2.fromOffset(12, 0)
                tLbl.Size = UDim2.new(1, -70, 1, 0)

                local defaultColor = data.Default or Theme.Accent
                local swatch = create("TextButton", {
                    Parent = frame,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -12, 0.5, 0),
                    Size = UDim2.fromOffset(42, 24),
                    BackgroundColor3 = defaultColor,
                    Text = "",
                    AutoButtonColor = false,
                })
                corner(swatch, 6)
                stroke(swatch, "Border", 0.25)

                local obj = {
                    Type = "Colorpicker",
                    Value = defaultColor,
                    Transparency = data.Transparency or 0,
                    Callback = data.Callback,
                    Changed = nil,
                    Instance = frame,
                }

                function obj:SetValueRGB(color, transparency, silent)
                    if typeof(color) ~= "Color3" then return end
                    self.Value = color
                    if transparency ~= nil then self.Transparency = transparency end
                    swatch.BackgroundColor3 = color
                    swatch.BackgroundTransparency = self.Transparency
                    if not silent then
                        Library:SafeCallback(self.Callback, color)
                        Library:SafeCallback(self.Changed, color)
                    end
                end

                function obj:SetValue(val, transparency)
                    if typeof(val) == "Color3" then
                        self:SetValueRGB(val, transparency)
                    elseif type(val) == "table" then
                        self:SetValueRGB(Color3.fromHSV(val[1] or 0, val[2] or 1, val[3] or 1), transparency)
                    end
                end

                function obj:GetValue() return self.Value end
                function obj:OnChanged(fn) self.Changed = fn; fn(self.Value) end
                function obj:SetTitle(v) tLbl.Text = tostring(v) end
                function obj:Destroy() frame:Destroy(); Library.Options[idx] = nil end

                swatch.MouseButton1Click:Connect(function()
                    Library.DialogOpen = true
                    local overlay = create("TextButton", {
                        Parent = root,
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BackgroundTransparency = 0.45,
                        Text = "",
                        AutoButtonColor = false,
                        ZIndex = 60,
                    })
                    corner(overlay, 12)

                    local modal = create("Frame", {
                        Parent = overlay,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(310, 235),
                        ZIndex = 61,
                        ThemeTag = { BackgroundColor3 = "Surface" },
                    })
                    corner(modal, 10)
                    stroke(modal, "Accent", 0.25)

                    local mTitle = textLabel(modal, data.Title or "Select Color", 14, "Text", true)
                    mTitle.Position = UDim2.fromOffset(14, 10)
                    mTitle.Size = UDim2.new(1, -28, 0, 22)
                    mTitle.ZIndex = 62

                    local preview = create("Frame", {
                        Parent = modal,
                        Position = UDim2.fromOffset(14, 40),
                        Size = UDim2.new(1, -28, 0, 32),
                        BackgroundColor3 = obj.Value,
                        ZIndex = 62,
                    })
                    corner(preview, 6)
                    stroke(preview, "Border", 0.3)

                    local tempColor = obj.Value
                    local hexBox = create("TextBox", {
                        Parent = modal,
                        Position = UDim2.fromOffset(14, 82),
                        Size = UDim2.new(1, -28, 0, 30),
                        Text = "#" .. tempColor:ToHex():upper(),
                        PlaceholderText = "#RRGGBB",
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 13,
                        ZIndex = 62,
                        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
                    })
                    corner(hexBox, 6)
                    stroke(hexBox, "Border", 0.35)

                    hexBox.FocusLost:Connect(function()
                        local ok, parsed = pcall(Color3.fromHex, hexBox.Text)
                        if ok and typeof(parsed) == "Color3" then
                            tempColor = parsed
                            preview.BackgroundColor3 = tempColor
                        end
                        hexBox.Text = "#" .. tempColor:ToHex():upper()
                    end)

                    -- Quick Preset Swatches
                    local presets = {
                        Color3.fromRGB(91, 119, 255),
                        Color3.fromRGB(50, 205, 220),
                        Color3.fromRGB(235, 82, 95),
                        Color3.fromRGB(255, 190, 75),
                        Color3.fromRGB(90, 215, 135),
                        Color3.fromRGB(175, 105, 255),
                        Color3.fromRGB(255, 255, 255),
                    }
                    local presetRow = create("Frame", {
                        Parent = modal,
                        Position = UDim2.fromOffset(14, 124),
                        Size = UDim2.new(1, -28, 0, 28),
                        BackgroundTransparency = 1,
                        ZIndex = 62,
                    })
                    create("UIListLayout", {
                        Parent = presetRow,
                        FillDirection = Enum.FillDirection.Horizontal,
                        Padding = UDim.new(0, 8),
                    })
                    for _, c in ipairs(presets) do
                        local pBtn = create("TextButton", {
                            Parent = presetRow,
                            Size = UDim2.fromOffset(32, 26),
                            BackgroundColor3 = c,
                            Text = "",
                            ZIndex = 63,
                        })
                        corner(pBtn, 5)
                        pBtn.MouseButton1Click:Connect(function()
                            tempColor = c
                            preview.BackgroundColor3 = c
                            hexBox.Text = "#" .. c:ToHex():upper()
                        end)
                    end

                    local doneBtn = create("TextButton", {
                        Parent = modal,
                        Position = UDim2.new(0, 14, 1, -44),
                        Size = UDim2.new(0.5, -18, 0, 32),
                        Text = "Done",
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 13,
                        ZIndex = 62,
                        ThemeTag = { BackgroundColor3 = "Accent", TextColor3 = "Text" },
                    })
                    corner(doneBtn, 7)

                    local cancelBtn = create("TextButton", {
                        Parent = modal,
                        Position = UDim2.new(0.5, 4, 1, -44),
                        Size = UDim2.new(0.5, -18, 0, 32),
                        Text = "Cancel",
                        Font = Enum.Font.GothamSemibold,
                        TextSize = 13,
                        ZIndex = 62,
                        ThemeTag = { BackgroundColor3 = "Surface2", TextColor3 = "Text" },
                    })
                    corner(cancelBtn, 7)

                    local function closeModal()
                        Library.DialogOpen = false
                        overlay:Destroy()
                    end
                    doneBtn.MouseButton1Click:Connect(function()
                        obj:SetValueRGB(tempColor)
                        closeModal()
                    end)
                    cancelBtn.MouseButton1Click:Connect(closeModal)
                end)

                Library.Options[idx] = obj
                return obj
            end

            return section
        end

        table.insert(window.Tabs, tab)
        if #window.Tabs == 1 then tab:Show() end
        return tab
    end

    -- ========================================================================
    -- DRAGGING & MOBILE RESPONSIVE SCALING
    -- ========================================================================
    do
        local dragging = false
        local dragInput = nil
        local startInput, startPos

        top.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragInput = (input.UserInputType == Enum.UserInputType.Touch) and input or nil
                startInput = input.Position
                startPos = root.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        dragInput = nil
                    end
                end)
            end
        end)

        addSignal(UserInputService.InputChanged, function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput then
                local delta = input.Position - startInput
                root.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    local function updateResponsive()
        if not root.Parent or window.Maximized then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local vp = camera.ViewportSize
        local availX = math.max(290, vp.X - 24)
        local availY = math.max(270, vp.Y - 48)
        local wantX = defaultSize.X.Offset > 0 and defaultSize.X.Offset or 640
        local wantY = defaultSize.Y.Offset > 0 and defaultSize.Y.Offset or 440
        local factor = math.min(1, availX / wantX, availY / wantY)
        root.Size = UDim2.fromOffset(math.floor(wantX * factor), math.floor(wantY * factor))

        if vp.X < 520 then
            tabBar.Size = UDim2.new(0, 114, 1, -66)
            pages.Position = UDim2.new(0, 124, 0, 56)
            pages.Size = UDim2.new(1, -134, 1, -66)
            subLabel.Visible = false
        else
            tabBar.Size = UDim2.new(0, tabWidth, 1, -66)
            pages.Position = UDim2.new(0, tabWidth + 20, 0, 56)
            pages.Size = UDim2.new(1, -(tabWidth + 30), 1, -66)
            subLabel.Visible = true
        end
    end

    local camera = workspace.CurrentCamera
    if camera then
        addSignal(camera:GetPropertyChangedSignal("ViewportSize"), updateResponsive)
    end
    updateResponsive()

    self.Window = window
    table.insert(self.Windows, window)
    return window
end

return Library
