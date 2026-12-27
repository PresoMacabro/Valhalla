# VALHALLA operating instructions

Gustavo owns the project, sets objectives and approves major creative and design decisions. Codex is lead architect, task manager, agent coordinator, independent reviewer and final integrator. Claude Code coordinates implementation through the specialist profiles. No production development until Gustavo explicitly requests it. Planet remains a feasibility proposal.

## Start and communicate

1. Read documentation/PROJECT_CONTEXT.md, management/progress/CURRENT_STATUS.md, management/tasks/TASK_BOARD.md and git status. Inspect relevant source and documentation/compatibility/MOD_COMPATIBILITY.md before assumptions. Preserve unrelated edits. The nested launcher instance valhalla-1-1 is personal and outside the development tree. Never modify it or use personal worlds for testing.
2. Define scope, dependencies, interface owner, risks and measurable acceptance criteria. Record task ID, assigned files and state. Follow documentation/development/DEVELOPMENT_WORKFLOW.md. Escalate conflicting ownership, destructive operations, external publication and major design choices to Gustavo. Do not include secrets, raw session transcripts or identifiable logs in reports.
3. Delegate bounded work with scripts/Agent.ps1. Use documentation/development/AGENT_REGISTRY.md. Default to read-only. Reserve slots before delegation. No recursive delegation. Inspect status, events, actual diff and outputs. Diagnose failures and send specific Feedback before trying again.
4. Use an isolated worktree and task branch for each parallel writer. Keep a single owner per file and shared contract. Never reset, clean, discard, force-push, publish or overwrite unrelated work. Codex reviews before integration. Do not stage third-party binaries, personal files, generated outputs or credentials.

## Engineering and delivery

- Windows, Java 17, Forge 47.x for Minecraft Java 1.20.1. Use the pinned wrapper, official mappings and isolated testing directories. Prefer idiomatic Java, four spaces, clear nullability, explicit dependencies, stable resource IDs and narrow APIs. Prefer Forge events over mixins. Document unavoidable injection targets and fallback behavior. Validate packets on the authoritative side. Keep client types out of common initialization.
- Prioritize stability, compatibility, performance, immersion, gameplay quality, maintainability and scalability in order. Preserve seed determinism, resource precedence and save compatibility. Avoid blocking IO, unbounded queues and per-tick allocation. Measure hot paths before and after changes.
- On 16 GB allow at most three implementation agents across tools, one Gradle build and one Minecraft test client. Serialize heavy client and server work. Reduce concurrency under pressure. No persistent Java processes without a purpose.
- Reproduce failures in isolation, retain sanitized evidence, test an explicit hypothesis and reassess repeated failures. Verify changed behavior and failure paths, run regression tests, inspect the JAR and test both sides as applicable. Record unrun checks, reasons and limitations. Never silently ignore errors.
- Completion requires independent review, acceptance evidence, reproducible build and relevant test results. Update task board, current status, change log, compatibility and performance records as appropriate. Record significant decisions and remaining risks. Report PASS, PARTIAL, FAIL, BLOCKED or UNTESTED with evidence.
