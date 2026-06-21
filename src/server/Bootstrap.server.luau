local StarterPlayer = game:GetService("StarterPlayer")
local TycoonService = require(script.Parent:WaitForChild("TycoonService"))

StarterPlayer.LoadCharacterAppearance = false

TycoonService.start()
