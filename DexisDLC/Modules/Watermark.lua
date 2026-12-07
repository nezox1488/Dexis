local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Stats = game:GetService("Stats")

local Watermark = {
    Enabled = true,
    ShowFPS = true,
    ShowPing = true,
    Gui = nil,
    FPSLabel = nil,
    PingLabel = nil,
    Frames = 0,
    LastTime = tick()
}

local function createWatermark()
    if Watermark.Gui then return end
    
    Watermark.Gui = Instance.new("ScreenGui")
    Watermark.Gui.Name = "DexisWatermark"
    Watermark.Gui.ResetOnSpawn = false
    Watermark.Gui.IgnoreGuiInset = true
    Watermark.Gui.DisplayOrder = 500
    Watermark.Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame", Watermark.Gui)
    frame.Size = UDim2.new(0, 250, 0, 24)
    frame.Position = UDim2.new(0.5, 0, 0, 10)
    frame.AnchorPoint = Vector2.new(0.5, 0)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    
    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 6)
    
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(200, 40, 40)
    stroke.Thickness = 1
    stroke.Transparency = 0.5

    local layout = Instance.new("UIListLayout", frame)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 6)

    local logo = Instance.new("TextLabel", frame)
    logo.Size = UDim2.new(0, 20, 1, 0)
    logo.BackgroundTransparency = 1
    logo.Text = "D"
    logo.TextColor3 = Color3.fromRGB(230, 60, 60)
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 16

    local sep1 = Instance.new("TextLabel", frame)
    sep1.Size = UDim2.new(0, 10, 1, 0)
    sep1.BackgroundTransparency = 1
    sep1.Text = "|"
    sep1.TextColor3 = Color3.fromRGB(100, 100, 100)
    sep1.Font = Enum.Font.GothamBold
    sep1.TextSize = 12

    local name = Instance.new("TextLabel", frame)
    name.Size = UDim2.new(0, 50, 1, 0)
    name.BackgroundTransparency = 1
    name.Text = "Dexis"
    name.TextColor3 = Color3.fromRGB(255, 255, 255)
    name.Font = Enum.Font.GothamBold
    name.TextSize = 13

    local sep2 = Instance.new("TextLabel", frame)
    sep2.Size = UDim2.new(0, 10, 1, 0)
    sep2.BackgroundTransparency = 1
    sep2.Text = "|"
    sep2.TextColor3 = Color3.fromRGB(100, 100, 100)
    sep2.Font = Enum.Font.GothamBold
    sep2.TextSize = 12

    Watermark.FPSLabel = Instance.new("TextLabel", frame)
    Watermark.FPSLabel.Size = UDim2.new(0, 60, 1, 0)
    Watermark.FPSLabel.BackgroundTransparency = 1
    Watermark.FPSLabel.Text = "FPS: 60"
    Watermark.FPSLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    Watermark.FPSLabel.Font = Enum.Font.GothamBold
    Watermark.FPSLabel.TextSize = 12

    Watermark.PingLabel = Instance.new("TextLabel", frame)
    Watermark.PingLabel.Size = UDim2.new(0, 60, 1, 0)
    Watermark.PingLabel.BackgroundTransparency = 1
    Watermark.PingLabel.Text = "Ping: 0"
    Watermark.PingLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    Watermark.PingLabel.Font = Enum.Font.GothamBold
    Watermark.PingLabel.TextSize = 12
end

RunService.RenderStepped:Connect(function()
    if not Watermark.Enabled then
        if Watermark.Gui then Watermark.Gui.Enabled = false end
        return
    end
    
    if Watermark.Gui then Watermark.Gui.Enabled = true end
    if not Watermark.Gui then createWatermark() end

    -- FPS
    Watermark.Frames = Watermark.Frames + 1
    local now = tick()
    if now - Watermark.LastTime >= 0.5 then
        local fps = math.floor(Watermark.Frames / (now - Watermark.LastTime))
        Watermark.Frames = 0
        Watermark.LastTime = now
        if Watermark.ShowFPS and Watermark.FPSLabel then
            Watermark.FPSLabel.Text = "FPS: " .. fps
            Watermark.FPSLabel.Visible = true
        elseif Watermark.FPSLabel then
            Watermark.FPSLabel.Visible = false
        end
    end

    -- Ping
    if Watermark.ShowPing and Watermark.PingLabel then
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        Watermark.PingLabel.Text = "Ping: " .. ping
        Watermark.PingLabel.Visible = true
    elseif Watermark.PingLabel then
        Watermark.PingLabel.Visible = false
    end
end)

return Watermark
