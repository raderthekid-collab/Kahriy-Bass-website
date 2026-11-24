# Open World Map (Blockout) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One paste-into-Studio install script that builds the street hub + open-world fields/queue spots and installs a working teleport sign and queue pads.

**Architecture:** A pure-data layout module (no Roblox APIs) is the single source of truth for every zone's position/size/level. A builder module turns that layout into Parts. Runtime scripts (teleport sign, queue pads) read the same layout from a ModuleScript in ReplicatedStorage. A Python bundler inlines all sources into `dist/InstallMap.lua`; pasting it in the command bar builds `Workspace.Map` and writes the runtime scripts' `.Source`.

**Tech Stack:** Luau (Roblox), Python 3 + `lupa` (Lua 5.4) to run tests of the pure modules and a smoke test of the builder against a fake Roblox API.

**Spec:** `r6-soccer/docs/specs/2026-11-24-open-world-map-design.md`

## Global Constraints
- Files tested under lupa must use the Lua/Luau common subset: no `+=`, no `continue`, no type annotations, no backtick strings.
- Studs: walk speed 16 studs/s; walking hub center → farthest zone center ≤ 25 s (≤ 400 studs), farthest ≥ 20 s (≥ 320 studs).
- Level requirements: 2v2 = 1, 4v4 = 15, 6v6 = 30, 11v11 = 120. Display only (no gating yet).
- Statue is an original striker built from parts; no real-player name anywhere.
- Re-running the installer replaces `Workspace.Map` and the installed scripts; never duplicates.

## Review Focus
- Re-running installer twice → exactly one `Workspace.Map`, one of each script (test in Task 4).
- Client sends an unknown/garbage destination id → server ignores it, no error (test in Task 3).
- Player spam-clicks teleport → server rate-limits to 1 per 2 s (test in Task 3).
- Player leaves while standing on a queue pad → count drops (Task 3 manual check).
- Zones overlap or block streets → layout test asserts no two zone rectangles overlap (Task 1).

---

### Task 1: MapLayout (pure data)
**Files:** Create `r6-soccer/src/shared/MapLayout.lua`, `r6-soccer/tests/MapLayout_spec.lua`, `r6-soccer/tests/run.py`
**Interfaces — Produces:**
- `MapLayout.zones` : list of `{id, kind, label, center={x,z}, size={x,z}, level}`; kinds: `hub`,`field2v2`,`field4v4`,`queue6v6`,`queue11v11`. ids: `hub`,`field2v2_a`,`field2v2_b`,`field4v4_a`,`field4v4_b`,`queue6v6`,`queue11v11`.
- `MapLayout.getZone(id) -> zone|nil`
- `MapLayout.destinations() -> list of zones` (all non-hub zones, sorted by level then id)
- `MapLayout.walkSeconds(zoneA, zoneB) -> number` (center distance / 16)
- `MapLayout.WALK_SPEED = 16`
- [ ] Tests: ids exist; levels match constraints; no rectangles overlap; max walk from hub in [20,25]; destinations sorted; getZone("nope") == nil.
- [ ] Run `python3 r6-soccer/tests/run.py` → FAIL; implement; → PASS; commit.

### Task 2: MapBuilder
**Files:** Create `r6-soccer/src/build/MapBuilder.lua`, `r6-soccer/tests/fake_roblox.lua`, `r6-soccer/tests/MapBuilder_spec.lua`
**Interfaces — Consumes:** MapLayout. **Produces:** `MapBuilder.build(layout, parent) -> Folder "Map"` with child folders `Hub, Buildings, Fields, Queues, Streets, Skyline`; hub contains `Fountain`, `StrikerStatue`, `ShopStand`, `TeleportSign` (with ProximityPrompt), `ClubsBillboard`; each field zone a Model named by id with `Goal_A`,`Goal_B`; each queue zone a `QueuePad` part with attribute `QueueId`. Sets Lighting to warm late-afternoon.
- [ ] Smoke test with fake API: build runs; folders/names above exist; every destination has a `SpawnPoint` part.
- [ ] Implement; pass; commit.

### Task 3: Runtime scripts
**Files:** Create `r6-soccer/src/server/TravelServer.lua`, `r6-soccer/src/server/TravelRules.lua`, `r6-soccer/src/client/TravelBoardClient.lua`, `r6-soccer/tests/TravelRules_spec.lua`
**Interfaces — Produces:** `TravelRules.new(layout, now)` → object with `:request(userId, destId) -> ok, reason` (reasons `"unknown"`, `"cooldown"`; cooldown 2 s). RemoteEvent `ReplicatedStorage.Remotes.TravelRequest`. Server teleports HumanoidRootPart to destination `SpawnPoint` + 3 studs up. Queue pads: server counts players whose root is within pad bounds every 0.5 s, sets pad BillboardGui text `"6v6 QUEUE  n/12"` / `"11v11 QUEUE  n/22"` and `"Teleporting…"` when full.
- [ ] Tests for TravelRules: unknown id, non-string id, cooldown, ok after 2 s.
- [ ] Implement; pass; commit.

### Task 4: Bundler + installer
**Files:** Create `r6-soccer/tools/bundle.py`, `r6-soccer/src/build/Install.lua`, output `r6-soccer/dist/InstallMap.lua`, `r6-soccer/README.md`
**Produces:** InstallMap.lua that (a) destroys old `Workspace.Map`/installed scripts, (b) creates ModuleScripts `ReplicatedStorage.MapLayout`, `ServerScriptService.TravelRules`, Script `ServerScriptService.TravelServer`, LocalScript `StarterPlayerScripts.TravelBoardClient` with `.Source` from files, (c) builds the map, (d) prints "Map installed".
- [ ] Test: run InstallMap.lua twice under fake API → one Map, one of each script.
- [ ] README: how to paste, how to edit/re-art.
- [ ] Commit, push.
