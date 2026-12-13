--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Networking = require(
	"@game/ServerScriptService/Modules/Systems/Core/Networking/Implementation/NetworkingService"
)
local Packets =
	require("@game/ServerScriptService/Modules/Systems/Core/Networking/SystemPackage/Packets")
local ProfileTemplate = require("../SystemPackage/ProfileTemplate")

local Vendor = ReplicatedStorage:WaitForChild("Vendor")
-- luau-lsp cannot resolve a require into a binary .rbxm, so call require through a value.
local import: (ModuleScript) -> any = require :: any
local DataService: any = import(Vendor:WaitForChild("DataService") :: ModuleScript)

local store = DataService({
	template = ProfileTemplate,
	profileStoreIndex = "SleepSimulator",
	-- shortcut: Studio has no DataStore access, so a Studio session uses the mock store.
	useMock = RunService:IsStudio(),
})

local server = store.server

local Module = {}

function Module:GetSnapshot(player: Player): Packets.DataSyncPayload?
	local value = server[player]
	if not value then
		return nil
	end
	return {
		version = value.version(),
		sleepiness = value.sleepiness(),
		fatigue = value.fatigue(),
		coins = value.coins(),
		bedTier = value.bedTier(),
		rebirths = value.rebirths(),
		dreamCatches = value.dreamCatches(),
		stats = {
			totalSleepSeconds = value.stats.totalSleepSeconds(),
			totalDreams = value.stats.totalDreams(),
		},
		updatedAt = value.updatedAt(),
	}
end

function Module:Sync(player: Player)
	local snapshot = Module:GetSnapshot(player)
	if not snapshot then
		return
	end
	Networking:Send(player, "DataSync", snapshot)
end

function Module:Init()
	server.Service:addPlayerRemovingCallback(function(_player: Player, data: any)
		data.updatedAt = os.time()
	end)

	Networking:OnClientToServer("RequestSync", function(player: Player)
		Module:Sync(player)
	end)

	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(function()
			server.Service:waitForData(player)
			Module:Sync(player)
		end)
	end)

	-- shortcut: DataService keeps ProfileStore's private profile table and has no public close
	-- method. ProfileStore only saves on session end, so a shutdown has to end sessions here.
	game:BindToClose(function()
		for _, player in Players:GetPlayers() do
			server.Service:_playerRemoving(player)
		end
	end)
end

return Module
