-- config.lua
-- Responsabilidade: persistência de config
-- Depende de: HttpService, writefile/isfile (executor)

local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "KarsHub_Config.json"

_G.Config = {}

function _G.Config.Save(flags, silent)
    if not writefile then
        if not silent and _G.Notify then
            _G.Notify("Config", "Executor não suporta writefile", 3, _G.Theme.Danger)
        end
        return
    end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(flags))
    end)
end

function _G.Config.Load()
    local data = {}
    if not isfile or not readfile then return data end
    pcall(function()
        if isfile(CONFIG_FILE) then
            local raw = readfile(CONFIG_FILE)
            if raw and #raw > 0 then
                local decoded = HttpService:JSONDecode(raw)
                if type(decoded) == "table" then
                    for k, v in pairs(decoded) do
                        data[k] = v
                    end
                end
            end
        end
    end)
    return data
end

function _G.Config.Delete()
    if not delfile then
        if _G.Notify then
            _G.Notify("Config", "Executor não suporta delfile", 3, _G.Theme.Danger)
        end
        return false
    end
    return pcall(function() delfile(CONFIG_FILE) end)
end
