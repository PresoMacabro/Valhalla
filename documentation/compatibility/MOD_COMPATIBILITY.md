# Local compatibility inventory

Observed 2026-12-26 in valhalla-1-1/mods. Read META-INF/mods.toml, using the manifest for TerraBlender's file version. The latest launcher log confirms Minecraft 1.20.1 and Forge 47.4.32. This is a selected metadata audit of 78 top-level JARs. Runtime integration is UNTESTED.

| Component and ID | Installed | Declared dependency or risk |
|---|---|---|
| JJThunder To The Max (jjthunder_to_the_max) | 0.2.0 | Forge 47+, MC 1.20.1. mods.toml supplies the mod version even though the manifest says 1.0.0 |
| Valhalla Continents (valhalla_continents) | 0.1.2 | JJThunder exactly 0.2.0, Forge [47,48), MC 1.20.1 |
| Valhalla Biome Scale (valhalla_biome_scale) | 1.0.0 | Continents exactly 0.1.2, Regions Unexplored [0.5.6,0.6), MC 1.20.1 |
| Regions Unexplored (regions_unexplored) | 0.5.6 | TerraBlender >=3.0.0.163, Forge >=47, MC [1.20.1,1.21) |
| TerraBlender (terrablender) | 3.0.1.11 | Forge >=47.1.0 |
| Vulkanite (sgvulkanite) | 0.1.0+mc1.20.1-forge | Forge >=47, exact MC 1.20.1, Embeddium optional. Check renderer and worldgen mixins |

The named mandatory versions are present. JJThunder changes overworld terrain. Continents includes plate noise and density functions. Biome Scale adds climate detail and river functions and overrides vanilla overworld temperature, vegetation and erosion resources. Its description states an intent to retain the terrain profile while growing climate zones. Confirm actual precedence, climate boundaries, terrain continuity and generation cost before changing the stack. Never infer planetary compatibility from these metadata checks.
