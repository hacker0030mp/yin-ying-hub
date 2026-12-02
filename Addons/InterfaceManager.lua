--[[
    YIN-YING HUB InterfaceManager (Unified Edition)
    Version: 2.0.0
    Runtime: Roblox Luau (Studio & Executor/Live Client compatible)

    Combines:
    - Fluent InterfaceManager's local file persistence (`writefile`/`readfile` -> `options.json`),
      Acrylic blur toggle, and interactive `AddKeybind` for MenuKeybind.
    - YIN-YING HUB InterfaceManager's `SaveManager` server bridge (`_invoke("SaveInterface")` / `_invoke("LoadInterface")`),
      method chaining (`SetFolder`, `SetLibrary`, `SetWindow`, `SetSaveManager`), and `ApplySettings()`.
    - Automatically detects whether local filesystem APIs (`writefile`/`readfile`) or `SaveManager` bridge is available!
]]

local HttpService = game:GetService("HttpService")

local InterfaceManager = {
    Folder = "YIN-YING-HUB",
    Library = nil,
    Window = nil,
    SaveManager = nil,
    Settings = {
        Theme = "Dark",
        Acrylic = true,
        Transparency = true,
        MenuKeybind = "LeftControl",
    },
    _keyConnection = nil,
}

-- ============================================================================
-- CONFIGURATION & SETTERS (Supports method chaining)
-- ============================================================================
function InterfaceManager:SetFolder(folder)
    self.Folder = folder
    self:BuildFolderTree()
    return self
end

function InterfaceManager:SetLibrary(library)
    self.Library = library
    return self
end

function InterfaceManager:SetWindow(window)
    self.Window = window
    return self
end

function InterfaceManager:SetSaveManager(saveManager)
    self.SaveManager = saveManager
    return self
end

-- ============================================================================
-- STORAGE BACKEND (Auto-switches between SaveManager Bridge & Local Filesystem)
-- ============================================================================
local function hasFileSystem()
    return type(writefile) == "function"
        and type(readfile) == "function"
        and type(isfile) == "function"
        and type(isfolder) == "function"
        and type(makefolder) == "function"
end

function InterfaceManager:BuildFolderTree()
    if not hasFileSystem() then return false end

    local paths = {}
    local parts = self.Folder:split("/")
    for idx = 1, #parts do
        paths[#paths + 1] = table.concat(parts, "/", 1, idx)
    end

    table.insert(paths, self.Folder)
    table.insert(paths, self.Folder .. "/settings")

    for i = 1, #paths do
        local str = paths[i]
        if not isfolder(str) then
            makefolder(str)
        end
    end
    return true
end

function InterfaceManager:SaveSettings()
    -- 1. Priority: YIN-YING HUB SaveManager server bridge (Roblox Studio / Live Game)
    if self.SaveManager and type(self.SaveManager._invoke) == "function" then
        return self.SaveManager:_invoke("SaveInterface", {
            folder = self.Folder,
            settings = self.Settings,
        })
    end

    -- 2. Fallback: Local filesystem (Fluent style options.json)
    if hasFileSystem() then
        self:BuildFolderTree()
        local ok, err = pcall(function()
            writefile(self.Folder .. "/options.json", HttpService:JSONEncode(self.Settings))
        end)
        return ok, err
    end

    return false, "No storage backend available (neither SaveManager nor writefile)"
end

function InterfaceManager:LoadSettings()
    -- 1. Priority: YIN-YING HUB SaveManager server bridge
    if self.SaveManager and type(self.SaveManager._invoke) == "function" then
        local ok, data = self.SaveManager:_invoke("LoadInterface", { folder = self.Folder })
        if ok and type(data) == "table" then
            for key, value in pairs(data) do
                if self.Settings[key] ~= nil then
                    self.Settings[key] = value
                end
            end
            return true
        end
        return false, data
    end

    -- 2. Fallback: Local filesystem (Fluent style options.json)
    if hasFileSystem() then
        local path = self.Folder .. "/options.json"
        if isfile(path) then
            local data = readfile(path)
            local success, decoded = pcall(HttpService.JSONDecode, HttpService, data)
            if success and type(decoded) == "table" then
                for i, v in next, decoded do
                    if self.Settings[i] ~= nil then
                        self.Settings[i] = v
                    end
                end
                return true
            end
        end
        return false, "No local options.json found"
    end

    return false, "No storage backend available"
end

-- ============================================================================
-- APPLY SETTINGS TO LIBRARY & WINDOW
-- ============================================================================
function InterfaceManager:ApplySettings()
    local Library = self.Library
    local Window = self.Window or (Library and Library.Window)
    if not Library then return end

    if self.Settings.Theme and Library.SetTheme then
        pcall(function() Library:SetTheme(self.Settings.Theme) end)
    end

    if Library.UseAcrylic and Library.ToggleAcrylic then
        Library:ToggleAcrylic(self.Settings.Acrylic == true)
    end

    if Library.ToggleTransparency then
        Library:ToggleTransparency(self.Settings.Transparency == true)
    elseif Window and Window.SetTransparency then
        Window:SetTransparency(self.Settings.Transparency == true)
    end

    local keyEnum = Enum.KeyCode[tostring(self.Settings.MenuKeybind)]
    if keyEnum then
        Library.MinimizeKey = keyEnum
        if Window and Window.SetToggleKey then
            Window:SetToggleKey(keyEnum)
        end
    end
end

-- ============================================================================
-- BUILD INTERFACE SETTINGS UI SECTION
-- ============================================================================
function InterfaceManager:BuildInterfaceSection(tab)
    assert(self.Library, "Must set InterfaceManager.Library before calling BuildInterfaceSection")
    local Library = self.Library
    local Settings = self.Settings

    self:LoadSettings()

    local section = tab:AddSection("Interface")
    local themes = Library.Themes or { "Dark", "Light", "Midnight" }

    -- Theme Selector
    local InterfaceTheme = section:AddDropdown("InterfaceTheme", {
        Title = "Theme",
        Description = "Changes the interface theme.",
        Values = themes,
        Default = Settings.Theme,
        Callback = function(Value)
            Settings.Theme = Value
            if Library.SetTheme then
                Library:SetTheme(Value)
            end
            self:SaveSettings()
        end,
    })
    if InterfaceTheme and InterfaceTheme.SetValue then
        InterfaceTheme:SetValue(Settings.Theme, true)
    end

    -- Acrylic Blur Toggle (Shown when Library.UseAcrylic is enabled)
    if Library.UseAcrylic then
        section:AddToggle("AcrylicToggle", {
            Title = "Acrylic",
            Description = "The blurred background requires graphic quality 8+",
            Default = Settings.Acrylic,
            Callback = function(Value)
                Settings.Acrylic = Value
                if Library.ToggleAcrylic then
                    Library:ToggleAcrylic(Value)
                end
                self:SaveSettings()
            end,
        })
    end

    -- Transparency Toggle
    section:AddToggle("TransparentToggle", {
        Title = "Transparency",
        Description = "Makes the interface transparent.",
        Default = Settings.Transparency,
        Callback = function(Value)
            Settings.Transparency = Value
            if Library.ToggleTransparency then
                Library:ToggleTransparency(Value)
            elseif self.Window and self.Window.SetTransparency then
                self.Window:SetTransparency(Value)
            end
            self:SaveSettings()
        end,
    })

    -- Minimize / Toggle Keybind
    if section.AddKeybind then
        local MenuKeybind = section:AddKeybind("MenuKeybind", {
            Title = "Minimize Bind",
            Default = Settings.MenuKeybind,
        })
        MenuKeybind:OnChanged(function()
            Settings.MenuKeybind = MenuKeybind.Value
            local keyEnum = Enum.KeyCode[tostring(MenuKeybind.Value)]
            if keyEnum then
                Library.MinimizeKey = keyEnum
                if self.Window and self.Window.SetToggleKey then
                    self.Window:SetToggleKey(keyEnum)
                end
            end
            self:SaveSettings()
        end)
        Library.MinimizeKeybind = MenuKeybind
    else
        local keyOptions = { "LeftControl", "RightShift", "RightControl", "F4", "F6", "F8" }
        section:AddDropdown("MenuKeybind", {
            Title = "Toggle menu key",
            Values = keyOptions,
            Default = Settings.MenuKeybind,
            Callback = function(value)
                Settings.MenuKeybind = value
                local keyEnum = Enum.KeyCode[value]
                if keyEnum then
                    Library.MinimizeKey = keyEnum
                    if self.Window and self.Window.SetToggleKey then
                        self.Window:SetToggleKey(keyEnum)
                    end
                end
                self:SaveSettings()
            end,
        })
    end

    self:ApplySettings()
    return section
end

return InterfaceManager
