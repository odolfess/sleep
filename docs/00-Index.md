---
title: Sleep Simulator — Index
type: moc
status: active
milestone: M0
updated: 2026-12-13
tags: [roblox, sleep-simulator, moc]
---

# Sleep Simulator — Index

Roblox experience built on the Crusherfire `roblox-skills` v0.1.7 template: ModuleLoader 4.0.1,
`centau/vide` 0.4.0, Rojo-first, one place (`places/main`).

## Notes

- [[01-GDD-Sleep-Simulator]] — loop, bed tiers, dream-catch minigame, rebirth economy
- [[02-Architecture]] — ModuleLoader graph, DataService schema, NetRay packets, tags, Workspace paths
- [[03-Task-Board]] — M0–M5 milestone checklist

## Repo map

| Path | What lives there |
| --- | --- |
| `places/main/default.project.json` | single Rojo entry point (Packages, Vendor, Workspace, StarterPlayer) |
| `places/main/src/ServerScriptService/Modules/Systems/` | server systems (`LOAD_MODULE` + relocate) |
| `places/main/src/StarterPlayer/StarterPlayerScripts/` | client `Start.client.luau` and client systems |
| `places/main/src/Workspace/` | committed geometry (`.model.json`) — beds, zones, arena |
| `places/main/src/ServerScriptService/Tests/Specs/` | Jest specs run in Studio + CI |
| `roblox_packages/` | pesde output (gitignored) |
| `rbxm_packages/` | 5 vendored `.rbxm` packages, mounted at `ReplicatedStorage.Vendor` |
| `docs/` | this vault |
| `tools/ci/` | build, specs, publish Lune scripts |

## Status

- [x] M0 — repo reconciled, packages vendored, vault created
- [ ] M1 — data + networking
- [ ] M2 — sleep loop + HUD
- [ ] M3 — bed tiers
- [ ] M4 — dream-catch minigame
- [ ] M5 — rebirth + polish

See [[03-Task-Board]] for the live checklist.
