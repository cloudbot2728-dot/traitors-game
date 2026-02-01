-- MinigameManager.lua
-- Manages minigame selection and execution

local MinigameManager = {}
MinigameManager.__index = MinigameManager

-- Minigame definitions
local MINIGAMES = {
    -- ==================== PHYSICAL/OBBY ====================
    {
        Id = "tower_climb",
        Name = "Tower Climb",
        Description = "Race to the top of the tower! First to reach the summit wins immunity.",
        Category = "Physical",
        Duration = 120,
    },
    {
        Id = "lava_floor",
        Name = "The Floor is Lava",
        Description = "Platforms sink into lava! Stay alive the longest to win.",
        Category = "Physical",
        Duration = 90,
    },
    {
        Id = "disappearing_platforms",
        Name = "Vanishing Path",
        Description = "Cross the bridge before the platforms disappear beneath your feet!",
        Category = "Physical",
        Duration = 60,
    },
    {
        Id = "obstacle_sprint",
        Name = "Obstacle Sprint",
        Description = "Race through the obstacle course! Fastest time wins.",
        Category = "Physical",
        Duration = 120,
    },
    {
        Id = "rising_water",
        Name = "Rising Tide",
        Description = "Climb! The water is rising and it won't stop!",
        Category = "Physical",
        Duration = 90,
    },
    {
        Id = "falling_debris",
        Name = "Falling Sky",
        Description = "Dodge the falling debris! Last one standing wins.",
        Category = "Physical",
        Duration = 60,
    },
    
    -- ==================== PUZZLE/MENTAL ====================
    {
        Id = "memory_match",
        Name = "Memory Match",
        Description = "Remember the pattern and repeat it! Longest sequence wins.",
        Category = "Puzzle",
        Duration = 90,
    },
    {
        Id = "simon_says",
        Name = "Simon Says",
        Description = "Follow the commands - but only when Simon says!",
        Category = "Puzzle",
        Duration = 60,
    },
    {
        Id = "hidden_objects",
        Name = "Hidden Treasures",
        Description = "Find the hidden objects in the room! Most found wins.",
        Category = "Puzzle",
        Duration = 120,
    },
    {
        Id = "maze_escape",
        Name = "Maze Runner",
        Description = "Navigate the maze and find the exit! First out wins.",
        Category = "Puzzle",
        Duration = 120,
    },
    {
        Id = "code_crack",
        Name = "Code Breaker",
        Description = "Crack the code using the clues! First to solve it wins.",
        Category = "Puzzle",
        Duration = 90,
    },
    {
        Id = "pattern_complete",
        Name = "Pattern Master",
        Description = "Complete the pattern sequence! Most correct answers wins.",
        Category = "Puzzle",
        Duration = 60,
    },
    
    -- ==================== COLLECTION ====================
    {
        Id = "gold_rush",
        Name = "Gold Rush",
        Description = "Collect as many gold coins as possible! Highest total wins.",
        Category = "Collection",
        Duration = 90,
    },
    {
        Id = "scavenger_hunt",
        Name = "Scavenger Hunt",
        Description = "Find all the items on your list! First to complete wins.",
        Category = "Collection",
        Duration = 120,
    },
    {
        Id = "treasure_chest",
        Name = "Treasure Hunt",
        Description = "Search the area for hidden treasure chests! Most valuable haul wins.",
        Category = "Collection",
        Duration = 90,
    },
    {
        Id = "gem_collector",
        Name = "Gem Collector",
        Description = "Collect matching gems to score points! Highest score wins.",
        Category = "Collection",
        Duration = 60,
    },
    
    -- ==================== SURVIVAL ====================
    {
        Id = "musical_chairs",
        Name = "Musical Thrones",
        Description = "When the music stops, find a throne! Those left standing are out.",
        Category = "Survival",
        Duration = 120,
    },
    {
        Id = "hot_potato",
        Name = "Cursed Relic",
        Description = "Don't be holding the cursed relic when time runs out!",
        Category = "Survival",
        Duration = 60,
    },
    {
        Id = "shrinking_arena",
        Name = "Shrinking Arena",
        Description = "The arena shrinks over time! Don't fall off the edge.",
        Category = "Survival",
        Duration = 90,
    },
    {
        Id = "statue_game",
        Name = "Red Light, Green Light",
        Description = "Move on green, freeze on red! Get caught moving and you're out.",
        Category = "Survival",
        Duration = 90,
    },
    
    -- ==================== COMBAT-LITE ====================
    {
        Id = "snowball_fight",
        Name = "Snowball Showdown",
        Description = "Hit others with snowballs to knock them out! Last one standing wins.",
        Category = "Combat",
        Duration = 90,
    },
    {
        Id = "bumper_cars",
        Name = "Bumper Bash",
        Description = "Push others off the platform! Last one standing wins.",
        Category = "Combat",
        Duration = 60,
    },
    {
        Id = "spleef",
        Name = "Spleef",
        Description = "Break the floor beneath other players! Don't fall!",
        Category = "Combat",
        Duration = 90,
    },
    {
        Id = "tag",
        Name = "Infected Tag",
        Description = "One player is 'it' - don't get tagged! Last untagged wins.",
        Category = "Combat",
        Duration = 60,
    },
    {
        Id = "dodgeball",
        Name = "Dodgeball",
        Description = "Dodge, duck, dip, dive and dodge! Last team standing wins.",
        Category = "Combat",
        Duration = 90,
    },
    
    -- ==================== TEAM/COOPERATION ====================
    {
        Id = "relay_race",
        Name = "Gold Relay",
        Description = "Teams carry gold across the course! Fastest team wins.",
        Category = "Team",
        Duration = 120,
    },
    {
        Id = "build_bridge",
        Name = "Bridge Builders",
        Description = "Work together to build a bridge across the gap!",
        Category = "Team",
        Duration = 120,
    },
    {
        Id = "chain_puzzle",
        Name = "Chain Reaction",
        Description = "Each player has a piece of the puzzle. Work together to solve it!",
        Category = "Team",
        Duration = 90,
    },
    
    -- ==================== LUCK/CHANCE ====================
    {
        Id = "wheel_fortune",
        Name = "Wheel of Fate",
        Description = "Spin the wheel! Highest number wins immunity.",
        Category = "Luck",
        Duration = 30,
    },
    {
        Id = "card_draw",
        Name = "High Card",
        Description = "Draw a card! Highest card wins.",
        Category = "Luck",
        Duration = 30,
    },
    {
        Id = "random_teleport",
        Name = "Teleport Roulette",
        Description = "Random teleports! Land on the golden platform to win.",
        Category = "Luck",
        Duration = 60,
    },
    
    -- ==================== STEALTH/DECEPTION ====================
    {
        Id = "hide_seek",
        Name = "Hide and Seek",
        Description = "Hide from the seeker! Last one found wins.",
        Category = "Stealth",
        Duration = 120,
    },
    {
        Id = "who_moved",
        Name = "Statue Gallery",
        Description = "Pretend to be a statue! The guard will catch anyone who moves.",
        Category = "Stealth",
        Duration = 90,
    },
    {
        Id = "imposter_tasks",
        Name = "Task Master",
        Description = "Complete your tasks around the map! Fastest completion wins.",
        Category = "Stealth",
        Duration = 120,
    },
}

function MinigameManager.new()
    local self = setmetatable({}, MinigameManager)
    
    self.PlayedMinigames = {}  -- Track recently played to avoid repeats
    self.MaxHistory = 5        -- Don't repeat last 5 minigames
    
    return self
end

function MinigameManager:GetAllMinigames()
    return MINIGAMES
end

function MinigameManager:SelectRandomMinigame()
    -- Filter out recently played
    local available = {}
    
    for _, game in ipairs(MINIGAMES) do
        local recentlyPlayed = false
        for _, playedId in ipairs(self.PlayedMinigames) do
            if playedId == game.Id then
                recentlyPlayed = true
                break
            end
        end
        
        if not recentlyPlayed then
            table.insert(available, game)
        end
    end
    
    -- If all have been played recently, reset
    if #available == 0 then
        self.PlayedMinigames = {}
        available = MINIGAMES
    end
    
    -- Select random
    local selected = available[math.random(#available)]
    
    -- Add to history
    table.insert(self.PlayedMinigames, selected.Id)
    if #self.PlayedMinigames > self.MaxHistory then
        table.remove(self.PlayedMinigames, 1)
    end
    
    print("[MinigameManager] Selected minigame: " .. selected.Name)
    return selected
end

function MinigameManager:RunMinigame(minigame, players, immunitySpots)
    -- This is where the actual minigame logic would run
    -- For now, return random winners
    
    print("[MinigameManager] Running minigame: " .. minigame.Name)
    print("[MinigameManager] Players: " .. #players .. ", Immunity spots: " .. immunitySpots)
    
    -- Simulate minigame duration (shortened for testing)
    wait(5)  -- In production, this would be minigame.Duration
    
    -- Shuffle players and pick winners
    local shuffled = {}
    for _, p in ipairs(players) do
        table.insert(shuffled, p)
    end
    
    for i = #shuffled, 2, -1 do
        local j = math.random(i)
        shuffled[i], shuffled[j] = shuffled[j], shuffled[i]
    end
    
    -- Return top N as winners
    local winners = {}
    for i = 1, math.min(immunitySpots, #shuffled) do
        table.insert(winners, shuffled[i])
        print("[MinigameManager] Winner: " .. shuffled[i].Name)
    end
    
    return winners
end

function MinigameManager:GetMinigameById(id)
    for _, game in ipairs(MINIGAMES) do
        if game.Id == id then
            return game
        end
    end
    return nil
end

function MinigameManager:GetMinigamesByCategory(category)
    local filtered = {}
    for _, game in ipairs(MINIGAMES) do
        if game.Category == category then
            table.insert(filtered, game)
        end
    end
    return filtered
end

return MinigameManager
