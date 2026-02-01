-- GameUI.lua
-- Client-side UI management for The Traitors

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

local GameUI = {}

-- UI References (created dynamically)
local MainScreen = nil
local RoleReveal = nil
local MinigameHUD = nil
local RoundTable = nil
local VotingPanel = nil
local MurderSelect = nil  -- Traitors only
local GameOverScreen = nil
local Notifications = nil

-- ==================== UI CREATION ====================

function GameUI.Initialize()
    print("[GameUI] Initializing UI...")
    
    -- Create main ScreenGui
    MainScreen = Instance.new("ScreenGui")
    MainScreen.Name = "TraitorsUI"
    MainScreen.ResetOnSpawn = false
    MainScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    MainScreen.Parent = PlayerGui
    
    -- Create UI components
    GameUI.CreateNotificationSystem()
    GameUI.CreateRoleRevealUI()
    GameUI.CreateMinigameHUD()
    GameUI.CreateRoundTableUI()
    GameUI.CreateVotingPanel()
    GameUI.CreateMurderSelectUI()
    GameUI.CreateGameOverScreen()
    
    -- Connect to server events
    GameUI.ConnectEvents()
    
    print("[GameUI] UI Initialized")
end

-- ==================== NOTIFICATION SYSTEM ====================

function GameUI.CreateNotificationSystem()
    Notifications = Instance.new("Frame")
    Notifications.Name = "Notifications"
    Notifications.Size = UDim2.new(0.4, 0, 0.3, 0)
    Notifications.Position = UDim2.new(0.3, 0, 0.05, 0)
    Notifications.BackgroundTransparency = 1
    Notifications.Parent = MainScreen
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 10)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = Notifications
end

function GameUI.ShowNotification(text, duration, color)
    duration = duration or 3
    color = color or Color3.fromRGB(50, 50, 50)
    
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(1, 0, 0, 60)
    notif.BackgroundColor3 = color
    notif.BackgroundTransparency = 0.2
    notif.Parent = Notifications
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = notif
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextSize = 24
    label.Font = Enum.Font.GothamBold
    label.TextWrapped = true
    label.Parent = notif
    
    -- Animate out
    delay(duration, function()
        local tween = TweenService:Create(notif, TweenInfo.new(0.5), {BackgroundTransparency = 1})
        local textTween = TweenService:Create(label, TweenInfo.new(0.5), {TextTransparency = 1})
        tween:Play()
        textTween:Play()
        tween.Completed:Wait()
        notif:Destroy()
    end)
end

-- ==================== ROLE REVEAL UI ====================

function GameUI.CreateRoleRevealUI()
    RoleReveal = Instance.new("Frame")
    RoleReveal.Name = "RoleReveal"
    RoleReveal.Size = UDim2.new(1, 0, 1, 0)
    RoleReveal.BackgroundColor3 = Color3.new(0, 0, 0)
    RoleReveal.BackgroundTransparency = 0.3
    RoleReveal.Visible = false
    RoleReveal.Parent = MainScreen
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0.5, 0, 0.5, 0)
    container.Position = UDim2.new(0.25, 0, 0.25, 0)
    container.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    container.Parent = RoleReveal
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = container
    
    local roleText = Instance.new("TextLabel")
    roleText.Name = "RoleText"
    roleText.Size = UDim2.new(1, 0, 0.4, 0)
    roleText.Position = UDim2.new(0, 0, 0.1, 0)
    roleText.BackgroundTransparency = 1
    roleText.Text = "YOUR ROLE"
    roleText.TextColor3 = Color3.new(1, 1, 1)
    roleText.TextSize = 48
    roleText.Font = Enum.Font.GothamBold
    roleText.Parent = container
    
    local roleName = Instance.new("TextLabel")
    roleName.Name = "RoleName"
    roleName.Size = UDim2.new(1, 0, 0.3, 0)
    roleName.Position = UDim2.new(0, 0, 0.45, 0)
    roleName.BackgroundTransparency = 1
    roleName.Text = "FAITHFUL"
    roleName.TextColor3 = Color3.fromRGB(100, 200, 100)
    roleName.TextSize = 72
    roleName.Font = Enum.Font.GothamBlack
    roleName.Parent = container
    
    local infoText = Instance.new("TextLabel")
    infoText.Name = "InfoText"
    infoText.Size = UDim2.new(0.8, 0, 0.2, 0)
    infoText.Position = UDim2.new(0.1, 0, 0.75, 0)
    infoText.BackgroundTransparency = 1
    infoText.Text = ""
    infoText.TextColor3 = Color3.fromRGB(200, 200, 200)
    infoText.TextSize = 20
    infoText.Font = Enum.Font.Gotham
    infoText.TextWrapped = true
    infoText.Parent = container
end

function GameUI.ShowRoleReveal(roleInfo)
    local container = RoleReveal:FindFirstChild("Container")
    local roleName = container:FindFirstChild("RoleName")
    local infoText = container:FindFirstChild("InfoText")
    
    if roleInfo.role == "Traitor" then
        roleName.Text = "TRAITOR"
        roleName.TextColor3 = Color3.fromRGB(200, 50, 50)
        
        if roleInfo.fellowTraitors and #roleInfo.fellowTraitors > 0 then
            infoText.Text = "Fellow traitors: " .. table.concat(roleInfo.fellowTraitors, ", ")
        else
            infoText.Text = "You are the only traitor. Be careful."
        end
    else
        roleName.Text = "FAITHFUL"
        roleName.TextColor3 = Color3.fromRGB(100, 200, 100)
        infoText.Text = "There are " .. roleInfo.traitorCount .. " traitors among you. Find them."
    end
    
    RoleReveal.Visible = true
    
    -- Auto-hide after reveal time
    delay(GameConfig.ROLE_REVEAL_TIME, function()
        RoleReveal.Visible = false
    end)
end

-- ==================== MINIGAME HUD ====================

function GameUI.CreateMinigameHUD()
    MinigameHUD = Instance.new("Frame")
    MinigameHUD.Name = "MinigameHUD"
    MinigameHUD.Size = UDim2.new(0.3, 0, 0.1, 0)
    MinigameHUD.Position = UDim2.new(0.35, 0, 0.02, 0)
    MinigameHUD.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MinigameHUD.BackgroundTransparency = 0.3
    MinigameHUD.Visible = false
    MinigameHUD.Parent = MainScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = MinigameHUD
    
    local gameName = Instance.new("TextLabel")
    gameName.Name = "GameName"
    gameName.Size = UDim2.new(1, 0, 0.5, 0)
    gameName.BackgroundTransparency = 1
    gameName.Text = "MINIGAME NAME"
    gameName.TextColor3 = Color3.new(1, 1, 1)
    gameName.TextSize = 24
    gameName.Font = Enum.Font.GothamBold
    gameName.Parent = MinigameHUD
    
    local timer = Instance.new("TextLabel")
    timer.Name = "Timer"
    timer.Size = UDim2.new(1, 0, 0.5, 0)
    timer.Position = UDim2.new(0, 0, 0.5, 0)
    timer.BackgroundTransparency = 1
    timer.Text = "2:00"
    timer.TextColor3 = Color3.fromRGB(255, 200, 100)
    timer.TextSize = 28
    timer.Font = Enum.Font.GothamBold
    timer.Parent = MinigameHUD
end

function GameUI.ShowMinigameHUD(minigameInfo)
    local gameName = MinigameHUD:FindFirstChild("GameName")
    gameName.Text = minigameInfo.name
    
    MinigameHUD.Visible = true
    
    -- Show notification with description
    GameUI.ShowNotification(minigameInfo.description, 5, Color3.fromRGB(50, 100, 150))
    GameUI.ShowNotification("🛡️ " .. minigameInfo.immunitySpots .. " immunity spots available!", 5, Color3.fromRGB(100, 150, 50))
end

function GameUI.UpdateMinigameTimer(timeLeft)
    local timer = MinigameHUD:FindFirstChild("Timer")
    local minutes = math.floor(timeLeft / 60)
    local seconds = timeLeft % 60
    timer.Text = string.format("%d:%02d", minutes, seconds)
end

function GameUI.HideMinigameHUD()
    MinigameHUD.Visible = false
end

-- ==================== ROUND TABLE / VOTING ====================

function GameUI.CreateRoundTableUI()
    RoundTable = Instance.new("Frame")
    RoundTable.Name = "RoundTable"
    RoundTable.Size = UDim2.new(0.4, 0, 0.15, 0)
    RoundTable.Position = UDim2.new(0.3, 0, 0.02, 0)
    RoundTable.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
    RoundTable.BackgroundTransparency = 0.2
    RoundTable.Visible = false
    RoundTable.Parent = MainScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = RoundTable
    
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0.5, 0)
    title.BackgroundTransparency = 1
    title.Text = "⚔️ ROUND TABLE ⚔️"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 28
    title.Font = Enum.Font.GothamBlack
    title.Parent = RoundTable
    
    local phase = Instance.new("TextLabel")
    phase.Name = "Phase"
    phase.Size = UDim2.new(1, 0, 0.5, 0)
    phase.Position = UDim2.new(0, 0, 0.5, 0)
    phase.BackgroundTransparency = 1
    phase.Text = "Discussion Phase - 1:30"
    phase.TextColor3 = Color3.fromRGB(255, 200, 100)
    phase.TextSize = 20
    phase.Font = Enum.Font.GothamBold
    phase.Parent = RoundTable
end

function GameUI.CreateVotingPanel()
    VotingPanel = Instance.new("Frame")
    VotingPanel.Name = "VotingPanel"
    VotingPanel.Size = UDim2.new(0.3, 0, 0.5, 0)
    VotingPanel.Position = UDim2.new(0.35, 0, 0.25, 0)
    VotingPanel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    VotingPanel.BackgroundTransparency = 0.1
    VotingPanel.Visible = false
    VotingPanel.Parent = MainScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = VotingPanel
    
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundTransparency = 1
    title.Text = "🗳️ VOTE TO BANISH"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 24
    title.Font = Enum.Font.GothamBold
    title.Parent = VotingPanel
    
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "PlayerList"
    scroll.Size = UDim2.new(0.9, 0, 0.85, 0)
    scroll.Position = UDim2.new(0.05, 0, 0.12, 0)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 6
    scroll.Parent = VotingPanel
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = scroll
end

function GameUI.ShowRoundTable(phase, timeLeft)
    RoundTable.Visible = true
    
    local phaseLabel = RoundTable:FindFirstChild("Phase")
    local minutes = math.floor(timeLeft / 60)
    local seconds = timeLeft % 60
    
    if phase == "discussion" then
        phaseLabel.Text = string.format("Discussion Phase - %d:%02d", minutes, seconds)
    else
        phaseLabel.Text = string.format("VOTING - %d:%02d", minutes, seconds)
    end
end

function GameUI.ShowVotingPanel(alivePlayers)
    VotingPanel.Visible = true
    
    local scroll = VotingPanel:FindFirstChild("PlayerList")
    
    -- Clear existing buttons
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    -- Create vote buttons for each alive player
    for i, playerData in ipairs(alivePlayers) do
        if playerData.Name ~= LocalPlayer.Name then  -- Can't vote for yourself
            local button = Instance.new("TextButton")
            button.Name = playerData.Name
            button.Size = UDim2.new(1, 0, 0, 50)
            button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            button.Text = playerData.Name
            button.TextColor3 = Color3.new(1, 1, 1)
            button.TextSize = 20
            button.Font = Enum.Font.GothamBold
            button.LayoutOrder = i
            button.Parent = scroll
            
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = button
            
            button.MouseButton1Click:Connect(function()
                GameUI.OnVoteClicked(playerData)
            end)
        end
    end
end

function GameUI.OnVoteClicked(targetData)
    -- Visual feedback
    local scroll = VotingPanel:FindFirstChild("PlayerList")
    for _, button in ipairs(scroll:GetChildren()) do
        if button:IsA("TextButton") then
            if button.Name == targetData.Name then
                button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            else
                button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            end
        end
    end
    
    -- Send vote to server
    local Events = ReplicatedStorage:WaitForChild("Events")
    Events.SubmitVote:FireServer(targetData.UserId)
    
    GameUI.ShowNotification("Voted to banish: " .. targetData.Name, 2, Color3.fromRGB(150, 50, 50))
end

function GameUI.HideRoundTable()
    RoundTable.Visible = false
    VotingPanel.Visible = false
end

-- ==================== MURDER SELECT (TRAITORS ONLY) ====================

function GameUI.CreateMurderSelectUI()
    MurderSelect = Instance.new("Frame")
    MurderSelect.Name = "MurderSelect"
    MurderSelect.Size = UDim2.new(0.35, 0, 0.6, 0)
    MurderSelect.Position = UDim2.new(0.325, 0, 0.2, 0)
    MurderSelect.BackgroundColor3 = Color3.fromRGB(60, 20, 20)
    MurderSelect.BackgroundTransparency = 0.1
    MurderSelect.Visible = false
    MurderSelect.Parent = MainScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 15)
    corner.Parent = MurderSelect
    
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundTransparency = 1
    title.Text = "🗡️ SELECT YOUR VICTIMS"
    title.TextColor3 = Color3.fromRGB(255, 100, 100)
    title.TextSize = 24
    title.Font = Enum.Font.GothamBlack
    title.Parent = MurderSelect
    
    local subtitle = Instance.new("TextLabel")
    subtitle.Name = "Subtitle"
    subtitle.Size = UDim2.new(1, 0, 0.05, 0)
    subtitle.Position = UDim2.new(0, 0, 0.1, 0)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Choose 2 faithful to murder"
    subtitle.TextColor3 = Color3.fromRGB(200, 150, 150)
    subtitle.TextSize = 16
    subtitle.Font = Enum.Font.Gotham
    subtitle.Parent = MurderSelect
    
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "TargetList"
    scroll.Size = UDim2.new(0.9, 0, 0.8, 0)
    scroll.Position = UDim2.new(0.05, 0, 0.17, 0)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 6
    scroll.Parent = MurderSelect
    
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = scroll
end

function GameUI.ShowMurderSelect(targets, requiredMurders)
    MurderSelect.Visible = true
    
    local scroll = MurderSelect:FindFirstChild("TargetList")
    local subtitle = MurderSelect:FindFirstChild("Subtitle")
    subtitle.Text = "Choose " .. requiredMurders .. " faithful to murder"
    
    -- Clear existing
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    local selectedCount = 0
    local selectedTargets = {}
    
    for i, targetData in ipairs(targets) do
        local button = Instance.new("TextButton")
        button.Name = targetData.Name
        button.Size = UDim2.new(1, 0, 0, 50)
        button.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
        button.Text = targetData.Name .. (targetData.IsImmune and " 🛡️" or "")
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextSize = 20
        button.Font = Enum.Font.GothamBold
        button.LayoutOrder = i
        button.Parent = scroll
        
        if targetData.IsImmune then
            button.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            button.TextColor3 = Color3.fromRGB(100, 100, 100)
        end
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = button
        
        button.MouseButton1Click:Connect(function()
            if targetData.IsImmune then
                GameUI.ShowNotification("That player has immunity!", 2, Color3.fromRGB(100, 100, 50))
                return
            end
            
            if selectedTargets[targetData.UserId] then
                -- Deselect
                selectedTargets[targetData.UserId] = nil
                selectedCount = selectedCount - 1
                button.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
            elseif selectedCount < requiredMurders then
                -- Select
                selectedTargets[targetData.UserId] = true
                selectedCount = selectedCount + 1
                button.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
                
                -- Send to server
                local Events = ReplicatedStorage:WaitForChild("Events")
                Events.TraitorSelectMurder:FireServer(targetData.UserId)
                
                GameUI.ShowNotification("🗡️ Target selected: " .. targetData.Name, 2, Color3.fromRGB(150, 30, 30))
            end
        end)
    end
end

function GameUI.HideMurderSelect()
    MurderSelect.Visible = false
end

-- ==================== GAME OVER ====================

function GameUI.CreateGameOverScreen()
    GameOverScreen = Instance.new("Frame")
    GameOverScreen.Name = "GameOver"
    GameOverScreen.Size = UDim2.new(1, 0, 1, 0)
    GameOverScreen.BackgroundColor3 = Color3.new(0, 0, 0)
    GameOverScreen.BackgroundTransparency = 0.4
    GameOverScreen.Visible = false
    GameOverScreen.Parent = MainScreen
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0.6, 0, 0.7, 0)
    container.Position = UDim2.new(0.2, 0, 0.15, 0)
    container.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    container.Parent = GameOverScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 20)
    corner.Parent = container
    
    local winner = Instance.new("TextLabel")
    winner.Name = "Winner"
    winner.Size = UDim2.new(1, 0, 0.2, 0)
    winner.Position = UDim2.new(0, 0, 0.05, 0)
    winner.BackgroundTransparency = 1
    winner.Text = "FAITHFUL WIN!"
    winner.TextColor3 = Color3.fromRGB(100, 200, 100)
    winner.TextSize = 56
    winner.Font = Enum.Font.GothamBlack
    winner.Parent = container
    
    local goldInfo = Instance.new("TextLabel")
    goldInfo.Name = "GoldInfo"
    goldInfo.Size = UDim2.new(1, 0, 0.1, 0)
    goldInfo.Position = UDim2.new(0, 0, 0.25, 0)
    goldInfo.BackgroundTransparency = 1
    goldInfo.Text = "💰 500 Gold each!"
    goldInfo.TextColor3 = Color3.fromRGB(255, 215, 0)
    goldInfo.TextSize = 32
    goldInfo.Font = Enum.Font.GothamBold
    goldInfo.Parent = container
    
    local roleReveal = Instance.new("TextLabel")
    roleReveal.Name = "RoleReveal"
    roleReveal.Size = UDim2.new(0.9, 0, 0.5, 0)
    roleReveal.Position = UDim2.new(0.05, 0, 0.4, 0)
    roleReveal.BackgroundTransparency = 1
    roleReveal.Text = "Roles will appear here..."
    roleReveal.TextColor3 = Color3.new(1, 1, 1)
    roleReveal.TextSize = 18
    roleReveal.Font = Enum.Font.Gotham
    roleReveal.TextWrapped = true
    roleReveal.TextYAlignment = Enum.TextYAlignment.Top
    roleReveal.Parent = container
end

function GameUI.ShowGameOver(gameData)
    GameOverScreen.Visible = true
    
    local container = GameOverScreen:FindFirstChild("Container")
    local winner = container:FindFirstChild("Winner")
    local goldInfo = container:FindFirstChild("GoldInfo")
    local roleReveal = container:FindFirstChild("RoleReveal")
    
    if gameData.traitorsWin then
        winner.Text = "🗡️ TRAITORS WIN! 🗡️"
        winner.TextColor3 = Color3.fromRGB(200, 50, 50)
    else
        winner.Text = "✨ FAITHFUL WIN! ✨"
        winner.TextColor3 = Color3.fromRGB(100, 200, 100)
    end
    
    goldInfo.Text = "💰 " .. gameData.goldPerWinner .. " Gold each!"
    
    -- Build role reveal text
    local roleText = "=== ALL ROLES REVEALED ===\n\n"
    
    roleText = roleText .. "🗡️ TRAITORS:\n"
    for name, info in pairs(gameData.allRoles) do
        if info.role == "Traitor" then
            roleText = roleText .. "• " .. name .. " (" .. info.status .. ")\n"
        end
    end
    
    roleText = roleText .. "\n✨ FAITHFUL:\n"
    for name, info in pairs(gameData.allRoles) do
        if info.role == "Faithful" then
            roleText = roleText .. "• " .. name .. " (" .. info.status .. ")\n"
        end
    end
    
    roleReveal.Text = roleText
end

-- ==================== EVENT CONNECTIONS ====================

function GameUI.ConnectEvents()
    local Events = ReplicatedStorage:WaitForChild("Events")
    
    Events.RoleAssigned.OnClientEvent:Connect(function(roleInfo)
        GameUI.ShowRoleReveal(roleInfo)
    end)
    
    Events.MinigameStarted.OnClientEvent:Connect(function(minigameInfo)
        GameUI.ShowMinigameHUD(minigameInfo)
    end)
    
    Events.MinigameEnded.OnClientEvent:Connect(function(results)
        GameUI.HideMinigameHUD()
        for _, winner in ipairs(results.winners) do
            GameUI.ShowNotification("🛡️ " .. winner.Name .. " won immunity!", 3, Color3.fromRGB(100, 150, 50))
        end
    end)
    
    Events.MurderRevealed.OnClientEvent:Connect(function(data)
        GameUI.ShowNotification("💀 " .. data.victimName .. " was MURDERED!", 5, Color3.fromRGB(150, 30, 30))
    end)
    
    Events.VotingStarted.OnClientEvent:Connect(function(data)
        GameUI.ShowRoundTable(data.phase, data.duration)
        if data.phase == "voting" then
            GameUI.ShowVotingPanel(data.alivePlayers or {})
        end
    end)
    
    Events.BanishmentRevealed.OnClientEvent:Connect(function(data)
        GameUI.HideRoundTable()
        if data.result == "banished" then
            local color = data.wasTraitor and Color3.fromRGB(100, 200, 100) or Color3.fromRGB(200, 100, 100)
            local emoji = data.wasTraitor and "✅" or "❌"
            GameUI.ShowNotification(emoji .. " " .. data.playerName .. " was a " .. data.role .. "!", 5, color)
        elseif data.result == "tie" then
            GameUI.ShowNotification("⚖️ " .. data.message, 4, Color3.fromRGB(150, 150, 50))
        end
    end)
    
    Events.ImmunityGranted.OnClientEvent:Connect(function(data)
        GameUI.ShowNotification("🛡️ " .. data.playerName .. " has immunity!", 3, Color3.fromRGB(100, 150, 50))
    end)
    
    Events.GameEnded.OnClientEvent:Connect(function(gameData)
        GameUI.ShowGameOver(gameData)
    end)
    
    -- Traitor-only events
    Events.TraitorSelectMurder.OnClientEvent:Connect(function(data)
        GameUI.ShowMurderSelect(data.targets, data.requiredMurders)
        
        -- Auto-hide after time limit
        delay(data.timeLimit, function()
            GameUI.HideMurderSelect()
        end)
    end)
    
    Events.TimerUpdate.OnClientEvent:Connect(function(data)
        if data.type == "minigame" then
            GameUI.UpdateMinigameTimer(data.timeLeft)
        elseif data.type == "roundtable" then
            GameUI.ShowRoundTable(data.phase, data.timeLeft)
        end
    end)
end

return GameUI
