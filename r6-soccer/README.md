# R6 Street Soccer — Open World

A Roblox R6 open-world street soccer game ("like 2K park, but soccer").
This folder is separate from the bass guitar website in the rest of the repo.

## Install the map (one paste)

1. Open your place in **Roblox Studio**.
2. Turn on the Command Bar: **View → Command Bar**.
3. Open [`paste/InstallMap.lua`](paste/InstallMap.lua), copy **all** of it, paste it into the Command Bar, press **Enter**.
4. Output shows `✅ R6 Street Soccer map installed`. Press **Play**.

Running it again rebuilds the map (no copies). **Ctrl+Z** undoes it.

It creates:

| Where | What |
|---|---|
| `Workspace.Map` | Hub, Buildings, Fields, Queues, Streets, Skyline folders |
| `ReplicatedStorage.MapLayout` | Where every zone is (shared by server + client) |
| `ServerScriptService.TravelRules` / `TravelServer` | Travel Board + queue pad logic |
| `StarterPlayerScripts.TravelBoardClient` | Travel Board menu UI |

## What's in the world

- **Hub**: plaza with painted ring, fountain + bronze *Legend* striker statue, **Store** stand (west), **Travel Board** (east),
  Gear Up, Skills Lab, The Block, Info Center, Top 10 Clubs billboard over the north entrance, side alleys, graffiti walls.
- **South**: 2 × 2v2 street courts (fenced), 2 × 4v4 grass fields (bleachers, floodlights).
- **North**: 6v6 queue plaza (lvl 30), 11v11 stadium gate (lvl 120) with glowing queue pads that count players.
- Sunset lighting, city blocks, skyline and a suspension bridge in the distance.

Level locks are **display only** until the level system is built.

## 3D models

Palm trees and street lamps come from the Roblox Toolbox (see `src/map/MapAssets.lua`).
All scripts inside downloaded models are deleted for safety. If a model can't load,
a part-built version is used so the map always builds. Swap any asset id there for one you like.

To decorate by hand, just edit `Workspace.Map` in Studio. Note: re-running the installer rebuilds the map
and **overwrites hand edits**, so do hand-decorating after you're done re-installing.

## Developing

```bash
pip install lupa
python3 tests/run.py        # runs all tests against a fake Roblox API
python3 tools/bundle.py     # rebuilds paste/InstallMap.lua from src/
```
