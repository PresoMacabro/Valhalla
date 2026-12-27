# Performance baseline

Host observed 2026-12-26 on Windows 11 Pro, Intel Core i5-14400F with 16 logical processors, NVIDIA GeForce RTX 5060, 16 GB installed RAM (15.83 GiB OS-visible, about 5.86 GiB free at audit). D drive had about 800 GiB free. A single Java helper reached about 4.5 GiB resident during cold Forge preparation. This is a snapshot, not a peak measurement.

Conservative defaults are three implementation slots, one writer per worktree, one Gradle operation, two Gradle workers, 2 GiB Gradle heap, 512 MiB test heap, one test fork and one game client. Serialize heavy client and server benchmarks. Check idle and peak memory before adjusting. Foreground IDE import and unmanaged processes count toward capacity.

Game baseline is UNTESTED. For Phase 01 record hashes, JVM flags, seed, coordinates, view and simulation distance, graphics settings, driver, warmup, repeated runs and cache state. Measure frame time p50/p95/p99, server tick time, chunk throughput, GC pauses, heap and process memory. Compare controlled one-change runs. Save sanitized results and comparisons separately. Report sample size, spread, symptoms and rollback criteria.
