
--==================================================
-- KOYUN HUB | AUTO AIM
-- Roblox Studio - LocalScript
-- NPCs dentro de workspace.NPCs
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local PlayerGui = Player:WaitForChild("PlayerGui")

local Enabled = false
local FOV = 150
local Smoothness = 0.15

local NPCFolder = workspace:WaitForChild("NPCs")

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "KoyunAim"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(240, 145)
Main.Position = UDim2.new(0.5, -120, 0.7, 0)
Main.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 38)
Title.BackgroundColor3 = Color3.fromRGB(25, 90, 160)
Title.Text = "KOYUN | AUTO AIM"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.Parent = Main

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.new(1, -20, 0, 38)
Toggle.Position = UDim2.fromOffset(10, 48)
Toggle.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
Toggle.Text = "AUTO AIM: OFF"
Toggle.TextColor3 = Color3.new(1, 1, 1)
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 13
Toggle.Parent = Main

Instance.new("UICorner", Toggle).CornerRadius = UDim.new(0, 8)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -20, 0, 35)
Info.Position = UDim2.fromOffset(10, 95)
Info.BackgroundTransparency = 1
Info.Text = "FOV: 150 | NPC TARGETS"
Info.TextColor3 = Color3.fromRGB(160, 200, 255)
Info.Font = Enum.Font.Gotham
Info.TextSize = 11
Info.Parent = Main

-- Toggle
Toggle.MouseButton1Click:Connect(function()
    Enabled = not Enabled

    Toggle.Text = Enabled and "AUTO AIM: ON" or "AUTO AIM: OFF"

    Toggle.BackgroundColor3 = Enabled
        and Color3.fromRGB(20, 120, 190)
        or Color3.fromRGB(50, 55, 70)
end)

-- Encontrar NPC mais próximo do centro da tela
local function GetTarget()
    local BestTarget = nil
    local BestDistance = FOV
    local Viewport = Camera.ViewportSize
    local Center = Vector2.new(Viewport.X / 2, Viewport.Y / 2)

    for _, NPC in ipairs(NPCFolder:GetChildren()) do
        if NPC:IsA("Model") then
            local Humanoid = NPC:FindFirstChildOfClass("Humanoid")
            local Head = NPC:FindFirstChild("Head")

            if Humanoid and Head and Humanoid.Health > 0 then
                local Position, Visible =
                    Camera:WorldToViewportPoint(Head.Position)

                if Visible and Position.Z > 0 then
                    local ScreenPosition =
                        Vector2.new(Position.X, Position.Y)

                    local Distance = (ScreenPosition - Center).Magnitude

                    if Distance < BestDistance then
                        BestDistance = Distance
                        BestTarget = Head
                    end
                end
            end
        end
    end

    return BestTarget
end

-- Atualização da mira
local Connection

Connection = RunService.RenderStepped:Connect(function()
    if not Enabled then return end

    local Target = GetTarget()

    if Target and Target.Parent then
        local Goal = CFrame.lookAt(
            Camera.CFrame.Position,
            Target.Position
        )

        Camera.CFrame = Camera.CFrame:Lerp(
            Goal,
            Smoothness
        )
    end
end)

-- Limpeza
Gui.Destroying:Connect(function()
    Enabled = false

    if Connection then
        Connection:Disconnect()
    end
end)

print("KOYUN AUTO AIM carregado!")
