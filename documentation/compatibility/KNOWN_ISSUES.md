# Known issues

- COMP-01. The December 25 crash report records Regions Unexplored missing its required TerraBlender. TerraBlender 3.0.1.11 is present now and the next log reaches Forge initialization. Reproduce in an isolated instance before closing the historical issue.
- COMP-02. The December 26 log reports no minVersion on zfastnoise and five sgvulkanite mixin configs. Embeddium reports modifications to its internals. Confirm the injecting components and compare a minimal renderer set before attributing instability.
- COMP-03. Glowroot recipes chrysoprase_candy_bar_trickery and glow_candy_trickery reference unknown items trickery:chrysoprase_bar and trickery:glow_candy. Inspect optional recipe conditions and installed versions in a test pack.
- COMP-04. The same log includes Realms and profile key errors. Investigate launcher connectivity separately from mod errors. Keep account details private.
- DEV-01. The host has no configured Git name or email and no initial commit. Parallel implementation worktrees need a base commit. CLI tools and the VS Code extension can differ in version.
- DEV-02. System JAVA_HOME and PATH lack a default JDK. The runner detects the installed launcher Java 17 compiler in this workspace. Other checkouts need JAVA_HOME or javac on PATH. First-run Forge tooling can briefly use several GB outside the Gradle heap.
