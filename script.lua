--[[
    MALIGNO TECH - ANTI TACKLE HUB
    Função: Falha a hitbox dos oponentes no carrinho
    Efeito: Você fica imune a tackles (carrinhos)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Variáveis de controle
local antiTackleActive = false
local originalHitboxSize = nil
local originalTransparency = nil

-- Função para falhar a hitbox dos oponentes
local function failOpponentHitbox(opponent)
    if not opponent or not opponent.Parent then return end
    
    -- Tenta achar a hitbox (geralmente chamada de "Hitbox" ou "Handle")
    local hitbox = opponent:FindFirstChild("Hitbox") or opponent:FindFirstChild("Handle")
    
    if hitbox and hitbox:IsA("BasePart") then
        -- Salva valores originais
        if not originalHitboxSize then
            originalHitboxSize = hitbox.Size
            originalTransparency = hitbox.Transparency
        end
        
        -- Reduz o tamanho da hitbox drasticamente
        hitbox.Size = Vector3.new(0.1, 0.1, 0.1)
        hitbox.Transparency = 1
        hitbox.CanCollide = false
        
        -- Desativa detecção de toque
        hitbox.Touched:Connect(function()
            -- Impede qualquer interação
        end)
    end
    
    -- Tenta desativar a colisão de todas as partes
    for _, part in ipairs(opponent:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
            part.Transparency = 1
        end
    end
end

-- Função principal Anti Tackle
local function toggleAntiTackle()
    antiTackleActive = not antiTackleActive
    
    if antiTackleActive then
        print("[MALIGNO TECH] Anti Tackle ATIVADO - Você está imune a carrinhos!")
        
        -- Aplica em todos os oponentes atuais
        for _, otherPlayer in ipairs(Players:GetPlayers()) do
            if otherPlayer ~= player then
                local otherChar = otherPlayer.Character
                if otherChar then
                    failOpponentHitbox(otherChar)
                end
            end
        end
        
        -- Fica monitorando novos oponentes
        RunService.Heartbeat:Connect(function()
            if not antiTackleActive then return end
            
            for _, otherPlayer in ipairs(Players:GetPlayers()) do
                if otherPlayer ~= player then
                    local otherChar = otherPlayer.Character
                    if otherChar then
                        failOpponentHitbox(otherChar)
                    end
                end
            end
        end)
        
    else
        print("[MALIGNO TECH] Anti Tackle DESATIVADO")
        -- Restaura valores (opcional)
    end
end

-- ============================================
-- CRIAÇÃO DA GUI (MALIGNO TECH HUB)
-- ============================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MALIGNO TECH"
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 200, 0, 150)
mainFrame.Position = UDim2.new(0.5, -100, 0.5, -75)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Arredondamento
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MALIGNO TECH"
title.TextColor3 = Color3.fromRGB(255, 50, 50)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- Botão Anti Tackle
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.8, 0, 0, 40)
toggleButton.Position = UDim2.new(0.1, 0, 0.4, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
toggleButton.Text = "🔴 Anti Tackle: OFF"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextScaled = true
toggleButton.Font = Enum.Font.GothamBold

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = toggleButton

toggleButton.Parent = mainFrame

-- Estado visual
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 25)
statusLabel.Position = UDim2.new(0, 0, 0.75, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: Aguardando..."
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = mainFrame

-- Função do botão
toggleButton.MouseButton1Click:Connect(function()
    toggleAntiTackle()
    
    if antiTackleActive then
        toggleButton.Text = "🟢 Anti Tackle: ON"
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 150, 50)
        statusLabel.Text = "Status: ✅ IMUNE A CARRINHOS"
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
    else
        toggleButton.Text = "🔴 Anti Tackle: OFF"
        toggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        statusLabel.Text = "Status: ❌ Desativado"
        statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end)

-- Botão Fechar
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 25, 0, 25)
closeBtn.Position = UDim2.new(1, -30, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

closeBtn.Parent = mainFrame
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

print("[MALIGNO TECH] Hub carregado com sucesso!")
