-- window.lua
-- Responsabilidade: ScreenGui, Hub object, janela, sidebar, drag, float btn, close confirm
-- Depende de: Theme, Helpers

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local Theme = _G.Theme
local Tween = _G.Tween
local Corner = _G.Corner
local Stroke = _G.Stroke
local FLOAT_THUMB = _G.FLOAT_THUMB

local LocalPlayer = Players.LocalPlayer

-- Hub object (criado aqui, usado por todos os módulos)
_G.Hub = { Flags = {}, Tabs = {}, Minimized = false, Running = {}, ToggleRenderers = {} }

-- ScreenGui
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KarsHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
local ok = pcall(function() ScreenGui.Parent = parentGui end)
if not ok then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
_G.ScreenGui = ScreenGui

-- Main frame
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 480, 0, 320)
Main.Position = UDim2.new(0.5, -240, 0.5, -160)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui
Corner(Main, 10)
Stroke(Main, Theme.Stroke, 1)

local Grad = Instance.new("UIGradient")
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 12, 26)),
    ColorSequenceKeypoint.new(1, Theme.Background),
})
Grad.Rotation = 45
Grad.Parent = Main

local Shadow = Instance.new("Frame")
Shadow.Size = UDim2.new(1, 14, 1, 14)
Shadow.Position = UDim2.new(0, -7, 0, -7)
Shadow.BackgroundColor3 = Color3.new(0, 0, 0)
Shadow.BackgroundTransparency = 0.6
Shadow.BorderSizePixel = 0
Shadow.ZIndex = 0
Shadow.Parent = Main
Corner(Shadow, 14)

-- TopBar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 32)
TopBar.BackgroundColor3 = Theme.Sidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = Main

local TG = Instance.new("UIGradient")
TG.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(110, 45, 230)),
    ColorSequenceKeypoint.new(1, Theme.Accent),
})
TG.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "KARS HUB"
Title.Font = Theme.FontBold
Title.TextSize = 12
Title.TextColor3 = Theme.Text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -56, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.BackgroundTransparency = 0.85
MinBtn.Text = "—"
MinBtn.Font = Theme.FontBold
MinBtn.TextSize = 12
MinBtn.TextColor3 = Theme.Text
MinBtn.BorderSizePixel = 0
MinBtn.Parent = TopBar
Corner(MinBtn, 5)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundTransparency = 0.85
CloseBtn.Text = "×"
CloseBtn.Font = Theme.FontBold
CloseBtn.TextSize = 13
CloseBtn.TextColor3 = Theme.Text
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = TopBar
Corner(CloseBtn, 5)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, -32)
Sidebar.Position = UDim2.new(0, 0, 0, 32)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SL = Instance.new("UIListLayout")
SL.Padding = UDim.new(0, 4)
SL.SortOrder = Enum.SortOrder.LayoutOrder
SL.Parent = Sidebar

local SP = Instance.new("UIPadding")
SP.PaddingTop = UDim.new(0, 8)
SP.PaddingLeft = UDim.new(0, 6)
SP.PaddingRight = UDim.new(0, 6)
SP.Parent = Sidebar

-- Content
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -120, 1, -32)
Content.Position = UDim2.new(0, 120, 0, 32)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- CreateTab
function _G.Hub:CreateTab(config)
    local tab = { Name = config.Name, Items = {}, _order = 0 }

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -14, 1, -14)
    page.Position = UDim2.new(0, 7, 0, 7)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Accent
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = Content
    tab.page = page

    local pl = Instance.new("UIListLayout")
    pl.Padding = UDim.new(0, 6)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    pl.Parent = page

    local pp = Instance.new("UIPadding")
    pp.PaddingRight = UDim.new(0, 6)
    pp.PaddingBottom = UDim.new(0, 8)
    pp.Parent = page

    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(1, 0, 0, 28)
    tabBtn.BackgroundColor3 = Theme.Sidebar
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.BorderSizePixel = 0
    tabBtn.LayoutOrder = #self.Tabs + 1
    tabBtn.Parent = Sidebar
    Corner(tabBtn, 6)

    if config.Icon then
        local img = Instance.new("ImageLabel")
        img.Image = config.Icon
        img.ImageColor3 = Theme.SubText
        img.BackgroundTransparency = 1
        img.Size = UDim2.new(0, 14, 0, 14)
        img.Position = UDim2.new(0, 8, 0.5, -7)
        img.Active = false
        img.Parent = tabBtn
    end

    local tabLabel = Instance.new("TextLabel")
    tabLabel.Size = UDim2.new(1, -30, 1, 0)
    tabLabel.Position = UDim2.new(0, 28, 0, 0)
    tabLabel.BackgroundTransparency = 1
    tabLabel.Text = config.Name
    tabLabel.Font = Theme.Font
    tabLabel.TextSize = 11
    tabLabel.TextColor3 = Theme.SubText
    tabLabel.TextXAlignment = Enum.TextXAlignment.Left
    tabLabel.Active = false
    tabLabel.Parent = tabBtn

    local ind = Instance.new("Frame")
    ind.Size = UDim2.new(0, 3, 0, 14)
    ind.Position = UDim2.new(0, 0, 0.5, -7)
    ind.BackgroundColor3 = Theme.Accent
    ind.BorderSizePixel = 0
    ind.Visible = false
    ind.Parent = tabBtn
    Corner(ind, 2)

    self.Tabs[#self.Tabs + 1] = { button = tabBtn, page = page, indicator = ind, label = tabLabel }

    local function selectTab()
        for _, t in ipairs(self.Tabs) do
            t.page.Visible = false
            t.indicator.Visible = false
            Tween(t.button, 0.14, { BackgroundColor3 = Theme.Sidebar })
            Tween(t.label, 0.14, { TextColor3 = Theme.SubText })
        end
        page.Visible = true
        ind.Visible = true
        Tween(tabBtn, 0.14, { BackgroundColor3 = Theme.Surface })
        Tween(tabLabel, 0.14, { TextColor3 = Theme.Text })
    end

    tabBtn.MouseButton1Click:Connect(selectTab)
    tabBtn.MouseEnter:Connect(function()
        if not page.Visible then Tween(tabBtn, 0.14, { BackgroundColor3 = Theme.SurfaceHover }) end
    end)
    tabBtn.MouseLeave:Connect(function()
        if not page.Visible then Tween(tabBtn, 0.14, { BackgroundColor3 = Theme.Sidebar }) end
    end)
    if #self.Tabs == 1 then selectTab() end

    function tab:Section(title, desc)
        tab._order = tab._order + 1
        local sec = _G.Components.Section(page, title, desc, tab._order)
        tab.Items[#tab.Items + 1] = sec
        return sec
    end

    function tab:CreateToggle(cfg)
        tab._order = tab._order + 1
        local c = _G.Components.Toggle(page, cfg, tab._order, self.ToggleRenderers)
        tab.Items[#tab.Items + 1] = c
        return c
    end

    function tab:CreateButton(cfg)
        tab._order = tab._order + 1
        local b = _G.Components.Button(page, cfg, tab._order)
        tab.Items[#tab.Items + 1] = b
        return b
    end

    function tab:CreateLabel(text)
        tab._order = tab._order + 1
        local l = _G.Components.Label(page, text, tab._order)
        tab.Items[#tab.Items + 1] = l
        return l
    end

    return tab
end

-- Drag da janela
do
    local dragging, dragInput, dragStart, startPos
    local function updateDrag(i)
        local d = i.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
    TopBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = Main.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    TopBar.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            dragInput = i
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == dragInput and dragging then updateDrag(i) end
    end)
end

-- FloatBtn
local FloatBtn = Instance.new("ImageButton")
FloatBtn.Size = UDim2.new(0, 52, 0, 52)
FloatBtn.Position = UDim2.new(0, 16, 0, 100)
FloatBtn.BackgroundColor3 = Theme.Background
FloatBtn.BackgroundTransparency = 0
FloatBtn.Image = FLOAT_THUMB
FloatBtn.ImageColor3 = Color3.new(1, 1, 1)
FloatBtn.ScaleType = Enum.ScaleType.Crop
FloatBtn.BorderSizePixel = 0
FloatBtn.Visible = false
FloatBtn.AutoButtonColor = false
FloatBtn.ClipsDescendants = true
FloatBtn.Parent = ScreenGui

local FloatStroke = Stroke(FloatBtn, Theme.Accent, 2)

task.spawn(function()
    pcall(function() ContentProvider:PreloadAsync({FloatBtn}) end)
end)

FloatBtn.MouseEnter:Connect(function()
    FloatStroke.Color = Theme.AccentLight
    FloatStroke.Thickness = 2.5
end)
FloatBtn.MouseLeave:Connect(function()
    FloatStroke.Color = Theme.Accent
    FloatStroke.Thickness = 2
end)

local function setMinimized(state)
    _G.Hub.Minimized = state
    Main.Visible = not state
    Shadow.Visible = not state
    FloatBtn.Visible = state
end

MinBtn.MouseButton1Click:Connect(function() setMinimized(true) end)
FloatBtn.MouseButton1Click:Connect(function() setMinimized(false) end)

-- Drag do FloatBtn
do
    local dragging, startPos, dragStart
    FloatBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = FloatBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            FloatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        setMinimized(not _G.Hub.Minimized)
    end
end)

pcall(function()
    UserInputService.WindowFocusReleased:Connect(function()
        if _G.Hub.Flags.autoSave == true then
            _G.Config.Save(_G.Hub.Flags, true)
        end
    end)
end)

-- Shutdown
local function shutdownHub()
    if _G.FeatureActions then
        for flagName, action in pairs(_G.FeatureActions) do
            if _G.Hub.Flags[flagName] == true then
                pcall(action, false)
            end
            _G.Hub.Flags[flagName] = false
            local r = _G.Hub.ToggleRenderers[flagName]
            if r and r.setState then r.setState(false) end
        end
    end
    if _G.Hub.Flags.autoSave == true then
        _G.Config.Save(_G.Hub.Flags, true)
    end
    ScreenGui:Destroy()
end

-- Close confirm modal
local ConfirmGui = nil
local function openCloseConfirm()
    if ConfirmGui and ConfirmGui.Parent then return end

    ConfirmGui = Instance.new("Frame")
    ConfirmGui.Name = "CloseConfirm"
    ConfirmGui.Size = UDim2.new(0, 260, 0, 132)
    ConfirmGui.Position = UDim2.new(0.5, -130, 0.5, -66)
    ConfirmGui.BackgroundColor3 = Theme.Background
    ConfirmGui.BorderSizePixel = 0
    ConfirmGui.ZIndex = 200
    ConfirmGui.Parent = ScreenGui
    Corner(ConfirmGui, 10)
    Stroke(ConfirmGui, Theme.Accent, 1.2)

    local cGrad = Instance.new("UIGradient")
    cGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 15, 34)),
        ColorSequenceKeypoint.new(1, Theme.Background),
    })
    cGrad.Rotation = 45
    cGrad.Parent = ConfirmGui

    local cTitle = Instance.new("TextLabel")
    cTitle.Size = UDim2.new(1, -24, 0, 22)
    cTitle.Position = UDim2.new(0, 12, 0, 10)
    cTitle.BackgroundTransparency = 1
    cTitle.Text = "Fechar Hub?"
    cTitle.Font = Theme.FontBold
    cTitle.TextSize = 13
    cTitle.TextColor3 = Theme.Text
    cTitle.TextXAlignment = Enum.TextXAlignment.Left
    cTitle.ZIndex = 201
    cTitle.Parent = ConfirmGui

    local cDesc = Instance.new("TextLabel")
    cDesc.Size = UDim2.new(1, -24, 0, 20)
    cDesc.Position = UDim2.new(0, 12, 0, 34)
    cDesc.BackgroundTransparency = 1
    cDesc.Text = "Todos os módulos serão desativados."
    cDesc.Font = Theme.Font
    cDesc.TextSize = 10
    cDesc.TextColor3 = Theme.SubText
    cDesc.TextXAlignment = Enum.TextXAlignment.Left
    cDesc.ZIndex = 201
    cDesc.Parent = ConfirmGui

    local function makeBtn(text, color, xPos, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 108, 0, 32)
        btn.Position = UDim2.new(0, xPos, 1, -44)
        btn.BackgroundColor3 = color
        btn.Text = text
        btn.Font = Theme.FontBold
        btn.TextSize = 11
        btn.TextColor3 = Theme.Text
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.ZIndex = 202
        btn.Parent = ConfirmGui
        Corner(btn, 6)
        Stroke(btn, Theme.Stroke, 1)

        btn.MouseEnter:Connect(function()
            Tween(btn, 0.12, { BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.12) })
        end)
        btn.MouseLeave:Connect(function()
            Tween(btn, 0.12, { BackgroundColor3 = color })
        end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    makeBtn("Cancelar", Theme.Surface, 12, function()
        if ConfirmGui then ConfirmGui:Destroy(); ConfirmGui = nil end
    end)

    makeBtn("Fechar", Theme.AccentDark, 140, function()
        if ConfirmGui then ConfirmGui:Destroy(); ConfirmGui = nil end
        shutdownHub()
    end)
end

CloseBtn.MouseButton1Click:Connect(openCloseConfirm)
