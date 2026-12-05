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

local function create(player)
    if ESP.Boxes[player] then return end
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

RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if isEnemy(player) then
            create(player)
            local drawings = ESP.Boxes[player]
            if not drawings then continue end
            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if ESP.Enabled and char and hum and hum.Health > 0 then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local head = char:FindFirstChild("Head")
                if hrp and head then
                    local rootPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    if onScreen then
                        local height = math.abs(rootPos.Y - headPos.Y) * 1.5
                        local width = height / 2
                        drawings.box.Size = Vector2.new(width, height)
                        drawings.box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                        drawings.box.Visible = true
                        drawings.name.Text = player.Name
                        drawings.name.Position = Vector2.new(rootPos.X, headPos.Y - 16)
                        drawings.name.Visible = true
                    else
                        drawings.box.Visible = false
                        drawings.name.Visible = false
                    end
                end
            else
                drawings.box.Visible = false
                drawings.name.Visible = false
            end
        end
    end
end)

return ESP
