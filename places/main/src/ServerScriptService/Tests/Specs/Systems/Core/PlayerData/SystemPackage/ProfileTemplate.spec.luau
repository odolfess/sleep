--!strict

local JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
local describe = JestGlobals.describe
local expect = JestGlobals.expect
local it = JestGlobals.it

local Packets =
	require("@game/ServerScriptService/Modules/Systems/Core/Networking/SystemPackage/Packets")
local ProfileTemplate = require(
	"@game/ServerScriptService/Modules/Systems/Core/PlayerData/SystemPackage/ProfileTemplate"
)

describe("ProfileTemplate", function()
	it("starts with expected defaults and validates as a DataSync snapshot", function()
		expect(ProfileTemplate.version).toBe(1)
		expect(ProfileTemplate.bedTier).toBe(1)
		expect(ProfileTemplate.coins).toBe(0)
		expect(ProfileTemplate.stats.totalDreams).toBe(0)
		expect(Packets.ValidateServerToClient("DataSync", ProfileTemplate)).toBe(true)
	end)
end)
