local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local ESP = { 
    Enabled = true, 
    MaxDistance = 1000, 
    Boxes = {},
    ShowBox = true,
    ShowHealth = true,
    ShowSkeleton = false,
    ShowChams = false,
    ShowGlow = false
}

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Team then return false end
    return player.Team.Name == "PACT" or player.Team.Name == "Zombies"
end

local function removeESP(player)
    if ESP.Boxes[player] then
        local data = ESP.Boxes[player]
        if data.Box then data.Box:Remove() end
        if data.Name then data.Name:Remove() end
        if data.HealthBar then data.HealthBar:Remove() end
        if data.HealthBarBg then data.HealthBarBg:Remove() end
        if data.Glow then data.Glow:Destroy() end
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

    local healthBar = Drawing.new("Square")
    healthBar.Color = Color3.fromRGB(0, 255, 0)
    healthBar.Thickness = 1
    healthBar.Filled = true
    healthBar.Visible = false

    local healthBarBg = Drawing.new("Square")
    healthBarBg.Color = Color3.fromRGB(0, 0, 0)
    healthBarBg.Thickness = 1
    healthBarBg.Filled = true
    healthBarBg.Visible = false

    ESP.Boxes[player] = { 
        Box = box, 
        Name = name, 
        HealthBar = healthBar,
        HealthBarBg = healthBarBg,
        Glow = nil
    }
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)
for _, player in ipairs(Players:GetPlayers()) do createESP(player) end

RunService.RenderStepped:Connect(function()
    if not ESP.Enabled then
        for _, drawings in pairs(ESP.Boxes) do
            if drawings.Box then drawings.Box.Visible = false end
            if drawings.Name then drawings.Name.Visible = false end
            if drawings.HealthBar then drawings.HealthBar.Visible = false end
            if drawings.HealthBarBg then drawings.HealthBarBg.Visible = false end
            if drawings.Glow then drawings.Glow.Enabled = false end
        end
        return
    end
    
    for player, drawings in pairs(ESP.Boxes) do
        if not isEnemy(player) or not player.Character then
            if drawings.Box then drawings.Box.Visible = false end
            if drawings.Name then drawings.Name.Visible = false end
            if drawings.HealthBar then drawings.HealthBar.Visible = false end
            if drawings.HealthBarBg then drawings.HealthBarBg.Visible = false end
            if drawings.Glow then drawings.Glow.Enabled = false end
            continue
        end
        
        local char = player.Character
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        
        if hum and hum.Health > 0 and hrp and head then
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
            if dist <= ESP.MaxDistance then
                local rootPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                
                if onScreen then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local height = math.abs(rootPos.Y - headPos.Y) * 1.5
                    local width = height / 2
                    
                    if ESP.ShowBox then
                        drawings.Box.Size = Vector2.new(width, height)
                        drawings.Box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                        drawings.Box.Visible = true
                    else
                        drawings.Box.Visible = false
                    end
                    
                    if ESP.ShowHealth then
                        local hpPct = hum.Health / hum.MaxHealth
                        drawings.HealthBarBg.Size = Vector2.new(3, height)
                        drawings.HealthBarBg.Position = Vector2.new(rootPos.X - width / 2 - 6, headPos.Y)
                        drawings.HealthBarBg.Visible = true
                        
                        drawings.HealthBar.Size = Vector2.new(3, height * hpPct)
                        drawings.HealthBar.Position = Vector2.new(rootPos.X - width / 2 - 6, headPos.Y + (height * (1 - hpPct)))
                        drawings.HealthBar.Visible = true
                    else
                        drawings.HealthBar.Visible = false
                        drawings.HealthBarBg.Visible = false
                    end

                    drawings.Name.Text = player.Name .. " [" .. math.floor(dist) .. "m]"
                    drawings.Name.Position = Vector2.new(rootPos.X, headPos.Y - 16)
                    drawings.Name.Visible = true
                    
                    if ESP.ShowGlow then
                        if not drawings.Glow then
                            drawings.Glow = Instance.new("Highlight")
                            drawings.Glow.Adornee = char
                            drawings.Glow.FillColor = Color3.fromRGB(255, 0, 0)
                            drawings.Glow.FillTransparency = 0.5
                            drawings.Glow.OutlineColor = Color3.fromRGB(255, 0, 0)
                            drawings.Glow.Parent = char
                        end
                        drawings.Glow.Enabled = true
                    else
                        if drawings.Glow then drawings.Glow.Enabled = false end
                    end
                else
                    drawings.Box.Visible = false
                    drawings.Name.Visible = false
                    drawings.HealthBar.Visible = false
                    drawings.HealthBarBg.Visible = false
                    if drawings.Glow then drawings.Glow.Enabled = false end
                end
            else
                drawings.Box.Visible = false
                drawings.Name.Visible = false
                drawings.HealthBar.Visible = false
                drawings.HealthBarBg.Visible = false
                if drawings.Glow then drawings.Glow.Enabled = false end
            end
        else
            drawings.Box.Visible = false
            drawings.Name.Visible = false
            drawings.HealthBar.Visible = false
            drawings.HealthBarBg.Visible = false
            if drawings.Glow then drawings.Glow.Enabled = false end
        end
    end
end)

return ESP
