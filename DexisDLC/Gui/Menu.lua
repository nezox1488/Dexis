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

-- Цветовая палитра как на скриншоте (темный фон, красный акцент)
local ACCENT_COLOR = Color3.fromRGB(200, 40, 40) -- Темно-красный
local ACCENT_LIGHT = Color3.fromRGB(230, 60, 60)
local BACKGROUND_COLOR = Color3.fromRGB(20, 20, 22) -- Очень темный
local SIDEBAR_COLOR = Color3.fromRGB(30, 30, 33)
local ROW_COLOR = Color3.fromRGB(40, 40, 45)
local TEXT_COLOR = Color3.fromRGB(200, 200, 200)
local BORDER_COLOR = Color3.fromRGB(60, 60, 65)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DexisDLC"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 850, 0, 550)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = BACKGROUND_COLOR
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui
Renderer.Corner(MainFrame, 8)
Renderer.Stroke(MainFrame, BORDER_COLOR, 1, 0)

-- Левая панель (Sidebar)
local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 200, 1, 0)
Sidebar.BackgroundColor3 = SIDEBAR_COLOR
Sidebar.BorderSizePixel = 0
Renderer.Corner(Sidebar, 8)

local SidebarTitle = Instance.new("TextLabel", Sidebar)
SidebarTitle.Size = UDim2.new(1, -20, 0, 50)
SidebarTitle.Position = UDim2.new(0, 10, 0, 10)
SidebarTitle.BackgroundTransparency = 1
SidebarTitle.Text = "DexisDLC"
SidebarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SidebarTitle.Font = Enum.Font.GothamBold
SidebarTitle.TextSize = 20
SidebarTitle.TextXAlignment = Enum.TextXAlignment.Left
SidebarTitle.Parent = Sidebar

-- Функция создания кнопок в Sidebar
local ActiveCategory = "Combat"
local CategoryButtons = {}
local CategoryContents = {}

local Categories = {
    { Name = "Combat", Features = {"Aimbot", "TriggerBot"} },
    { Name = "Visuals", Features = {"ESP", "Arrows"} },
    { Name = "Misc", Features = {"Unload"} }
}

-- Правая часть (Контент)
local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, -200, 1, 0)
ContentFrame.Position = UDim2.new(0, 200, 0, 0)
ContentFrame.BackgroundTransparency = 1

-- Верхняя панель вкладок
local TopBar = Instance.new("Frame", ContentFrame)
TopBar.Size = UDim2.new(1, -20, 0, 40)
TopBar.Position = UDim2.new(0, 10, 0, 10)
TopBar.BackgroundTransparency = 1

-- Функция создания чекбокса в стиле Dota
local function CreateCheckbox(parent, label, currentValue, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 36)
    frame.BackgroundColor3 = ROW_COLOR
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0
    Renderer.Corner(frame, 4)

    local indicator = Instance.new("Frame", frame)
    indicator.Size = UDim2.new(0, 4, 1, 0)
    indicator.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(60, 60, 60)
    indicator.BorderSizePixel = 0
    Renderer.Corner(indicator, 4)
    indicator.Parent = frame

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -50, 1, 0)
    text.Position = UDim2.new(0, 15, 0, 0)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = currentValue and Color3.fromRGB(255, 255, 255) or TEXT_COLOR
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left

    local check = Instance.new("TextLabel", frame)
    check.Size = UDim2.new(0, 20, 0, 20)
    check.Position = UDim2.new(1, -30, 0.5, -10)
    check.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(50, 50, 55)
    check.Text = currentValue and "✓" or ""
    check.TextColor3 = Color3.fromRGB(255, 255, 255)
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    Renderer.Corner(check, 4)

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        currentValue = not currentValue
        indicator.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(60, 60, 60)
        text.TextColor3 = currentValue and Color3.fromRGB(255, 255, 255) or TEXT_COLOR
        check.BackgroundColor3 = currentValue and ACCENT_COLOR or Color3.fromRGB(50, 50, 55)
        check.Text = currentValue and "✓" or ""
        callback(currentValue)
    end)
end

-- Функция создания слайдера в стиле Dota
local function CreateSlider(parent, label, min, max, current, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 50)
    frame.BackgroundColor3 = ROW_COLOR
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0
    Renderer.Corner(frame, 4)

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, -20, 0, 20)
    text.Position = UDim2.new(0, 10, 0, 5)
    text.BackgroundTransparency = 1
    text.Text = label
    text.TextColor3 = TEXT_COLOR
    text.Font = Enum.Font.Gotham
    text.TextSize = 13
    text.TextXAlignment = Enum.TextXAlignment.Left

    local valueText = Instance.new("TextLabel", frame)
    valueText.Size = UDim2.new(0, 50, 0, 20)
    valueText.Position = UDim2.new(1, -60, 0, 5)
    valueText.BackgroundTransparency = 1
    valueText.Text = tostring(current)
    valueText.TextColor3 = ACCENT_LIGHT
    valueText.Font = Enum.Font.GothamBold
    valueText.TextSize = 13
    valueText.TextXAlignment = Enum.TextXAlignment.Right

    local track = Instance.new("Frame", frame)
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 30)
    track.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Renderer.Corner(track, 3)

    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((current - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT_COLOR
    Renderer.Corner(fill, 3)

    local thumb = Instance.new("Frame", track)
    thumb.Size = UDim2.new(0, 14, 0, 14)
    thumb.Position = UDim2.new((current - min) / (max - min), -7, 0.5, -7)
    thumb.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
    Renderer.Corner(thumb, 7)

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
            valueText.Text = tostring(val)
            callback(val)
        end
    end)
end

-- Функция построения контента категории
local function BuildCategoryContent(categoryName)
    if CategoryContents[categoryName] then
        CategoryContents[categoryName].Visible = true
        return
    end
    
    local scroll = Instance.new("ScrollingFrame", ContentFrame)
    scroll.Size = UDim2.new(1, -20, 1, -60)
    scroll.Position = UDim2.new(0, 10, 0, 50)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = ACCENT_COLOR
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    CategoryContents[categoryName] = scroll

    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    -- Пример заполнения для Combat
    if categoryName == "Combat" then
        local title = Instance.new("TextLabel", scroll)
        title.Size = UDim2.new(1, -20, 0, 30)
        title.BackgroundTransparency = 1
        title.Text = "Combat Settings"
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 16
        title.TextXAlignment = Enum.TextXAlignment.Left

        -- Aimbot
        local aimbotHeader = Instance.new("TextLabel", scroll)
        aimbotHeader.Size = UDim2.new(1, -20, 0, 25)
        aimbotHeader.BackgroundTransparency = 1
        aimbotHeader.Text = "Aimbot"
        aimbotHeader.TextColor3 = ACCENT_LIGHT
        aimbotHeader.Font = Enum.Font.GothamBold
        aimbotHeader.TextSize = 14
        aimbotHeader.TextXAlignment = Enum.TextXAlignment.Left

        CreateCheckbox(scroll, "Wall Check", Aimbot.WallCheck, function(v) Aimbot.WallCheck = v end)
        CreateSlider(scroll, "FOV", 50, 800, Aimbot.FOV, function(v) Aimbot.FOV = v end)
        CreateSlider(scroll, "Distance", 100, 2000, Aimbot.MaxDistance, function(v) Aimbot.MaxDistance = v end)

        -- TriggerBot
        local triggerHeader = Instance.new("TextLabel", scroll)
        triggerHeader.Size = UDim2.new(1, -20, 0, 25)
        triggerHeader.BackgroundTransparency = 1
        triggerHeader.Text = "TriggerBot"
        triggerHeader.TextColor3 = ACCENT_LIGHT
        triggerHeader.Font = Enum.Font.GothamBold
        triggerHeader.TextSize = 14
        triggerHeader.TextXAlignment = Enum.TextXAlignment.Left

        CreateCheckbox(scroll, "Wall Check", TriggerBot.WallCheck, function(v) TriggerBot.WallCheck = v end)
        CreateSlider(scroll, "Delay (ms)", 100, 2000, TriggerBot.Delay, function(v) TriggerBot.Delay = v end)
    
    elseif categoryName == "Visuals" then
        -- ESP
        local espHeader = Instance.new("TextLabel", scroll)
        espHeader.Size = UDim2.new(1, -20, 0, 25)
        espHeader.BackgroundTransparency = 1
        espHeader.Text = "ESP Settings"
        espHeader.TextColor3 = ACCENT_LIGHT
        espHeader.Font = Enum.Font.GothamBold
        espHeader.TextSize = 14
        espHeader.TextXAlignment = Enum.TextXAlignment.Left

        CreateCheckbox(scroll, "Show Box", ESP.ShowBox, function(v) ESP.ShowBox = v end)
        CreateCheckbox(scroll, "Health Bar", ESP.ShowHealth, function(v) ESP.ShowHealth = v end)
        CreateCheckbox(scroll, "Glow", ESP.ShowGlow, function(v) ESP.ShowGlow = v end)
        CreateSlider(scroll, "Max Distance", 100, 2000, ESP.MaxDistance, function(v) ESP.MaxDistance = v end)

        -- Arrows
        local arrowsHeader = Instance.new("TextLabel", scroll)
        arrowsHeader.Size = UDim2.new(1, -20, 0, 25)
        arrowsHeader.BackgroundTransparency = 1
        arrowsHeader.Text = "Arrows"
        arrowsHeader.TextColor3 = ACCENT_LIGHT
        arrowsHeader.Font = Enum.Font.GothamBold
        arrowsHeader.TextSize = 14
        arrowsHeader.TextXAlignment = Enum.TextXAlignment.Left

        CreateSlider(scroll, "Radius", 40, 300, Arrows.Radius, function(v) Arrows.Radius = v end)
        CreateSlider(scroll, "Size", 8, 64, Arrows.Size, function(v) Arrows.Size = v end)
    end
end

-- Инициализация вкладок
for _, cat in ipairs(Categories) do
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -20, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, 60 + (#CategoryButtons * 45))
    btn.BackgroundTransparency = 1
    btn.Text = cat.Name
    btn.TextColor3 = TEXT_COLOR
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Иконка (можно заменить на картинку)
    local icon = Instance.new("TextLabel", btn)
    icon.Size = UDim2.new(0, 20, 0, 20)
    icon.Position = UDim2.new(0, 0, 0.5, -10)
    icon.BackgroundColor3 = Color3.fromRGB(100, 100, 100) -- Заглушка
    icon.Text = ""
    Renderer.Corner(icon, 4)

    local labelPad = Instance.new("UIPadding", btn)
    labelPad.PaddingLeft = UDim.new(0, 30)

    btn.MouseButton1Click:Connect(function()
        -- Сброс активной кнопки
        for _, b in pairs(CategoryButtons) do
            b.TextColor3 = TEXT_COLOR
            b.BackgroundTransparency = 1
        end
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        
        -- Скрываем все контенты
        for _, content in pairs(CategoryContents) do
            content.Visible = false
        end
        
        -- Показываем выбранный
        BuildCategoryContent(cat.Name)
    end)
    
    table.insert(CategoryButtons, btn)
end

-- Открытие/Закрытие меню
local function SetMenu(open)
    IsMenuOpen = open
    Helpers.PlayToggleSound(open)
    if open then
        MainFrame.Visible = true
        Renderer.SetBlur(15)
        -- Можно добавить анимацию открытия
    else
        Renderer.SetBlur(0)
        MainFrame.Visible = false
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Unloaded then return end
    if input.UserInputType == Enum.UserInputType.Keyboard and not gameProcessed then
        if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.Insert then
            SetMenu(not IsMenuOpen)
        end
    end
end)

-- Инициализация первого контента при запуске
BuildCategoryContent("Combat")
CategoryButtons[1].TextColor3 = Color3.fromRGB(255, 255, 255)

function Menu.Unload()
    if Unloaded then return end
    Unloaded = true
    Renderer.SetBlur(0)
    Helpers.ShowNotification("DexisDLC выгружен", false)
    task.delay(0.4, function() ScreenGui:Destroy() end)
end

return Menu
