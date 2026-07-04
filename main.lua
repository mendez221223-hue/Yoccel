local ScreenGui = Instance.new("ScreenGui")
local MainPanel = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local ScrollFrame = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")

ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

MainPanel.Name = "PanelZombie"
MainPanel.Parent = ScreenGui
MainPanel.BackgroundColor3 = Color3.fromRGB(30, 10, 10)
MainPanel.Position = UDim2.new(0.05, 0, 0.2, 0)
MainPanel.Size = UDim2.new(0, 220, 0, 360)
MainPanel.Active = true
MainPanel.Draggable = true 

Title.Name = "Titulo"
Title.Parent = MainPanel
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(50, 15, 15)
Title.Text = "ZOMBIE MODS v2.0"
Title.TextColor3 = Color3.fromRGB(255, 200, 200)
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold

ScrollFrame.Parent = MainPanel
ScrollFrame.Position = UDim2.new(0, 0, 0, 40)
ScrollFrame.Size = UDim2.new(1, 0, 1, -40)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 520)
ScrollFrame.ScrollBarThickness = 6

UIListLayout.Parent = ScrollFrame
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

local Jugador = game.Players.LocalPlayer
local Volando = false
local KillAuraZombies = false
local AutoRecogerSuministros = false

local function CrearBotón(texto, orden, funcion)
    local Boton = Instance.new("TextButton")
    Boton.Parent = ScrollFrame
    Boton.Size = UDim2.new(0.9, 0, 0, 35)
    Boton.BackgroundColor3 = Color3.fromRGB(45, 25, 25)
    Boton.Text = texto
    Boton.TextColor3 = Color3.fromRGB(255, 230, 230)
    Boton.Font = Enum.Font.SourceSans
    Boton.TextSize = 14
    Boton.LayoutOrder = orden
    
    Boton.MouseButton1Click:Connect(funcion)
    return Boton
end

CrearBotón("Correr Súper Rápido", 1, function()
    local Char = Jugador.Character or Jugador.CharacterAdded:Wait()
    if Char:FindFirstChildOfClass("Humanoid") then
        Char:FindFirstChildOfClass("Humanoid").WalkSpeed = 45
    end
end)

CrearBotón("Velocidad Normal", 2, function()
    local Char = Jugador.Character
    if Char and Char:FindFirstChildOfClass("Humanoid") then
        Char:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
    end
end)

local UserInputService = game:GetService("UserInputService")
UserInputService.JumpRequest:Connect(function()
    local Char = Jugador.Character
    if Char and Char:FindFirstChildOfClass("Humanoid") then
        Char:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)
CrearBotón("Salto Infinito: [ACTIVO]", 3, function() end)

CrearBotón("Alternar Vuelo (Techos)", 4, function()
    Volando = not Volando
    local Char = Jugador.Character
    local Root = Char and Char:FindFirstChild("HumanoidRootPart")
    if not Root then return end
    
    if Volando then
        local BV = Instance.new("BodyVelocity")
        BV.Name = "FuerzaVuelo"
        BV.Velocity = Vector3.new(0, 0, 0)
        BV.MaxForce = Vector3.new(400000, 400000, 400000)
        BV.Parent = Root
        
        task.spawn(function()
            while Volando and Root and BV.Parent do
                BV.Velocity = Char.Humanoid.MoveDirection * 50
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    BV.Velocity = BV.Velocity + Vector3.new(0, 30, 0)
                elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    BV.Velocity = BV.Velocity + Vector3.new(0, -30, 0)
                end
                task.wait()
            end
        end)
    else
        if Root:FindFirstChild("FuerzaVuelo") then
            Root.FuerzaVuelo:Destroy()
        end
    end
end)

CrearBotón("Alternar Kill Aura (Zombies)", 5, function()
    KillAuraZombies = not KillAuraZombies
    if KillAuraZombies then
        task.spawn(function()
            while KillAuraZombies do
                local Char = Jugador.Character
                local Root = Char and Char:FindFirstChild("HumanoidRootPart")
                if Root then
                    for _, objeto in pairs(workspace:GetChildren()) do
                        if objeto:IsA("Model") and objeto:FindFirstChildOfClass("Humanoid") and objeto ~= Char then
                            local ZombieRoot = objeto:FindFirstChild("HumanoidRootPart")
                            local ZombieHumanoid = objeto:FindFirstChildOfClass("Humanoid")
                            
                            if ZombieRoot and ZombieHumanoid and ZombieHumanoid.Health > 0 then
                                local Distancia = (Root.Position - ZombieRoot.Position).Magnitude
                                if Distancia < 18 then
                                    ZombieHumanoid:TakeDamage(25) 
                                end
                            end
                        end
                    end
                end
                task.wait(0.2)
            end
        end)
    end
end)

CrearBotón("Alternar Auto-Recolectar", 6, function()
    AutoRecogerSuministros = not AutoRecogerSuministros
    if AutoRecogerSuministros then
        task.spawn(function()
            while AutoRecogerSuministros do
                local Char = Jugador.Character
                local Root = Char and Char:FindFirstChild("HumanoidRootPart")
                if Root then
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v:IsA("Tool") or v.Name:lower():find("box") or v.Name:lower():find("ammo") or v.Name:lower():find("supply") then
                            local ParteContacto = v:IsA("Tool") and v:FindFirstChildOfClass("MeshPart") or v:FindFirstChildOfClass("Part") or v
                            if ParteContacto and ParteContacto:IsA("BasePart") then
                                local Distancia = (Root.Position - ParteContacto.Position).Magnitude
                                if Distancia < 40 then
                                    local Touch = ParteContacto:FindFirstChildOfClass("TouchTransmitter")
                                    if Touch then
                                        firetouchinterest(Root, ParteContacto, 0)
                                        firetouchinterest(Root, ParteContacto, 1)
                                    else
                                        ParteContacto.CFrame = Root.CFrame
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(0.8)
            end
        end)
    end
end)

CrearBotón("Quitar Neblina de la Noche", 7, function()
    game.Lighting.FogEnd = 999999
    game.Lighting.FogStart = 999999
    if game.Lighting:FindFirstChildOfClass("Atmosphere") then
        game.Lighting:FindFirstChildOfClass("Atmosphere"):Destroy()
    end
    for _, efecto in pairs(game.Lighting:GetChildren()) do
        if efecto:IsA("ColorCorrectionEffect") or efecto:IsA("BloomEffect") then
            efecto:Destroy()
        end
    end
end)

CrearBotón("Brillo Apocalipsis (Ver Todo)", 8, function()
    game.Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    game.Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    game.Lighting.Brightness = 2
    game.Lighting.ClockTime = 14
end)
