local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Aimbot = {
    Enabled = false,
    FOV = 250,
    WallCheck = false,
    MaxDistance = 800
}

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Team then return false end
    return player.Team.Name == "PACT" or player.Team.Name == "Zombies"
end

local function isVisible(targetPart)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    local result = workspace:Raycast(origin, direction, rayParams)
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
                local distance = (hrp.Position - Camera.CFrame.Position).Magnitude
                if distance <= Aimbot.MaxDistance then
                    if Aimbot.WallCheck and not isVisible(head) then continue end
                    local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < shortest then
                            shortest = dist
                            closest = head
                        end
                    end
                end
            end
        end
    end
    if closest then Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position) end
end)

return Aimbot
