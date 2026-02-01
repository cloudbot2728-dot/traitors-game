-- GameConfig.lua
-- Central configuration for The Traitors game

local GameConfig = {
    -- Player counts
    MIN_PLAYERS = 20,
    MAX_PLAYERS = 20,
    
    -- Traitor counts (random between these)
    MIN_TRAITORS = 2,
    MAX_TRAITORS = 5,
    
    -- Round settings
    MAX_ROUNDS = 6,
    ENDGAME_PLAYER_COUNT = 5,
    
    -- Timing (seconds)
    LOBBY_COUNTDOWN = 30,
    ROLE_REVEAL_TIME = 10,
    MINIGAME_MAX_TIME = 120,  -- 2 minutes
    DISCUSSION_TIME = 90,     -- 1.5 minutes
    VOTING_TIME = 30,
    VOTE_REVEAL_TIME = 10,
    MURDER_SELECT_TIME = 60,  -- Time traitors have to pick murders
    
    -- Immunity
    IMMUNITY_SPOTS_MIN = 1,
    IMMUNITY_SPOTS_MAX = 3,
    
    -- Murders per round
    MURDERS_PER_ROUND = 2,
    
    -- Gold rewards (per minigame)
    GOLD_BASE_REWARD = 100,
    GOLD_WINNER_BONUS = 50,
    GOLD_IMMUNITY_BONUS = 25,
    
    -- Game states
    States = {
        LOBBY = "Lobby",
        ROLE_ASSIGNMENT = "RoleAssignment",
        MINIGAME = "Minigame",
        MURDER_SELECTION = "MurderSelection",
        MURDER_REVEAL = "MurderReveal",
        ROUND_TABLE = "RoundTable",
        VOTING = "Voting",
        BANISHMENT = "Banishment",
        ENDGAME_VOTE = "EndgameVote",
        GAME_OVER = "GameOver",
    },
    
    -- Roles
    Roles = {
        NONE = "None",
        FAITHFUL = "Faithful",
        TRAITOR = "Traitor",
        SPECTATOR = "Spectator",
    },
    
    -- Player status
    Status = {
        ALIVE = "Alive",
        MURDERED = "Murdered",
        BANISHED = "Banished",
    },
}

return GameConfig
