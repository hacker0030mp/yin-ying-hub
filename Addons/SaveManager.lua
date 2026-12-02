-- Unified SaveManager (Hybrid: Executor Filesystem & Remote DataStore)
-- รองรับทั้งการเซฟลงเครื่อง (writefile/readfile) และเซฟขึ้นเซิร์ฟเวอร์ (RemoteFunction) อัตโนมัติ

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SaveManager = {
	Folder = "YIN-YING-HUB",
	RemoteName = "YinYingConfigRemote",
	StorageMode = "Auto", -- "Auto" | "Local" | "Remote"
	Options = {},
	Ignore = {},
	Library = nil,
	_remote = nil,
}

-- ตรวจสอบว่า Environment ปัจจุบันรองรับ Executor Filesystem API หรือไม่
local function hasLocalFS()
	return type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(listfiles) == "function"
end

-- กรองชื่อไฟล์ให้ปลอดภัย
local function safeName(value)
	if type(value) ~= "string" then return nil end
	value = value:gsub("[%c/\\:*?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if #value < 1 or #value > 32 then return nil end
	return value
end

-- จัดการ Parser สำหรับทั้งรูปแบบ Fluent UI และ Custom Control
SaveManager.Parser = {
	Toggle = {
		Save = function(idx, obj, val)
			return { type = "Toggle", idx = idx, value = val }
		end,
		Load = function(idx, data, applyFn)
			applyFn(data.value)
		end,
	},
	Slider = {
		Save = function(idx, obj, val)
			return { type = "Slider", idx = idx, value = tostring(val) }
		end,
		Load = function(idx, data, applyFn)
			applyFn(tonumber(data.value) or data.value)
		end,
	},
	Dropdown = {
		Save = function(idx, obj, val)
			return { type = "Dropdown", idx = idx, value = val, multi = obj.Multi }
		end,
		Load = function(idx, data, applyFn)
			applyFn(data.value)
		end,
	},
	Colorpicker = {
		Save = function(idx, obj, val)
			local hex = (typeof(val) == "Color3") and val:ToHex() or tostring(val)
			return {
				type = "Colorpicker",
				idx = idx,
				value = hex,
				transparency = obj.Transparency or 0,
			}
		end,
		Load = function(idx, data, applyFn)
			local color
			if type(data.value) == "string" then
				color = Color3.fromHex(data.value)
			elseif type(data.value) == "table" then
				color = Color3.new(
					math.clamp(tonumber(data.value.r) or 1, 0, 1),
					math.clamp(tonumber(data.value.g) or 1, 0, 1),
					math.clamp(tonumber(data.value.b) or 1, 0, 1)
				)
			end
			if color then
				applyFn(color, data.transparency)
			end
		end,
	},
	Keybind = {
		Save = function(idx, obj, val)
			local keyStr = (typeof(val) == "EnumItem") and val.Name or tostring(val)
			return { type = "Keybind", idx = idx, mode = obj.Mode, key = keyStr, value = keyStr }
		end,
		Load = function(idx, data, applyFn)
			local rawKey = data.key or data.value
			if type(rawKey) == "table" and rawKey.name then
				rawKey = rawKey.name
			end
			applyFn(rawKey, data.mode)
		end,
	},
	Input = {
		Save = function(idx, obj, val)
			return { type = "Input", idx = idx, text = tostring(val or ""), value = tostring(val or "") }
		end,
		Load = function(idx, data, applyFn)
			local txt = data.text or data.value
			if type(txt) == "string" then
				applyFn(txt)
			end
		end,
	},
}

-- เลือกโหมดการบันทึกอัตโนมัติ
function SaveManager:_getMode()
	if self.StorageMode == "Local" or self.StorageMode == "Remote" then
		return self.StorageMode
	end
	return hasLocalFS() and "Local" or "Remote"
end

function SaveManager:SetStorageMode(mode)
	assert(mode == "Auto" or mode == "Local" or mode == "Remote", "Invalid StorageMode")
	self.StorageMode = mode
	if self:_getMode() == "Local" then
		self:BuildFolderTree()
	end
	return self
end

function SaveManager:SetFolder(folder)
	if type(folder) == "string" and folder ~= "" then
		self.Folder = folder
		if self:_getMode() == "Local" then
			self:BuildFolderTree()
		end
	end
	return self
end

function SaveManager:SetLibrary(library)
	self.Library = library
	if library and library.Options then
		self.Options = library.Options
	end
	return self
end

function SaveManager:SetRemote(remote)
	self._remote = remote
	return self
end

function SaveManager:SetIgnoreIndexes(list)
	for _, key in ipairs(list or {}) do
		self.Ignore[key] = true
	end
	return self
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		"InterfaceTheme", "AcrylicToggle", "TransparentToggle", "MenuKeybind"
	})
	return self
end

-- รองรับการลงทะเบียน Control แบบ Manual (สไตล์ YIN-YING HUB)
function SaveManager:RegisterOption(index, kind, control)
	assert(type(index) == "string" and index ~= "", "RegisterOption requires a string index")
	assert(type(kind) == "string", "RegisterOption requires an option type")
	assert(type(control) == "table", "RegisterOption requires a control object")
	self.Options[index] = { Type = kind, Control = control }
	return control
end

-- ดึงค่าปัจจุบันจาก Option (รองรับทั้ง .Value และ :GetValue()/:GetState()/:GetKey())
function SaveManager:_readOptionValue(option)
	local target = option.Control or option
	if option.Type == "Toggle" and target.GetState then
		return target:GetState()
	elseif option.Type == "Keybind" and target.GetKey then
		return target:GetKey()
	elseif target.GetValue then
		return target:GetValue()
	end
	return target.Value
end

-- นำค่ากลับไปใส่ใน Option (รองรับทั้ง :SetValue(), :SetValueRGB(), :SetState(), :SetKey())
function SaveManager:_writeOptionValue(option, val, extra)
	local target = option.Control or option
	if option.Type == "Colorpicker" then
		if target.SetValueRGB then
			target:SetValueRGB(val, extra)
		elseif target.SetValue then
			target:SetValue(val)
		end
	elseif option.Type == "Keybind" then
		if target.SetKey then
			local keyEnum = (typeof(val) == "EnumItem") and val or Enum.KeyCode[tostring(val)]
			if keyEnum then target:SetKey(keyEnum) end
		elseif target.SetValue then
			target:SetValue(val, extra)
		end
	elseif option.Type == "Toggle" and target.SetState then
		target:SetState(val)
	elseif target.SetValue then
		target:SetValue(val)
	end
end

-- ระบบสร้างโฟลเดอร์สำหรับโหมด Local
function SaveManager:BuildFolderTree()
	if not hasLocalFS() then return end
	local paths = {
		self.Folder,
		self.Folder .. "/settings"
	}
	for _, path in ipairs(paths) do
		if not isfolder(path) then
			makefolder(path)
		end
	end
end

-- ระบบติดต่อ Server สำหรับโหมด Remote
function SaveManager:_invoke(action, payload)
	local remote = self._remote
	if not remote then
		remote = ReplicatedStorage:WaitForChild(self.RemoteName, 10)
		self._remote = remote
	end
	if not remote or not remote:IsA("RemoteFunction") then
		return false, "Config RemoteFunction not found. Install the server script."
	end
	local ok, result = pcall(function()
		return remote:InvokeServer(action, payload)
	end)
	if not ok then return false, tostring(result) end
	if type(result) ~= "table" then return false, "Invalid server response" end
	return result.ok == true, result.data or result.error
end

function SaveManager:Save(name)
	name = safeName(name)
	if not name then
		return false, "Config name must be 1-32 valid characters"
	end

	local serialized = {}
	for idx, option in pairs(self.Options) do
		if not self.Ignore[idx] and self.Parser[option.Type] then
			local rawVal = self:_readOptionValue(option)
			if rawVal ~= nil then
				serialized[idx] = self.Parser[option.Type].Save(idx, option.Control or option, rawVal)
			end
		end
	end

	if self:_getMode() == "Local" then
		self:BuildFolderTree()
		local fullPath = self.Folder .. "/settings/" .. name .. ".json"
		local listObjects = {}
		for _, item in pairs(serialized) do
			table.insert(listObjects, item)
		end

		local success, encoded = pcall(HttpService.JSONEncode, HttpService, { objects = listObjects })
		if not success then
			return false, "Failed to encode data"
		end

		writefile(fullPath, encoded)
		return true
	else
		return self:_invoke("Save", {
			folder = self.Folder,
			name = name,
			objects = serialized,
		})
	end
end

function SaveManager:Load(name)
	name = safeName(name)
	if not name then
		return false, "Select a valid config first"
	end

	local itemsToLoad = {}

	if self:_getMode() == "Local" then
		local file = self.Folder .. "/settings/" .. name .. ".json"
		if not isfile(file) then return false, "Invalid config file" end

		local success, decoded = pcall(HttpService.JSONDecode, HttpService, readfile(file))
		if not success or type(decoded) ~= "table" then
			return false, "Decode error"
		end

		itemsToLoad = decoded.objects or decoded
	else
		local ok, data = self:_invoke("Load", { folder = self.Folder, name = name })
		if not ok then return false, data end
		if type(data) ~= "table" then return false, "Config data is invalid" end
		itemsToLoad = data
	end

	for key, item in pairs(itemsToLoad) do
		local idx = item.idx or key
		local option = self.Options[idx]
		local parser = item.type and self.Parser[item.type]

		if option and parser and not self.Ignore[idx] then
			task.spawn(function()
				parser.Load(idx, item, function(val, extra)
					self:_writeOptionValue(option, val, extra)
				end)
			end)
		end
	end

	return true
end

function SaveManager:RefreshConfigList()
	if self:_getMode() == "Local" then
		self:BuildFolderTree()
		local list = listfiles(self.Folder .. "/settings")
		local out = {}
		for _, file in ipairs(list) do
			if file:sub(-5) == ".json" then
				local name = file:match("([^/\\]+)%.json$")
				if name and name ~= "options" then
					table.insert(out, name)
				end
			end
		end
		table.sort(out)
		return out
	else
		local ok, data = self:_invoke("List", { folder = self.Folder })
		if not ok or type(data) ~= "table" then return {} end
		table.sort(data)
		return data
	end
end

function SaveManager:SetAutoload(name)
	name = safeName(name)
	if not name then return false, "Select a valid config first" end

	if self:_getMode() == "Local" then
		self:BuildFolderTree()
		writefile(self.Folder .. "/settings/autoload.txt", name)
		return true
	else
		return self:_invoke("SetAutoload", { folder = self.Folder, name = name })
	end
end

function SaveManager:GetAutoload()
	if self:_getMode() == "Local" then
		local path = self.Folder .. "/settings/autoload.txt"
		if isfile(path) then
			return readfile(path)
		end
		return nil
	else
		local ok, name = self:_invoke("GetAutoload", { folder = self.Folder })
		if ok and type(name) == "string" and name ~= "" then
			return name
		end
		return nil
	end
end

function SaveManager:LoadAutoloadConfig()
	local name = self:GetAutoload()
	if not name or name == "" then
		return false, "No autoload config"
	end

	local success, err = self:Load(name)
	if self.Library and self.Library.Notify then
		self.Library:Notify({
			Title = "Interface",
			Content = "Config loader",
			SubContent = success
				and string.format("Auto loaded config %q", name)
				or ("Failed to load autoload config: " .. tostring(err)),
			Duration = 7,
		})
	end
	return success, err
end

function SaveManager:BuildConfigSection(tab)
	assert(self.Library, "Must set SaveManager.Library first")

	-- รองรับทั้ง tab:AddSection("Title") และ tab:AddSection({ Title = "Title" })
	local okSec, section = pcall(function() return tab:AddSection("Configuration") end)
	if not okSec or not section then
		section = tab:AddSection({ Title = "Configuration" })
	end

	local nameInput = section:AddInput("SaveManager_ConfigName", { Title = "Config name", Placeholder = "Enter a config name" })
	local configList = section:AddDropdown("SaveManager_ConfigList", {
		Title = "Config list",
		Values = self:RefreshConfigList(),
		Options = self:RefreshConfigList(),
		AllowNull = true,
	})

	local function getInputName()
		return (nameInput and nameInput.GetValue and nameInput:GetValue())
			or (self.Options.SaveManager_ConfigName and self.Options.SaveManager_ConfigName.Value)
			or ""
	end

	local function getSelectedConfig()
		return (configList and configList.GetValue and configList:GetValue())
			or (self.Options.SaveManager_ConfigList and self.Options.SaveManager_ConfigList.Value)
	end

	local function updateList()
		local updated = self:RefreshConfigList()
		if configList then
			if configList.SetValues then configList:SetValues(updated) end
			if configList.SetOptions then configList:SetOptions(updated) end
			if configList.SetValue then configList:SetValue(nil) end
		end
	end

	local function notify(subContent)
		if self.Library and self.Library.Notify then
			self.Library:Notify({
				Title = "Interface",
				Content = "Config loader",
				SubContent = tostring(subContent),
				Duration = 7,
			})
		end
	end

	section:AddButton({
		Title = "Create config",
		Callback = function()
			local name = getInputName()
			if name:gsub(" ", "") == "" then
				return notify("Invalid config name (empty)")
			end
			local success, err = self:Save(name)
			if not success then
				return notify("Failed to save config: " .. tostring(err))
			end
			notify(string.format("Created config %q", name))
			updateList()
		end,
	})

	section:AddButton({
		Title = "Load config",
		Callback = function()
			local name = getSelectedConfig()
			local success, err = self:Load(name)
			if not success then
				return notify("Failed to load config: " .. tostring(err))
			end
			notify(string.format("Loaded config %q", name))
		end,
	})

	section:AddButton({
		Title = "Overwrite config",
		Callback = function()
			local name = getSelectedConfig()
			local success, err = self:Save(name)
			if not success then
				return notify("Failed to overwrite config: " .. tostring(err))
			end
			notify(string.format("Overwrote config %q", name))
		end,
	})

	section:AddButton({
		Title = "Refresh list",
		Callback = function()
			updateList()
		end,
	})

	local currentAutoload = self:GetAutoload()
	local autoloadBtn
	autoloadBtn = section:AddButton({
		Title = "Set as autoload",
		Description = "Current autoload config: " .. (currentAutoload or "none"),
		Callback = function()
			local name = getSelectedConfig()
			local success, err = self:SetAutoload(name)
			if not success then
				return notify("Failed to set autoload: " .. tostring(err))
			end
			if autoloadBtn and autoloadBtn.SetDesc then
				autoloadBtn:SetDesc("Current autoload config: " .. tostring(name))
			end
			notify(string.format("Set %q to auto load", name))
		end,
	})

	self:SetIgnoreIndexes({ "SaveManager_ConfigList", "SaveManager_ConfigName" })
	return section
end

if SaveManager:_getMode() == "Local" then
	SaveManager:BuildFolderTree()
end

return SaveManager
