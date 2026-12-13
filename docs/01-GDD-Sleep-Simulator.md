---
title: GDD — Sleep Simulator
type: design
status: draft
milestone: M0
updated: 2026-12-13
tags: [gdd, sleep-simulator, economy]
---

# GDD — Sleep Simulator

Back to [[00-Index]].

## Fantasy

Player is permanently tired. Sleep is the only income. Beds raise sleep rate; dreams pay bonuses;
rebirth resets progress for a permanent multiplier.

## Core loop

1. **Get sleepy** — `sleepiness` rises over time everywhere (`+1 / s` base). Being awake is the
   default state and always progresses, so leaving and returning is never wasted.
2. **Sleep** — stand in a `SleepZone` volume (or sit on a bed). While asleep, `sleepiness` drains and
   `coins` accrue at `bedRate × rebirthMultiplier`.
3. **Dream** — every N seconds of sleep the server opens a dream window. Client throws an orb; a
   caught orb pays a bonus and closes the window.
4. **Upgrade** — spend coins on the next bed tier. Each tier multiplies income and shortens the
   dream window.
5. **Rebirth** — at a threshold, reset to tier 1 for a permanent multiplier.

Server owns `sleepiness`, `coins`, tier, and every timer. Client sends intents only.

## Sleep / fatigue model

| Field | Range | Rule |
| --- | --- | --- |
| `sleepiness` | 0–100 | `+1/s` awake, `-tier.drainRate/s` asleep |
| `fatigue` | 0–100 | mirror of sleepiness used for HUD tint only |
| asleep state | bool | server-derived from tagged zone membership, never from a client flag |

Sleep starts only when the server confirms the character is inside a `SleepZone` with the `SleepZone`
tag. Exiting the zone ends the session.

## Bed tiers

| Tier | Cost | Coins/s | Dream window | Notes |
| --- | --- | --- | --- | --- |
| 1 — Mattress | 0 | 1 | 12 s | start bed, free |
| 2 — Bunk | 150 | 3 | 10 s | first real upgrade |
| 3 — Memory Foam | 1,200 | 9 | 8 s | |
| 4 — Cloud Bed | 9,000 | 27 | 6 s | |

Beds are Studio geometry under `Workspace.Beds`, each with the `Bed` tag and `Tier` / `Multiplier`
attributes. Purchase is validated server-side against `bedTier + 1` and the cost table.

## Dream-catch minigame

- Server opens a window and sends its id + spawn anchor.
- Client renders an orb (`SwiftCast` travel, `GoodPool` reuse) and offers a throw action through
  `ContextActionUtility` (works on touch, gamepad, keyboard).
- Client reports `CatchOrb(windowId, orbId)`; server validates window lifetime and the character's
  distance to the anchor, then pays.
- Miss = window closes, no penalty. Catch = bonus coins + `dreamCatches` counter.

## Economy

- Coins are earned only by sleeping (income tick) and caught dreams (bonus).
- No coins are ever accepted from the client.
- `Rebirth` requires `coins >= rebirthCost(rebirths)`; cost grows `1.6^rebirths`; multiplier is
  `1 + 0.25 × rebirths`.

## Out of scope for M0

Shop, pets, quests, leaderboards — not designed yet.
