# Working cycle

1. **Analysis**. Read project context, live task board and Git status. Reproduce the request with sanitized inputs.
2. **Architecture**. Define interfaces, side ownership, risks, dependencies, rollback and acceptance evidence. Record major decisions.
3. **Decomposition**. Record one task per independently verifiable change. Give shared contracts one owner.
4. **Delegation**. Codex assigns a specialist by task ID. Use a separate worktree per parallel writer after a base commit exists. Example from the root is `git worktree add -b task/VH-123 .worktrees/VH-123 HEAD`. Launch that checkout's script. Never let two writers own overlapping files, even in separate trees.
5. **Monitoring**. Check Status, Log, Git changes and resource use. Stop a conflicting task before reassigning it. Limit all implementation agents to three, only one writer per checkout, one build and one client. Serialize heavy runs, including IDE imports.
6. **Review**. Inspect the entire diff including untracked files. Check correctness, tests, optional dependencies, allocation, side isolation and unnecessary complexity. Record actionable findings in management/reviews.
7. **Integration**. Codex integrates accepted changes only. Check the task branch against the current base and preserve user edits. No destructive Git or remote publication without authorization.
8. **Testing**. Run targeted checks and the full build. Verify metadata, Java version, JAR contents, server safety and logs. Compare benchmarks for hot paths. Use disposable worlds only.
9. **Correction**. Send the smallest reproducer, expected result and precise affected path via Feedback. Recheck the actual file. Reassess the approach on repeated failure.
10. **Delivery**. Record evidence and unrun cases in the task board, current status, relevant documentation and changelog. Only package explicitly approved outputs.

## Controller commands

Run from the repository root in Windows PowerShell. The host defaults to Restricted. VS Code tasks and these commands select RemoteSigned for the local child process only. Respect any stricter organization policy.

```powershell
$runner = @('-NoProfile','-NonInteractive','-ExecutionPolicy','RemoteSigned','-File','scripts/Agent.ps1')
powershell.exe @runner Start VH-123 -Agent code-reviewer -Prompt 'Review the template metadata for Java 17 and report findings.'
powershell.exe @runner Status VH-123
powershell.exe @runner Log VH-123
powershell.exe @runner Report VH-123
powershell.exe @runner Resume VH-123 -Prompt 'Identify the supporting file and line.'
powershell.exe @runner Feedback VH-123 -Prompt 'Recheck the loader range against the installed version.'
```

Use a unique ID for each new task. Run waits in the foreground. Start uses a hidden worker. Stop requests cancellation of that ID only. It terminates the worker-owned CLI process and preserves partial files for review. Poll Status for a terminal result. Status and Report emit JSON. Local records under .local/agents contain private prompts and results. Never commit or share raw sessions. A resumed task inherits its specialist, scope and Claude session. Inspect the latest report and denials after each turn.

For an approved implementation use Run or Start with a writable specialist and an existing owned directory such as `-Scope testing/forge-template/src/test`. Leave Scope absent for research. The allowed roots cover individual module directories, template sources, curated pack data and isolated agent fixtures. Provide task ID, scope, dependencies, constraints, acceptance checks and output format. Use -Timeout in seconds and -Low for small probes. Default timeout is 300 seconds. After interruption inspect existing edits before creating a fresh task.

The installed CLI advertises `claude --bg`, `claude agents --json`, `claude logs <id>`, `claude --resume <id>` and `claude stop <id>`. The session list is separate from specialist discovery. Managed jobs consistently use `claude -p` with structured events, including when the native background service is unavailable. Use the project runner's IDs for its jobs. Do not start unmanaged jobs alongside it without accounting for limits.
