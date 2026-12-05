local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Renderer = {}

-- Блюр
local blur = Instance.new("BlurEffect")
blur.Name = "DexisDLC_Blur"
blur.Size = 0
blur.Parent = Lighting

function Renderer.SetBlur(size)
    TweenService:Create(blur, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {Size = size}):Play()
end

function Renderer.Corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end

function Renderer.Stroke(parent, color, thick, transp)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(0, 180, 255)
    s.Thickness = thick or 1
    s.Transparency = transp or 0.3
    s.Parent = parent
    return s
end

function Renderer.Gradient(parent, c1, c2)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}
    g.Parent = parent
    return g
end

return Renderer