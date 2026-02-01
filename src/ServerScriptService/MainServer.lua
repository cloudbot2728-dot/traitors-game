-- MainServer.lua
-- Entry point for server-side game logic

local GameLoop = require(script.Parent:WaitForChild("GameLoop"))

print("========================================")
print("   THE TRAITORS - Server Starting")
print("========================================")

-- Initialize the game
GameLoop.Initialize()

print("Server ready. Waiting for players...")
