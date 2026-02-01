# The Traitors - Roblox Game

A social deduction game based on the TV series "The Traitors". 20 players, hidden traitors, minigames, murders, and dramatic round table votes!

## 🎮 How to Play

1. **20 players** join the game
2. **2-5 traitors** are secretly assigned (rest are faithful)
3. Each round:
   - **Minigame** - Compete for immunity from murder
   - **Murder** - Traitors secretly kill 2 faithful
   - **Round Table** - Vote to banish someone (traitor or faithful?)
4. When **5 players remain**, faithful can end the game
5. **Win condition:**
   - Faithful win if all traitors are banished
   - Traitors win if ANY traitor survives to endgame
6. Winners split the **gold pool**!

## 📁 Project Structure

```
traitors-game/
├── src/
│   ├── ServerScriptService/     # Server-side logic
│   │   ├── MainServer.lua       # Entry point
│   │   ├── GameManager.lua      # Core game state
│   │   ├── GameLoop.lua         # Game flow controller
│   │   ├── MinigameManager.lua  # Minigame selection
│   │   └── Minigames/           # Individual minigame scripts
│   │       └── GoldRush.lua
│   │
│   ├── ReplicatedStorage/       # Shared modules
│   │   ├── GameConfig.lua       # Game settings
│   │   └── PlayerData.lua       # Player state class
│   │
│   ├── StarterGui/              # UI scripts
│   │   └── GameUI.lua           # All UI components
│   │
│   ├── StarterPlayerScripts/    # Client entry
│   │   └── MainClient.lua
│   │
│   └── Workspace/               # (Game world assets go here)
│
├── docs/
│   └── DESIGN.md                # Full game design document
│
└── README.md
```

## 🛠️ Setup in Roblox Studio

### 1. Create New Place
- Open Roblox Studio
- Create a new Baseplate or empty place

### 2. Set Up Folder Structure
In Explorer, create these folders:
- `ServerScriptService` (should exist)
- `ReplicatedStorage` (should exist)
- `StarterGui` (should exist)
- `StarterPlayerScripts` (should exist)

### 3. Import Scripts
Copy each `.lua` file to its corresponding location:

| File | Roblox Location |
|------|-----------------|
| `GameConfig.lua` | ReplicatedStorage → ModuleScript |
| `PlayerData.lua` | ReplicatedStorage → ModuleScript |
| `GameUI.lua` | ReplicatedStorage → ModuleScript |
| `MainServer.lua` | ServerScriptService → Script |
| `GameManager.lua` | ServerScriptService → ModuleScript |
| `GameLoop.lua` | ServerScriptService → ModuleScript |
| `MinigameManager.lua` | ServerScriptService → ModuleScript |
| `MainClient.lua` | StarterPlayerScripts → LocalScript |

### 4. Create Events Folder
In ReplicatedStorage, create a Folder called "Events". The scripts will auto-create the RemoteEvents on first run.

### 5. Build Your World
- Create a lobby area
- Create a round table room (castle hall vibes)
- Create minigame arenas

## ⚙️ Configuration

Edit `GameConfig.lua` to customize:

```lua
MIN_PLAYERS = 20          -- Minimum to start (lower for testing)
MAX_ROUNDS = 6            -- Hard cap on rounds
DISCUSSION_TIME = 90      -- Seconds for round table chat
VOTING_TIME = 30          -- Seconds to cast vote
MURDERS_PER_ROUND = 2     -- Deaths per round
```

## 🎲 Minigames (35 Total)

**Physical:** Tower Climb, Lava Floor, Obstacle Sprint, Rising Water, Falling Debris

**Puzzle:** Memory Match, Simon Says, Maze Runner, Code Breaker, Pattern Master

**Collection:** Gold Rush, Scavenger Hunt, Treasure Hunt, Gem Collector

**Survival:** Musical Thrones, Cursed Relic, Shrinking Arena, Red Light Green Light

**Combat:** Snowball Fight, Bumper Bash, Spleef, Tag, Dodgeball

**Team:** Gold Relay, Bridge Builders, Chain Reaction

**Luck:** Wheel of Fate, High Card, Teleport Roulette

**Stealth:** Hide and Seek, Statue Gallery, Task Master

## 💰 Monetization (Cosmetic Only)

- Achievement shields (display accomplishments)
- Cloaks and outfits
- Round table seat customization
- Emotes
- NO pay-to-win mechanics

## 🧪 Testing

For local testing, change in `GameLoop.lua`:
```lua
local minPlayers = 4  -- Instead of GameConfig.MIN_PLAYERS (20)
```

## 📝 TODO

- [ ] Build lobby environment
- [ ] Build round table castle room
- [ ] Implement all 35 minigames
- [ ] Add sound effects and music
- [ ] Add character customization
- [ ] Add achievement system
- [ ] Add data persistence (DataStore)
- [ ] Polish death/banishment animations
- [ ] Add spectator mode features
- [ ] Voice chat integration (Roblox voice)

## 🎨 Art Style

Think medieval castle meets reality TV:
- Stone walls, torches, dramatic lighting
- Round table with individual shields/crests
- Cloaked characters
- Gold coins and treasure chests
- Dramatic reveal moments

---

Made with ☁️ by Cloudboy
