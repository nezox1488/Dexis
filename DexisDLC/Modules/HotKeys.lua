local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local HotKeys = {
    Enabled = true,
    Gui = nil,
    List = {},
    Bindings = {} -- Сюда Menu будет записывать { FeatureName = "Aimbot", Key = "J" }
}

function HotKeys.Update()
    if not HotKeys.Gui then return end
    
    for _, child in ipairs(HotKeys.Gui:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end

    local count = 0
    for feature, key in pairs(HotKeys.Bindings) do
        count = count + 1
        local row = Instance.new("Frame", HotKeys.Gui)
        row.Size = UDim2.new(0, 140, 0, 24)
        row.Position = UDim2.new(0, 10, 1, -10 - (count * 28))
        row.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
        row.BackgroundTransparency = 0.2
        row.BorderSizePixel = 0
        row.Visible = HotKeys.Enabled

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
        keyBox.Size = UDim2.new(0, 20, 0, 20)
        keyBox.Position = UDim2.new(1, -25, 0.5, -10)
        keyBox.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        keyBox.Text = key
        keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        keyBox.Font = Enum.Font.GothamBold
        keyBox.TextSize = 10

        local boxCorner = Instance.new("UICorner", keyBox)
        boxCorner.CornerRadius = UDim.new(0, 4)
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

    local title = Instance.new("TextLabel", HotKeys.Gui)
    title.Size = UDim2.new(0, 140, 0, 20)
    title.Position = UDim2.new(0, 10, 1, -40)
    title.BackgroundTransparency = 1
    title.Text = "Hotkeys"
    title.TextColor3 = Color3.fromRGB(200, 200, 200)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
end

RunService = game:GetService("RunService")
RunService.RenderStepped:Connect(function()
    if HotKeys.Enabled then
        HotKeys.CreateGui()
        if HotKeys.Gui then HotKeys.Gui.Enabled = true end
    else
        if HotKeys.Gui then HotKeys.Gui.Enabled = false end
    end
end)

return HotKeys
