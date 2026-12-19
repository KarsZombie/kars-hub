-- status.lua
-- Responsabilidade: aba Status (ping, fps, memória, uptime)
-- Depende de: Theme, Helpers, Components, Hub

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Theme = _G.Theme
local Corner = _G.Corner
local Stroke = _G.Stroke
local Icons = _G.Icons
local LocalPlayer = Players.LocalPlayer

local TabStatus = _G.Hub:CreateTab({ Name = "Status", Icon = Icons.info })
TabStatus:Section("Conexão", "Rede e servidor")

local currentFPS = 0
local frames = 0
local lastFPS = os.clock()
local sessionStart = os.clock()

RunService.RenderStepped:Connect(function()
    frames = frames + 1
    local now = os.clock()
    if now - lastFPS >= 0.5 then
        currentFPS = math.floor(frames / (now - lastFPS))
        frames = 0
        lastFPS = now
    end
end)

local statusRefs = {}

local function addStatusRow(key, labelText)
    TabStatus._order = TabStatus._order + 1
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 28)
    card.BackgroundColor3 = Theme.Surface
    card.BorderSizePixel = 0
    card.LayoutOrder = TabStatus._order
    card.Parent = TabStatus.page
    Corner(card, 6)
    Stroke(card, Theme.Stroke, 1)

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -130, 1, 0)
    nameLbl.Position = UDim2.new(0, 12, 0, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = labelText
    nameLbl.Font = Theme.Font
    nameLbl.TextSize = 11
    nameLbl.TextColor3 = Theme.Text
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 110, 1, 0)
    valLbl.Position = UDim2.new(1, -122, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = "--"
    valLbl.Font = Theme.FontBold
    valLbl.TextSize = 10
    valLbl.TextColor3 = Theme.SubText
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = card

    statusRefs[key] = valLbl
end

addStatusRow("ping",    "Ping")
addStatusRow("fps",     "FPS")
addStatusRow("memory",  "Memória (Lua)")
addStatusRow("players", "Jogadores Online")
addStatusRow("uptime",  "Tempo de Sessão")
addStatusRow("server",  "Relógio do Servidor")
addStatusRow("config",  "Config Salva")

task.spawn(function()
    while _G.ScreenGui.Parent do
        task.wait(0.5)

        if statusRefs.ping then
            local okP, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
            if okP and type(ping) == "number" then
                local ms = math.floor(ping * 1000)
                statusRefs.ping.Text = tostring(ms) .. " ms"
                statusRefs.ping.TextColor3 = ms <= 100 and Theme.Success or (ms <= 200 and Theme.AccentLight or Theme.Danger)
            else
                statusRefs.ping.Text = "-- ms"
                statusRefs.ping.TextColor3 = Theme.SubText
            end
        end

        if statusRefs.fps then
            statusRefs.fps.Text = tostring(currentFPS) .. " FPS"
            statusRefs.fps.TextColor3 = currentFPS >= 50 and Theme.Success or (currentFPS >= 30 and Theme.AccentLight or Theme.Danger)
        end

        if statusRefs.memory then
            local mb = collectgarbage("count") / 1024
            statusRefs.memory.Text = string.format("%.1f MB", mb)
            statusRefs.memory.TextColor3 = Theme.AccentLight
        end

        if statusRefs.players then
            statusRefs.players.Text = tostring(#Players:GetPlayers()) .. " online"
            statusRefs.players.TextColor3 = Theme.Text
        end

        if statusRefs.uptime then
            local elapsed = math.floor(os.clock() - sessionStart)
            statusRefs.uptime.Text = string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60)
            statusRefs.uptime.TextColor3 = Theme.Text
        end

        if statusRefs.server then
            local okS, st = pcall(function() return workspace:GetServerTimeNow() end)
            if okS and type(st) == "number" then
                local t = math.floor(st)
                statusRefs.server.Text = string.format("%02d:%02d:%02d", math.floor(t / 3600) % 24, math.floor(t / 60) % 60, t % 60)
                statusRefs.server.TextColor3 = Theme.AccentLight
            else
                statusRefs.server.Text = "--"
            end
        end

        if statusRefs.config then
            local exists = false
            if isfile then
                local okf, res = pcall(isfile, "KarsHub_Config.json")
                exists = okf and res == true
            end
            statusRefs.config.Text = exists and "Salvo" or "Ausente"
            statusRefs.config.TextColor3 = exists and Theme.Success or Theme.SubText
        end
    end
end)
