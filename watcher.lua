-- watcher.lua
-- Responsabilidade: reconciliar estado dos toggles com estado real dos módulos
-- Depende de: Hub, FeatureActions

local Hub = _G.Hub
local FeatureActions = _G.FeatureActions

local INTERVAL = 1.0
local running = {}

local function isRunning(flagName)
    local mod = Hub.Running[flagName]
    if mod then
        local api = mod.API or mod
        if api.IsEnabled then
            local ok, r = pcall(api.IsEnabled)
            if ok then return r == true end
        end
    end
    return running[flagName] == true
end

local function reconcile()
    for flagName, action in pairs(FeatureActions) do
        local want = Hub.Flags[flagName] == true
        local have = isRunning(flagName)
        if want and not have then
            local ok, err = pcall(action, true)
            if ok then
                running[flagName] = true
                print("[KarsHub] watcher: ativou " .. flagName)
            else
                warn("[KarsHub] watcher: falha ao ativar " .. flagName .. ": " .. tostring(err))
            end
        elseif not want and have then
            local ok, err = pcall(action, false)
            if ok then
                running[flagName] = false
                print("[KarsHub] watcher: desativou " .. flagName)
            else
                warn("[KarsHub] watcher: falha ao desativar " .. flagName .. ": " .. tostring(err))
            end
        end
    end
end

task.spawn(function()
    while _G.ScreenGui and _G.ScreenGui.Parent do
        task.wait(INTERVAL)
        pcall(reconcile)
    end
end)
