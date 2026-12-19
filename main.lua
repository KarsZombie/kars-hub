-- main.lua
-- Responsabilidade: cria abas Principal e Configs, aplica config salva
-- Depende de: tudo acima

local Theme = _G.Theme
local Icons = _G.Icons
local Hub = _G.Hub
local Notify = _G.Notify
local Config = _G.Config
local FeatureActions = _G.FeatureActions

-- Carrega config ANTES de criar toggles
local saved = Config.Load()
for k, v in pairs(saved) do
    Hub.Flags[k] = v
end

-- Aba Principal
local TabMain = Hub:CreateTab({ Name = "Principal", Icon = Icons.home })
TabMain:Section("Combate", "Habilidades e assistência de chute")

TabMain:CreateToggle({
    Name = "Inf Stamina",
    Icon = Icons.zap,
    Flag = "infStamina",
    Callback = function(state)
        local okc, errc = pcall(FeatureActions.infStamina, state)
        if okc then
            Notify("Inf Stamina", state and "Ativado" or "Desativado", 2)
        else
            Notify("Inf Stamina", "Erro: " .. tostring(errc), 4, Theme.Danger)
            warn("[KarsHub] StaminaInf erro:", errc)
        end
    end
})

TabMain:CreateToggle({
    Name = "Auto Drible",
    Icon = Icons.wind,
    Flag = "autoDrible",
    Callback = function(state)
        local okc, errc = pcall(FeatureActions.autoDrible, state)
        if okc then
            Notify("Auto Drible", state and "Ativado" or "Desativado", 2)
        else
            Notify("Auto Drible", "Erro: " .. tostring(errc), 4, Theme.Danger)
            warn("[KarsHub] Drible erro:", errc)
        end
    end
})

TabMain:CreateToggle({
    Name = "CornerAim",
    Icon = Icons.crosshair,
    Flag = "cornerAim",
    Callback = function(state)
        local okc, errc = pcall(FeatureActions.cornerAim, state)
        if okc then
            Notify("CornerAim", state and "Ativado" or "Desativado", 2)
        else
            Notify("CornerAim", "Erro: " .. tostring(errc), 4, Theme.Danger)
            warn("[KarsHub] CornerAim erro:", errc)
        end
    end
})

-- Aba Configs
local TabConfig = Hub:CreateTab({ Name = "Configs", Icon = Icons.settings })
TabConfig:Section("Salvamento", "Auto Save dos toggles")

TabConfig:CreateToggle({
    Name = "Auto Save",
    Icon = Icons.save,
    Flag = "autoSave",
    Default = true,
    Callback = function(state)
        Notify("Config", state and "Auto Save ativado" or "Auto Save desativado", 2)
        if state then Config.Save(Hub.Flags, true) end
    end
})

TabConfig:CreateButton({
    Name = "Resetar Configurações",
    Icon = Icons.trash,
    Callback = function()
        for flagName, action in pairs(FeatureActions) do
            if Hub.Flags[flagName] == true then
                pcall(action, false)
            end
            Hub.Flags[flagName] = false
            local r = Hub.ToggleRenderers[flagName]
            if r and r.setState then r.setState(false) end
        end
        Config.Delete()
        Notify("Config", "Resetado e arquivo apagado.", 3)
    end
})

-- Auto-aplicar flags salvas
task.spawn(function()
    task.wait(0.4)
    for flagName in pairs(Hub.ToggleRenderers) do
        if Hub.Flags[flagName] == true and FeatureActions[flagName] then
            pcall(FeatureActions[flagName], true)
        end
    end
    local any = false
    for k, v in pairs(Hub.Flags) do
        if v == true and FeatureActions[k] then
            any = true
            break
        end
    end
    if any then
        Notify("Config", "Configurações anteriores aplicadas.", 3)
    end
end)
