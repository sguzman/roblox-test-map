local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))

local TycoonService = {}

local state = {
	owner = nil,
	map = nil,
	upgrades = {},
}

local function getLeaderValue(player, name)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return nil
	end

	return leaderstats:FindFirstChild(name)
end

local function setPromptLabel(prompt, unlocked, price)
	if unlocked then
		prompt.ActionText = "Purchased"
		prompt.ObjectText = "Unlocked"
	else
		prompt.ActionText = "Purchase"
		prompt.ObjectText = "$" .. tostring(price)
	end
end

local function setUpgradeVisible(upgrade, visible)
	if upgrade.VisualModel then
		state.map.SetVisualsVisible(upgrade.VisualModel, visible)
	end
	upgrade.Pad.Base.Color = visible and Color3.fromRGB(69, 156, 94) or Color3.fromRGB(36, 40, 48)
	upgrade.Pad.Plate.Color = visible and Color3.fromRGB(116, 197, 124) or Color3.fromRGB(214, 177, 93)
	upgrade.Prompt.Enabled = not visible
	setPromptLabel(upgrade.Prompt, visible, upgrade.Price)
	upgrade.Unlocked = visible
end

local function updateProgressText()
	if not state.map or not state.map.ProgressText then
		return
	end

	if not state.owner then
		state.map.ProgressText.Text = "Claim the bank to unlock upgrades."
		return
	end

	local ownerName = state.owner.Name
	local unlockedCount = 0
	for _, upgrade in ipairs(state.upgrades) do
		if upgrade.Unlocked then
			unlockedCount += 1
		end
	end

	state.map.ProgressText.Text = "Owner: " .. ownerName .. "\nUnlocked: " .. tostring(unlockedCount) .. "/" .. tostring(#state.upgrades)
end

local function resetTycoon()
	state.owner = nil
	if state.map then
		state.map.Root:SetAttribute("OwnerUserId", 0)
		state.map.Root:SetAttribute("OwnerName", "")
		state.map.ClaimPrompt.Enabled = true
		if state.map.ClaimStatusText then
			state.map.ClaimStatusText.Text = "CLAIM BANK"
		end
		for _, upgrade in ipairs(state.upgrades) do
			setUpgradeVisible(upgrade, false)
		end
	end
	updateProgressText()
end

local function claimBank(player)
	if state.owner then
		return state.owner == player
	end

	state.owner = player
	state.map.Root:SetAttribute("OwnerUserId", player.UserId)
	state.map.Root:SetAttribute("OwnerName", player.Name)
	if state.map.ClaimStatusText then
		state.map.ClaimStatusText.Text = "OWNED BY " .. player.Name
	end

	local cash = getLeaderValue(player, "Cash")
	local income = getLeaderValue(player, "IncomePerTick")
	if cash then
		cash.Value += Config.ClaimBonusCash
	end
	if income then
		income.Value = Config.BaseIncomePerTick
	end

	state.map.ClaimPrompt.Enabled = false

	for _, upgrade in ipairs(state.upgrades) do
		upgrade.Prompt.Enabled = true
	end

	updateProgressText()
	return true
end

local function purchaseUpgrade(player, upgrade)
	if state.owner ~= player then
		return
	end

	if upgrade.Unlocked then
		return
	end

	local cash = getLeaderValue(player, "Cash")
	local income = getLeaderValue(player, "IncomePerTick")
	if not cash or not income then
		return
	end

	if cash.Value < upgrade.Price then
		return
	end

	cash.Value -= upgrade.Price
	income.Value += upgrade.IncomeBonus
	setUpgradeVisible(upgrade, true)
	updateProgressText()
end

local function bindPrompts()
	state.map.ClaimPrompt.Triggered:Connect(function(player)
		claimBank(player)
	end)

	state.map.ClaimClick.MouseClick:Connect(function(player)
		claimBank(player)
	end)

	for _, upgrade in ipairs(state.upgrades) do
		setPromptLabel(upgrade.Prompt, upgrade.Unlocked, upgrade.Price)
		upgrade.Prompt.Enabled = false
		upgrade.Prompt.Triggered:Connect(function(player)
			purchaseUpgrade(player, upgrade)
		end)
	end
end

local function createLeaderstats(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = Config.StartingCash
	cash.Parent = leaderstats

	local income = Instance.new("IntValue")
	income.Name = "IncomePerTick"
	income.Value = 0
	income.Parent = leaderstats
end

local function startIncomeLoop()
	task.spawn(function()
		while true do
			task.wait(Config.IncomeTickSeconds)
			local owner = state.owner
			if owner and owner.Parent then
				local income = getLeaderValue(owner, "IncomePerTick")
				local cash = getLeaderValue(owner, "Cash")
				if income and cash then
					cash.Value += income.Value
				end
			end
		end
	end)
end

function TycoonService.start()
	state.map = MapBuilder.build()
	state.upgrades = state.map.UpgradeDefinitions
	bindPrompts()
	updateProgressText()
	startIncomeLoop()

	Players.PlayerAdded:Connect(function(player)
		createLeaderstats(player)

		player.AncestryChanged:Connect(function(_, parent)
			if parent == nil and state.owner == player then
				resetTycoon()
			end
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		if state.owner == player then
			resetTycoon()
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		if not player:FindFirstChild("leaderstats") then
			createLeaderstats(player)
		end
	end
end

return TycoonService
