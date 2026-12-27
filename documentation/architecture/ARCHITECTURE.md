# Development architecture

| Location | Contract |
|---|---|
| mods-source/valhalla-continents | Reserved for terrain ownership once source is supplied |
| mods-source/valhalla-biomes | Reserved for climate and biome work, including evaluation of Biome Scale |
| mods-source/valhalla-compat | Reserved for bounded adapters with optional dependency guards |
| mods-source/valhalla-planet | Proposal only. No world topology changes approved |
| modpack | Curated redistributable configuration, datapacks and resource sources. No live synchronization |
| testing/forge-template | Independent Forge MDK example with its own wrapper, run directories and tests |
| testing/client, testing/server, testing/integration | Disposable future pack instances and controlled integration fixtures |
| .local | Ignored agent records, tooling and Gradle caches |
| benchmarks, management, documentation | Share sanitized measurements, assignments, decisions and handoffs |
| releases, backups | Local artifacts only. Distribution needs explicit approval |

Preserve existing registry names, resource locations and world data. Before integrating worldgen, assign one owner to each overridden resource and establish load order with a fixed seed. Use dimension and side boundaries explicitly. Keep optional rendering dependencies out of dedicated-server class loading. Validate absence as well as presence. No component depends on a personal world or automatic launcher deployment.

The fixture compiles with the Java 17 toolchain and uses official Minecraft mappings. ForgeGradle 7 uses a separate Mavenizer helper toolchain. Production modules must define independent IDs, packages, tests, dependency ranges and release ownership before reuse.
