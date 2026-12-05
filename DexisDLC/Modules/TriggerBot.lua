local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")

local TriggerBot = {
    Enabled = false,
    Delay = 700, -- мс
    WallCheck = true
}

local lastShot = 0
local isShooting = false

local function isEnemy(player)
    if player == LocalPlayer then return false end
    if not player.Team then return false end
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
    if not TriggerBot.Enabled or isShooting then return end
    
    -- Проверяем задержку в самом начале
    if tick() - lastShot < (TriggerBot.Delay / 1000) then return end

    local mouse = UserInputService:GetMouseLocation()
    local ray = Camera:ViewportPointToRay(mouse.X, mouse.Y)
    
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    
    -- Один Raycast за кадр
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, rayParams)
    
    if result and result.Instance then
        local hitPlayer = Players:GetPlayerFromCharacter(result.Instance.Parent)
        if hitPlayer and isEnemy(hitPlayer) then
            local head = hitPlayer.Character and hitPlayer.Character:FindFirstChild("Head")
            
            if TriggerBot.WallCheck and head then
                if not isVisible(head) then return end
            end
            
            -- Обновляем время выстрела и ставим флаг
            lastShot = tick()
            isShooting = true
            
            -- Стреляем через task.spawn, чтобы не вешать RenderStepped
            task.spawn(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendMouseButtonEvent(mouse.X, mouse.Y, 0, true, game, 1)
                task.wait(0.05)
                vim:SendMouseButtonEvent(mouse.X, mouse.Y, 0, false, game, 1)
                isShooting = false
            end)
        end
    end
end)

return TriggerBot
