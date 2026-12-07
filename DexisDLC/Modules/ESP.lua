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
    ShowGlow = false
}

local function isEnemy(player)
    if player == LocalPlayer or not player.Team then return false end
    return player.Team.Name == "PACT" or player.Team.Name == "Zombies"
end

local function removeESP(player)
    if ESP.Boxes[player] then
        local d = ESP.Boxes[player]
        if d.Box then d.Box:Remove() end
        if d.Name then d.Name:Remove() end
        if d.HealthBar then d.HealthBar:Remove() end
        if d.HealthBarBg then d.HealthBarBg:Remove() end
        if d.Glow then d.Glow:Destroy() end
        -- Удаляем линии скелета
        if d.SkeletonLines then
            for _, line in pairs(d.SkeletonLines) do line:Remove() end
        end
        ESP.Boxes[player] = nil
    end
end

local function createESP(player)
    if player == LocalPlayer or ESP.Boxes[player] then return end
    
    -- Создаем линии для скелета (8 линий)
    local skeletonLines = {}
    for i = 1, 8 do
        local line = Drawing.new("Line")
        line.Color = Color3.fromRGB(255, 255, 255)
        line.Thickness = 1
        line.Visible = false
        table.insert(skeletonLines, line)
    end

    ESP.Boxes[player] = { 
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        HealthBar = Drawing.new("Square"),
        HealthBarBg = Drawing.new("Square"),
        SkeletonLines = skeletonLines,
        Glow = nil
    }
    
    local d = ESP.Boxes[player]
    d.Box.Color = Color3.fromRGB(255, 50, 50)
    d.Box.Thickness = 1
    d.Box.Filled = false
    d.Box.Visible = false

    d.Name.Color = Color3.fromRGB(255, 255, 255)
    d.Name.Size = 14
    d.Name.Center = true
    d.Name.Outline = true
    d.Name.Visible = false

    d.HealthBar.Color = Color3.fromRGB(0, 255, 0)
    d.HealthBar.Filled = true
    d.HealthBar.Visible = false

    d.HealthBarBg.Color = Color3.fromRGB(0, 0, 0)
    d.HealthBarBg.Filled = true
    d.HealthBarBg.Visible = false
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)
for _, p in ipairs(Players:GetPlayers()) do createESP(p) end

RunService.RenderStepped:Connect(function()
    for player, d in pairs(ESP.Boxes) do
        -- Если модуль выключен или это не враг — скрываем ВСЁ
        if not ESP.Enabled or not isEnemy(player) or not player.Character then
            d.Box.Visible = false
            d.Name.Visible = false
            d.HealthBar.Visible = false
            d.HealthBarBg.Visible = false
            for _, line in pairs(d.SkeletonLines) do line.Visible = false end
            if d.Glow then d.Glow.Enabled = false end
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
                        d.Box.Size = Vector2.new(width, height)
                        d.Box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                        d.Box.Visible = true
                    else
                        d.Box.Visible = false
                    end
                    
                    if ESP.ShowHealth then
                        local hp = hum.Health / hum.MaxHealth
                        d.HealthBarBg.Size = Vector2.new(3, height)
                        d.HealthBarBg.Position = Vector2.new(rootPos.X - width / 2 - 6, headPos.Y)
                        d.HealthBarBg.Visible = true
                        
                        d.HealthBar.Size = Vector2.new(3, height * hp)
                        d.HealthBar.Position = Vector2.new(rootPos.X - width / 2 - 6, headPos.Y + (height * (1 - hp)))
                        d.HealthBar.Visible = true
                    else
                        d.HealthBar.Visible = false
                        d.HealthBarBg.Visible = false
                    end

                    d.Name.Text = player.Name .. " [" .. math.floor(dist) .. "m]"
                    d.Name.Position = Vector2.new(rootPos.X, headPos.Y - 16)
                    d.Name.Visible = true

                    -- СКЕЛЕТ
                    if ESP.ShowSkeleton then
                        local function getScreenPos(partName)
                            local part = char:FindFirstChild(partName)
                            if part then
                                local pos, onScr = Camera:WorldToViewportPoint(part.Position)
                                if onScr then return Vector2.new(pos.X, pos.Y) end
                            end
                            return nil
                        end

                        local hPos = getScreenPos("Head")
                        local tPos = getScreenPos("Torso") or getScreenPos("UpperTorso")
                        local llPos = getScreenPos("Left Leg") or getScreenPos("LeftUpperLeg")
                        local rlPos = getScreenPos("Right Leg") or getScreenPos("RightUpperLeg")
                        local laPos = getScreenPos("Left Arm") or getScreenPos("LeftUpperArm")
                        local raPos = getScreenPos("Right Arm") or getScreenPos("RightUpperArm")

                        local lines = d.SkeletonLines
                        -- Сбрасываем видимость
                        for _, l in pairs(lines) do l.Visible = false end

                        if hPos and tPos then
                            lines[1].From = hPos; lines[1].To = tPos; lines[1].Visible = true -- Голова к торсу
                            if llPos and rlPos then
                                lines[2].From = tPos; lines[2].To = llPos; lines[2].Visible = true -- Торс к левой ноге
                                lines[3].From = tPos; lines[3].To = rlPos; lines[3].Visible = true -- Торс к правой ноге
                                lines[4].From = llPos; lines[4].To = rlPos; lines[4].Visible = true -- Ноги между собой
                            end
                            if laPos and raPos then
                                lines[5].From = tPos; lines[5].To = laPos; lines[5].Visible = true -- Торс к левой руке
                                lines[6].From = tPos; lines[6].To = raPos; lines[6].Visible = true -- Торс к правой руке
                                lines[7].From = laPos; lines[7].To = raPos; lines[7].Visible = true -- Руки между собой
                            end
                        end
                    else
                        for _, line in pairs(d.SkeletonLines) do line.Visible = false end
                    end
                    
                    if ESP.ShowGlow then
                        if not d.Glow then
                            d.Glow = Instance.new("Highlight")
                            d.Glow.Adornee = char
                            d.Glow.FillColor = Color3.fromRGB(255, 0, 0)
                            d.Glow.FillTransparency = 0.5
                            d.Glow.OutlineColor = Color3.fromRGB(255, 0, 0)
                            d.Glow.Parent = char
                        end
                        d.Glow.Enabled = true
                    else
                        if d.Glow then d.Glow.Enabled = false end
                    end
                else
                    -- Если не на экране, скрываем всё
                    d.Box.Visible = false
                    d.Name.Visible = false
                    d.HealthBar.Visible = false
                    d.HealthBarBg.Visible = false
                    for _, line in pairs(d.SkeletonLines) do line.Visible = false end
                    if d.Glow then d.Glow.Enabled = false end
                end
            else
                -- Если слишком далеко, скрываем всё
                d.Box.Visible = false
                d.Name.Visible = false
                d.HealthBar.Visible = false
                d.HealthBarBg.Visible = false
                for _, line in pairs(d.SkeletonLines) do line.Visible = false end
                if d.Glow then d.Glow.Enabled = false end
            end
        end
    end
end)

return ESP
