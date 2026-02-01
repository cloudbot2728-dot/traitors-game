-- MainClient.lua  
-- Entry point for client-side game logic

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Wait for UI module
local GameUI = require(ReplicatedStorage:WaitForChild("GameUI"))

print("========================================")
print("   THE TRAITORS - Client Starting")
print("   Player: " .. Players.LocalPlayer.Name)
print("========================================")

-- Initialize UI
GameUI.Initialize()

print("Client ready!")
