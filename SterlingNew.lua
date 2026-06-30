-- SterlingNew - Aimbot + ESP + FOV
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local aimbotEnabled = false
local espEnabled = false
local aimPart = "Head"
local aimSmoothness = 0.15
local fovRadius = 300

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 2
fovCircle.NumSides = 64
fovCircle.Radius = fovRadius
fovCircle.Filled = false
fovCircle.Transparency = 0.7
fovCircle.Color = Color3.fromRGB(0, 255, 100)
fovCircle.Visible = false

local ESPObjects = {}

-- GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 260, 0, 200)
Frame.Position = UDim2.new(0.5, -130, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Title.Text = "SterlingNew"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextScaled = true
Title.Parent = Frame

local AimbotBtn = Instance.new("TextButton")
AimbotBtn.Size = UDim2.new(0.9, 0, 0, 35)
AimbotBtn.Position = UDim2.new(0.05, 0, 0.28, 0)
AimbotBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
AimbotBtn.Text = "Aimbot: OFF"
AimbotBtn.TextColor3 = Color3.new(1, 0.3, 0.3)
AimbotBtn.TextScaled = true
AimbotBtn.Parent = Frame

local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0.9, 0, 0, 35)
ESPBtn.Position = UDim2.new(0.05, 0, 0.5, 0)
ESPBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ESPBtn.Text = "ESP: OFF"
ESPBtn.TextColor3 = Color3.new(1, 0.3, 0.3)
ESPBtn.TextScaled = true
ESPBtn.Parent = Frame

-- Funções ESP
local function createESP(player)
    if player == LocalPlayer then return end
    local esp = {}
    esp.Box = Drawing.new("Square")
    esp.Box.Thickness = 2
    esp.Box.Filled = false
    esp.Box.Color = Color3.fromRGB(255, 0, 0)
    
    esp.Name = Drawing.new("Text")
    esp.Name.Size = 16
    esp.Name.Center = true
    esp.Name.Outline = true
    esp.Name.Color = Color3.new(1, 1, 1)
    
    esp.Health = Drawing.new("Text")
    esp.Health.Size = 14
    esp.Health.Center = true
    esp.Health.Outline = true
    
    esp.Distance = Drawing.new("Text")
    esp.Distance.Size = 14
    esp.Distance.Center = true
    esp.Distance.Outline = true
    esp.Distance.Color = Color3.fromRGB(255, 255, 100)
    
    ESPObjects[player] = esp
end

local function updateESP()
    for player, esp in pairs(ESPObjects) do
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local root = player.Character.HumanoidRootPart
            local head = player.Character:FindFirstChild("Head")
            local hum = player.Character:FindFirstChild("Humanoid")
            
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if onScreen then
                local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
                local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
                local h = bottom.Y - top.Y
                local w = h / 2
                
                esp.Box.Visible = true
                esp.Box.Size = Vector2.new(w, h)
                esp.Box.Position = Vector2.new(pos.X - w/2, top.Y)
                
                esp.Name.Visible = true
                esp.Name.Text = player.Name
                esp.Name.Position = Vector2.new(pos.X, top.Y - 20)
                
                if hum then
                    local hp = math.floor(hum.Health)
                    esp.Health.Visible = true
                    esp.Health.Text = hp .. " HP"
                    esp.Health.Position = Vector2.new(pos.X, top.Y + h + 5)
                    esp.Health.Color = Color3.fromHSV(hp/100 * 0.3, 1, 1)
                end
                
                local dist = math.floor((LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude) or 0)
                esp.Distance.Visible = true
                esp.Distance.Text = dist .. " studs"
                esp.Distance.Position = Vector2.new(pos.X, top.Y + h + 22)
            else
                for _, v in pairs(esp) do v.Visible = false end
            end
        end
    end
end

local function getClosest()
    local closest, dist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr \~= LocalPlayer and plr.Character and plr.Character:FindFirstChild(aimPart) then
            local pos = plr.Character[aimPart].Position
            local vpos, onScreen = Camera:WorldToViewportPoint(pos)
            if onScreen then
                local d = (Vector2.new(vpos.X, vpos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if d < fovRadius and d < dist then
                    dist = d
                    closest = plr
                end
            end
        end
    end
    return closest
end

-- Loops
RunService.RenderStepped:Connect(function()
    fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    fovCircle.Visible = aimbotEnabled
    
    if aimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = getClosest()
        if target and target.Character and target.Character:FindFirstChild(aimPart) then
            local tpos = Camera:WorldToViewportPoint(target.Character[aimPart].Position)
            local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
            mousemoverel((tpos.X - center.X) * aimSmoothness, (tpos.Y - center.Y) * aimSmoothness)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if espEnabled then updateESP() end
end)

-- Toggles
AimbotBtn.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    AimbotBtn.Text = "Aimbot: " .. (aimbotEnabled and "ON" or "OFF")
    AimbotBtn.TextColor3 = aimbotEnabled and Color3.new(0,1,0) or Color3.new(1,0.3,0.3)
end)

ESPBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPBtn.Text = "ESP: " .. (espEnabled and "ON" or "OFF")
    ESPBtn.TextColor3 = espEnabled and Color3.new(0,1,0) or Color3.new(1,0.3,0.3)
end)

-- Inicialização
for _, plr in ipairs(Players:GetPlayers()) do
    createESP(plr)
end
Players.PlayerAdded:Connect(createESP)

print("SterlingNew carregado com sucesso!")
