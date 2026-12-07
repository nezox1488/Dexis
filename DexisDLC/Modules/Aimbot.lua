local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Aimbot = {
    Enabled = false,
    FOV = 250,
    MaxDistance = 800,
    WallCheck = false,
    Smoothness = 0.5 -- 0.1 = резко, 0.9 = плавно
}

local function isEnemy(player)
    if player == LocalPlayer or not player.Team then return false end
    return player.Team.Name == "PACT" or player.Team.Name == "Zombies"
end

local function isVisible(targetPart)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    local result = workspace:Raycast(Camera.CFrame.Position, targetPart.Position - Camera.CFrame.Position, rayParams)
    if result then return result.Instance:IsDescendantOf(targetPart.Parent) end
    return true
end

RunService.RenderStepped:Connect(function()
    if not Aimbot.Enabled then return end
    local closest, shortest = nil, Aimbot.FOV
    
    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            
            if head and hrp and hum and hum.Health > 0 then
                local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
                if dist <= Aimbot.MaxDistance then
                    if Aimbot.WallCheck and not isVisible(head) then continue end
                    
                    local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                        local distToCenter = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        
                        if distToCenter < shortest then
                            shortest = distToCenter
                            closest = head
                        end
                    end
                end
            end
        end
    end
    
    if closest then
        local targetCFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
        if Aimbot.Smoothness >= 1 then
            Camera.CFrame = targetCFrame
        else
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 1 - Aimbot.Smoothness)
        end
    end
end)

return Aimbot
