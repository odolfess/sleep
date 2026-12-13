---
title: Task Board — Sleep Simulator
type: board
status: active
milestone: M1
updated: 2026-12-13
tags: [tasks, milestones, m0]
---

# Task Board

Back to [[00-Index]] · architecture in [[02-Architecture]] · design in [[01-GDD-Sleep-Simulator]].

One milestone at a time. A milestone is done when all five CLI gates pass, Studio
`get_console_output` shows no errors, this note is updated, and the commit is pushed.

## M0 — Reconcile, dependencies, vault, Studio sync

- [x] Archive/remove legacy root project (`default.project.json`, `src/`) so `places/main` is the only entry point
- [x] Create `rbxm_packages/` and copy the 5 `.rbxm` packages
- [x] Mount `ReplicatedStorage.Vendor` (DataService, NetRay, SwiftCast, ContextActionUtility, GoodPool)
- [x] Install `Observers`, `Trove`, `t` through pesde's wally index
- [x] Download `globalTypes.None.d.luau`
- [x] Create `docs/` vault: index, GDD, architecture, this board
- [x] Restart `rojo serve places/main/default.project.json` (project `my-game`)
- [x] Delete stray `Server` / `Shared` / `Hello` from the live place
- [x] Verify `ReplicatedStorage.Vendor` + `Start` scripts present in Studio after the plugin reconnects, console clean
- [x] Pass all five CLI gates and push

## M1 — Data + networking

- [x] `Core/Networking`: packet table + `t` schemas, `LoaderPriority` 20
- [x] `Core/PlayerData`: DataService session, default profile, `DataSync` on join
- [x] Save on `PlayerRemoving`, autosave loop, `BindToClose` flush
- [x] Reject malformed payloads at the NetRay boundary (spec)
- [x] Jest spec for profile defaults + validation
- [x] Studio playtest: join/leave, profile persists

## M2 — Sleep loop + HUD

- [ ] `Gameplay/Sleep`: sleepiness tick, asleep state from `SleepZone` membership
- [ ] `Bed`/`SleepZone` observers via `Observers`, cleanup via `Trove`
- [ ] Inspect Figma layout/tokens with `figma-console-mcp` before building `UI/SleepHud`
- [ ] Client `UI/SleepHud` (vide): meter, asleep state, coins/sec
- [ ] `Workspace/SleepZones` committed as `.model.json` with tag + `DrainRate`
- [ ] Studio playtest: enter/leave zone toggles state, HUD follows

## M3 — Bed tiers

- [ ] Tier table in `Gameplay/Beds` (4 tiers, cost/rate/window)
- [ ] `PurchaseBed` handler with server-side cost + sequence validation
- [ ] `Workspace/Beds` built via Studio MCP, committed as `.model.json` + tags/attributes
- [ ] Client purchase UI in `UI/SleepHud`
- [ ] Studio playtest: buy tier 2, income doubles as designed

## M4 — Dream-catch minigame

- [ ] `Gameplay/DreamCatch`: window open/close on a server timer, payout on validated catch
- [ ] `UI/DreamClient`: `SwiftCast` travel + `GoodPool` reuse, `ContextActionUtility` throw binding
- [ ] `Workspace/DreamArena` + anchors committed with tags
- [ ] Server validates distance + window lifetime; client cannot award itself coins
- [ ] Studio playtest: catch pays, miss closes, mobile button works

## M5 — Rebirth + polish

- [ ] Rebirth cost/multiplier + reset flow in `Core/PlayerData`
- [ ] Offline earnings on load
- [ ] Lightweight 3D asset/mesh refinement with `forma-rust-blender` (deferred to M5 Polish)
- [ ] Sound/lighting pass, HUD copy, number formatting
- [ ] Final gate run + publish-ready `tools/ci/build`
