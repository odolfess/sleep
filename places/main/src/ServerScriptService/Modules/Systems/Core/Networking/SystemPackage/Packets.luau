--!strict

local t: any = require("@game/ReplicatedStorage/Packages/t")

local Packets = {}

export type DataSyncPayload = {
	version: number,
	sleepiness: number,
	fatigue: number,
	coins: number,
	bedTier: number,
	rebirths: number,
	dreamCatches: number,
	stats: { totalSleepSeconds: number, totalDreams: number },
	updatedAt: number,
}

Packets.ClientToServer = {
	RequestSync = t.strictInterface({}),
	PurchaseBed = t.strictInterface({ tier = t.number }),
	EnterBed = t.strictInterface({}),
	ExitBed = t.strictInterface({}),
	ThrowOrb = t.strictInterface({ windowId = t.string }),
	CatchOrb = t.strictInterface({ windowId = t.string, orbId = t.string }),
}

Packets.ServerToClient = {
	DataSync = t.strictInterface({
		version = t.number,
		sleepiness = t.number,
		fatigue = t.number,
		coins = t.number,
		bedTier = t.number,
		rebirths = t.number,
		dreamCatches = t.number,
		stats = t.strictInterface({ totalSleepSeconds = t.number, totalDreams = t.number }),
		updatedAt = t.number,
	}),
	SleepState = t.strictInterface({
		asleep = t.boolean,
		sleepiness = t.number,
		rate = t.number,
	}),
}

local clientToServer = Packets.ClientToServer :: { [string]: any }
local serverToClient = Packets.ServerToClient :: { [string]: any }

-- Packets are the trust boundary: a payload failing its validator never reaches a handler.
function Packets.ValidateClientToServer(name: string, payload: any): (boolean, string?)
	local validator = clientToServer[name]
	if not validator then
		return false, `unknown packet "{name}"`
	end
	return validator(payload)
end

function Packets.ValidateServerToClient(name: string, payload: any): (boolean, string?)
	local validator = serverToClient[name]
	if not validator then
		return false, `unknown packet "{name}"`
	end
	return validator(payload)
end

return Packets
