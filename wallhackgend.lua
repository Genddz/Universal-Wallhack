local Players = game:GetService("Players")

local function highlightCharacter(character)
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 0, 0) -- red fill
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- white outline
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Parent = character
end

local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
        highlightCharacter(character)
    end)
end

-- run for players already in the game
for _, player in pairs(Players:GetPlayers()) do
    if player.Character then
        highlightCharacter(player.Character)
    end
    onPlayerAdded(player)
end

-- run for new players
Players.PlayerAdded:Connect(onPlayerAdded)
