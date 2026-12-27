# VALHALLA roadmap

Gustavo decides when a phase begins. This sequence is a plan. Only the environment is in scope for initialization.

| Phase | Objective |
|---|---|
| 01 | Performance, stability and compatibility. Reproduce outstanding issues and establish controlled baselines |
| 02 | Terrain, continents, oceans, rivers and caves |
| 02.5 | Proposed planetary geometry and finite world systems, pending feasibility |
| 03 | Biomes, vegetation and environmental diversity |
| 04 | Structures, settlements, ruins and dungeons |
| 05 | Dimensions and mythology |
| 06 | Wildlife, creatures, monsters and bosses |
| 07 | Souls-like combat, animations and movement |
| 08 | Weapons, armor, magic and character progression |
| 09 | NPCs, factions, relationships and reputation |
| 10 | Taming, mounts and companions |
| 11 | Cooking, farming, survival and professions |
| 12 | Quests, lore and progression |
| 13 | Sound design, ambience, shaders and immersion |
| 14 | HUD, menus and resource packs |
| 15 | Balancing, integration and final optimization |

## Existing terrain work

The local installation combines JJThunder To The Max 0.2.0 with Valhalla Continents 0.1.2 plate and noise data, Valhalla Biome Scale 1.0.0 climate functions, Regions Unexplored 0.5.6 and TerraBlender 3.0.1.11. The [inventory](documentation/compatibility/MOD_COMPATIBILITY.md) distinguishes metadata from observed behavior. Establish reference seeds, terrain profiles and effective resource order before redesign.

## Valhalla Planet research proposal

Explore six connected faces, each approximately 7,745,968 blocks per edge. Six such squares give roughly 10% of the area of a nominal 60 million block square. This geometric estimate establishes neither a coordinate representation nor an engine limit.

Research on-demand terrain, continuous geography, seamless face transitions, local gravity transformations and latitude-based climate. Test integer precision, chunk adjacency, round trips, corners, entities, projectiles, synchronization and persistence. Check JJThunder, Valhalla Continents and Regions Unexplored independently, then together. Compare generation cost, frame time, tick time and memory to a fixed baseline. Minimal overhead is a target. Feasibility, compatibility and acceptable costs remain open. No implementation is authorized.
