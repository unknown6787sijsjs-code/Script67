local Players = game:Service("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local flying = false
local speed = 50
local bbg, bv

-- Função para ativar/desativar o voo
local function toggleFly()
    flying = not flying
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    
    if not root or not humanoid then return end
    
    if flying then
        -- Desativa estados padrão que interferem no voo
        humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        
        -- Cria os componentes de força física para manter o corpo no ar
        bbg = Instance.new("BodyGyro", root)
        bbg.P = 9e4
        bbg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bbg.cframe = root.CFrame
        
        bv = Instance.new("BodyVelocity", root)
        bv.velocity = Vector3.new(0, 0.1, 0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        
        -- Loop de movimentação baseado na câmera
        task.spawn(function()
            while flying and root and humanoid do
                task.wait()
                local camera = workspace.CurrentCamera
                local moveDirection = Vector3.new(0, 0, 0)
                
                -- Detecta os comandos de movimento padrão (WASD / Teclado Virtual)
                if humanoid.MoveDirection.Magnitude > 0 then
                    moveDirection = camera.CFrame:VectorToWorldSpace(Vector3.new(humanoid.MoveDirection.X, 0, humanoid.MoveDirection.Z))
                end
                
                -- Controle de subida/descida sutil ou direção da câmera
                bv.velocity = moveDirection * speed
                bbg.cframe = camera.CFrame
            end
        end)
    else
        -- Desativa o voo e limpa as forças do personagem
        if bbg then bbg:Destroy() end
        if bv then bv:Destroy() end
        humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end

-- Ouvinte do Chat para ler o comando /fly
LocalPlayer.Chatted:Connect(function(message)
    if message:lower() == "/fly" then
        toggleFly()
    end
end)

print("Script de Fly carregado! Digite /fly no chat para ativar/desativar.")
