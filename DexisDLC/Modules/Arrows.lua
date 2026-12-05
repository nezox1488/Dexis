local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

local Arrows = {
    Enabled = false,
    Radius = 80,
    Size = 24,
    MaxDist = 2000,
    Mode = 1,
    Color = Color3.fromRGB(255, 255, 255),
    AnimSpeed = 3.2,
}

local ARROW_TEXTURES = {
    [1] = "rbxassetid://107466177907852",
    [2] = "rbxassetid://73377822137093",
}

local arrowList = {}
local arrowProg = {}
local arrowLastPos = {}

local arrowGui = Instance.new("ScreenGui")
arrowGui.Name = "DexisArrows"
arrowGui.ResetOnSpawn = false
arrowGui.IgnoreGuiInset = true
arrowGui.DisplayOrder = 400
arrowGui.Parent = CoreGui

local function arrowRoot(p)
    local c = p.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function arrowAlive(p)
    local c = p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function easeOutCubic(t)
    return 1 - (1 - t) ^ 3
end

Players.PlayerRemoving:Connect(function(plr)
    if arrowList[plr] then arrowList[plr]:Destroy() end
    arrowList[plr] = nil
    arrowProg[plr] = nil
    arrowLastPos[plr] = nil
end)

RunService.RenderStepped:Connect(function(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local myRoot = arrowRoot(LocalPlayer)

    local wantShow = {}
    if Arrows.Enabled and myRoot then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local r = arrowRoot(plr)
                if r and arrowAlive(plr) then
                    local dist = (r.Position - myRoot.Position).Magnitude
                    if dist <= Arrows.MaxDist then
                        wantShow[plr] = true
                    end
                end
            end
        end
    end

    for plr in pairs(wantShow) do
        if not arrowList[plr] then
            local arrow = Instance.new("ImageLabel")
            arrow.Name = "Arrow_" .. plr.Name
            arrow.AnchorPoint = Vector2.new(0.5, 0.5)
            arrow.BackgroundTransparency = 1
            arrow.BorderSizePixel = 0
            arrow.Image = ARROW_TEXTURES[Arrows.Mode] or ARROW_TEXTURES[1]
            arrow.ImageColor3 = Color3.new(1, 1, 1)
            arrow.ImageTransparency = 1
            arrow.Size = UDim2.fromOffset(0, 0)
            arrow.Visible = false
            local g = Instance.new("UIGradient")
            g.Name = "ShimmerGradient"
            g.Parent = arrow
            arrow.Parent = arrowGui
            arrowList[plr] = arrow
            arrowProg[plr] = 0
        end
    end

    local toRemove = {}
    for plr, arrow in pairs(arrowList) do
        local target = wantShow[plr] and 1 or 0
        local cur = arrowProg[plr] or 0

        if cur ~= target then
            local step = dt * Arrows.AnimSpeed
            if target > cur then cur = math.min(cur + step, 1) else cur = math.max(cur - step, 0) end
            arrowProg[plr] = cur
        end

        local r = arrowRoot(plr)
        local localPos
        if r then
            localPos = cam.CFrame:PointToObjectSpace(r.Position)
            arrowLastPos[plr] = localPos
        else
            localPos = arrowLastPos[plr]
        end

        local tex = ARROW_TEXTURES[Arrows.Mode] or ARROW_TEXTURES[1]
        if arrow.Image ~= tex then arrow.Image = tex end

        if cur <= 0.001 and not r then
            arrow.Visible = false
            table.insert(toRemove, plr)
        elseif not localPos then
            arrow.Visible = false
            if cur <= 0.001 then table.insert(toRemove, plr) end
        else
            local eased
            if target == 1 then eased = easeOutCubic(cur) else eased = cur end
            eased = math.max(eased, 0)

            local angle = math.deg(math.atan2(localPos.X, -localPos.Z))
            local rad = math.rad(angle)
            local radLen = Arrows.Radius * eased
            local offX = math.sin(rad) * radLen
            local offY = -math.cos(rad) * radLen

            local curSize = Arrows.Size * eased
            arrow.Size = UDim2.fromOffset(curSize, curSize)
            arrow.Position = UDim2.fromOffset(cx + offX, cy + offY)
            arrow.Rotation = angle
            arrow.ImageTransparency = 1 - cur
            arrow.Visible = cur > 0.001

            local g = arrow:FindFirstChild("ShimmerGradient")
            if g then
                local t = tick()
                local h, s, v = Color3.toHSV(Arrows.Color)
                local w1 = (math.sin(t * 3.2) + 1) / 2
                local w2 = (math.cos(t * 2.1) + 1) / 2
                local w3 = (math.sin(t * 4.5 + 1.5) + 1) / 2
                local dark = Color3.fromHSV(h, s, math.clamp(v * (0.35 + w1 * 0.3), 0, 1))
                local mid = Color3.fromHSV(h, math.clamp(s * (0.8 + w2 * 0.2), 0, 1), math.clamp(v * (0.65 + w2 * 0.35), 0, 1))
                local light = Color3.fromHSV(h, math.max(0, s * 0.65), math.clamp(v * (1.1 + w3 * 0.4), 0, 1))
                g.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, dark),
                    ColorSequenceKeypoint.new(0.5, mid),
                    ColorSequenceKeypoint.new(1, light),
                })
                g.Offset = Vector2.new(math.sin(t * 2.5) * 0.2, math.cos(t * 1.8) * 0.2)
                g.Rotation = (t * 50) % 360
            end
        end
    end

    for _, plr in ipairs(toRemove) do
        if arrowList[plr] then arrowList[plr]:Destroy() end
        arrowList[plr] = nil
        arrowProg[plr] = nil
        arrowLastPos[plr] = nil
    end
end)

return Arrows
