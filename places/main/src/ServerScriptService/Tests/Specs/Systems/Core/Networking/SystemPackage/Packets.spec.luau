--!strict

local JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

local Packets =
	require("@game/ServerScriptService/Modules/Systems/Core/Networking/SystemPackage/Packets")

describe("Packets", function()
	it("accepts a well formed PurchaseBed", function()
		expect(Packets.ValidateClientToServer("PurchaseBed", { tier = 2 })).toBe(true)
	end)

	it("rejects a string tier", function()
		expect(Packets.ValidateClientToServer("PurchaseBed", { tier = "2" })).toBe(false)
	end)

	it("rejects an unknown packet", function()
		expect(Packets.ValidateClientToServer("GiveCoins", { coins = 999 })).toBe(false)
	end)

	it("rejects a server packet sent from a client", function()
		expect(Packets.ValidateClientToServer("DataSync", { coins = 999 })).toBe(false)
	end)

	it("rejects a partial DataSync snapshot", function()
		expect(Packets.ValidateServerToClient("DataSync", { coins = 10 })).toBe(false)
	end)
end)
