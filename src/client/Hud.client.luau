local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BankTycoonHud"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000
screenGui.Parent = playerGui

local container = Instance.new("Frame")
container.AnchorPoint = Vector2.new(0, 0)
container.Position = UDim2.fromOffset(18, 18)
container.Size = UDim2.fromOffset(280, 140)
container.BackgroundColor3 = Color3.fromRGB(20, 24, 31)
container.BackgroundTransparency = 0.15
container.BorderSizePixel = 0
container.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 16)
corner.Parent = container

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1
stroke.Color = Color3.fromRGB(218, 188, 118)
stroke.Transparency = 0.25
stroke.Parent = container

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 43, 54)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 24, 31)),
})
gradient.Rotation = 90
gradient.Parent = container

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(16, 10)
title.Size = UDim2.fromOffset(200, 28)
title.Font = Enum.Font.GothamBlack
title.Text = "BANK TYCOON"
title.TextColor3 = Color3.fromRGB(248, 237, 210)
title.TextSize = 22
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = container

local function makeLine(y, label, accent)
	local line = Instance.new("TextLabel")
	line.BackgroundTransparency = 1
	line.Position = UDim2.fromOffset(16, y)
	line.Size = UDim2.fromOffset(248, 24)
	line.Font = Enum.Font.GothamSemibold
	line.TextColor3 = accent
	line.TextSize = 18
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.Parent = container
	return line
end

local cashLine = makeLine(44, "Cash", Color3.fromRGB(255, 243, 219))
local incomeLine = makeLine(72, "Income", Color3.fromRGB(173, 229, 165))
local hintLine = makeLine(100, "Hint", Color3.fromRGB(201, 207, 218))
hintLine.TextSize = 14

local cash
local income

local function refresh()
	if cash then
		cashLine.Text = "Cash: $" .. tostring(cash.Value)
	else
		cashLine.Text = "Cash: loading..."
	end

	if income then
		incomeLine.Text = "Income: +" .. tostring(income.Value) .. " / tick"
	else
		incomeLine.Text = "Income: loading..."
	end

	local map = workspace:FindFirstChild("BankTycoonMap")
	if map and map:GetAttribute("OwnerUserId") == player.UserId then
		hintLine.Text = "You own the bank."
		hintLine.TextColor3 = Color3.fromRGB(173, 229, 165)
	else
		hintLine.Text = "Claim the front desk to begin."
		hintLine.TextColor3 = Color3.fromRGB(201, 207, 218)
	end
end

task.defer(refresh)

task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats")
	cash = leaderstats:WaitForChild("Cash")
	income = leaderstats:WaitForChild("IncomePerTick")

	cash.Changed:Connect(refresh)
	income.Changed:Connect(refresh)

	while not workspace:FindFirstChild("BankTycoonMap") do
		task.wait(0.25)
	end
	local map = workspace:WaitForChild("BankTycoonMap")
	map:GetAttributeChangedSignal("OwnerUserId"):Connect(refresh)
	refresh()
end)
