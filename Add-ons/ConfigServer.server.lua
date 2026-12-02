-- YIN-YING HUB Config Server
-- Place this Script in ServerScriptService.
-- Enable Studio Access to API Services for DataStore testing.
-- Each player's data is isolated by UserId. Clients cannot read/write other users' data.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local STORE = DataStoreService:GetDataStore("YinYingHubConfigs_v1")
local REMOTE_NAME = "YinYingConfigRemote"
local MAX_CONFIGS = 30
local MAX_JSON_BYTES = 45000

local remote = ReplicatedStorage:FindFirstChild(REMOTE_NAME)
if not remote then
    remote = Instance.new("RemoteFunction")
    remote.Name = REMOTE_NAME
    remote.Parent = ReplicatedStorage
end

local function validFolder(value)
    return type(value) == "string"
        and #value >= 1 and #value <= 40
        and value:match("^[%w_%-]+$") ~= nil
end

local function validName(value)
    return type(value) == "string"
        and #value >= 1 and #value <= 32
        and value:match("^[%w%s_%-]+$") ~= nil
end

local function keyFor(player, folder)
    return "u" .. player.UserId .. "_" .. folder
end

local function cleanConfigObjects(objects)
    if type(objects) ~= "table" then return nil end
    local clean = {}
    local count = 0
    for index, entry in pairs(objects) do
        if type(index) == "string" and #index <= 64 and type(entry) == "table"
            and type(entry.type) == "string" then
            local kind = entry.type
            if kind == "Toggle" or kind == "Slider" or kind == "Dropdown"
                or kind == "Input" or kind == "Keybind" or kind == "Colorpicker" then
                local value = entry.value
                local allowed = type(value) == "string" or type(value) == "number"
                    or type(value) == "boolean" or type(value) == "table"
                if allowed then
                    clean[index] = {type = kind, value = value}
                    count += 1
                    if count > 150 then return nil end
                end
            end
        end
    end
    return clean
end

local function response(ok, data, err)
    return {ok = ok, data = data, error = err}
end

remote.OnServerInvoke = function(player, action, payload)
    if type(action) ~= "string" or type(payload) ~= "table" then
        return response(false, nil, "Bad request")
    end

    local folder = payload.folder or "YIN-YING-HUB"
    if not validFolder(folder) then return response(false, nil, "Invalid folder") end
    local key = keyFor(player, folder)

    local success, result = pcall(function()
        if action == "List" then
            local record = STORE:GetAsync(key) or {configs = {}}
            local names = {}
            for name in pairs(record.configs or {}) do
                if validName(name) then table.insert(names, name) end
            end
            return names

        elseif action == "Save" then
            local name = payload.name
            if not validName(name) then error("Invalid config name") end
            local objects = cleanConfigObjects(payload.objects)
            if not objects then error("Invalid config data") end
            local encoded = game:GetService("HttpService"):JSONEncode(objects)
            if #encoded > MAX_JSON_BYTES then error("Config is too large") end
            local updated = STORE:UpdateAsync(key, function(old)
                old = old or {configs = {}, interface = {}}
                old.configs = old.configs or {}
                local existing = 0
                for _ in pairs(old.configs) do existing += 1 end
                if not old.configs[name] and existing >= MAX_CONFIGS then
                    error("Maximum number of configs reached")
                end
                old.configs[name] = objects
                return old
            end)
            return true

        elseif action == "Load" then
            if not validName(payload.name) then error("Invalid config name") end
            local record = STORE:GetAsync(key) or {configs = {}}
            local config = record.configs and record.configs[payload.name]
            if not config then error("Config not found") end
            return config

        elseif action == "SetAutoload" then
            if not validName(payload.name) then error("Invalid config name") end
            STORE:UpdateAsync(key, function(old)
                old = old or {configs = {}, interface = {}}
                if not old.configs or not old.configs[payload.name] then
                    error("Config not found")
                end
                old.autoload = payload.name
                return old
            end)
            return true

        elseif action == "GetAutoload" then
            local record = STORE:GetAsync(key) or {}
            return record.autoload or ""

        elseif action == "SaveInterface" then
            local settings = payload.settings
            if type(settings) ~= "table" then error("Invalid interface settings") end
            local clean = {
                Theme = (settings.Theme == "Dark" or settings.Theme == "Light" or settings.Theme == "Midnight") and settings.Theme or "Dark",
                Transparency = settings.Transparency == true,
                MenuKeybind = type(settings.MenuKeybind) == "string" and settings.MenuKeybind:sub(1, 24) or "RightShift",
            }
            STORE:UpdateAsync(key, function(old)
                old = old or {configs = {}}
                old.interface = clean
                return old
            end)
            return true

        elseif action == "LoadInterface" then
            local record = STORE:GetAsync(key) or {}
            return record.interface or {}

        else
            error("Unknown action")
        end
    end)

    if not success then
        warn("[YIN-YING HUB] DataStore request failed for", player.UserId, tostring(result))
        return response(false, nil, tostring(result))
    end
    return response(true, result)
end
