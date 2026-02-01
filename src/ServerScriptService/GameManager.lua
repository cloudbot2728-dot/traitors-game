-- GameManager.lua
-- Core game state machine and logic

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local PlayerData = require(ReplicatedStorage:WaitForChild("PlayerData"))

local GameManager = {}
GameManager.__index = GameManager

function GameManager.new()
    local self = setmetatable({}, GameManager)
    
    -- Game state
    self.CurrentState = GameConfig.States.LOBBY
    self.CurrentRound = 0
    self.GoldPool = 0
    
    -- Players
    self.PlayerDataMap = {}  -- UserId -> PlayerData
    self.Traitors = {}       -- List of traitor PlayerData
    self.Faithful = {}       -- List of faithful PlayerData
    
    -- Round tracking
    self.ImmunePlayers = {}  -- Players immune this round
    self.MurderTargets = {}  -- Selected murder targets
    self.Votes = {}          -- Vote tracking
    
    return self
end

-- ==================== PLAYER MANAGEMENT ====================

function GameManager:AddPlayer(player)
    local data = PlayerData.new(player)
    self.PlayerDataMap[player.UserId] = data
    return data
end

function GameManager:RemovePlayer(player)
    self.PlayerDataMap[player.UserId] = nil
end

function GameManager:GetPlayerData(player)
    return self.PlayerDataMap[player.UserId]
end

function GameManager:GetAlivePlayers()
    local alive = {}
    for _, data in pairs(self.PlayerDataMap) do
        if data:IsAlive() then
            table.insert(alive, data)
        end
    end
    return alive
end

function GameManager:GetAliveCount()
    return #self:GetAlivePlayers()
end

function GameManager:GetAliveTraitors()
    local alive = {}
    for _, data in ipairs(self.Traitors) do
        if data:IsAlive() then
            table.insert(alive, data)
        end
    end
    return alive
end

function GameManager:GetAliveFaithful()
    local alive = {}
    for _, data in ipairs(self.Faithful) do
        if data:IsAlive() then
            table.insert(alive, data)
        end
    end
    return alive
end

-- ==================== ROLE ASSIGNMENT ====================

function GameManager:AssignRoles()
    local allPlayers = {}
    for _, data in pairs(self.PlayerDataMap) do
        table.insert(allPlayers, data)
    end
    
    -- Shuffle players
    for i = #allPlayers, 2, -1 do
        local j = math.random(i)
        allPlayers[i], allPlayers[j] = allPlayers[j], allPlayers[i]
    end
    
    -- Determine number of traitors (2-5)
    local numTraitors = math.random(GameConfig.MIN_TRAITORS, GameConfig.MAX_TRAITORS)
    numTraitors = math.min(numTraitors, math.floor(#allPlayers / 4))  -- Max 25% traitors
    
    -- Assign roles
    self.Traitors = {}
    self.Faithful = {}
    
    for i, data in ipairs(allPlayers) do
        if i <= numTraitors then
            data:SetRole(GameConfig.Roles.TRAITOR)
            table.insert(self.Traitors, data)
        else
            data:SetRole(GameConfig.Roles.FAITHFUL)
            table.insert(self.Faithful, data)
        end
    end
    
    print("[GameManager] Assigned roles: " .. numTraitors .. " traitors, " .. #self.Faithful .. " faithful")
    
    return numTraitors
end

-- ==================== MURDER SYSTEM ====================

function GameManager:GetMurderableTargets()
    local targets = {}
    for _, data in pairs(self.PlayerDataMap) do
        if data:CanBeMurdered() then
            table.insert(targets, data)
        end
    end
    return targets
end

function GameManager:RegisterMurderTarget(targetData)
    if #self.MurderTargets >= GameConfig.MURDERS_PER_ROUND then
        return false, "Maximum murders already selected"
    end
    
    if not targetData:CanBeMurdered() then
        return false, "Target cannot be murdered"
    end
    
    -- Check not already targeted
    for _, existing in ipairs(self.MurderTargets) do
        if existing.UserId == targetData.UserId then
            return false, "Target already selected"
        end
    end
    
    table.insert(self.MurderTargets, targetData)
    return true, "Murder target registered"
end

function GameManager:ExecuteMurders()
    local murdered = {}
    
    for _, targetData in ipairs(self.MurderTargets) do
        targetData:SetStatus(GameConfig.Status.MURDERED)
        table.insert(murdered, targetData)
        print("[GameManager] " .. targetData.Name .. " was murdered!")
    end
    
    self.MurderTargets = {}
    return murdered
end

-- ==================== VOTING SYSTEM ====================

function GameManager:RegisterVote(voterData, targetData)
    if not voterData:IsAlive() then
        return false, "Dead players cannot vote"
    end
    
    if not targetData:IsAlive() then
        return false, "Cannot vote for dead player"
    end
    
    voterData:Vote(targetData)
    return true, "Vote registered"
end

function GameManager:TallyVotes()
    -- Reset vote counts
    for _, data in pairs(self.PlayerDataMap) do
        data.VotesReceived = 0
    end
    
    -- Count votes
    for _, voterData in pairs(self.PlayerDataMap) do
        if voterData:IsAlive() and voterData.CurrentVote then
            voterData.CurrentVote.VotesReceived = voterData.CurrentVote.VotesReceived + 1
        end
    end
    
    -- Find player with most votes
    local maxVotes = 0
    local banishTarget = nil
    local isTie = false
    
    for _, data in pairs(self.PlayerDataMap) do
        if data:IsAlive() then
            if data.VotesReceived > maxVotes then
                maxVotes = data.VotesReceived
                banishTarget = data
                isTie = false
            elseif data.VotesReceived == maxVotes and maxVotes > 0 then
                isTie = true
            end
        end
    end
    
    return banishTarget, maxVotes, isTie
end

function GameManager:ExecuteBanishment(targetData)
    if not targetData then return nil end
    
    targetData:SetStatus(GameConfig.Status.BANISHED)
    
    local wasTraitor = targetData:IsTraitor()
    
    print("[GameManager] " .. targetData.Name .. " was banished! They were a " .. targetData.Role)
    
    return wasTraitor
end

-- ==================== ROUND MANAGEMENT ====================

function GameManager:StartNewRound()
    self.CurrentRound = self.CurrentRound + 1
    self.MurderTargets = {}
    self.ImmunePlayers = {}
    
    -- Reset player round state
    for _, data in pairs(self.PlayerDataMap) do
        data:ResetForNewRound()
    end
    
    print("[GameManager] Starting round " .. self.CurrentRound)
end

function GameManager:GrantImmunity(playerData)
    playerData:SetImmune(true)
    table.insert(self.ImmunePlayers, playerData)
end

function GameManager:AddToGoldPool(amount)
    self.GoldPool = self.GoldPool + amount
end

-- ==================== WIN CONDITIONS ====================

function GameManager:CheckEndgameCondition()
    return self:GetAliveCount() <= GameConfig.ENDGAME_PLAYER_COUNT
end

function GameManager:CheckMaxRounds()
    return self.CurrentRound >= GameConfig.MAX_ROUNDS
end

function GameManager:CheckTraitorsWin()
    -- Traitors win if: game ends and at least 1 traitor alive
    return #self:GetAliveTraitors() > 0
end

function GameManager:CheckFaithfulWin()
    -- Faithful win if: all traitors banished/dead
    return #self:GetAliveTraitors() == 0
end

function GameManager:DistributeWinnings()
    local winners = {}
    local goldPerWinner = 0
    
    if self:CheckFaithfulWin() then
        -- Faithful win - split gold among alive faithful
        winners = self:GetAliveFaithful()
    else
        -- Traitors win - split gold among alive traitors
        winners = self:GetAliveTraitors()
    end
    
    if #winners > 0 then
        goldPerWinner = math.floor(self.GoldPool / #winners)
        
        for _, data in ipairs(winners) do
            data:AddGold(goldPerWinner)
        end
    end
    
    return winners, goldPerWinner
end

-- ==================== STATE MANAGEMENT ====================

function GameManager:SetState(newState)
    local oldState = self.CurrentState
    self.CurrentState = newState
    print("[GameManager] State changed: " .. oldState .. " -> " .. newState)
end

function GameManager:GetState()
    return self.CurrentState
end

function GameManager:Reset()
    self.CurrentState = GameConfig.States.LOBBY
    self.CurrentRound = 0
    self.GoldPool = 0
    self.PlayerDataMap = {}
    self.Traitors = {}
    self.Faithful = {}
    self.ImmunePlayers = {}
    self.MurderTargets = {}
    self.Votes = {}
end

return GameManager
