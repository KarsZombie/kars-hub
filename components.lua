-- components.lua
-- Responsabilidade: componentes de UI (Section, Label, Toggle, Button)
-- Depende de: Theme, Helpers, Hub

local Theme = _G.Theme
local Tween = _G.Tween
local Corner = _G.Corner
local Stroke = _G.Stroke

_G.Components = {}

function _G.Components.Section(parent, title, desc, order)
    local sec = Instance.new("Frame")
    sec.Size = UDim2.new(1, 0, 0, 32)
    sec.BackgroundTransparency = 1
    sec.LayoutOrder = order
    sec.Parent = parent

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.BackgroundTransparency = 1
    l.Text = title
    l.Font = Theme.FontBold
    l.TextSize = 12
    l.TextColor3 = Theme.AccentLight
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = sec

    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, 0, 0, 12)
    s.Position = UDim2.new(0, 0, 0, 16)
    s.BackgroundTransparency = 1
    s.Text = desc or ""
    s.Font = Theme.Font
    s.TextSize = 9
    s.TextColor3 = Theme.SubText
    s.TextXAlignment = Enum.TextXAlignment.Left
    s.Parent = sec

    return sec
end

function _G.Components.Label(parent, text, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 18)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Theme.Font
    l.TextSize = 10
    l.TextColor3 = Theme.SubText
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = order
    l.Parent = parent
    return l
end

function _G.Components.Toggle(parent, cfg, order, renderers)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(1, 0, 0, 32)
    c.BackgroundColor3 = Theme.Surface
    c.BorderSizePixel = 0
    c.LayoutOrder = order
    c.Parent = parent
    Corner(c, 6)
    Stroke(c, Theme.Stroke, 1)

    if cfg.Icon then
        local img = Instance.new("ImageLabel")
        img.Image = cfg.Icon
        img.ImageColor3 = Theme.SubText
        img.BackgroundTransparency = 1
        img.Size = UDim2.new(0, 14, 0, 14)
        img.Position = UDim2.new(0, 10, 0.5, -7)
        img.Active = false
        img.Parent = c
    end

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 1, 0)
    l.Position = UDim2.new(0, cfg.Icon and 32 or 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = cfg.Name
    l.Font = Theme.Font
    l.TextSize = 11
    l.TextColor3 = Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = c

    local tr = Instance.new("Frame")
    tr.Size = UDim2.new(0, 36, 0, 18)
    tr.Position = UDim2.new(1, -46, 0.5, -9)
    tr.BackgroundColor3 = Color3.fromRGB(45, 35, 65)
    tr.BorderSizePixel = 0
    tr.Parent = c
    Corner(tr, 9)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = UDim2.new(0, 2, 0.5, -7)
    dot.BackgroundColor3 = Color3.fromRGB(200, 190, 220)
    dot.BorderSizePixel = 0
    dot.Parent = tr
    Corner(dot, 7)

    local flagName = cfg.Flag
    local state = cfg.Default or false
    if flagName and _G.Hub.Flags[flagName] ~= nil then
        state = _G.Hub.Flags[flagName]
    elseif flagName then
        _G.Hub.Flags[flagName] = state
    end

    local function render()
        Tween(tr, 0.18, { BackgroundColor3 = state and Theme.Accent or Color3.fromRGB(45, 35, 65) })
        Tween(dot, 0.18, {
            Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
            BackgroundColor3 = state and Color3.new(1, 1, 1) or Color3.fromRGB(200, 190, 220),
        })
    end
    render()

    if flagName and renderers then
        renderers[flagName] = {
            render = render,
            setState = function(v)
                state = v
                render()
            end,
        }
    end

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.ZIndex = 10
    hit.Parent = c

    hit.MouseButton1Click:Connect(function()
        state = not state
        if flagName then _G.Hub.Flags[flagName] = state end
        render()
        if cfg.Callback then pcall(cfg.Callback, state) end
        if _G.Hub.Flags.autoSave == true then
            _G.Config.Save(_G.Hub.Flags, true)
        end
    end)

    return c
end

function _G.Components.Button(parent, cfg, order)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32)
    b.BackgroundColor3 = Theme.Surface
    b.Text = ""
    b.Font = Theme.Font
    b.TextSize = 11
    b.TextColor3 = Theme.Text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.LayoutOrder = order
    b.Parent = parent
    Corner(b, 6)
    Stroke(b, Theme.Stroke, 1)

    if cfg.Icon then
        local img = Instance.new("ImageLabel")
        img.Image = cfg.Icon
        img.ImageColor3 = Theme.SubText
        img.BackgroundTransparency = 1
        img.Size = UDim2.new(0, 14, 0, 14)
        img.Position = UDim2.new(0, 10, 0.5, -7)
        img.Active = false
        img.Parent = b
    end

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -40, 1, 0)
    l.Position = UDim2.new(0, cfg.Icon and 32 or 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = cfg.Name
    l.Font = Theme.Font
    l.TextSize = 11
    l.TextColor3 = Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Active = false
    l.Parent = b

    b.MouseEnter:Connect(function() Tween(b, 0.14, { BackgroundColor3 = Theme.SurfaceHover }) end)
    b.MouseLeave:Connect(function() Tween(b, 0.14, { BackgroundColor3 = Theme.Surface }) end)
    b.MouseButton1Down:Connect(function() Tween(b, 0.07, { BackgroundColor3 = Theme.AccentDark }) end)
    b.MouseButton1Up:Connect(function() Tween(b, 0.1, { BackgroundColor3 = Theme.SurfaceHover }) end)
    b.MouseButton1Click:Connect(function()
        if cfg.Callback then
            local okc, errc = pcall(cfg.Callback)
            if not okc and _G.Notify then _G.Notify("Erro", tostring(errc), 3, Theme.Danger) end
        end
    end)

    return b
end
