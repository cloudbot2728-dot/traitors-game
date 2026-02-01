-- PlayerData.lua
-- Manages player state during the game

local PlayerData = {}
PlayerData.__index = PlayerData

function PlayerData.new(player)
    local self = setmetatable({}, PlayerData)
    
    self.Player = player
    self.UserId = player.UserId
    self.Name = player.Name
    
    -- Game state
    self.Role = "None"           -- Faithful, Traitor, None
    self.Status = "Alive"        -- Alive, Murdered, Banished
    self.IsImmune = false        -- Current round immunity
    
    -- Stats for this game
    self.GoldEarned = 0
    self.MinigamesWon = 0
    self.CorrectVotes = 0
    self.MurdersMade = 0         -- For traitors
    
    -- Voting
    self.CurrentVote = nil       -- Who they voted for
    self.VotesReceived = 0       -- How many votes against them
    
    return self
end

function PlayerData:SetRole(role)
    self.Role = role
end

function PlayerData:SetStatus(status)
    self.Status = status
end

function PlayerData:SetImmune(immune)
    self.IsImmune = immune
end

function PlayerData:AddGold(amount)
    self.GoldEarned = self.GoldEarned + amount
end

function PlayerData:IsAlive()
    return self.Status == "Alive"
end

function PlayerData:IsTraitor()
    return self.Role == "Traitor"
end

function PlayerData:IsFaithful()
    return self.Role == "Faithful"
end

function PlayerData:CanBeMurdered()
    return self:IsAlive() and not self.IsImmune and not self:IsTraitor()
end

function PlayerData:Vote(targetPlayerData)
    self.CurrentVote = targetPlayerData
end

function PlayerData:ClearVote()
    self.CurrentVote = nil
end

function PlayerData:ResetForNewRound()
    self.IsImmune = false
    self.CurrentVote = nil
    self.VotesReceived = 0
end

function PlayerData:GetSummary()
    return {
        Name = self.Name,
        Role = self.Role,
        Status = self.Status,
        IsImmune = self.IsImmune,
        GoldEarned = self.GoldEarned,
    }
end

return PlayerData
