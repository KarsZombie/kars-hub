-- features.lua
-- Responsabilidade: loaders e ações das 3 features
-- Depende de: Hub, Config

local URLS = {
    Stamina   = "https://gist.githubusercontent.com/KarsZombie/5094ff9fffec3cbcad0e162c7c3949f3/raw/62f565316f28657a20582f8868c3caf1d1b758a3/InfStamina.lua",
    Dribble   = "https://gist.githubusercontent.com/KarsZombie/4db944d68f87829357160b75a6368617/raw/de399a959b28d1d978a10b90fda4e5d399d9b107/TesteAutoDible.lua",
    CornerAim = "https://gist.githubusercontent.com/KarsZombie/5d4afacc3fd564c45817a44cc0f530f2/raw/42556da58fe9a1995dbd070ee0f4dc9920c6a12f/CornerAim.lua",
}

local function fetchSource(url, label)
    local src = game:HttpGet(url)
    if not src or #src < 10 then error(label .. ": Gist vazio ou bloqueado") end
    local chunk = loadstring(src)
    if not chunk then error(label .. ": loadstring falhou") end
    return chunk
end

local function loadStaminaInf()
    if _G.Hub.Running.infStamina then return _G.Hub.Running.infStamina end
    local mod = fetchSource(URLS.Stamina, "InfStamina")()
    if type(mod) ~= "table" then error("InfStamina: módulo não retornou tabela") end
    _G.Hub.Running.infStamina = mod
    return mod
end

local function loadDribble()
    if _G.Hub.Running.autoDrible then return _G.Hub.Running.autoDrible end
    local prev = getgenv and getgenv().DEF_AUTOSTART
    if getgenv then getgenv().DEF_AUTOSTART = false end
    local mod = fetchSource(URLS.Dribble, "Drible")()
    if getgenv then getgenv().DEF_AUTOSTART = prev end
    if type(mod) ~= "table" then error("Drible: módulo não retornou tabela") end
    _G.Hub.Running.autoDrible = mod
    return mod
end

local function enableCornerAim()
    if _G.Hub.Running.cornerAim then return end
    local chunk = fetchSource(URLS.CornerAim, "CornerAim")
    chunk()
    _G.Hub.Running.cornerAim = true
end

local function disableCornerAim()
    if not _G.Hub.Running.cornerAim then return end
    local g = (getgenv and getgenv()) or _G
    if type(g.__CornerAimCleanup) == "function" then
        pcall(g.__CornerAimCleanup)
        g.__CornerAimCleanup = nil
    end
    _G.Hub.Running.cornerAim = nil
end

_G.FeatureActions = {
    infStamina = function(state)
        local mod = loadStaminaInf()
        if state then mod.Start() else mod.Stop() end
    end,
    autoDrible = function(state)
        local mod = loadDribble()
        local api = mod.API or mod
        if state then
            if api.Enable then api.Enable() end
        else
            if api.Disable then api.Disable() end
        end
    end,
    cornerAim = function(state)
        if state then enableCornerAim() else disableCornerAim() end
    end,
}
