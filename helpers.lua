-- helpers.lua
-- Responsabilidade: funções utilitárias de UI
-- Depende de: TweenService, Theme

local TweenService = game:GetService("TweenService")

function _G.Tween(obj, time, props, style)
    local info = TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

function _G.Corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end

function _G.Stroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or _G.Theme.Stroke
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end
