local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local ESP = { Enabled = true, MaxDistance = 1000, Boxes = {} }

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Team then return false end
    return player.Team.Name == "PACT" or player.Team.Name == "Zombies"
end

local function removeESP(player)
    if ESP.Boxes[player] then
        ESP.Boxes[player].box:Remove()
        ESP.Boxes[player].name:Remove()
        ESP.Boxes[player] = nil
    end
end

local function createESP(player)
    if player == LocalPlayer or ESP.Boxes[player] then return end
    local box = Drawing.new("Square")
    box.Color = Color3.fromRGB(255, 60, 60)
    box.Thickness = 1
    box.Filled = false
    box.Visible = false

    local name = Drawing.new("Text")
    name.Color = Color3.fromRGB(255, 255, 255)
    name.Size = 14
    name.Center = true
    name.Outline = true
    name.Visible = false

    ESP.Boxes[player] = { box = box, name = name }
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)
for _, player in ipairs(Players:GetPlayers()) do createESP(player) end

RunService.RenderStepped:Connect(function()
    if not ESP.Enabled then
        for _, drawings in pairs(ESP.Boxes) do
            if drawings.box.Visible then
                drawings.box.Visible = false
                drawings.name.Visible = false
            end
        end
        return
    end
    
    for player, drawings in pairs(ESP.Boxes) do
        if not isEnemy(player) or not player.Character then
            if drawings.box.Visible then
                drawings.box.Visible = false
                drawings.name.Visible = false
            end
            continue
        end
        
        local char = player.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        
        if hum and hum.Health > 0 and hrp and head then
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
            if dist <= ESP.MaxDistance then
                -- Оптимизация: сначала проверяем позицию, потом рисуем
                local rootPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local height = math.abs(rootPos.Y - headPos.Y) * 1.5
                    local width = height / 2
                    drawings.box.Size = Vector2.new(width, height)
                    drawings.box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                    drawings.box.Visible = true
                    
                    drawings.name.Text = player.Name .. " [" .. math.floor(dist) .. "m]"
                    drawings.name.Position = Vector2.new(rootPos.X, headPos.Y - 16)
                    drawings.name.Visible = true
                else
                    drawings.box.Visible = false
                    drawings.name.Visible = false
                end
            else
                drawings.box.Visible = false
                drawings.name.Visible = false
            end
        else
            drawings.box.Visible = false
            drawings.name.Visible = false
        end
    end
end)

return ESP
