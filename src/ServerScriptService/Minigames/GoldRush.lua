-- GoldRush.lua
-- Minigame: Collect as many gold coins as possible!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GoldRush = {}

-- Configuration
local CONFIG = {
    Duration = 90,
    CoinCount = 50,
    SpawnAreaSize = Vector3.new(100, 10, 100),
    CoinValue = 10,
    RespawnDelay = 3,
}

-- State
local coins = {}
local playerScores = {}
local isRunning = false

function GoldRush.Setup(arena)
    -- arena is the workspace folder/model for this minigame
    print("[GoldRush] Setting up...")
    
    -- Create coin template
    local coinTemplate = Instance.new("Part")
    coinTemplate.Name = "GoldCoin"
    coinTemplate.Shape = Enum.PartType.Cylinder
    coinTemplate.Size = Vector3.new(0.5, 2, 2)
    coinTemplate.Orientation = Vector3.new(0, 0, 90)
    coinTemplate.BrickColor = BrickColor.new("Bright yellow")
    coinTemplate.Material = Enum.Material.Foil
    coinTemplate.Anchored = true
    coinTemplate.CanCollide = false
    
    -- Add sparkle
    local sparkle = Instance.new("Sparkles")
    sparkle.SparkleColor = Color3.fromRGB(255, 215, 0)
    sparkle.Parent = coinTemplate
    
    return coinTemplate
end

function GoldRush.SpawnCoins(arena, coinTemplate, count)
    local center = arena.Position or Vector3.new(0, 5, 0)
    
    for i = 1, count do
        local coin = coinTemplate:Clone()
        coin.Name = "Coin_" .. i
        
        -- Random position within arena
        local x = center.X + math.random(-50, 50)
        local y = center.Y + math.random(2, 8)
        local z = center.Z + math.random(-50, 50)
        coin.Position = Vector3.new(x, y, z)
        
        -- Touch detection
        coin.Touched:Connect(function(hit)
            local player = Players:GetPlayerFromCharacter(hit.Parent)
            if player and coin.Parent then
                GoldRush.CollectCoin(player, coin)
            end
        end)
        
        coin.Parent = arena
        table.insert(coins, coin)
    end
    
    print("[GoldRush] Spawned " .. count .. " coins")
end

function GoldRush.CollectCoin(player, coin)
    if not isRunning then return end
    
    -- Remove coin
    coin.Parent = nil
    
    -- Add score
    if not playerScores[player.UserId] then
        playerScores[player.UserId] = 0
    end
    playerScores[player.UserId] = playerScores[player.UserId] + CONFIG.CoinValue
    
    -- Notify player
    local Events = ReplicatedStorage:FindFirstChild("Events")
    if Events then
        local scoreEvent = Events:FindFirstChild("MinigameAction")
        if scoreEvent then
            scoreEvent:FireClient(player, {
                action = "score_update",
                score = playerScores[player.UserId],
            })
        end
    end
    
    -- Respawn coin after delay
    delay(CONFIG.RespawnDelay, function()
        if isRunning then
            GoldRush.RespawnCoin(coin)
        end
    end)
end

function GoldRush.RespawnCoin(coin)
    local x = math.random(-50, 50)
    local y = math.random(2, 8)
    local z = math.random(-50, 50)
    coin.Position = Vector3.new(x, y, z)
    coin.Parent = workspace:FindFirstChild("MinigameArena") or workspace
end

function GoldRush.Start(players)
    print("[GoldRush] Starting with " .. #players .. " players")
    isRunning = true
    playerScores = {}
    
    -- Initialize scores
    for _, playerData in ipairs(players) do
        playerScores[playerData.UserId] = 0
    end
end

function GoldRush.Stop()
    print("[GoldRush] Stopping")
    isRunning = false
    
    -- Clean up coins
    for _, coin in ipairs(coins) do
        if coin.Parent then
            coin:Destroy()
        end
    end
    coins = {}
end

function GoldRush.GetResults()
    -- Sort players by score
    local results = {}
    
    for userId, score in pairs(playerScores) do
        table.insert(results, {
            UserId = userId,
            Score = score,
        })
    end
    
    table.sort(results, function(a, b)
        return a.Score > b.Score
    end)
    
    return results
end

function GoldRush.GetWinners(immunitySpots)
    local results = GoldRush.GetResults()
    local winners = {}
    
    for i = 1, math.min(immunitySpots, #results) do
        table.insert(winners, results[i])
    end
    
    return winners
end

return GoldRush
