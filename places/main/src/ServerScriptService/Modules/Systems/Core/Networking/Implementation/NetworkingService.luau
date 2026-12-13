--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packets = require("../SystemPackage/Packets")

local Vendor = ReplicatedStorage:WaitForChild("Vendor")
-- luau-lsp cannot resolve a require into a binary .rbxm, so call require through a value.
local import: (ModuleScript) -> any = require :: any
local NetRay: any = import(Vendor:WaitForChild("NetRay") :: ModuleScript)

local SERVER_EVENTS =
	{ "RequestSync", "PurchaseBed", "EnterBed", "ExitBed", "ThrowOrb", "CatchOrb" }
local CLIENT_EVENTS = { "DataSync", "SleepState" }

local Module = {}

local events: { [string]: any } = {}

local function register(name: string): any
	local cached = events[name]
	if cached then
		return cached
	end
	local event
	if RunService:IsServer() then
		event = NetRay:RegisterEvent(name)
	else
		-- The remote replicates from the server, so a client may have to wait for it.
		local deadline = os.clock() + 15
		repeat
			event = NetRay:GetEvent(name)
			if not event then
				task.wait(0.1)
			end
		until event ~= nil or os.clock() > deadline
		if not event then
			error(`[Networking] NetRay event "{name}" never replicated`)
		end
	end
	events[name] = event
	return event
end

function Module:OnClientToServer(name: string, handler: (player: Player, payload: any) -> ())
	assert(RunService:IsServer(), "OnClientToServer is server only")
	register(name):OnEvent(function(player: Player, payload: any)
		local ok, err = Packets.ValidateClientToServer(name, payload)
		if not ok then
			warn(`[Networking] dropped "{name}" from {player.Name}: {err}`)
			return
		end
		handler(player, payload)
	end)
end

function Module:OnServerToClient(name: string, handler: (payload: any) -> ())
	register(name):OnEvent(function(payload: any)
		handler(payload)
	end)
end

function Module:Send(player: Player, name: string, payload: any)
	register(name):FireClient(player, payload)
end

function Module:SendAll(name: string, payload: any)
	register(name):FireAllClients(payload)
end

function Module:SendToServer(name: string, payload: any)
	assert(not RunService:IsServer(), "SendToServer is client only")
	register(name):FireServer(payload)
end

function Module:Init()
	if RunService:IsServer() then
		for _, name in SERVER_EVENTS do
			register(name)
		end
		for _, name in CLIENT_EVENTS do
			register(name)
		end
	end
end

return Module
