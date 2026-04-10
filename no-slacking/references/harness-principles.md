# Harness Principles

Read this file when you need to repair a broken harness, explain why the
workflow is strict, or decide whether a proposed shortcut is safe.

## Failure Modes To Design Against

Long-running coding agents usually fail in four ways:

1. **Over-scoped sessions**: the agent tries to ship too much at once and leaves
   the repo half-changed when context runs out
2. **Premature completion**: the agent sees partial success and decides the job
   is done even though backlog remains
3. **Environment drift**: each session starts from an uncertain server or
   dependency state
4. **Memory drift**: later sessions lose the reasoning behind earlier changes

The harness exists to make those failures visible and recoverable.

## Artifact Mapping

| Risk | Guardrail | Artifact |
|------|-----------|----------|
| Plan drift | Human approval locks the design before coding | `architecture.md`, `task.json` |
| Over-scoped work | One task per commit keeps each unit bounded | `task.json` |
| Premature success | Remaining `passes: false` tasks keep work visible | `task.json` |
| Environment drift | Every session reruns the same bootstrap | `init.sh` |
| Memory drift | Every session writes a handoff entry | `progress.md` |
| Tool-specific drift | Repo-local instructions stay with the codebase | `AGENTS.md`, `CLAUDE.md` |

## Session Contract

Every coding session should satisfy this contract:

1. Start from repo facts, not memory
2. Make one bounded change set per task
3. Verify before claiming success
4. Leave clear handoff notes
5. Either commit atomically or stop in a clean state

If a proposed shortcut breaks any of those points, it is probably the wrong
shortcut.

## Task List Invariants

- The design must be approved before implementation begins
- A bare approval reply should have a deterministic post-approval meaning; do
  not make the agent guess whether approval also means "start now"
- Task descriptions and verification steps are stable once coding begins
- `passes` is the mutable progress bit
- Tasks are ordered by dependency, not by UI surface area
- Tasks should be small enough that failure leaves the repo understandable
- If the backlog is wrong, repair it before resuming normal coding

## Bootstrap Contract

Before automation or long-running coding begins, the repo should have:

- An `architecture.md` the user has reviewed
- A task file with dependency-ordered tasks and recorded approval state
- A progress log with the scaffold entry
- An idempotent `init.sh`
- Repo-local instruction files for the target agent runtimes
- A clean baseline that the next session can start from without guesswork

## Automation Contract

The outer loop is only a launcher. It is not intelligence.

- Do one manual proving session first
- Do not launch unattended runs until the plan approval is recorded
- Keep early unattended batches short
- Inspect logs between batches
- If repeated runs finish with zero completed tasks, stop and repair the harness
- Prefer a supervisor loop that relaunches fresh sessions over trying to keep a
  single interactive session alive indefinitely
- Treat sub-agents as optional acceleration inside one session, not as the main
  cross-platform harness mechanism
- Interactive sessions are pull-based: `codex resume` resumes the conversation,
  not a background worker. A task shown as "next" is backlog state until the
  current prompt explicitly asks for checkpoint mode or continuous batch mode,
  or a bare approval reply triggers the repo's configured post-approval policy

## Compatibility Posture

- Keep project artifacts tool-agnostic wherever possible
- Localize agent-specific differences to repo instruction files and launcher
  scripts
- When CLI flags drift, update the adapter layer rather than rewriting the
  backlog or the progress log
