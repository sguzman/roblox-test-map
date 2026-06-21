local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local MapBuilder = {}

local COLORS = {
	Grass = Color3.fromRGB(92, 140, 84),
	Road = Color3.fromRGB(48, 48, 52),
	Concrete = Color3.fromRGB(204, 200, 192),
	BankBody = Color3.fromRGB(245, 240, 226),
	BankTrim = Color3.fromRGB(77, 106, 88),
	Glass = Color3.fromRGB(174, 218, 235),
	Wood = Color3.fromRGB(124, 88, 61),
	Metal = Color3.fromRGB(117, 123, 132),
	Gold = Color3.fromRGB(214, 177, 93),
	Dark = Color3.fromRGB(36, 40, 48),
	Cash = Color3.fromRGB(95, 153, 88),
}

local function createPart(parent, name, size, cframe, color, material, transparency)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Transparency = transparency or 0
	part.Parent = parent
	return part
end

local function createModel(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

local function createSpawn(parent, position)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "BankSpawn"
	spawnLocation.Size = Vector3.new(8, 1, 8)
	spawnLocation.CFrame = CFrame.new(position)
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.AllowTeamChangeOnTouch = false
	spawnLocation.Duration = 0
	spawnLocation.Material = Enum.Material.SmoothPlastic
	spawnLocation.Color = COLORS.Gold
	spawnLocation.Parent = parent
	return spawnLocation
end

local function storeOriginalState(model)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc:SetAttribute("OriginalTransparency", desc.Transparency)
			desc:SetAttribute("OriginalCanCollide", desc.CanCollide)
			desc:SetAttribute("OriginalCanTouch", desc.CanTouch)
			desc:SetAttribute("OriginalCanQuery", desc.CanQuery)
		end
	end
end

local function setModelVisible(model, visible)
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") then
			local originalTransparency = desc:GetAttribute("OriginalTransparency")
			local originalCanCollide = desc:GetAttribute("OriginalCanCollide")
			local originalCanTouch = desc:GetAttribute("OriginalCanTouch")
			local originalCanQuery = desc:GetAttribute("OriginalCanQuery")

			desc.Transparency = visible and (originalTransparency or 0) or 1
			desc.CanCollide = visible and (originalCanCollide ~= false) or false
			desc.CanTouch = visible and (originalCanTouch ~= false) or false
			desc.CanQuery = visible and (originalCanQuery ~= false) or false
		elseif desc:IsA("Decal") or desc:IsA("Texture") then
			desc.Transparency = visible and 0 or 1
		elseif desc:IsA("SurfaceGui") then
			desc.Enabled = visible
		end
	end
end

local function addCornerPillar(parent, position, height, color)
	return createPart(
		parent,
		"Pillar",
		Vector3.new(3, height, 3),
		CFrame.new(position + Vector3.new(0, height / 2, 0)),
		color,
		Enum.Material.Concrete
	)
end

local function buildBankShell(parent)
	local model = createModel(parent, "BankShell")

	createPart(model, "Floor", Vector3.new(132, 2, 92), CFrame.new(0, 1, 0), COLORS.Concrete, Enum.Material.Concrete)
	createPart(model, "Roof", Vector3.new(132, 2, 92), CFrame.new(0, 26, 0), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "BackWall", Vector3.new(132, 24, 3), CFrame.new(0, 14, -44.5), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "LeftWall", Vector3.new(3, 24, 92), CFrame.new(-64.5, 14, 0), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "RightWall", Vector3.new(3, 24, 92), CFrame.new(64.5, 14, 0), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "FrontLeftWall", Vector3.new(36, 24, 3), CFrame.new(-46, 14, 44.5), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "FrontRightWall", Vector3.new(36, 24, 3), CFrame.new(46, 14, 44.5), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(model, "FrontBeam", Vector3.new(8, 6, 6), CFrame.new(0, 21, 44.5), COLORS.BankTrim, Enum.Material.SmoothPlastic)
	createPart(model, "LeftColumn", Vector3.new(4, 24, 4), CFrame.new(-36, 14, 42), COLORS.BankTrim, Enum.Material.SmoothPlastic)
	createPart(model, "RightColumn", Vector3.new(4, 24, 4), CFrame.new(36, 14, 42), COLORS.BankTrim, Enum.Material.SmoothPlastic)
	createPart(model, "FrontAwnings", Vector3.new(44, 1, 10), CFrame.new(0, 24, 40), COLORS.Dark, Enum.Material.Metal)

	local glassDoor = createPart(model, "GlassDoor", Vector3.new(14, 14, 1), CFrame.new(0, 8, 44.2), COLORS.Glass, Enum.Material.Glass, 0.25)
	glassDoor.CanCollide = true

	local signBase = createPart(model, "SignBase", Vector3.new(36, 5, 2), CFrame.new(0, 29.5, 44.8), COLORS.Dark, Enum.Material.SmoothPlastic)
	local signPlate = createPart(model, "SignPlate", Vector3.new(32, 3, 1), CFrame.new(0, 29.5, 45.5), COLORS.Gold, Enum.Material.SmoothPlastic)

	local bankName = Instance.new("BillboardGui")
	bankName.Name = "BankName"
	bankName.Size = UDim2.fromOffset(300, 100)
	bankName.StudsOffset = Vector3.new(0, 1, 0)
	bankName.AlwaysOnTop = true
	bankName.Parent = signPlate

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.Text = "BANK TYCOON"
	label.TextColor3 = Color3.fromRGB(30, 28, 25)
	label.TextScaled = true
	label.Parent = bankName

	addCornerPillar(model, Vector3.new(-61, 1, -41), 25, COLORS.BankTrim)
	addCornerPillar(model, Vector3.new(61, 1, -41), 25, COLORS.BankTrim)
	addCornerPillar(model, Vector3.new(-61, 1, 41), 25, COLORS.BankTrim)
	addCornerPillar(model, Vector3.new(61, 1, 41), 25, COLORS.BankTrim)

	local lobby = createModel(model, "Lobby")
	createPart(lobby, "LobbyFloor", Vector3.new(52, 1, 28), CFrame.new(-4, 2.5, 18), COLORS.Concrete, Enum.Material.Concrete)
	createPart(lobby, "ReceptionDesk", Vector3.new(18, 6, 5), CFrame.new(-16, 5, 27), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(lobby, "WaitingBench", Vector3.new(10, 2, 3), CFrame.new(2, 4, 22), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(lobby, "WaitingBenchTwo", Vector3.new(10, 2, 3), CFrame.new(14, 4, 22), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(lobby, "QueueDivider", Vector3.new(1, 5, 16), CFrame.new(-2, 4.5, 20), COLORS.BankTrim, Enum.Material.Metal)
	createPart(lobby, "TellerGlass", Vector3.new(1, 8, 18), CFrame.new(-16, 8, 18), COLORS.Glass, Enum.Material.Glass, 0.35)
	createPart(lobby, "ATM", Vector3.new(5, 8, 4), CFrame.new(25, 6, 29), COLORS.Dark, Enum.Material.Metal)
	createPart(lobby, "FloorStripe", Vector3.new(38, 0.2, 1), CFrame.new(0, 2.05, 31), COLORS.Gold, Enum.Material.SmoothPlastic)

	local securityBase = createModel(model, "SecurityBase")
	createPart(securityBase, "MonitorDesk", Vector3.new(12, 4, 5), CFrame.new(24, 4, -10), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(securityBase, "SecurityScreen", Vector3.new(7, 4, 1), CFrame.new(24, 7, -12), COLORS.Metal, Enum.Material.SmoothPlastic)
	createPart(securityBase, "CameraPoleLeft", Vector3.new(1, 18, 1), CFrame.new(-58, 10, 38), COLORS.Dark, Enum.Material.Metal)
	createPart(securityBase, "CameraPoleRight", Vector3.new(1, 18, 1), CFrame.new(58, 10, 38), COLORS.Dark, Enum.Material.Metal)
	createPart(securityBase, "SecurityArch", Vector3.new(18, 1, 3), CFrame.new(0, 3, 39), COLORS.Metal, Enum.Material.Metal)

	local vaultBase = createModel(model, "VaultBase")
	createPart(vaultBase, "VaultRoomFloor", Vector3.new(28, 1, 22), CFrame.new(27, 2.5, -28), COLORS.Concrete, Enum.Material.Concrete)
	createPart(vaultBase, "VaultWall", Vector3.new(24, 16, 2), CFrame.new(27, 10, -39), COLORS.Metal, Enum.Material.Metal)
	createPart(vaultBase, "VaultSideLeft", Vector3.new(2, 16, 22), CFrame.new(15, 10, -28), COLORS.Metal, Enum.Material.Metal)
	createPart(vaultBase, "VaultSideRight", Vector3.new(2, 16, 22), CFrame.new(39, 10, -28), COLORS.Metal, Enum.Material.Metal)
	createPart(vaultBase, "VaultCeiling", Vector3.new(28, 1, 22), CFrame.new(27, 18, -28), COLORS.Metal, Enum.Material.Metal)
	createPart(vaultBase, "VaultDoor", Vector3.new(10, 12, 2), CFrame.new(27, 8, -39), COLORS.Dark, Enum.Material.Metal)
	createPart(vaultBase, "CashRack", Vector3.new(14, 4, 3), CFrame.new(22, 4, -22), COLORS.Cash, Enum.Material.WoodPlanks)
	createPart(vaultBase, "CashRackTwo", Vector3.new(14, 4, 3), CFrame.new(32, 4, -22), COLORS.Cash, Enum.Material.WoodPlanks)

	local officeBase = createModel(model, "OfficeBase")
	createPart(officeBase, "OfficeFloor", Vector3.new(30, 1, 20), CFrame.new(-32, 15.5, -24), COLORS.Concrete, Enum.Material.Concrete)
	createPart(officeBase, "OfficeWallBack", Vector3.new(30, 12, 2), CFrame.new(-32, 21, -34), COLORS.BankBody, Enum.Material.SmoothPlastic)
	createPart(officeBase, "OfficeDesk", Vector3.new(10, 4, 6), CFrame.new(-40, 18, -20), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(officeBase, "OfficeChair", Vector3.new(3, 4, 3), CFrame.new(-31, 18, -18), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(officeBase, "OfficeLamp", Vector3.new(1, 4, 1), CFrame.new(-36, 21, -23), COLORS.Gold, Enum.Material.Neon)

	local driveThruBase = createModel(model, "DriveThruBase")
	createPart(driveThruBase, "Lane", Vector3.new(18, 1, 58), CFrame.new(82, 1.5, -2), COLORS.Road, Enum.Material.Asphalt)
	createPart(driveThruBase, "LaneCanopy", Vector3.new(18, 1, 14), CFrame.new(82, 12, -18), COLORS.BankTrim, Enum.Material.SmoothPlastic)
	createPart(driveThruBase, "ATMBooth", Vector3.new(6, 8, 5), CFrame.new(92, 5, -3), COLORS.Dark, Enum.Material.Metal)
	createPart(driveThruBase, "DriveThruWall", Vector3.new(2, 10, 40), CFrame.new(73, 6, -2), COLORS.BankBody, Enum.Material.SmoothPlastic)

	storeOriginalState(model)
	return model
end

local function createRoad(parent)
	local road = createModel(parent, "Road")
	createPart(road, "MainRoad", Vector3.new(240, 1, 24), CFrame.new(0, 0.5, 72), COLORS.Road, Enum.Material.Asphalt)
	createPart(road, "ParkingStrip", Vector3.new(120, 1, 18), CFrame.new(0, 0.5, 50), COLORS.Dark, Enum.Material.Asphalt)
	createPart(road, "Sidewalk", Vector3.new(144, 1, 10), CFrame.new(0, 0.5, 34), COLORS.Concrete, Enum.Material.Concrete)
	return road
end

local function buildUpgradePad(parent, name, position, price)
	local pad = createModel(parent, name .. "Pad")
	local base = createPart(pad, "Base", Vector3.new(11, 1, 11), CFrame.new(position), COLORS.Dark, Enum.Material.SmoothPlastic)
	base.Material = Enum.Material.SmoothPlastic
	local plate = createPart(pad, "Plate", Vector3.new(9, 0.4, 9), CFrame.new(position + Vector3.new(0, 0.7, 0)), COLORS.Gold, Enum.Material.Neon)
	plate.CanCollide = false

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "PromptBillboard"
	billboard.Size = UDim2.fromOffset(240, 90)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = plate

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.Text = name .. "\n$" .. tostring(price)
	text.TextColor3 = Color3.fromRGB(255, 248, 222)
	text.TextScaled = true
	text.TextStrokeTransparency = 0.6
	text.Parent = billboard

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Purchase"
	prompt.ObjectText = name
	prompt.HoldDuration = 0.35
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 12
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = base

	return pad, prompt, plate
end

local function buildLobbyExpansion(parent)
	local model = createModel(parent, "LobbyExpansionVisuals")
	createPart(model, "ReceptionLight", Vector3.new(1, 8, 1), CFrame.new(-16, 18, 24), COLORS.Gold, Enum.Material.Neon)
	createPart(model, "ReceptionLightTwo", Vector3.new(1, 8, 1), CFrame.new(-6, 18, 24), COLORS.Gold, Enum.Material.Neon)
	createPart(model, "ReceptionDeskTop", Vector3.new(18, 1, 6), CFrame.new(-16, 7, 27), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(model, "ReceptionDeskFront", Vector3.new(18, 4, 1), CFrame.new(-16, 5.5, 24.5), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(model, "ReceptionChair", Vector3.new(3, 3, 3), CFrame.new(-10, 4.5, 22), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(model, "ReceptionChairTwo", Vector3.new(3, 3, 3), CFrame.new(-4, 4.5, 22), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(model, "LobbyPlant", Vector3.new(3, 6, 3), CFrame.new(8, 5, 27), COLORS.Grass, Enum.Material.Grass)
	createPart(model, "LobbyPlantPot", Vector3.new(4, 2, 4), CFrame.new(8, 2.5, 27), COLORS.Dark, Enum.Material.SmoothPlastic)
	storeOriginalState(model)
	return model
end

local function buildSecurityUpgrade(parent)
	local model = createModel(parent, "SecurityUpgradeVisuals")
	createPart(model, "SecurityDeskTop", Vector3.new(12, 1, 5), CFrame.new(24, 5, -10), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(model, "SecurityMonitor", Vector3.new(4, 3, 1), CFrame.new(22, 7, -11), COLORS.Metal, Enum.Material.SmoothPlastic)
	createPart(model, "SecurityMonitorTwo", Vector3.new(4, 3, 1), CFrame.new(26, 7, -11), COLORS.Metal, Enum.Material.SmoothPlastic)
	createPart(model, "CameraLeft", Vector3.new(1, 1, 1), CFrame.new(-58, 18, 36), COLORS.Gold, Enum.Material.Neon)
	createPart(model, "CameraRight", Vector3.new(1, 1, 1), CFrame.new(58, 18, 36), COLORS.Gold, Enum.Material.Neon)
	createPart(model, "EntryScanner", Vector3.new(4, 7, 1), CFrame.new(0, 6, 39), COLORS.Gold, Enum.Material.Neon)
	storeOriginalState(model)
	return model
end

local function buildVaultUpgrade(parent)
	local model = createModel(parent, "VaultUpgradeVisuals")
	createPart(model, "VaultWheel", Vector3.new(2, 10, 2), CFrame.new(27, 8, -37), COLORS.Gold, Enum.Material.Metal)
	createPart(model, "VaultRim", Vector3.new(8, 10, 1), CFrame.new(27, 8, -38), COLORS.Dark, Enum.Material.Metal)
	createPart(model, "CashStackOne", Vector3.new(6, 2, 3), CFrame.new(21, 4, -18), COLORS.Cash, Enum.Material.WoodPlanks)
	createPart(model, "CashStackTwo", Vector3.new(6, 2, 3), CFrame.new(30, 4, -18), COLORS.Cash, Enum.Material.WoodPlanks)
	createPart(model, "VaultShelf", Vector3.new(12, 4, 2), CFrame.new(27, 6, -24), COLORS.Metal, Enum.Material.Metal)
	storeOriginalState(model)
	return model
end

local function buildOfficeUpgrade(parent)
	local model = createModel(parent, "OfficeUpgradeVisuals")
	createPart(model, "Stairs", Vector3.new(10, 12, 4), CFrame.new(-18, 8, -8), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(model, "UpperFloor", Vector3.new(34, 1, 20), CFrame.new(-32, 27, -24), COLORS.Concrete, Enum.Material.Concrete)
	createPart(model, "OfficeSofa", Vector3.new(8, 3, 4), CFrame.new(-44, 16, -26), COLORS.Dark, Enum.Material.SmoothPlastic)
	createPart(model, "OfficeTable", Vector3.new(8, 1, 5), CFrame.new(-39, 17, -24), COLORS.Wood, Enum.Material.WoodPlanks)
	createPart(model, "OfficeFiling", Vector3.new(4, 8, 4), CFrame.new(-26, 19, -30), COLORS.Metal, Enum.Material.Metal)
	createPart(model, "OfficeWindow", Vector3.new(14, 8, 1), CFrame.new(-32, 22, -34), COLORS.Glass, Enum.Material.Glass, 0.35)
	storeOriginalState(model)
	return model
end

local function buildDriveThruUpgrade(parent)
	local model = createModel(parent, "DriveThruUpgradeVisuals")
	createPart(model, "DriveCanopyRoof", Vector3.new(22, 1, 16), CFrame.new(82, 13, -18), COLORS.BankTrim, Enum.Material.SmoothPlastic)
	createPart(model, "DriveCanopySupportLeft", Vector3.new(1, 14, 1), CFrame.new(74, 7, -18), COLORS.Metal, Enum.Material.Metal)
	createPart(model, "DriveCanopySupportRight", Vector3.new(1, 14, 1), CFrame.new(90, 7, -18), COLORS.Metal, Enum.Material.Metal)
	createPart(model, "DriveATM", Vector3.new(6, 10, 5), CFrame.new(92, 6, -3), COLORS.Dark, Enum.Material.Metal)
	createPart(model, "DriveLaneStripe", Vector3.new(18, 0.2, 1), CFrame.new(82, 1.1, 8), COLORS.Gold, Enum.Material.Neon)
	storeOriginalState(model)
	return model
end

local function setVisualsVisible(model, visible)
	setModelVisible(model, visible)
end

function MapBuilder.build()
	local existing = Workspace:FindFirstChild(Config.MapName)
	if existing then
		existing:Destroy()
	end

	local map = createModel(Workspace, Config.MapName)
	map:SetAttribute("OwnerUserId", 0)
	map:SetAttribute("OwnerName", "")

	local baseplate = createPart(map, "Baseplate", Vector3.new(320, 2, 320), CFrame.new(0, -1, 0), COLORS.Grass, Enum.Material.Grass)
	baseplate.Name = "Ground"
	createRoad(map)
	createSpawn(map, Vector3.new(-40, 3, 80))
	buildBankShell(map)

	local upgradeRoot = createModel(map, "UpgradeRoot")
	local claimPadModel, claimPrompt = buildUpgradePad(upgradeRoot, "Claim Bank", Vector3.new(0, 1.5, 56), 0)
	claimPrompt.ActionText = "Claim"
	claimPrompt.ObjectText = "Front Desk"
	claimPrompt.HoldDuration = 0.15
	claimPrompt.MaxActivationDistance = 18
	claimPadModel.Name = "ClaimPad"
	claimPadModel:SetAttribute("IsClaimPad", true)
	local claimClick = Instance.new("ClickDetector")
	claimClick.MaxActivationDistance = 24
	claimClick.Parent = claimPadModel:WaitForChild("Base")
	local claimBeacon = createPart(map, "ClaimBeacon", Vector3.new(4, 14, 4), CFrame.new(0, 8, 51), COLORS.Gold, Enum.Material.Neon)
	claimBeacon.CanCollide = false
	local claimSign = Instance.new("BillboardGui")
	claimSign.Name = "ClaimSign"
	claimSign.Size = UDim2.fromOffset(240, 100)
	claimSign.StudsOffset = Vector3.new(0, 7, 0)
	claimSign.AlwaysOnTop = true
	claimSign.Parent = claimBeacon
	local claimSignLabel = Instance.new("TextLabel")
	claimSignLabel.BackgroundTransparency = 1
	claimSignLabel.Size = UDim2.fromScale(1, 1)
	claimSignLabel.Font = Enum.Font.GothamBlack
	claimSignLabel.Text = "CLAIM BANK"
	claimSignLabel.TextColor3 = Color3.fromRGB(255, 248, 222)
	claimSignLabel.TextScaled = true
	claimSignLabel.TextStrokeTransparency = 0.4
	claimSignLabel.Parent = claimSign

	local upgradeDefinitions = {}
	local visualBuilders = {
		LobbyExpansion = buildLobbyExpansion,
		SecurityUpgrade = buildSecurityUpgrade,
		VaultUpgrade = buildVaultUpgrade,
		OfficeUpgrade = buildOfficeUpgrade,
		DriveThruUpgrade = buildDriveThruUpgrade,
	}

	for index, def in ipairs(Config.Upgrades) do
		local xOffset = 20 + ((index - 1) * 22)
		local yOffset = 1.5
		local zOffset = 88
		local padModel, prompt, plate = buildUpgradePad(upgradeRoot, def.Name, Vector3.new(xOffset, yOffset, zOffset), def.Price)
		padModel.Name = def.Id .. "Pad"

		local visualBuilder = visualBuilders[def.Id]
		local visualModel = visualBuilder and visualBuilder(map) or createModel(map, def.Id .. "Visuals")
		setVisualsVisible(visualModel, false)

		plate.Color = COLORS.Gold
		prompt.Enabled = false

		upgradeDefinitions[index] = {
			Id = def.Id,
			Name = def.Name,
			Price = def.Price,
			IncomeBonus = def.IncomeBonus,
			Description = def.Description,
			Pad = padModel,
			Prompt = prompt,
			VisualModel = visualModel,
			Unlocked = false,
		}
	end

	local summaryBoard = createPart(map, "ProgressBoard", Vector3.new(36, 18, 2), CFrame.new(0, 12, 69), COLORS.Dark, Enum.Material.SmoothPlastic)
	local ui = Instance.new("SurfaceGui")
	ui.Face = Enum.NormalId.Front
	ui.AlwaysOnTop = true
	ui.Parent = summaryBoard
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Size = UDim2.fromScale(1, 1)
	text.Font = Enum.Font.GothamBold
	text.TextColor3 = Color3.fromRGB(252, 242, 216)
	text.TextScaled = true
	text.TextWrapped = true
		text.Text = "Claim the glowing pad in front of the bank to unlock upgrades."
	text.Parent = ui

	Lighting.Technology = Enum.Technology.Future
	Lighting.ClockTime = 15.75
	Lighting.Brightness = 2
	Lighting.EnvironmentDiffuseScale = 0.25
	Lighting.EnvironmentSpecularScale = 0.8
	Lighting.Ambient = Color3.fromRGB(90, 94, 104)
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 123, 138)

	return {
		Root = map,
		ClaimPrompt = claimPrompt,
		ClaimClick = claimClick,
		ClaimStatusText = claimSignLabel,
		UpgradeDefinitions = upgradeDefinitions,
		SetVisualsVisible = setVisualsVisible,
		ProgressText = text,
	}
end

return MapBuilder
