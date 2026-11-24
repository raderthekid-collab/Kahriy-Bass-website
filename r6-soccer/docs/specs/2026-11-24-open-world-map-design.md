# R6 Street Soccer — Open World Map (Blockout) Design

## Intent
A Roblox R6 open-world street soccer game ("like 2K park, but soccer"). Up to 30
players per server. Players spawn in a street-style hub, walk out into the city to
play 2v2 / 4v4, and queue for 6v6 / 11v11 matches that run in separate arenas.
This step builds the **map only**: a laid-out blockout matching the owner's
concept art (sunset street plaza, graffiti, palms, skyline + bridge).

## Goals
- Spawn hub with: fountain + original legendary-striker statue in the center
  (NOT a real-player likeness), shop stand for game passes/purchases on one side,
  teleport sign on the other side.
- Hub buildings from the concept: Gear Up, The Block, Skills Lab, Info Center,
  Top 10 Clubs billboard (placeholder text), side alleys out of the hub.
- Open-world fields reachable on foot: 2 × 2v2 (small, street style),
  2 × 4v4 (slightly nicer).
- Queue spots: 6v6 queue plaza (level 30) and 11v11 stadium gate (level 120),
  each with a glowing queue pad + waiting counter.
- Walk from hub to the farthest spot ≈ 20–25 s.

## Non-goals (later steps)
Ball, controls, possession, levels/XP, real level locks, separate 6v6/11v11
arenas, clubs, matchmaking, NPC crowds, shop purchases, final art.

## Layout (top = north)
```
                 [ 11v11 STADIUM GATE ]  (queue, lvl 120)
                 [   6v6 QUEUE PLAZA  ]  (queue, lvl 30)
                            │
  ┌────────────── SPAWN / MAIN HUB ──────────────┐
  │ Gear Up      The Block        Skills Lab     │
  │ SHOP STAND   FOUNTAIN+STATUE  TELEPORT SIGN  │
  │ Info Center  Top 10 Clubs billboard          │
  └────┬────────────────────────────────┬────────┘
   side alley                       side alley
  [ 2v2 FIELD A ]                  [ 2v2 FIELD B ]
          [ 4v4 FIELD A ]  [ 4v4 FIELD B ]
```

## Approach
- Delivered as ONE Luau build script pasted into Studio's command bar. It wipes
  and rebuilds `Workspace.Map` (organized folders: Hub, Buildings, Fields,
  Queues, Streets, Skyline) so the owner can edit/re-art afterwards.
- Plus a small runtime server script + client script for the teleport sign
  (ProximityPrompt → destination menu → server teleports within the world) and
  queue pads (count players standing on them, show "Teleporting…" placeholder).
- Level requirements shown on the teleport sign and pads with lock icons;
  display only until the level system exists. Server teleport validates only
  that the destination exists (no level gate yet).
- Considered: hand-building in Studio (slow, not reproducible) and Rojo
  project (needs tooling the owner may not have). Build script chosen.

## Builder's calls
Exact dimensions, colors (sunset palette: warm concrete, yellow paint lines,
purple/yellow banners), lighting (late-afternoon sun, warm atmosphere),
placeholder palms built from parts.
