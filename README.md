# VALHALLA

Minecraft Java 1.20.1 · Forge 47.4.32 · Java 17 · Windows / VS Code

This repository separates development tools from Gustavo's SKlauncher instance. The existing game, personal configuration and worlds stay in the ignored valhalla-1-1 directory. No production mod or automatic deployment is included.

Start with [project context](documentation/PROJECT_CONTEXT.md), [current status](management/progress/CURRENT_STATUS.md), [task board](management/tasks/TASK_BOARD.md) and [setup evidence](management/reports/SETUP.md). See the [roadmap](ROADMAP.md) for future work.

## Build and verify

Use **Terminal → Run Build Task** in VS Code or run from the workspace root in Windows PowerShell.

```powershell
$ps = @('-NoProfile','-NonInteractive','-ExecutionPolicy','RemoteSigned','-File')
powershell.exe @ps scripts/Forge.ps1 Build
powershell.exe @ps scripts/Forge.ps1 Test
powershell.exe @ps scripts/Project.ps1 Continuity
powershell.exe @ps scripts/Project.ps1 Review
powershell.exe @ps scripts/Project.ps1 Progress
```

The wrapper, ForgeGradle and Java toolchain belong to [testing/forge-template](testing/forge-template). Build validates the renamed examplemod-1.0.0.jar in build/libs, including required resources and class version 61. The unobfuscated sibling is for development. Never install either into the pack. The Negative action deliberately fails one JUnit test. Follow with Test to recover. Local logs stay in testing/logs.

The runner looks for JAVA_HOME, the relative launcher Java 17 compiler or javac on PATH. The launcher runtime is used read-only. VS Code paths reflect this workstation. Update them if relocating. A fresh cache needs internet access for Gradle, Forge, libraries and Mavenizer helpers. ForgeGradle 7 uses Java 25 for tooling and the renamer requests Java 8. This machine reuses the Mavenizer JDK 8 through the ignored .local/gradle/gradle.properties file. If provisioning fails in a fresh checkout, set org.gradle.java.installations.paths in that local file to the installed JDK 8 directory using forward slashes. Game and test code target Java 17.

## Run and debug

Start **Forge test client** or **Forge dedicated server** separately. Their working directories are testing/forge-template/run/client and run/server. Read the Minecraft EULA before deciding whether to accept it in a test server. No EULA is accepted automatically. For debugging, start a Forge debug task, wait for the local debugger listener and use the VS Code Java attach configuration. Stop the game normally before starting another run. The runner serializes managed Gradle work. Avoid concurrent IDE imports.

## Agent coordination

See [working cycle and commands](documentation/development/DEVELOPMENT_WORKFLOW.md) and [agent registry](documentation/development/AGENT_REGISTRY.md). Claude sessions use the local CLI sign-in and scoped tools. Use approved sanitized inputs only. Codex owns integration. No production changes before Gustavo's explicit request.

## Reuse

Copy the template's tracked source, wrapper and build files into a new approved module, excluding generated folders. Change project name, package, mod ID, version, author, license, dependency ranges, tests and metadata together. Run Forge.ps1 with -Project mods-source/valhalla-compat or another assigned module. Add module-specific artifact checks before release. Preserve upstream licenses.
