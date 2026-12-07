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
local Watermark = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/Watermark.lua"))()
local HotKeys = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Modules/HotKeys.lua"))()

HotKeys.Modules = { Aimbot = Aimbot, TriggerBot = TriggerBot, ESP = ESP, Arrows = Arrows, Watermark = Watermark, HotKeys = HotKeys }

local Menu = {}
local IsMenuOpen = false
local Unloaded = false

local ACCENT = Color3.fromRGB(200, 40, 40)
local ACCENT_LIGHT = Color3.fromRGB(230, 60, 60)
local BG = Color3.fromRGB(20, 20, 22)
local SIDEBAR = Color3.fromRGB(28, 28, 30)
local ROW = Color3.fromRGB(40, 40, 45)
local TEXT = Color3.fromRGB(200, 200, 200)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DexisDLC"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 850, 0, 550)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = BG
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.BackgroundTransparency = 1
MainFrame.Parent = ScreenGui
Renderer.Corner(MainFrame, 8)

-- Анимация открытия
local function AnimateOpen()
    MainFrame.Visible = true
    MainFrame.Size = UDim2.new(0, 0, 0, 0)
    MainFrame.BackgroundTransparency = 1
    TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 850, 0, 550),
        BackgroundTransparency = 0
    }):Play()
end

local function AnimateClose()
    local tween = TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1
    })
    tween:Play()
    tween.Completed:Connect(function()
        MainFrame.Visible = false
    end)
end

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 200, 1, 0)
Sidebar.BackgroundColor3 = SIDEBAR
Sidebar.BorderSizePixel = 0
Renderer.Corner(Sidebar, 8)

local SidebarTitle = Instance.new("TextLabel", Sidebar)
SidebarTitle.Size = UDim2.new(1, -20, 0, 50)
SidebarTitle.Position = UDim2.new(0, 15, 0, 10)
SidebarTitle.BackgroundTransparency = 1
SidebarTitle.Text = "DexisDLC"
SidebarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SidebarTitle.Font = Enum.Font.GothamBold
SidebarTitle.TextSize = 20
SidebarTitle.TextXAlignment = Enum.TextXAlignment.Left
SidebarTitle.Parent = Sidebar

local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, -200, 1, 0)
ContentFrame.Position = UDim2.new(0, 200, 0, 0)
ContentFrame.BackgroundTransparency = 1

local function CreateCheckbox(parent, label, current, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 36)
    frame.BackgroundColor3 = ROW
    Renderer.Corner(frame, 4)

    local ind = Instance.new("Frame", frame)
    ind.Size = UDim2.new(0, 4, 1, 0)
    ind.BackgroundColor3 = current and ACCENT or Color3.fromRGB(60, 60, 60)
    Renderer.Corner(ind, 4)

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -50, 1, 0)
    text.Position = UDim2.new(0, 15, 0, 0)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = current and Color3.fromRGB(255, 255, 255) or TEXT
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left

    local check = Instance.new("TextLabel", frame)
    check.Size = UDim2.new(0, 20, 0, 20)
    check.Position = UDim2.new(1, -30, 0.5, -10)
    check.BackgroundColor3 = current and ACCENT or Color3.fromRGB(50, 50, 55)
    check.Text = current and "✓" or ""
    check.TextColor3 = Color3.fromRGB(255, 255, 255)
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    Renderer.Corner(check, 4)

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        current = not current
        ind.BackgroundColor3 = current and ACCENT or Color3.fromRGB(60, 60, 60)
        text.TextColor3 = current and Color3.fromRGB(255, 255, 255) or TEXT
        check.BackgroundColor3 = current and ACCENT or Color3.fromRGB(50, 50, 55)
        check.Text = current and "✓" or ""
        callback(current)
    end)
end

local function CreateSlider(parent, label, min, max, current, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 50)
    frame.BackgroundColor3 = ROW
    Renderer.Corner(frame, 4)

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -20, 0, 20)
    text.Position = UDim2.new(0, 10, 0, 5)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = TEXT
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left

    local val = Instance.new("TextLabel", frame)
    val.Size = UDim2.new(0, 50, 0, 20)
    val.Position = UDim2.new(1, -60, 0, 5)
    val.BackgroundTransparency = 1
    val.Text = tostring(current)
    val.TextColor3 = ACCENT_LIGHT
    val.Font = Enum.Font.GothamBold
    val.TextSize = 13
    val.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", frame)
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 30)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Renderer.Corner(track, 3)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((current - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT
    Renderer.Corner(fill, 3)

    local thumb = Instance.new("Frame", track)
    thumb.Size = UDim2.new(0, 14, 0, 14)
    thumb.Position = UDim2.new((current - min) / (max - min), -7, 0.5, -7)
    thumb.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
    Renderer.Corner(thumb, 7)

    local dragging = false
    track.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + rel * (max - min))
            fill.Size = UDim2.new(rel, 0, 1, 0)
            thumb.Position = UDim2.new(rel, -7, 0.5, -7)
            val.Text = tostring(v)
            callback(v)
        end
    end)
end

local function CreateBindButton(parent, featureName)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 36)
    frame.BackgroundColor3 = ROW
    Renderer.Corner(frame, 4)

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -60, 1, 0)
    text.Position = UDim2.new(0, 10, 0, 0)
    text.BackgroundTransparency = 1
    text.Text = "Keybind"
    text.TextColor3 = TEXT
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left

    local keyLabel = Instance.new("TextLabel", frame)
    keyLabel.Size = UDim2.new(0, 40, 0, 20)
    keyLabel.Position = UDim2.new(1, -50, 0.5, -10)
    keyLabel.BackgroundColor3 = HotKeys.Bindings[featureName] and ACCENT or Color3.fromRGB(50, 50, 55)
    keyLabel.Text = HotKeys.Bindings[featureName] and HotKeys.Bindings[featureName].Name or "None"
    keyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    keyLabel.Font = Enum.Font.GothamBold
    keyLabel.TextSize = 11
    Renderer.Corner(keyLabel, 4)

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""

    local listening = false
    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        keyLabel.Text = "..."
        keyLabel.BackgroundColor3 = ACCENT
        
        local conn
        conn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    keyLabel.Text = HotKeys.Bindings[featureName] and HotKeys.Bindings[featureName].Name or "None"
                    keyLabel.BackgroundColor3 = HotKeys.Bindings[featureName] and ACCENT or Color3.fromRGB(50, 50, 55)
                    listening = false
                    conn:Disconnect()
                    return
                end
                
                -- Сохраняем ПОЛНОЕ имя клавиши (KeyCode)
                HotKeys.Bindings[featureName] = input.KeyCode
                keyLabel.Text = input.KeyCode.Name
                keyLabel.BackgroundColor3 = ACCENT
                listening = false
                conn:Disconnect()
                HotKeys.Update()
                Helpers.ShowNotification("Bind set: " .. featureName .. " -> " .. input.KeyCode.Name, true)
            end
        end)
    end)
end

local Categories = {
    { Name = "Combat", Modules = {"Aimbot", "TriggerBot"} },
    { Name = "Visuals", Modules = {"ESP", "Arrows", "Watermark", "HotKeys"} },
    { Name = "Misc", Modules = {"Unload"} }
}

local ActiveCategory = nil
local CategoryContents = {}
local SidebarButtons = {}

local function BuildCategory(catName)
    if CategoryContents[catName] then
        for _, c in pairs(CategoryContents) do c.Visible = false end
        CategoryContents[catName].Visible = true
        return
    end

    local scroll = Instance.new("ScrollingFrame", ContentFrame)
    scroll.Size = UDim2.new(1, -20, 1, -20)
    scroll.Position = UDim2.new(0, 10, 0, 10)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = ACCENT
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    CategoryContents[catName] = scroll

    for _, c in pairs(CategoryContents) do
        if c ~= scroll then c.Visible = false end
    end

    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local catData = nil
    for _, c in ipairs(Categories) do if c.Name == catName then catData = c break end end

    for _, modName in ipairs(catData.Modules) do
        local mod = HotKeys.Modules[modName]
        if mod then
            local header = Instance.new("TextLabel", scroll)
            header.Size = UDim2.new(1, -20, 0, 25)
            header.BackgroundTransparency = 1
            header.Text = modName .. " Settings"
            header.TextColor3 = ACCENT_LIGHT
            header.Font = Enum.Font.GothamBold
            header.TextSize = 14
            header.TextXAlignment = Enum.TextXAlignment.Left

            CreateCheckbox(scroll, "Enabled", mod.Enabled, function(v) mod.Enabled = v; HotKeys.Update() end)
            CreateBindButton(scroll, modName)

            if modName == "Aimbot" then
                CreateCheckbox(scroll, "Wall Check", mod.WallCheck, function(v) mod.WallCheck = v end)
                CreateSlider(scroll, "FOV", 50, 800, mod.FOV, function(v) mod.FOV = v end)
                CreateSlider(scroll, "Distance", 100, 2000, mod.MaxDistance, function(v) mod.MaxDistance = v end)
                CreateSlider(scroll, "Smoothness", 10, 100, mod.Smoothness * 100, function(v) mod.Smoothness = v / 100 end)
            elseif modName == "TriggerBot" then
                CreateCheckbox(scroll, "Wall Check", mod.WallCheck, function(v) mod.WallCheck = v end)
                CreateSlider(scroll, "Delay (ms)", 50, 1000, mod.Delay, function(v) mod.Delay = v end)
            elseif modName == "ESP" then
                CreateCheckbox(scroll, "Show Box", mod.ShowBox, function(v) mod.ShowBox = v end)
                CreateCheckbox(scroll, "Health Bar", mod.ShowHealth, function(v) mod.ShowHealth = v end)
                CreateCheckbox(scroll, "Skeleton", mod.ShowSkeleton, function(v) mod.ShowSkeleton = v end)
                CreateCheckbox(scroll, "Glow", mod.ShowGlow, function(v) mod.ShowGlow = v end)
                CreateSlider(scroll, "Max Distance", 100, 2000, mod.MaxDistance, function(v) mod.MaxDistance = v end)
            elseif modName == "Arrows" then
                CreateSlider(scroll, "Radius", 40, 300, mod.Radius, function(v) mod.Radius = v end)
                CreateSlider(scroll, "Size", 8, 64, mod.Size, function(v) mod.Size = v end)
                CreateSlider(scroll, "Max Dist", 100, 5000, mod.MaxDist, function(v) mod.MaxDist = v end)
                CreateSlider(scroll, "Anim Speed", 1, 8, mod.AnimSpeed, function(v) mod.AnimSpeed = v end)
            elseif modName == "Watermark" then
                CreateCheckbox(scroll, "Show FPS", mod.ShowFPS, function(v) mod.ShowFPS = v end)
                CreateCheckbox(scroll, "Show Ping", mod.ShowPing, function(v) mod.ShowPing = v end)
            end
        elseif modName == "Unload" then
            local btn = Instance.new("TextButton", scroll)
            btn.Size = UDim2.new(1, -20, 0, 40)
            btn.BackgroundColor3 = ACCENT
            btn.Text = "Unload DexisDLC"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 14
            Renderer.Corner(btn, 4)
            btn.MouseButton1Click:Connect(function() Menu.Unload() end)
        end
    end
end

for i, cat in ipairs(Categories) do
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, 60 + (i - 1) * 45)
    btn.BackgroundTransparency = 1
    btn.Text = cat.Name
    btn.TextColor3 = TEXT
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 10)
    
    btn.MouseButton1Click:Connect(function()
        for _, b in pairs(SidebarButtons) do b.TextColor3 = TEXT; b.BackgroundTransparency = 1 end
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0.8
        BuildCategory(cat.Name)
    end)
    table.insert(SidebarButtons, btn)
end

BuildCategory("Combat")
SidebarButtons[1].TextColor3 = Color3.fromRGB(255, 255, 255)
SidebarButtons[1].BackgroundTransparency = 0.8

local function SetMenu(open)
    IsMenuOpen = open
    Helpers.PlayToggleSound(open)
    if open then
        AnimateOpen()
        Renderer.SetBlur(15)
    else
        AnimateClose()
        Renderer.SetBlur(0)
    end
end

-- Обработка нажатия клавиш (сравнение по Enum.KeyCode)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Unloaded then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard or gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.Insert then
        SetMenu(not IsMenuOpen)
    end
    
    -- Проверка биндов
    for featureName, boundKey in pairs(HotKeys.Bindings) do
        if input.KeyCode == boundKey then
            local mod = HotKeys.Modules[featureName]
            if mod then
                mod.Enabled = not mod.Enabled
                Helpers.ShowNotification(featureName .. ": " .. (mod.Enabled and "ON" or "OFF"), mod.Enabled)
                HotKeys.Update()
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
