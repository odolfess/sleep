--!strict

export type Stats = { totalSleepSeconds: number, totalDreams: number }

export type Profile = {
	version: number,
	sleepiness: number,
	fatigue: number,
	coins: number,
	bedTier: number,
	rebirths: number,
	dreamCatches: number,
	stats: Stats,
	updatedAt: number,
}

-- DataService reconciles this template on join, so new keys appear in existing saves.
local Template: Profile = {
	version = 1,
	sleepiness = 0,
	fatigue = 0,
	coins = 0,
	bedTier = 1,
	rebirths = 0,
	dreamCatches = 0,
	stats = { totalSleepSeconds = 0, totalDreams = 0 },
	updatedAt = 0,
}

return Template
