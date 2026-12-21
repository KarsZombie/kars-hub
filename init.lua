-- init.lua
-- ============================================================
--  KARS HUB - Entry Point
--  Carrega todos os módulos na ordem correta
--  Para adicionar/remover arquivo, edita a lista FILES abaixo
-- ============================================================

local BASE = "https://raw.githubusercontent.com/KarsZombie/kars-hub/main/"

-- ============================================================
--  LISTA DE ARQUIVOS (ordem de carregamento)
--  Dependências primeiro. Não muda a ordem sem saber o que faz.
-- ============================================================
local FILES = {
    "theme.lua",       -- Theme, Icons, FLOAT_THUMB
    "helpers.lua",     -- Tween, Corner, Stroke
    "config.lua",      -- Config save/load/delete
    "window.lua",      -- ScreenGui, Hub, frame, CreateTab
    "notify.lua",      -- Notify system
    "components.lua",  -- Section, Label, Toggle, Button
    "features.lua",    -- Feature loaders and actions
    "status.lua",      -- Status tab
    "main.lua",        -- Tabs creation, config apply
    "watcher.lua",     -- Reconcile toggle state with module state
}

local function fetch(path)
    local url = BASE .. path .. "?t=" .. tostring(os.time())
    local src = game:HttpGet(url)
    if not src or #src < 10 then
        error("Arquivo vazio ou bloqueado: " .. path)
    end
    local chunk = loadstring(src, path)
    if not chunk then
        error("loadstring falhou: " .. path)
    end
    return chunk()
end

print("[KarsHub] Iniciando carregamento...")
for i, path in ipairs(FILES) do
    local ok, err = pcall(fetch, path)
    if not ok then
        warn("[KarsHub] Falha ao carregar " .. path .. ": " .. tostring(err))
        return
    end
    print("[KarsHub] (" .. i .. "/" .. #FILES .. ") " .. path .. " OK")
end
print("[KarsHub] Todos os módulos carregados.")
