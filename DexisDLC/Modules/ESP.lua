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

-- Полная очистка Drawing и Highlight
local function removeESP(player)
    if ESP.Boxes[player] then
        local d = ESP.Boxes[player]
        if d.Box then d.Box:Remove() end
        if d.Name then d.Name:Remove() end
        if d.HealthBar then d.HealthBar:Remove() end
        if d.HealthBarBg then d.HealthBarBg:Remove() end
        if d.Glow then d.Glow:Destroy() end
        if d.SkeletonLines then
            for _, line in pairs(d.SkeletonLines) do line:Remove() end
        end
        ESP.Boxes[player] = nil
    end
end

local function createESP(player)
    if player == LocalPlayer or ESP.Boxes[player] then return end
    
    local skeletonLines = {}
    for i = 1, 5 do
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
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        
        -- Если модуль выключен, игрок мертв или не враг — ПОЛНОСТЬЮ скрываем
        if not ESP.Enabled or not isEnemy(player) or not char or not hum or hum.Health <= 0 then
            if d.Box.Visible then
                d.Box.Visible = false
                d.Name.Visible = false
                d.HealthBar.Visible = false
                d.HealthBarBg.Visible = false
                for _, line in pairs(d.SkeletonLines) do line.Visible = false end
                if d.Glow then d.Glow.Enabled = false end
            end
            continue
        end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        
        if hrp and head then
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
            if dist <= ESP.MaxDistance then
                local rootPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                
                if onScreen then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local height = math.abs(rootPos.Y - headPos.Y) * 1.5
                    local width = height / 2
                    
                    -- Отрисовка бокса
                    if ESP.ShowBox then
                        d.Box.Size = Vector2.new(width, height)
                        d.Box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                        d.Box.Visible = true
                    else
                        d.Box.Visible = false
                    end
                    
                    -- Отрисовка хп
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

                    -- Ник и дистанция
                    d.Name.Text = player.Name .. " [" .. math.floor(dist) .. "m]"
                    d.Name.Position = Vector2.new(rootPos.X, headPos.Y - 16)
                    d.Name.Visible = true

                    -- Скелет
                    if ESP.ShowSkeleton then
                        local function getScreenPos(partName)
                            local part = char:FindFirstChild(partName)
                            if part then
                                local pos, onScr = Camera:WorldToViewportPoint(part.Position)
                                if onScr then return Vector2.new(pos.X, pos.Y) end
                            end
                            return nil
                        end
                        local hPos, tPos = getScreenPos("Head"), getScreenPos("Torso") or getScreenPos("UpperTorso")
                        local llPos, rlPos = getScreenPos("Left Leg") or getScreenPos("LeftUpperLeg"), getScreenPos("Right Leg") or getScreenPos("RightUpperLeg")
                        local laPos, raPos = getScreenPos("Left Arm") or getScreenPos("LeftUpperArm"), getScreenPos("Right Arm") or getScreenPos("RightUpperArm")

                        for _, l in pairs(d.SkeletonLines) do l.Visible = false end
                        if hPos and tPos then
                            d.SkeletonLines[1].From, d.SkeletonLines[1].To, d.SkeletonLines[1].Visible = hPos, tPos, true
                            if llPos and rlPos then
                                d.SkeletonLines[2].From, d.SkeletonLines[2].To, d.SkeletonLines[2].Visible = tPos, llPos, true
                                d.SkeletonLines[3].From, d.SkeletonLines[3].To, d.SkeletonLines[3].Visible = tPos, rlPos, true
                            end
                            if laPos and raPos then
                                d.SkeletonLines[4].From, d.SkeletonLines[4].To, d.SkeletonLines[4].Visible = tPos, laPos, true
                                d.SkeletonLines[5].From, d.SkeletonLines[5].To, d.SkeletonLines[5].Visible = tPos, raPos, true
                            end
                        end
                    else
                        for _, line in pairs(d.SkeletonLines) do line.Visible = false end
                    end
                    
                    -- Глоу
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
                -- Если далеко, скрываем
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
