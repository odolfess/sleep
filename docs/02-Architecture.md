---
title: Architecture — Sleep Simulator
type: architecture
status: active
milestone: M0
updated: 2026-12-13
tags: [architecture, rojo, moduleloader, vide, dataservice, netray]
---

# Architecture

Back to [[00-Index]] · design in [[01-GDD-Sleep-Simulator]] · work in [[03-Task-Board]].

## Source of truth

- Rojo project: `places/main/default.project.json` (the only entry point).
- Everything code and geometry lives in Git under `places/main/src/`; Studio MCP authors and verifies,
  but committed files win.
- `ReplicatedStorage.Packages` ← `roblox_packages/` (pesde, gitignored).
- `ReplicatedStorage.Vendor` ← `rbxm_packages/*.rbxm` (5 vendored binary packages, committed).

```jsonc
"ReplicatedStorage": {
  "Packages": { "$path": "../../roblox_packages" },
  "Vendor":   { "$className": "Folder",
    "DataService":          { "$path": "../../rbxm_packages/DataService.rbxm" },
    "NetRay":               { "$path": "../../rbxm_packages/NetRay.rbxm" },
    "SwiftCast":            { "$path": "../../rbxm_packages/SwiftCast.rbxm" },
    "ContextActionUtility": { "$path": "../../rbxm_packages/ContextActionUtility.rbxm" },
    "GoodPool":             { "$path": "../../rbxm_packages/GoodPool.rbxm" } }
}
```

Vendor packages stay outside `roblox_packages/` because `pesde install` owns that folder.

## ModuleLoader 4.0.1

Both `Start.server.luau` and `Start.client.luau` do the same two lines:

```luau
const ModuleLoader = require("@game/ReplicatedStorage/Packages/ModuleLoader")
ModuleLoader.ChangeSettings({ USE_COLLECTION_SERVICE = true })
ModuleLoader.Start()
```

Lifecycle (from the loader's own docs): every module is required, then `:Init()` runs on each, then
`:Start()`, in `LoaderPriority` order (higher first). A yield in `Init`/`Start` blocks every module
after it.

Discovery: the `Modules/Systems` folder carries the `LOAD_MODULE` tag, so every descendant
ModuleScript loads. `RelocateToReplicatedStorage` cascades from that same folder, so server systems
land in `ReplicatedStorage.RELOCATED_MODULES` and clients rebuild the original paths locally.

System layout:

```
Modules/Systems/
  <Category>/<Name>/
    SystemPackage/    -- shared/reusable module(s), relocated, safe for both realms
    Implementation/  -- the loaded entry module (Init/Start), server-only by cascade
```

Attribute contract:

| Attribute | Where | Purpose |
| --- | --- | --- |
| `LOAD_MODULE` (tag) | `Modules/Systems` folder, and client `Modules/Systems` | loader discovery |
| `RelocateToReplicatedStorage` | `Modules/Systems` folder | cascades: modules reach clients |
| `LoaderPriority` | module | ordering, e.g. `PlayerData` 10, `Sleep` 5 |
| `ServerOnly` / `ClientOnly` | module | realm restriction when the cascade is wrong |

## Planned systems

| System | Realm | Path | Responsibility |
| --- | --- | --- | --- |
| `Core/Networking` | shared | `Modules/Systems/Core/Networking/SystemPackage` | NetRay packet definitions, `t` schemas |
| `Core/PlayerData` | server | `Modules/Systems/Core/PlayerData` | DataService load/save/replication |
| `Gameplay/Sleep` | server | `Modules/Systems/Gameplay/Sleep` | sleepiness tick, zone membership, dream windows |
| `Gameplay/Beds` | server | `Modules/Systems/Gameplay/Beds` | tier table, purchase validation |
| `Gameplay/DreamCatch` | server | `Modules/Systems/Gameplay/DreamCatch` | throw/catch authorisation, payout |
| `UI/SleepHud` | client | `StarterPlayerScripts/Modules/Systems/UI/SleepHud` | vide HUD |
| `UI/DreamClient` | client | `StarterPlayerScripts/Modules/Systems/UI/DreamClient` | orb visuals, input, Vide state |

## DataServiceTypedV105 (`ReplicatedStorage.Vendor.DataService`)

One profile per player, server-owned:

```luau
export type Profile = {
  version: number,        -- schema version, migrate on load
  sleepiness: number,     -- 0..100
  coins: number,
  bedTier: number,
  rebirths: number,
  dreamCatches: number,
  stats: { totalSleepSeconds: number, totalDreams: number },
  updatedAt: number,      -- os.time() of last write
}
```

Rules: load on `PlayerAdded`, `:WaitForDataLoaded`, save on `PlayerRemoving` + periodic autosave,
`BindToClose` flush. Never read the profile from a client.

## NetRay packet contracts

Declared once in `Core/Networking/SystemPackage`, validated with `t` on both ends.

| Packet | Direction | Payload | Server check |
| --- | --- | --- | --- |
| `PurchaseBed` | C→S | `{ tier: number }` | `tier == bedTier + 1`, `coins >= cost[tier]` |
| `EnterBed` | C→S | `{}` | character inside a `Bed`/`SleepZone` |
| `ExitBed` | C→S | `{}` | always allowed |
| `ThrowOrb` | C→S | `{ windowId: string }` | window open, owned by sender, anchor in range |
| `CatchOrb` | C→S | `{ windowId: string, orbId: string }` | same window, orb still live, distance ≤ 12 |
| `DataSync` | S→C | `Profile` (read-only copy) | n/a |
| `SleepState` | S→C | `{ asleep: boolean, sleepiness: number, rate: number }` | n/a |
| `DreamWindow` | S→C | `{ windowId: string, anchor: Vector3, endsAt: number }` | n/a |

Client-sent currency, multiplier, timer, or tier values are dropped, not clamped silently: reject and
let the next `DataSync` correct the client.

## Package boundaries

| Package | Where | Use |
| --- | --- | --- |
| `Observers` | server | watch `SleepZone` / `Bed` tag added/removed, tag instance counts |
| `Trove` | both | every connection, instance, task and observer a system creates; `Destroy()` in cleanup |
| `t` | shared | runtime validation at the NetRay boundary and DataService load |
| `ContextActionUtility` | client | one throw/interact action that maps keyboard, gamepad, touch |
| `SwiftCast` | client | orb travel (visual only; server re-simulates) |
| `GoodPool` | client | orb part reuse, no instance churn per throw |
| `vide` | client | reactive HUD (source/effect), server state mirrored into sources |

## Studio contract

Workspace paths the code expects (authored via Studio MCP, committed as `.model.json`):

```
Workspace
  Beds/                 -- Models, tag "Bed", attributes Tier, Multiplier
    Tier1 .. Tier4
  SleepZones/           -- Parts, tag "SleepZone", attribute DrainRate
    BedroomFloor
  DreamArena/           -- tag "DreamArena"; attribute AnchorId
    OrbAnchor           -- Part used as the dream spawn/aim origin
```

| Tag | Instance | Attributes | Read by |
| --- | --- | --- | --- |
| `Bed` | bed Model | `Tier: number`, `Multiplier: number` | `Beds`, `Sleep` |
| `SleepZone` | Part | `DrainRate: number` | `Sleep` |
| `DreamArena` | Model | — | `DreamCatch` |
| `DreamAnchor` | Part | — | `DreamCatch` |

Geometry rule: anything the server reasons about (bed positions, zone volumes, arena anchors) is
committed as `places/main/src/Workspace/*.model.json`; Studio MCP builds/measures it first, then the
values are written to disk, so a fresh `rojo build` reproduces the place.

## Toolchain

| Tool | Role | When |
| --- | --- | --- |
| Rojo + Rojo plugin in Studio | disk → place sync (`rojo serve`) | always |
| Studio MCP | 3D authoring, tags/attributes, playtest, console checks | always |
| `figma-console-mcp` | UI layout and design-token inspection before building `centau/vide` components | M2+, before any `UI/SleepHud` / `UI/DreamClient` layout work |
| [`forma-rust-blender`](https://github.com/Maathony/forma-rust-blender-) | lightweight 3D asset/mesh refinement | **deferred to M5 (Polish)**; not used in M1–M4 |

`docs/` is also the Obsidian vault, exposed as a Windows directory junction at
`C:\Users\Odi\Documents\Vault\fess\Roblox Studio\Sleep Simulator`. Edit through Git, never through
the vault copy.

## Quality gates

Run from the repo root, each as its own command:

```
rojo build places/main/default.project.json -o build/main.rbxl
rojo sourcemap places/main/default.project.json --absolute -o sourcemap.json
luau-lsp analyze --platform=roblox --sourcemap=sourcemap.json --definitions:@roblox=globalTypes.None.d.luau --ignore="**/roblox_packages/**" places/main/src
selene places tools
stylua --check places tools
```
