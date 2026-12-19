-- notify.lua
-- Responsabilidade: notificações visuais
-- Depende de: Theme, Helpers, ScreenGui

local Theme = _G.Theme
local Tween = _G.Tween
local Corner = _G.Corner
local Stroke = _G.Stroke

local NotifHolder = Instance.new("Frame")
NotifHolder.Size = UDim2.new(0, 240, 1, -16)
NotifHolder.Position = UDim2.new(1, -248, 0, 8)
NotifHolder.BackgroundTransparency = 1
NotifHolder.ZIndex = 50
NotifHolder.Parent = _G.ScreenGui

local NL = Instance.new("UIListLayout")
NL.Padding = UDim.new(0, 6)
NL.SortOrder = Enum.SortOrder.LayoutOrder
NL.Parent = NotifHolder

function _G.Notify(title, text, duration, color)
    duration = duration or 3
    color = color or Theme.Accent

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 46)
    card.BackgroundColor3 = Theme.Surface
    card.BorderSizePixel = 0
    card.Position = UDim2.new(1, 280, 0, 0)
    card.ClipsDescendants = true
    card.Parent = NotifHolder
    Corner(card, 7)
    local st = Stroke(card, color, 1)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -12)
    bar.Position = UDim2.new(0, 6, 0, 6)
    bar.BackgroundColor3 = color
    bar.BorderSizePixel = 0
    bar.Parent = card
    Corner(bar, 2)

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -18, 0, 18)
    t.Position = UDim2.new(0, 16, 0, 6)
    t.BackgroundTransparency = 1
    t.Text = title
    t.Font = Theme.FontBold
    t.TextSize = 12
    t.TextColor3 = Theme.Text
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = card

    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -18, 0, 16)
    d.Position = UDim2.new(0, 16, 0, 24)
    d.BackgroundTransparency = 1
    d.Text = text
    d.Font = Theme.Font
    d.TextSize = 10
    d.TextColor3 = Theme.SubText
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.TextTruncate = Enum.TextTruncate.AtEnd
    d.Parent = card

    Tween(card, 0.22, { Position = UDim2.new(0, 0, 0, 0) })
    task.delay(duration, function()
        Tween(card, 0.22, { Position = UDim2.new(1, 280, 0, 0), BackgroundTransparency = 1 })
        Tween(st, 0.22, { Transparency = 1 })
        task.wait(0.25)
        card:Destroy()
    end)
end
