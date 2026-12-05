local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Renderer = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Render/Renderer.lua"))()
local Helpers = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Utils/Helpers.lua"))()
local Aimbot = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/Aimbot.lua"))()
local ESP = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/ESP.lua"))()
local TriggerBot = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/TriggerBot.lua"))()
local Arrows = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/Arrows.lua"))()

local Menu = {}
local IsMenuOpen = false
local Unloaded = false

local ACCENT_COLOR = Color3.fromRGB(0, 200, 255)
local BACKGROUND_COLOR = Color3.fromRGB(18, 18, 24)
local MAIN_COLOR = Color3.fromRGB(30, 30, 40)
local ROW_COLOR = Color3.fromRGB(40, 40, 52)
local BORDER_COLOR = Color3.fromRGB(0, 150, 255)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DexisDLC"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 950, 0, 600)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundTransparency = 1
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local Columns = {
    { Name = "Combat", Features = {"Aimbot", "TriggerBot"} },
    { Name = "Visuals", Features = {"ESP", "Arrows"} },
    { Name = "Misc", Features = {"Unload"} }
}

local ColumnFrames = {}
local ActiveExpandedFeature = nil
local BindListeners = {}
local FeatureButtons = {}

local function CreateCheckbox(parent, label, currentValue, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 26)
    frame.BackgroundColor3 = ROW_COLOR
    frame.BackgroundTransparency = 0.5
    Renderer.Corner(frame, 4)
    
    local pad = Instance.new("UIPadding", frame)
    pad.PaddingLeft = UDim.new(0, 6)

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -35, 1, 0)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = Color3.fromRGB(200, 200, 210)
    text.Font = Enum.Font.Gotham
    text.TextSize = 12
    text.TextXAlignment = Enum.TextXAlignment.Left

    local box = Instance.new("Frame", frame)
    box.Size = UDim2.new(0, 16, 0, 16)
    box.Position = UDim2.new(1, -22, 0.5, -8)
    box.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(50, 50, 60)
    box.BorderSizePixel = 0
    Renderer.Corner(box, 4)

    local check = Instance.new("TextLabel", box)
    check.Size = UDim2.new(1, 0, 1, 0)
    check.BackgroundTransparency = 1
    check.Text = "✓"
    check.TextColor3 = Color3.fromRGB(255, 255, 255)
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    check.Visible = currentValue

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        currentValue = not currentValue
        box.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(50, 50, 60)
        check.Visible = currentValue
        callback(currentValue)
    end)
end

local function CreateSlider(parent, label, min, max, current, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.BackgroundTransparency = 1

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, 0, 0, 16)
    text.BackgroundTransparency = 1
    text.Text = label .. ": " .. current
    text.TextColor3 = Color3.fromRGB(200, 200, 210)
    text.Font = Enum.Font.Gotham
    text.TextSize = 12
    text.TextXAlignment = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", frame)
    track.Size = UDim2.new(1, 0, 0, 6)
    track.Position = UDim2.new(0, 0, 0, 20)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    Renderer.Corner(track, 3)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((current - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT_COLOR
    Renderer.Corner(fill, 3)

    local thumb = Instance.new("Frame", track)
    thumb.Size = UDim2.new(0, 14, 0, 14)
    thumb.Position = UDim2.new((current - min) / (max - min), -7, 0.5, -7)
    thumb.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    thumb.BorderSizePixel = 0
    Renderer.Corner(thumb, 7)
    Renderer.Stroke(thumb, ACCENT_COLOR, 2, 0)

    local dragging = false
    track.InputBegan:Connect(function(input) 
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end 
    end)
    UserInputService.InputEnded:Connect(function(input) 
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end 
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + rel * (max - min))
            fill.Size = UDim2.new(rel, 0, 1, 0)
            thumb.Position = UDim2.new(rel, -7, 0.5, -7)
            text.Text = label .. ": " .. val
            callback(val)
        end
    end)
end

local function BuildFeature(fc, featureName)
    local container = Instance.new("Frame", fc)
    container.Size = UDim2.new(1, 0, 0, 40)
    container.BackgroundTransparency = 1
    container.Name = featureName

    local btn = Instance.new("TextButton", container)
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = ROW_COLOR
    btn.BackgroundTransparency = 0.1
    btn.Text = ""
    Renderer.Corner(btn, 6)
    Renderer.Stroke(btn, BORDER_COLOR, 1, 0.5)
    FeatureButtons[featureName] = btn

    local nameT = Instance.new("TextLabel", btn)
    nameT.Size = UDim2.new(0.5, 0, 1, 0)
    nameT.Position = UDim2.new(0, 10, 0, 0)
    nameT.BackgroundTransparency = 1
    nameT.Text = featureName
    nameT.TextColor3 = Color3.fromRGB(220, 220, 230)
    nameT.Font = Enum.Font.GothamBold
    nameT.TextSize = 13
    nameT.TextXAlignment = Enum.TextXAlignment.Left

    local bindBox = Instance.new("TextButton", btn)
    bindBox.Size = UDim2.new(0, 20, 0, 20)
    bindBox.Position = UDim2.new(1, -85, 0.5, -10)
    bindBox.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    bindBox.Text = ""
    bindBox.Visible = false
    Renderer.Corner(bindBox, 4)
    Renderer.Stroke(bindBox, Color3.fromRGB(80, 80, 90), 1, 0)

    local bindText = Instance.new("TextLabel", bindBox)
    bindText.Size = UDim2.new(1, 0, 1, 0)
    bindText.BackgroundTransparency = 1
    bindText.Text = ""
    bindText.TextColor3 = Color3.fromRGB(255, 255, 255)
    bindText.Font = Enum.Font.GothamBold
    bindText.TextSize = 11

    local status = Instance.new("TextLabel", btn)
    status.Size = UDim2.new(0.3, 0, 1, 0)
    status.Position = UDim2.new(0.7, -10, 0, 0)
    status.BackgroundTransparency = 1
    status.Text = "Off"
    status.TextColor3 = Color3.fromRGB(120, 120, 130)
    status.Font = Enum.Font.GothamBold
    status.TextSize = 13
    status.TextXAlignment = Enum.TextXAlignment.Right

    local settingsFrame = Instance.new("Frame", container)
    settingsFrame.Size = UDim2.new(1, 0, 0, 0)
    settingsFrame.Position = UDim2.new(0, 0, 0, 42)
    settingsFrame.BackgroundTransparency = 1
    settingsFrame.ClipsDescendants = true
    settingsFrame.Visible = false

    local innerFrame = Instance.new("Frame", settingsFrame)
    innerFrame.Size = UDim2.new(1, -10, 0, 0)
    innerFrame.Position = UDim2.new(0, 5, 0, 0)
    innerFrame.BackgroundColor3 = MAIN_COLOR
    innerFrame.BackgroundTransparency = 0.3
    Renderer.Corner(innerFrame, 6)
    
    local innerLayout = Instance.new("UIListLayout", innerFrame)
    innerLayout.Padding = UDim.new(0, 6)
    innerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    innerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local pad = Instance.new("UIPadding", innerFrame)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)

    local isSettingsOpen = false

    btn.MouseButton1Click:Connect(function()
        if featureName == "Unload" then Menu.Unload() return end
        local module = featureName == "Aimbot" and Aimbot or (featureName == "ESP" and ESP or (featureName == "TriggerBot" and TriggerBot or (featureName == "Arrows" and Arrows or nil)))
        if module then
            module.Enabled = not module.Enabled
            status.Text = module.Enabled and "On" or "Off"
            status.TextColor3 = module.Enabled and ACCENT_COLOR or Color3.fromRGB(120, 120, 130)
            Helpers.PlayToggleSound(module.Enabled)
            Helpers.ShowNotification(featureName, module.Enabled)
        end
    end)

    btn.MouseButton2Click:Connect(function()
        if ActiveExpandedFeature == featureName then
            isSettingsOpen = false
            ActiveExpandedFeature = nil
            TweenService:Create(settingsFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, 0)}):Play()
            TweenService:Create(container, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, 40)}):Play()
            task.delay(0.25, function() if not isSettingsOpen then settingsFrame.Visible = false end end)
        else
            if ActiveExpandedFeature then
                local prev = fc:FindFirstChild(ActiveExpandedFeature)
                if prev then
                    local pFrame = prev:FindFirstChildWhichIsA("Frame")
                    if pFrame then
                        pFrame.Visible = false
                        TweenService:Create(pFrame, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 0)}):Play()
                        TweenService:Create(prev, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 40)}):Play()
                    end
                end
            end
            
            ActiveExpandedFeature = featureName
            isSettingsOpen = true
            settingsFrame.Visible = true
            
            innerFrame:ClearAllChildren()
            local layout = Instance.new("UIListLayout", innerFrame)
            layout.Padding = UDim.new(0, 6)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            
            local itemHeight = 0
            
            if featureName == "Aimbot" then
                CreateCheckbox(innerFrame, "Wall Check", Aimbot.WallCheck, function(v) Aimbot.WallCheck = v end)
                CreateSlider(innerFrame, "FOV", 50, 800, Aimbot.FOV, function(v) Aimbot.FOV = v end)
                CreateSlider(innerFrame, "Distance", 100, 2000, Aimbot.MaxDistance, function(v) Aimbot.MaxDistance = v end)
                itemHeight = 26 + 35 + 35 + 12
            elseif featureName == "TriggerBot" then
                CreateCheckbox(innerFrame, "Стрелять только если видно", TriggerBot.WallCheck, function(v) TriggerBot.WallCheck = v end)
                CreateSlider(innerFrame, "Задержка (мс)", 100, 2000, TriggerBot.Delay, function(v) TriggerBot.Delay = v end)
                itemHeight = 26 + 35 + 12
            elseif featureName == "ESP" then
                CreateCheckbox(innerFrame, "Box", ESP.ShowBox, function(v) ESP.ShowBox = v end)
                CreateCheckbox(innerFrame, "Health Bar", ESP.ShowHealth, function(v) ESP.ShowHealth = v end)
                CreateCheckbox(innerFrame, "Skeleton", ESP.ShowSkeleton, function(v) ESP.ShowSkeleton = v end)
                CreateCheckbox(innerFrame, "Chams", ESP.ShowChams, function(v) ESP.ShowChams = v end)
                CreateCheckbox(innerFrame, "Glow", ESP.ShowGlow, function(v) ESP.ShowGlow = v end)
                CreateSlider(innerFrame, "Max Distance", 100, 2000, ESP.MaxDistance, function(v) ESP.MaxDistance = v end)
                itemHeight = (26 * 5) + 35 + 36
            elseif featureName == "Arrows" then
                CreateSlider(innerFrame, "Radius", 40, 300, Arrows.Radius, function(v) Arrows.Radius = v end)
                CreateSlider(innerFrame, "Size", 8, 64, Arrows.Size, function(v) Arrows.Size = v end)
                CreateSlider(innerFrame, "Max Dist", 100, 5000, Arrows.MaxDist, function(v) Arrows.MaxDist = v end)
                CreateSlider(innerFrame, "Anim Speed", 1, 8, Arrows.AnimSpeed, function(v) Arrows.AnimSpeed = v end)
                itemHeight = (35 * 4) + 24
            end

            local targetHeight = itemHeight + 12
            TweenService:Create(settingsFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, targetHeight)}):Play()
            TweenService:Create(container, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 40 + targetHeight)}):Play()
        end
    end)
end

local function BuildColumn(columnData, index)
    local colFrame = Instance.new("Frame", MainFrame)
    colFrame.Size = UDim2.new(0, 280, 0, 580)
    colFrame.Position = UDim2.new(0, 15 + (index - 1) * 300, 0, 10)
    colFrame.BackgroundColor3 = BACKGROUND_COLOR
    colFrame.BackgroundTransparency = 0.1
    colFrame.Visible = false
    Renderer.Corner(colFrame, 10)
    Renderer.Stroke(colFrame, BORDER_COLOR, 1, 0.3)

    local title = Instance.new("TextLabel", colFrame)
    title.Size = UDim2.new(1, -20, 0, 35)
    title.Position = UDim2.new(0, 10, 0, 5)
    title.BackgroundTransparency = 1
    title.Text = columnData.Name
    title.TextColor3 = ACCENT_COLOR
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left

    local scroll = Instance.new("ScrollingFrame", colFrame)
    scroll.Size = UDim2.new(1, -10, 1, -50)
    scroll.Position = UDim2.new(0, 5, 0, 40)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = ACCENT_COLOR
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    for _, feat in ipairs(columnData.Features) do
        BuildFeature(scroll, feat)
    end

    ColumnFrames[columnData.Name] = colFrame
end

for i, col in ipairs(Columns) do BuildColumn(col, i) end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not IsMenuOpen then return end
    if input.UserInputType == Enum.UserInputType.MouseButton3 then
        local mouse = UserInputService:GetMouseLocation()
        for featureName, btn in pairs(FeatureButtons) do
            if mouse.X >= btn.AbsolutePosition.X and mouse.X <= btn.AbsolutePosition.X + btn.AbsoluteSize.X and
               mouse.Y >= btn.AbsolutePosition.Y and mouse.Y <= btn.AbsolutePosition.Y + btn.AbsoluteSize.Y then
                
                local bindBox = btn:FindFirstChildWhichIsA("TextButton")
                local bindText = bindBox and bindBox:FindFirstChildWhichIsA("TextLabel")
                
                if bindBox and bindText then
                    bindBox.Visible = not bindBox.Visible
                    if bindBox.Visible then
                        bindBox.Text = "?"
                        bindText.Text = ""
                        local conn
                        conn = UserInputService.InputBegan:Connect(function(keyInput, keyProcessed)
                            if keyProcessed then return end
                            if keyInput.UserInputType == Enum.UserInputType.Keyboard then
                                bindText.Text = keyInput.KeyCode.Name:sub(1,1)
                                bindBox.Text = ""
                                BindListeners[featureName] = keyInput.KeyCode
                                conn:Disconnect()
                            end
                        end)
                    end
                end
                break
            end
        end
    end
end)

local function SetMenu(open)
    IsMenuOpen = open
    Helpers.PlayToggleSound(open)
    if open then
        MainFrame.Visible = true
        Renderer.SetBlur(20)
        for _, colFrame in pairs(ColumnFrames) do
            colFrame.Visible = true
            colFrame.Position = UDim2.new(colFrame.Position.X.Scale, colFrame.Position.X.Offset, 0, -20)
            TweenService:Create(colFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(colFrame.Position.X.Scale, colFrame.Position.X.Offset, 0, 10), BackgroundTransparency = 0.1
            }):Play()
        end
    else
        Renderer.SetBlur(0)
        for _, colFrame in pairs(ColumnFrames) do
            TweenService:Create(colFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(colFrame.Position.X.Scale, colFrame.Position.X.Offset, 0, -20), BackgroundTransparency = 1
            }):Play()
            task.delay(0.25, function() if not IsMenuOpen then colFrame.Visible = false end end)
        end
        task.delay(0.3, function() if not IsMenuOpen then MainFrame.Visible = false end end)
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Unloaded then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard or gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.RightControl then
        SetMenu(not IsMenuOpen)
    end
    
    for featName, keyCode in pairs(BindListeners) do
        if input.KeyCode == keyCode then
            local module = featName == "Aimbot" and Aimbot or (featName == "ESP" and ESP or (featName == "TriggerBot" and TriggerBot or (featName == "Arrows" and Arrows or nil)))
            if module then
                module.Enabled = not module.Enabled
                Helpers.ShowNotification(featName .. " (Bind)", module.Enabled)
            end
        end
    end
end)

function Menu.Unload()
    if Unloaded then return end
    Unloaded = true
    Renderer.SetBlur(0)
    Helpers.ShowNotification("DexisDLC выгружен", false)
    task.delay(0.4, function() ScreenGui:Destroy() end)
end

return Menu
