-- Script de Servidor (ServerScriptService)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Un valor compartido para saber si el 'It' puede eliminar (toggle)
local IsTaggingEnabled = Instance.new("BoolValue")
IsTaggingEnabled.Name = "IsTaggingEnabled"
IsTaggingEnabled.Value = true -- Por defecto, activado
IsTaggingEnabled.Parent = ReplicatedStorage -- Se pone en ReplicatedStorage para que todos lo vean

local TheIt = nil

-- Función para manejar la lógica de Tocar y Regenerar
local function onTouch(otherPart)
    -- 1. Si el toggle está desactivado, sal del código
    if not IsTaggingEnabled.Value then return end

    -- 2. Identificar el personaje que tocó y su jugador
    local Character = otherPart.Parent
    local TouchedPlayer = Players:GetPlayerFromCharacter(Character)

    -- 3. Verificación: Asegurarse de que el toque es válido
    if TouchedPlayer and TheIt and TouchedPlayer ~= TheIt then
        -- Asegurarse de que el jugador que toca es el 'It'
        if Character == TheIt.Character then
            
            local Humanoid = TouchedPlayer.Character:FindFirstChild("Humanoid")
            if Humanoid then
                -- Regenerar (eliminar forzando el respawn)
                Humanoid.Health = 0
                print(TouchedPlayer.Name .. " ha sido eliminado por el IT (" .. TheIt.Name .. ")")
            end
        end
    end
end

-- Función para manejar los nuevos jugadores
local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
              
            -- Aplicar la restricción de salto (vía LocalScript)
            -- El script local lo manejará cuando el personaje sea añadido.
            
            -- Conectar el cuerpo del 'It' para detectar el toque
            -- Usamos el HumanoidRootPart, la parte más grande y central del personaje
            local HumanoidRootPart = character:WaitForChild("HumanoidRootPart")
            HumanoidRootPart.Touched:Connect(onTouch)
        end
    end)
end

-- Conectar jugadores existentes y futuros
for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end
Players.PlayerAdded:Connect(onPlayerAdded)

-- ** Lógica de Toggle (ejemplo: al escribir /tag en el chat) **
game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
    Text = "/tag para alternar la eliminación de 'It'",
    Color = Color3.new(1, 0.5, 0),
    Font = Enum.Font.SourceSansBold,
    FontSize = Enum.FontSize.Size18
})

game:GetService("Chat").MessageReceived:Connect(function(message)
    local source = message.Source
    if source == TheIt and message.Message == "/tag" then
        IsTaggingEnabled.Value = not IsTaggingEnabled.Value
        local status = IsTaggingEnabled.Value and "ACTIVADA" or "DESACTIVADA"
        
        game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {
            Text = "Capacidad de 'Tag' del IT: " .. status,
            Color = Color3.new(0, 1, 0.5),
            Font = Enum.Font.SourceSansBold,
            FontSize = Enum.FontSize.Size18
        })
    end
end)
