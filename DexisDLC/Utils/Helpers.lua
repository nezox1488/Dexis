local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local Renderer = loadstring(game:HttpGet("https://raw.githubusercontent.com/nezox1488/Dexis/main/DexisDLC/Render/Renderer.lua"))()

local Helpers = {}
local ACCENT_COLOR = Color3.fromRGB(0, 200, 255)

local SOUNDS = { ToggleOn = "rbxassetid://7249904928", ToggleOff = "rbxassetid://7249903719" }
local SoundSystem = { Enabled = true, LastPlayTime = 0, SoundCooldown = 0.15 }

local activeNotifications = {}

function Helpers.PlayToggleSound(isOn)
    if not SoundSystem.Enabled then return end
    local t = tick()
    if t - SoundSystem.LastPlayTime < SoundSystem.SoundCooldown then return end
    pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = isOn and SOUNDS.ToggleOn or SOUNDS.ToggleOff
        sound.Volume = 0.5
        sound.Parent = SoundService
        sound:Play()
        SoundSystem.LastPlayTime = t
        Debris:AddItem(sound, 2)
    end)
end

function Helpers.ShowNotification(message, isEnabled)
    local gui = Instance.new("ScreenGui")
    gui.Name = "DexisDLC_Notif"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000
    gui.IgnoreGuiInset = true
    gui.Parent = CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 40)
    -- ИСПОЛЬЗУЕМ ANCHORPOINT, ЧТОБЫ НЕ УЛЕТАЛО ЗА ЭКРАН
    frame.AnchorPoint = Vector2.new(1, 1)
    frame.Position = UDim2.new(1, 20, 1, -20) -- Стартуем за правым краем
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Renderer.Corner(frame, 8)
    Renderer.Stroke(frame, ACCENT_COLOR, 1, 0.4)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -40, 1, -10)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = message
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local icon = Instance.new("Frame")
    icon.Size = UDim2.new(0, 8, 0, 8)
    icon.Position = UDim2.new(1, -15, 0.5, -4)
    icon.BackgroundColor3 = isEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 60, 60)
    icon.BorderSizePixel = 0
    icon.Parent = frame
    Renderer.Corner(icon, 8)

    table.insert(activeNotifications, frame)

    local function updatePositions()
        for i, f in ipairs(activeNotifications) do
            if f and f.Parent then
                -- Сдвигаем вверх на 45 пикселей для каждого следующего
                local targetY = 1, -20 - ((i - 1) * 45)
                TweenService:Create(f, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.new(1, -20, targetY)
                }):Play()
            end
        end
    end

    -- Вылетаем
    TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = UDim2.new(1, -20, 1, -20)}):Play()
    
    updatePositions()

    task.delay(2.5, function()
        if frame and frame.Parent then
            TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                Position = UDim2.new(1, 20, 1, -20), BackgroundTransparency = 1
            }):Play()
            
            task.delay(0.3, function() 
                gui:Destroy() 
                for i, f in ipairs(activeNotifications) do
                    if f == frame then
                        table.remove(activeNotifications, i)
                        break
                    end
                end
                updatePositions()
            end)
        end
    end)
end

function Helpers.Notify(title, text, isEnabled)
    Helpers.ShowNotification(title .. " | " .. text, isEnabled)
end

return Helpers
