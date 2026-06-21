# Bank Tycoon Example

This repo is a filesystem-first Roblox prototype for a bank tycoon map.

What is in source:

- A Rojo project file in `default.project.json`
- Shared upgrade data in `src/shared/Config.luau`
- A server-side map builder in `src/server/MapBuilder.luau`
- A tycoon controller in `src/server/TycoonService.luau`
- A simple HUD in `src/client/Hud.client.luau`

How to iterate outside Roblox Studio:

1. Install Rojo.
2. Run `rojo serve`.
3. Open the generated place in Roblox Studio or sync with the Rojo plugin.
4. Use Studio only for final playtesting and visual tuning.

The prototype is a single-bank tycoon:

- Claim the front desk to become the owner.
- Buy upgrades with cash.
- Each unlock reveals new bank geometry and increases passive income.

Suggested next steps:

- Replace the procedural map with exported art assets from Blender when you want a more polished bank.
- Add save data with DataStoreService once the core progression feels right.
- Split the map into per-player plots if you want true multiplayer tycoon ownership.
