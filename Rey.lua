--[[ 
    REYHUB - RED EDITION (FINAL)
    - Tecla "V": Abrir/Cerrar menú.
    - FLING: Control de potencia para empujar enemigos.
    - SPEED, NOCLIP, JUMP & TP.
]]

local Player = game.Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Limpieza de versiones previas
if CoreGui:FindFirstChild("ReySkyHub") then CoreGui.ReySkyHub:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ReySkyHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- PANEL PRINCIPAL (Ajustado para los botones restantes)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 400)
MainFrame.Position = UDim2.new(0.5, -110, 0.4, -100)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 35)
Header.BackgroundColor3 = Color3.fromRGB(200, 0, 0) -- ROJO REYHUB
Header.Parent = MainFrame
Instance.new("UICorner", Header)

local NameLabel = Instance.new("TextLabel")
NameLabel.Size = UDim2.new(1, 0, 1, 0)
NameLabel.Text = "REYHUB [V]"
NameLabel.Font = Enum.Font.GothamBold
NameLabel.TextColor3 = Color3.new(1, 1, 1)
NameLabel.TextSize = 18
NameLabel.BackgroundTransparency = 1
NameLabel.Parent = Header

-- CREADOR DE BOTONES
local function CrearBtn(txt, pos, color, size)
    local btn = Instance.new("TextButton")
    btn.Size = size or UDim2.new(0, 95, 0, 50)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.Text = txt
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 13
    btn.Parent = MainFrame
    Instance.new("UICorner", btn)
    return btn
end

-- Variables de Estado
local FlingEnabled = false
local FlingPower = 500
local InfiniteJumpEnabled = false
local NoclipEnabled = false

-- SECCIÓN: WALK SPEED
local MenosWalk = CrearBtn("- WALK SPD", UDim2.new(0, 10, 0, 45), Color3.fromRGB(100, 0, 0))
local MasWalk = CrearBtn("+ WALK SPD", UDim2.new(0, 115, 0, 45), Color3.fromRGB(200, 0, 0))

-- SECCIÓN: FLING (Empujar Enemigos)
local FlingLess = CrearBtn("<", UDim2.new(0, 10, 0, 105), Color3.fromRGB(40, 0, 0), UDim2.new(0, 35, 0, 50))
local FlingBtn = CrearBtn("FLING: OFF\n(PWR: 500)", UDim2.new(0, 50, 0, 105), Color3.fromRGB(80, 0, 0), UDim2.new(0, 120, 0, 50))
local FlingMore = CrearBtn(">", UDim2.new(0, 175, 0, 105), Color3.fromRGB(40, 0, 0), UDim2.new(0, 35, 0, 50))

-- SECCIÓN: OTROS
local JumpBtn = CrearBtn("INFINITE JUMP: OFF", UDim2.new(0, 10, 0, 165), Color3.fromRGB(30, 30, 30), UDim2.new(0, 200, 0, 50))
local NoclipBtn = CrearBtn("NOCLIP: OFF", UDim2.new(0, 10, 0, 225), Color3.fromRGB(30, 30, 30), UDim2.new(0, 200, 0, 50))
local TPBtn = CrearBtn("SET TP POINT", UDim2.new(0, 10, 0, 285), Color3.fromRGB(150, 0, 0), UDim2.new(0, 200, 0, 80))

-- LÓGICA FLING AURA
RunService.Stepped:Connect(function()
    if FlingEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
        local MyRoot = Player.Character.HumanoidRootPart
        for _, v in pairs(game.Players:GetPlayers()) do
            if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local TargetRoot = v.Character.HumanoidRootPart
                if (MyRoot.Position - TargetRoot.Position).Magnitude < 10 then
                    TargetRoot.Velocity = Vector3.new(FlingPower, FlingPower, FlingPower)
                    TargetRoot.RotVelocity = Vector3.new(FlingPower * 10, FlingPower * 10, FlingPower * 10)
                    for _, part in pairs(v.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end
        end
    end
end)

FlingBtn.MouseButton1Click:Connect(function()
    FlingEnabled = not FlingEnabled
    FlingBtn.Text = FlingEnabled and "FLING: ON\n(PWR: "..FlingPower..")" or "FLING: OFF\n(PWR: "..FlingPower..")"
    FlingBtn.BackgroundColor3 = FlingEnabled and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(80, 0, 0)
end)

FlingMore.MouseButton1Click:Connect(function()
    FlingPower = FlingPower + 500
    FlingBtn.Text = FlingEnabled and "FLING: ON\n(PWR: "..FlingPower..")" or "FLING: OFF\n(PWR: "..FlingPower..")"
end)

FlingLess.MouseButton1Click:Connect(function()
    FlingPower = math.max(FlingPower - 500, 0)
    FlingBtn.Text = FlingEnabled and "FLING: ON\n(PWR: "..FlingPower..")" or "FLING: OFF\n(PWR: "..FlingPower..")"
end)

-- VELOCIDAD WALK
MasWalk.MouseButton1Click:Connect(function()
    local h = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = h.WalkSpeed + 10 end
end)

MenosWalk.MouseButton1Click:Connect(function()
    local h = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = math.max(h.WalkSpeed - 10, 0) end
end)

-- NOCLIP
NoclipBtn.MouseButton1Click:Connect(function()
    NoclipEnabled = not NoclipEnabled
    NoclipBtn.Text = NoclipEnabled and "NOCLIP: ON" or "NOCLIP: OFF"
    NoclipBtn.BackgroundColor3 = NoclipEnabled and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(30, 30, 30)
end)

RunService.Stepped:Connect(function()
    if NoclipEnabled and Player.Character then
        for _, part in pairs(Player.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- INFINITE JUMP
JumpBtn.MouseButton1Click:Connect(function()
    InfiniteJumpEnabled = not InfiniteJumpEnabled
    JumpBtn.Text = InfiniteJumpEnabled and "INFINITE JUMP: ON" or "INFINITE JUMP: OFF"
    JumpBtn.BackgroundColor3 = InfiniteJumpEnabled and Color3.fromRGB(200, 0, 0) or Color3.fromRGB(30, 30, 30)
end)

UserInputService.JumpRequest:Connect(function()
    if InfiniteJumpEnabled then
        local h = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState("Jumping") end
    end
end)

-- TELEPORT
local SavedPos = nil
TPBtn.MouseButton1Click:Connect(function()
    local Root = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
    if Root then
        if not SavedPos then
            SavedPos = Root.CFrame
            TPBtn.Text = "TELEPORT TO POINT"
            TPBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        else
            Root.CFrame = SavedPos
        end
    end
end)

-- ABRIR/CERRAR
UserInputService.InputBegan:Connect(function(input, gp) 
    if not gp and input.KeyCode == Enum.KeyCode.V then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

MainFrame.Visible = true
