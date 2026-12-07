local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local HotKeys = {
    Enabled = true,
    Gui = nil,
    Container = nil,
    Bindings = {}, -- { "Aimbot" = Enum.KeyCode.J }
    Modules = {} -- Ссылки на модули для проверки Enabled
}

function HotKeys.Update()
    if not HotKeys.Gui or not HotKeys.Container then return end
    
    for _, child in ipairs(HotKeys.Container:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local count = 0
    for feature, key in pairs(HotKeys.Bindings) do
        local mod = HotKeys.Modules[feature]
        -- Показываем ТОЛЬКО если модуль включен!
        if mod and mod.Enabled then
            count = count + 1
            local row = Instance.new("Frame", HotKeys.Container)
            row.Size = UDim2.new(0, 130, 0, 24)
            row.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
            row.BackgroundTransparency = 0.2
            row.BorderSizePixel = 0

            local corner = Instance.new("UICorner", row)
            corner.CornerRadius = UDim.new(0, 4)

            local text = Instance.new("TextLabel", row)
            text.Size = UDim2.new(1, -30, 1, 0)
            text.Position = UDim2.new(0, 8, 0, 0)
            text.BackgroundTransparency = 1
            text.Text = feature
            text.TextColor3 = Color3.fromRGB(255, 255, 255)
            text.Font = Enum.Font.GothamBold
            text.TextSize = 12
            text.TextXAlignment = Enum.TextXAlignment.Left

            local keyBox = Instance.new("TextLabel", row)
            keyBox.Size = UDim2.new(0, 24, 0, 20)
            keyBox.Position = UDim2.new(1, -30, 0.5, -10)
            keyBox.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
            keyBox.Text = key.Name
            keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
            keyBox.Font = Enum.Font.GothamBold
            keyBox.TextSize = 10

            local boxCorner = Instance.new("UICorner", keyBox)
            boxCorner.CornerRadius = UDim.new(0, 4)
        end
    end
end

function HotKeys.CreateGui()
    if HotKeys.Gui then return end
    
    HotKeys.Gui = Instance.new("ScreenGui")
    HotKeys.Gui.Name = "DexisHotkeys"
    HotKeys.Gui.ResetOnSpawn = false
    HotKeys.Gui.IgnoreGuiInset = true
    HotKeys.Gui.DisplayOrder = 500
    HotKeys.Gui.Parent = CoreGui

    HotKeys.Container = Instance.new("Frame", HotKeys.Gui)
    HotKeys.Container.Size = UDim2.new(0, 130, 1, 0)
    HotKeys.Container.Position = UDim2.new(0, 10, 0.5, 0)
    HotKeys.Container.AnchorPoint = Vector2.new(0, 0.5)
    HotKeys.Container.BackgroundTransparency = 1

    local layout = Instance.new("UIListLayout", HotKeys.Container)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Padding = UDim.new(0, 4)
end

RunService.RenderStepped:Connect(function()
    if HotKeys.Enabled then
        HotKeys.CreateGui()
        if HotKeys.Gui then HotKeys.Gui.Enabled = true end
    else
        if HotKeys.Gui then HotKeys.Gui.Enabled = false end
    end
end)

return HotKeys
