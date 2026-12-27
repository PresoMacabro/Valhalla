# Task board

Each task records ID, objective, owner, dependencies, owned paths, acceptance, implementation state, tests and limitations. Move entries between headings at milestones. Keep user decisions separate from technical results.

## Backlog

- **VH-101** — Establish the Phase 01 compatibility baseline. Owner Codex with compatibility-engineer and performance-engineer in sequence. Requires Gustavo's scope and an isolated test pack. Owns testing/client, testing/server, documentation/compatibility and benchmarks. Accept reproducible launch logs, triage of COMP-01 through COMP-04 and measured results. Unstarted, UNTESTED. No personal worlds.
- **VH-250** — Assess Planet feasibility. Owner planetary-engineer under Codex. Requires explicit approval and a Phase 02 reference. Scope limited to a future research note in documentation/architecture. Accept measurable constraints, compatibility evidence and go/no-go criteria. Unstarted, UNTESTED. No implementation authorized.

## Planning

No active task.

## Ready

No active task.

## In Progress

No active task.

## Under Review

No active task.

## Testing

No active task.

## Blocked

- **VH-GIT** — Establish the initial commit for worktrees. Owner Gustavo. Requires Git identity and an explicit commit decision. Scope is repository history only. Accept a reviewed base commit. Deferred by request, setup staged without a commit. No branch creation or remote publishing tested.

## Completed

- **VH-001** — Isolate launcher data and configure the workspace. Codex owns root instructions, editor settings, scripts and documentation. Requires installed Git and a writable checkout. Accept the continuity check, exclusions and a reviewed staging list. See [setup evidence](../reports/SETUP.md). No initial commit.
- **VH-002** — Verify delegation and correction. Codex and Claude Code own .claude, scripts/Agent.ps1 and testing/integration/agent-feedback. Depends on VH-001 and authenticated CLI access. Accept ten discovered profiles, two simultaneous read-only results and a verified resumed edit. PASS for these checks. Native background lifecycle remains untested.
- **VH-003** — Verify the isolated MDK. Codex owns testing/forge-template and scripts/Forge.ps1. Requires Forge Maven, Java 17 and build helpers. Accept a renamed Java 17 JAR, two passing tests and detection of one controlled failure. See [setup evidence](../reports/SETUP.md). Game starts and full pack compatibility remain untested.
