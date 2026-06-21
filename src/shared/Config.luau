return {
	MapName = "BankTycoonMap",
	StartingCash = 250,
	ClaimBonusCash = 250,
	BaseIncomePerTick = 10,
	IncomeTickSeconds = 5,
	Upgrades = {
		{
			Id = "LobbyExpansion",
			Name = "Lobby Expansion",
			Price = 100,
			IncomeBonus = 15,
			Description = "Adds the reception desk, chairs, and brighter lighting.",
		},
		{
			Id = "SecurityUpgrade",
			Name = "Security Upgrade",
			Price = 150,
			IncomeBonus = 20,
			Description = "Adds cameras, a guard post, and a stronger front entrance.",
		},
		{
			Id = "VaultUpgrade",
			Name = "Vault Upgrade",
			Price = 250,
			IncomeBonus = 35,
			Description = "Unlocks the vault room and cash storage racks.",
		},
		{
			Id = "OfficeUpgrade",
			Name = "Executive Office",
			Price = 350,
			IncomeBonus = 45,
			Description = "Builds the upstairs office and a second floor lounge.",
		},
		{
			Id = "DriveThruUpgrade",
			Name = "Drive-Thru ATM",
			Price = 450,
			IncomeBonus = 60,
			Description = "Adds the drive-thru lane and a premium ATM kiosk.",
		},
	},
}
