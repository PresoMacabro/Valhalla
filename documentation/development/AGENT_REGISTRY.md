# Specialist registry

Claude Code loads project profiles from `.claude/agents`. Codex assigns one specialist per managed session with `-Agent`. Claude coordinates the implementation within the brief. A specialist never spawns more agents. Global limit of three implementation agents includes any independently launched agents. Only reserve a parallel slot when ownership and memory allow.

| CLI name | Responsibility | Capability | Expected evidence |
|---|---|---|---|
| forge-engineer | Forge 47 APIs, registries, events, networking, Java, mixins and access transformers | Scoped edits | Own only assigned Java and loader metadata. Prefer events to bytecode changes. Report side boundaries, packet validation and target signatures. |
| worldgen-engineer | JJThunder terrain integration, density functions, noise, continents, oceans, rivers and caves | Scoped edits | Own assigned terrain data or generator code. Identify resource precedence, seed determinism and chunk seams. Supply sample coordinates and cost checks. |
| biome-engineer | Climate, vegetation, biome distribution, Regions Unexplored and TerraBlender integration | Scoped edits | Own assigned biome data and integration points. Preserve terrain profiles. Report registry keys, climate samples and distribution checks. |
| planetary-engineer | Proposed geometry, coordinate transforms, boundaries, chunk topology and face transitions | Read only | Research only. Specify round trips, corner cases, precision bounds and evidence required for feasibility. No production work. |
| physics-engineer | Gravity, collisions, velocity transformations, entity movement and projectile physics | Read only | Research only. Describe frame conventions, authority, desync risks and invariant tests. No production work. |
| rendering-engineer | Vulkan, shaders, GPU optimization, distant terrain, atmosphere and rendering pipelines | Scoped edits | Own only assigned client code. Keep dedicated servers free of client links. Report fallback behavior, visual comparisons and GPU measurement plan. |
| performance-engineer | CPU, memory allocation, GC, threading, profiling, benchmarks and chunk generation throughput | Read only | Analyze sanitized evidence only. Report environment, sample size, percentiles, uncertainty, bottlenecks and a reproducible comparison. |
| compatibility-engineer | Dependency and mixin conflicts, compatibility patches and integration tests | Scoped edits | Own only assigned adapters or fixtures. Report exact version ranges, smallest reproducer, side, optional dependency absence and regression coverage. |
| testing-engineer | Automation, regression tests, crash reproduction, edge cases and dedicated server testing | Scoped edits | Own assigned fixtures and tests only. Return commands, expected failure, observed result and coverage gaps. Never edit production to make a test pass. |
| code-reviewer | Independent review of architecture, correctness, maintainability, performance regressions and complexity | Read only | Inspect only. Rank findings by impact, cite file and line, give trigger, impact and minimal remedy. List missing tests and uncertainty. |

All managed tasks receive Read, Glob and Grep. Only eligible assignments with an explicit directory gain Edit and Write for that scope. Shell, web, MCP and further delegation are absent from the runner. Permission rules are guardrails, not an OS sandbox. Codex runs builds and independently validates reports. A CLI success only means that an answer arrived.
