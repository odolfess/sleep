--!strict

local Networking = require(
	"@game/ServerScriptService/Modules/Systems/Core/Networking/Implementation/NetworkingService"
)
local Packets =
	require("@game/ServerScriptService/Modules/Systems/Core/Networking/SystemPackage/Packets")

export type Snapshot = Packets.DataSyncPayload

local Module = {}

local snapshot: Snapshot? = nil
local changedEvent = Instance.new("BindableEvent")

Module.Changed = changedEvent.Event :: RBXScriptSignal

function Module:Get(): Snapshot?
	return snapshot
end

function Module:_accept(payload: any)
	local ok, err = Packets.ValidateServerToClient("DataSync", payload)
	if not ok then
		warn(`[PlayerDataClient] dropped a malformed DataSync: {err}`)
		return
	end
	snapshot = payload
	changedEvent:Fire(payload)
end

function Module:Init()
	Networking:OnServerToClient("DataSync", function(payload: any)
		Module:_accept(payload)
	end)

	-- The first snapshot can be fired before this module hooks up, so ask until one lands.
	task.spawn(function()
		for _ = 1, 20 do
			if snapshot then
				return
			end
			Networking:SendToServer("RequestSync", {})
			task.wait(1)
		end
	end)
end

return Module
