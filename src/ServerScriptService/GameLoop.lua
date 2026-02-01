-- GameLoop.lua
-- Main game loop controller - orchestrates the full game flow

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local GameManager = require(script.Parent:WaitForChild("GameManager"))
local MinigameManager = require(script.Parent:WaitForChild("MinigameManager"))

local GameLoop = {}

local gameManager = nil
local minigameManager = nil

-- Remote Events (create these in ReplicatedStorage)
local Events = {
    -- Server -> Client
    GameStateChanged = nil,
    RoleAssigned = nil,
    MinigameStarted = nil,
    MinigameEnded = nil,
    MurderRevealed = nil,
    VotingStarted = nil,
    VoteResults = nil,
    BanishmentRevealed = nil,
    GameEnded = nil,
    ImmunityGranted = nil,
    TimerUpdate = nil,
    
    -- Client -> Server
    PlayerReady = nil,
    MinigameAction = nil,
    SubmitVote = nil,
    TraitorSelectMurder = nil,
    EndgameVote = nil,
}

-- ==================== INITIALIZATION ====================

function GameLoop.Initialize()
    print("[GameLoop] Initializing...")
    
    -- Create game manager
    gameManager = GameManager.new()
    minigameManager = MinigameManager.new()
    
    -- Setup remote events
    GameLoop.SetupRemoteEvents()
    
    -- Player connections
    Players.PlayerAdded:Connect(function(player)
        GameLoop.OnPlayerJoined(player)
    end)
    
    Players.PlayerRemoving:Connect(function(player)
        GameLoop.OnPlayerLeft(player)
    end)
    
    -- Handle existing players (in case script reloads)
    for _, player in ipairs(Players:GetPlayers()) do
        GameLoop.OnPlayerJoined(player)
    end
    
    print("[GameLoop] Initialized successfully")
end

function GameLoop.SetupRemoteEvents()
    local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
    if not eventsFolder then
        eventsFolder = Instance.new("Folder")
        eventsFolder.Name = "Events"
        eventsFolder.Parent = ReplicatedStorage
    end
    
    -- Create all events
    local eventNames = {
        "GameStateChanged", "RoleAssigned", "MinigameStarted", "MinigameEnded",
        "MurderRevealed", "VotingStarted", "VoteResults", "BanishmentRevealed",
        "GameEnded", "ImmunityGranted", "TimerUpdate",
        "PlayerReady", "MinigameAction", "SubmitVote", "TraitorSelectMurder", "EndgameVote"
    }
    
    for _, name in ipairs(eventNames) do
        local event = eventsFolder:FindFirstChild(name)
        if not event then
            event = Instance.new("RemoteEvent")
            event.Name = name
            event.Parent = eventsFolder
        end
        Events[name] = event
    end
    
    -- Connect client -> server events
    Events.PlayerReady.OnServerEvent:Connect(GameLoop.OnPlayerReady)
    Events.SubmitVote.OnServerEvent:Connect(GameLoop.OnVoteSubmitted)
    Events.TraitorSelectMurder.OnServerEvent:Connect(GameLoop.OnMurderSelected)
    Events.EndgameVote.OnServerEvent:Connect(GameLoop.OnEndgameVote)
end

-- ==================== PLAYER EVENTS ====================

function GameLoop.OnPlayerJoined(player)
    print("[GameLoop] Player joined: " .. player.Name)
    
    if gameManager:GetState() == GameConfig.States.LOBBY then
        gameManager:AddPlayer(player)
        GameLoop.CheckLobbyReady()
    else
        -- Game in progress - add as spectator
        local data = gameManager:AddPlayer(player)
        data:SetRole(GameConfig.Roles.SPECTATOR)
        data:SetStatus(GameConfig.Status.MURDERED)  -- Spectators are "dead"
    end
end

function GameLoop.OnPlayerLeft(player)
    print("[GameLoop] Player left: " .. player.Name)
    gameManager:RemovePlayer(player)
end

function GameLoop.OnPlayerReady(player)
    -- Mark player as ready in lobby
    local data = gameManager:GetPlayerData(player)
    if data then
        data.IsReady = true
        GameLoop.CheckLobbyReady()
    end
end

-- ==================== LOBBY ====================

function GameLoop.CheckLobbyReady()
    local playerCount = 0
    local readyCount = 0
    
    for _, data in pairs(gameManager.PlayerDataMap) do
        playerCount = playerCount + 1
        if data.IsReady then
            readyCount = readyCount + 1
        end
    end
    
    -- For testing, allow fewer players (change to MIN_PLAYERS for production)
    local minPlayers = 4  -- GameConfig.MIN_PLAYERS
    
    if playerCount >= minPlayers and readyCount == playerCount then
        GameLoop.StartGame()
    end
end

-- ==================== MAIN GAME LOOP ====================

function GameLoop.StartGame()
    print("[GameLoop] ========== STARTING NEW GAME ==========")
    
    -- Phase 1: Role Assignment
    GameLoop.RoleAssignmentPhase()
    
    -- Main game loop
    while true do
        -- Check win conditions before each round
        if gameManager:CheckFaithfulWin() then
            GameLoop.EndGame(false)  -- Faithful win
            break
        end
        
        if gameManager:CheckMaxRounds() then
            -- Force endgame at max rounds
            GameLoop.EndgamePhase()
            break
        end
        
        -- Start new round
        gameManager:StartNewRound()
        
        -- Phase 2: Minigame
        GameLoop.MinigamePhase()
        
        -- Phase 3: Murder Selection (traitors pick targets)
        GameLoop.MurderSelectionPhase()
        
        -- Phase 4: Murder Reveal
        GameLoop.MurderRevealPhase()
        
        -- Check if enough players for round table
        if gameManager:GetAliveCount() < 3 then
            GameLoop.EndgamePhase()
            break
        end
        
        -- Phase 5: Round Table Discussion & Voting
        GameLoop.RoundTablePhase()
        
        -- Phase 6: Banishment
        GameLoop.BanishmentPhase()
        
        -- Check for endgame condition (5 players left)
        if gameManager:CheckEndgameCondition() then
            GameLoop.EndgamePhase()
            break
        end
    end
end

-- ==================== PHASE: ROLE ASSIGNMENT ====================

function GameLoop.RoleAssignmentPhase()
    print("[GameLoop] === ROLE ASSIGNMENT PHASE ===")
    gameManager:SetState(GameConfig.States.ROLE_ASSIGNMENT)
    
    -- Assign roles
    local numTraitors = gameManager:AssignRoles()
    
    -- Notify each player of their role (privately)
    for _, data in pairs(gameManager.PlayerDataMap) do
        local roleInfo = {
            role = data.Role,
            traitorCount = numTraitors,
        }
        
        -- If traitor, also send list of fellow traitors
        if data:IsTraitor() then
            roleInfo.fellowTraitors = {}
            for _, traitor in ipairs(gameManager.Traitors) do
                if traitor.UserId ~= data.UserId then
                    table.insert(roleInfo.fellowTraitors, traitor.Name)
                end
            end
        end
        
        Events.RoleAssigned:FireClient(data.Player, roleInfo)
    end
    
    -- Dramatic reveal timing
    wait(GameConfig.ROLE_REVEAL_TIME)
end

-- ==================== PHASE: MINIGAME ====================

function GameLoop.MinigamePhase()
    print("[GameLoop] === MINIGAME PHASE ===")
    gameManager:SetState(GameConfig.States.MINIGAME)
    
    -- Select random minigame
    local minigame = minigameManager:SelectRandomMinigame()
    
    -- Determine immunity spots for this round
    local immunitySpots = math.random(GameConfig.IMMUNITY_SPOTS_MIN, GameConfig.IMMUNITY_SPOTS_MAX)
    
    -- Notify all players
    Events.MinigameStarted:FireAllClients({
        name = minigame.Name,
        description = minigame.Description,
        duration = GameConfig.MINIGAME_MAX_TIME,
        immunitySpots = immunitySpots,
    })
    
    -- Run the minigame (this would call the specific minigame logic)
    local winners = minigameManager:RunMinigame(minigame, gameManager:GetAlivePlayers(), immunitySpots)
    
    -- Grant immunity to winners
    for i, winnerData in ipairs(winners) do
        if i <= immunitySpots then
            gameManager:GrantImmunity(winnerData)
            Events.ImmunityGranted:FireAllClients({
                playerName = winnerData.Name,
            })
        end
    end
    
    -- Add gold to pool
    gameManager:AddToGoldPool(GameConfig.GOLD_BASE_REWARD)
    
    Events.MinigameEnded:FireAllClients({
        winners = winners,
        goldPool = gameManager.GoldPool,
    })
    
    wait(3)  -- Brief pause
end

-- ==================== PHASE: MURDER SELECTION ====================

function GameLoop.MurderSelectionPhase()
    print("[GameLoop] === MURDER SELECTION PHASE ===")
    gameManager:SetState(GameConfig.States.MURDER_SELECTION)
    
    -- Get murderable targets
    local targets = gameManager:GetMurderableTargets()
    
    -- Send target list to traitors only
    for _, traitorData in ipairs(gameManager:GetAliveTraitors()) do
        Events.TraitorSelectMurder:FireClient(traitorData.Player, {
            targets = targets,
            requiredMurders = GameConfig.MURDERS_PER_ROUND,
            timeLimit = GameConfig.MURDER_SELECT_TIME,
        })
    end
    
    -- Wait for selections (with timeout)
    local startTime = tick()
    while tick() - startTime < GameConfig.MURDER_SELECT_TIME do
        if #gameManager.MurderTargets >= GameConfig.MURDERS_PER_ROUND then
            break  -- All murders selected
        end
        wait(1)
    end
    
    -- If traitors didn't select enough, auto-select randomly
    while #gameManager.MurderTargets < GameConfig.MURDERS_PER_ROUND do
        local availableTargets = gameManager:GetMurderableTargets()
        if #availableTargets == 0 then break end
        
        local randomTarget = availableTargets[math.random(#availableTargets)]
        gameManager:RegisterMurderTarget(randomTarget)
        print("[GameLoop] Auto-selected murder target: " .. randomTarget.Name)
    end
end

function GameLoop.OnMurderSelected(player, targetUserId)
    local traitorData = gameManager:GetPlayerData(player)
    
    -- Verify player is a traitor
    if not traitorData or not traitorData:IsTraitor() then
        return
    end
    
    -- Find target
    local targetData = nil
    for _, data in pairs(gameManager.PlayerDataMap) do
        if data.UserId == targetUserId then
            targetData = data
            break
        end
    end
    
    if targetData then
        local success, message = gameManager:RegisterMurderTarget(targetData)
        print("[GameLoop] Murder selection: " .. message)
    end
end

-- ==================== PHASE: MURDER REVEAL ====================

function GameLoop.MurderRevealPhase()
    print("[GameLoop] === MURDER REVEAL PHASE ===")
    gameManager:SetState(GameConfig.States.MURDER_REVEAL)
    
    local murdered = gameManager:ExecuteMurders()
    
    -- Dramatic reveal
    for _, victimData in ipairs(murdered) do
        Events.MurderRevealed:FireAllClients({
            victimName = victimData.Name,
        })
        wait(3)  -- Dramatic pause between reveals
    end
    
    wait(2)
end

-- ==================== PHASE: ROUND TABLE ====================

function GameLoop.RoundTablePhase()
    print("[GameLoop] === ROUND TABLE PHASE ===")
    gameManager:SetState(GameConfig.States.ROUND_TABLE)
    
    -- Discussion phase
    Events.VotingStarted:FireAllClients({
        phase = "discussion",
        duration = GameConfig.DISCUSSION_TIME,
        alivePlayers = gameManager:GetAlivePlayers(),
    })
    
    wait(GameConfig.DISCUSSION_TIME)
    
    -- Voting phase
    gameManager:SetState(GameConfig.States.VOTING)
    Events.VotingStarted:FireAllClients({
        phase = "voting",
        duration = GameConfig.VOTING_TIME,
    })
    
    wait(GameConfig.VOTING_TIME)
end

function GameLoop.OnVoteSubmitted(player, targetUserId)
    local voterData = gameManager:GetPlayerData(player)
    
    -- Find target
    local targetData = nil
    for _, data in pairs(gameManager.PlayerDataMap) do
        if data.UserId == targetUserId then
            targetData = data
            break
        end
    end
    
    if voterData and targetData then
        gameManager:RegisterVote(voterData, targetData)
    end
end

-- ==================== PHASE: BANISHMENT ====================

function GameLoop.BanishmentPhase()
    print("[GameLoop] === BANISHMENT PHASE ===")
    gameManager:SetState(GameConfig.States.BANISHMENT)
    
    -- Tally votes
    local banishTarget, voteCount, isTie = gameManager:TallyVotes()
    
    -- Announce vote results
    local voteResults = {}
    for _, data in pairs(gameManager.PlayerDataMap) do
        if data:IsAlive() then
            voteResults[data.Name] = data.VotesReceived
        end
    end
    
    Events.VoteResults:FireAllClients({
        results = voteResults,
        isTie = isTie,
    })
    
    wait(3)
    
    if isTie then
        -- Handle tie - could do revote or random
        print("[GameLoop] Vote was a tie! No banishment this round.")
        Events.BanishmentRevealed:FireAllClients({
            result = "tie",
            message = "The vote was tied. No one is banished.",
        })
    elseif banishTarget then
        local wasTraitor = gameManager:ExecuteBanishment(banishTarget)
        
        Events.BanishmentRevealed:FireAllClients({
            result = "banished",
            playerName = banishTarget.Name,
            wasTraitor = wasTraitor,
            role = banishTarget.Role,
        })
    else
        Events.BanishmentRevealed:FireAllClients({
            result = "none",
            message = "No votes were cast.",
        })
    end
    
    wait(GameConfig.VOTE_REVEAL_TIME)
end

-- ==================== PHASE: ENDGAME ====================

function GameLoop.EndgamePhase()
    print("[GameLoop] === ENDGAME PHASE ===")
    gameManager:SetState(GameConfig.States.ENDGAME_VOTE)
    
    -- Ask faithful if they want to end the game
    local faithfulAlive = gameManager:GetAliveFaithful()
    
    Events.GameStateChanged:FireAllClients({
        state = "endgame_vote",
        message = "Faithful: Do you believe all traitors have been found?",
        alivePlayers = gameManager:GetAliveCount(),
        traitorsRemaining = "???",  -- Don't reveal!
    })
    
    -- Collect votes (simplified - just wait and use majority)
    wait(30)
    
    -- For now, auto-end the game
    if gameManager:CheckTraitorsWin() then
        GameLoop.EndGame(true)  -- Traitors win
    else
        GameLoop.EndGame(false)  -- Faithful win
    end
end

function GameLoop.OnEndgameVote(player, wantsToEnd)
    -- Track endgame votes
    local data = gameManager:GetPlayerData(player)
    if data and data:IsFaithful() and data:IsAlive() then
        data.EndgameVote = wantsToEnd
    end
end

-- ==================== GAME END ====================

function GameLoop.EndGame(traitorsWin)
    print("[GameLoop] === GAME OVER ===")
    gameManager:SetState(GameConfig.States.GAME_OVER)
    
    -- Distribute winnings
    local winners, goldPerWinner = gameManager:DistributeWinnings()
    
    -- Reveal all roles
    local allRoles = {}
    for _, data in pairs(gameManager.PlayerDataMap) do
        allRoles[data.Name] = {
            role = data.Role,
            status = data.Status,
            gold = data.GoldEarned,
        }
    end
    
    Events.GameEnded:FireAllClients({
        traitorsWin = traitorsWin,
        winners = winners,
        goldPerWinner = goldPerWinner,
        totalGold = gameManager.GoldPool,
        allRoles = allRoles,
        totalRounds = gameManager.CurrentRound,
    })
    
    print("[GameLoop] " .. (traitorsWin and "TRAITORS WIN!" or "FAITHFUL WIN!"))
    print("[GameLoop] Gold distributed: " .. goldPerWinner .. " per winner")
    
    -- Reset for next game after delay
    wait(30)
    gameManager:Reset()
    
    print("[GameLoop] Game reset. Returning to lobby.")
end

return GameLoop
