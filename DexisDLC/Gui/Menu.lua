local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- ИСПРАВЛЕННЫЕ ССЫЛКИ ДЛЯ ЗАГРУЗКИ ЧЕРЕЗ LOADSTRING
local Renderer = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Render/Renderer.lua"))()
local Helpers = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Utils/Helpers.lua"))()
local Aimbot = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/Aimbot.lua"))()
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/ESP.lua"))()

local Menu = {}
local IsMenuOpen = false
local Unloaded = false

-- ==================== СТИЛЬ DEXISDLC ====================
local ACCENT_COLOR = Color3.fromRGB(0, 200, 255)
local BACKGROUND_COLOR = Color3.fromRGB(18, 18, 24)
local MAIN_COLOR = Color3.fromRGB(30, 30, 40)
local ROW_COLOR = Color3.fromRGB(40, 40, 52)
local BORDER_COLOR = Color3.fromRGB(0, 150, 255)
local COLUMN_TRANSP = 0.05

-- ==================== МЕНЮ ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DexisDLC"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 1300, 0, 600)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundTransparency = 1
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local Columns = {
    { Name = "Combat", Position = UDim2.new(0, 15, 0, 10), Features = {"Aimbot"} },
    { Name = "Visuals", Position = UDim2.new(0, 275, 0, 10), Features = {"ESP"} },
    { Name = "HUD", Position = UDim2.new(0, 535, 0, 10), Features = {"Watermark", "TargetHUD", "KeyBinds", "InventoryHud"} },
    { Name = "Misc", Position = UDim2.new(0, 795, 0, 10), Features = {"Unload"} }
}

local ColumnWindows = {}
local FeatureToggles = {}
local BIND_SETTINGS = {}
local ActiveSettingsFrame, ActiveSettingsFeature = nil, nil
local ListeningBind = false

local function MakeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function CalculateFixedHeight(columnData)
    return 45 + 48 * #columnData.Features + 8 * (#columnData.Features - 1) + 12
end

local function BuildFeatureButton(featuresContainer, featureName)
    local featureFrame = Instance.new("Frame", featuresContainer)
    featureFrame.Name = featureName .. "_Frame"
    featureFrame.Size = UDim2.new(1, 0, 0, 40)
    featureFrame.BackgroundTransparency = 1

    local featureButton = Instance.new("TextButton", featureFrame)
    featureButton.Size = UDim2.new(1, -4, 0, 40)
    featureButton.Position = UDim2.new(0, 2, 0, 0)
    featureButton.BackgroundColor3 = ROW_COLOR
    featureButton.BackgroundTransparency = 0.1
    featureButton.Text = ""
    featureButton.AutoButtonColor = false
    Renderer.Corner(featureButton, 6)
    Renderer.Stroke(featureButton, BORDER_COLOR, 1, 0.5)

    local nameText = Instance.new("TextLabel", featureButton)
    nameText.Size = UDim2.new(0.72, 0, 1, 0)
    nameText.Position = UDim2.new(0, 10, 0, 0)
    nameText.BackgroundTransparency = 1
    nameText.Text = featureName
    nameText.TextColor3 = Color3.fromRGB(220, 220, 230)
    nameText.Font = Enum.Font.GothamBold
    nameText.TextSize = 13
    nameText.TextXAlignment = Enum.TextXAlignment.Left

    local statusLabel = Instance.new("TextLabel", featureButton)
    statusLabel.Size = UDim2.new(0.28, 0, 1, 0)
    statusLabel.Position = UDim2.new(0.72, -8, 0, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.TextSize = 13
    statusLabel.TextXAlignment = Enum.TextXAlignment.Right
    statusLabel.Text = "Off"
    statusLabel.TextColor3 = Color3.fromRGB(120, 120, 130)

    FeatureToggles[featureName] = { Button = featureButton, NameLabel = nameText, StatusLabel = statusLabel, Enabled = false, Frame = featureFrame }

    featureButton.MouseEnter:Connect(function()
        TweenService:Create(featureButton, TweenInfo.new(0.1), {BackgroundTransparency = 0}):Play()
    end)
    featureButton.MouseLeave:Connect(function()
        TweenService:Create(featureButton, TweenInfo.new(0.1), {BackgroundTransparency = 0.1}):Play()
    end)

    featureButton.MouseButton1Click:Connect(function()
        if featureName == "Unload" then
            Menu.Unload()
            return
        end
        local module = featureName == "Aimbot" and Aimbot or (featureName == "ESP" and ESP or nil)
        if module then
            module.Enabled = not module.Enabled
            FeatureToggles[featureName].Enabled = module.Enabled
            statusLabel.Text = module.Enabled and "On" or "Off"
            statusLabel.TextColor3 = module.Enabled and ACCENT_COLOR or Color3.fromRGB(120, 120, 130)
            Helpers.PlayToggleSound(module.Enabled)
            Helpers.ShowNotification(featureName .. ": " .. (module.Enabled and "ENABLED" or "DISABLED"), module.Enabled)
        end
    end)

    featureButton.MouseButton2Click:Connect(function()
        if ActiveSettingsFrame then ActiveSettingsFrame:Destroy() end
        local settingsFrame = Instance.new("Frame")
        settingsFrame.Size = UDim2.new(0, 220, 0, 150)
        settingsFrame.Position = UDim2.new(0, featureButton.AbsolutePosition.X + featureButton.AbsoluteSize.X + 10, 0, featureButton.AbsolutePosition.Y)
        settingsFrame.BackgroundColor3 = MAIN_COLOR
        settingsFrame.BackgroundTransparency = 0.05
        settingsFrame.Parent = ScreenGui
        Renderer.Corner(settingsFrame, 8)
        Renderer.Stroke(settingsFrame, BORDER_COLOR, 1, 0.3)
        ActiveSettingsFrame = settingsFrame

        local layout = Instance.new("UIListLayout", settingsFrame)
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder

        local function addToggle(label, current, callback)
            local btn = Instance.new("TextButton", settingsFrame)
            btn.Size = UDim2.new(1, -10, 0, 30)
            btn.BackgroundColor3 = ROW_COLOR
            btn.Text = label
            btn.TextColor3 = Color3.fromRGB(220, 220, 230)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            Renderer.Corner(btn, 4)
            local pad = Instance.new("UIPadding", btn)
            pad.PaddingLeft = UDim.new(0, 8)
            btn.MouseButton1Click:Connect(function()
                current = not current
                btn.Text = label .. ": " .. (current and "ON" or "OFF")
                callback(current)
            end)
            btn.Text = label .. ": " .. (current and "ON" or "OFF")
        end

        if featureName == "Aimbot" then
            addToggle("Wall Check", Aimbot.WallCheck, function(v) Aimbot.WallCheck = v end)
            local fovLabel = Instance.new("TextLabel", settingsFrame)
            fovLabel.Size = UDim2.new(1, -10, 0, 20)
            fovLabel.BackgroundTransparency = 1
            fovLabel.Text = "FOV: " .. Aimbot.FOV
            fovLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
            fovLabel.Font = Enum.Font.Gotham
            fovLabel.TextSize = 12
            fovLabel.TextXAlignment = Enum.TextXAlignment.Left
            local pad2 = Instance.new("UIPadding", fovLabel)
            pad2.PaddingLeft = UDim.new(0, 8)
            local slider = Instance.new("TextButton", settingsFrame)
            slider.Size = UDim2.new(1, -20, 0, 10)
            slider.BackgroundColor3 = ROW_COLOR
            slider.Text = ""
            Renderer.Corner(slider, 5)
            local fill = Instance.new("Frame", slider)
            fill.Size = UDim2.new(Aimbot.FOV / 800, 0, 1, 0)
            fill.BackgroundColor3 = ACCENT_COLOR
            Renderer.Corner(fill, 5)
            local dragging = false
            slider.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local rel = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                    Aimbot.FOV = math.floor(rel * 800)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    fovLabel.Text = "FOV: " .. Aimbot.FOV
                end
            end)
        elseif featureName == "ESP" then
            local distLabel = Instance.new("TextLabel", settingsFrame)
            distLabel.Size = UDim2.new(1, -10, 0, 20)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = "Max Distance: " .. ESP.MaxDistance
            distLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
            distLabel.Font = Enum.Font.Gotham
            distLabel.TextSize = 12
            distLabel.TextXAlignment = Enum.TextXAlignment.Left
            local pad3 = Instance.new("UIPadding", distLabel)
            pad3.PaddingLeft = UDim.new(0, 8)
            local slider2 = Instance.new("TextButton", settingsFrame)
            slider2.Size = UDim2.new(1, -20, 0, 10)
            slider2.BackgroundColor3 = ROW_COLOR
            slider2.Text = ""
            Renderer.Corner(slider2, 5)
            local fill2 = Instance.new("Frame", slider2)
            fill2.Size = UDim2.new(ESP.MaxDistance / 2000, 0, 1, 0)
            fill2.BackgroundColor3 = ACCENT_COLOR
            Renderer.Corner(fill2, 5)
            local dragging2 = false
            slider2.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging2 = true end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging2 = false end end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging2 and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local rel = math.clamp((input.Position.X - slider2.AbsolutePosition.X) / slider2.AbsoluteSize.X, 0, 1)
                    ESP.MaxDistance = math.floor(rel * 2000)
                    fill2.Size = UDim2.new(rel, 0, 1, 0)
                    distLabel.Text = "Max Distance: " .. ESP.MaxDistance
                end
            end)
        end
    end)
end

local function BuildOneColumn(columnData)
    local columnWindow = Instance.new("Frame", MainFrame)
    columnWindow.Name = columnData.Name .. "_Column"
    columnWindow.Size = UDim2.new(0, 250, 0, CalculateFixedHeight(columnData))
    columnWindow.Position = columnData.Position
    columnWindow.BackgroundColor3 = BACKGROUND_COLOR
    columnWindow.BackgroundTransparency = COLUMN_TRANSP
    columnWindow.Visible = false
    Renderer.Corner(columnWindow, 10)
    Renderer.Stroke(columnWindow, BORDER_COLOR, 1, 0.4)

    local titleFrame = Instance.new("Frame", columnWindow)
    titleFrame.Size = UDim2.new(1, 0, 0, 35)
    titleFrame.BackgroundColor3 = MAIN_COLOR
    Renderer.Corner(titleFrame, 10)
    local titleLabel = Instance.new("TextLabel", titleFrame)
    titleLabel.Size = UDim2.new(1, -10, 1, 0)
    titleLabel.Position = UDim2.new(0, 10, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = columnData.Name
    titleLabel.TextColor3 = ACCENT_COLOR
    titleLabel.Font = Enum.Font.GothamBlack
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left

    local fc = Instance.new("Frame", columnWindow)
    fc.Name = "FeaturesContainer"
    fc.Size = UDim2.new(1, -12, 1, -47)
    fc.Position = UDim2.new(0, 6, 0, 41)
    fc.BackgroundTransparency = 1
    local layout = Instance.new("UIListLayout", fc)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    ColumnWindows[columnData.Name] = columnWindow

    for _, featureName in ipairs(columnData.Features) do
        BuildFeatureButton(fc, featureName)
    end
end

for _, columnData in ipairs(Columns) do BuildOneColumn(columnData) end

local function SetMenu(open)
    IsMenuOpen = open
    Helpers.PlayToggleSound(open)
    if open then
        MainFrame.Visible = true
        Renderer.SetBlur(25)
        for _, columnData in ipairs(Columns) do
            local cw = ColumnWindows[columnData.Name]
            if cw then
                cw.Visible = true
                cw.Position = UDim2.new(columnData.Position.X.Scale, columnData.Position.X.Offset, columnData.Position.Y.Scale, columnData.Position.Y.Offset - 30)
                cw.BackgroundTransparency = 1
                TweenService:Create(cw, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = columnData.Position, BackgroundTransparency = COLUMN_TRANSP
                }):Play()
            end
        end
    else
        Renderer.SetBlur(0)
        for _, columnData in ipairs(Columns) do
            local cw = ColumnWindows[columnData.Name]
            if cw then
                TweenService:Create(cw, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Position = UDim2.new(columnData.Position.X.Scale, columnData.Position.X.Offset, columnData.Position.Y.Scale, columnData.Position.Y.Offset + 30),
                    BackgroundTransparency = 1
                }):Play()
                task.delay(0.25, function() if not IsMenuOpen then cw.Visible = false end end)
            end
        end
        task.delay(0.3, function() if not IsMenuOpen then MainFrame.Visible = false end end)
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Unloaded or ListeningBind then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard or gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        SetMenu(not IsMenuOpen)
    end
end)

function Menu.Unload()
    if Unloaded then return end
    Unloaded = true
    Renderer.SetBlur(0)
    Helpers.ShowNotification("DexisDLC выгружен", false)
    task.delay(0.4, function()
        ScreenGui:Destroy()
    end)
end

return Menu
