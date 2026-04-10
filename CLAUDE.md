# Realtime Workspace Todos — Agent Workflow

This repository uses a long-running harness. The backlog is the source of truth
after the plan is approved. `Task N is next` means queue order only, not a
background job.

**The product code lives in `todo_app/`.** All source-of-truth files listed
below are inside that subdirectory. Always resolve relative paths against
`todo_app/` unless stated otherwise.

## Source Of Truth Files

- `todo_app/architecture.md` — approved system design and scope boundaries
- `todo_app/task.json` — ordered backlog with immutable task definitions
- `todo_app/progress.md` — cross-session handoff log
- `todo_app/init.sh` — idempotent environment bootstrap

## Planning Gate

Before any product implementation:

1. Read the user prompt or requirements document
2. Write or update `architecture.md`
3. Write or update `task.json` with dependency-ordered tasks
4. Keep `approval.status` as `needs-user-approval` until the user explicitly approves
5. Summarize the plan and ask the user whether it is reasonable
6. Stop after asking for approval; do not implement product code yet

If the user asks for revisions, update the planning files and ask again.
Only after the user explicitly approves the plan should you set
`approval.status` to `approved`, record that approval in `progress.md`,
and enter a coding mode.

If the user's approval reply is bare approval text with no narrower execution
instruction, such as `approve`, `approved`, `looks good`, `go ahead`,
`可以`, `同意`, `开始`, or `继续`, treat that as:

1. Approval to record in `task.json`
2. Authorization to start the default post-approval execution policy from
   `execution.default_mode_after_approval`
3. Permission to spend up to `execution.default_tasks_per_run` tasks in that
   first session, or up to `execution.default_max_runs_after_approval`
   supervised sessions if the default mode is `automation-loop`

## Two Execution Modes

### Mode A — Checkpoint Mode (default)

Use this when the prompt does not explicitly ask for continuous work and the
latest user reply was not a bare approval that should trigger the default
post-approval policy.

- Complete exactly one verified task
- Make exactly one task commit
- Stop and report cleanly

### Mode B — Continuous Batch Mode

Enter this mode when the current prompt explicitly asks to continue, keep going,
run continuously, process the queue, work until blocked, or similar wording
such as `continuous`, `batch`, `keep going`, `continue until blocked`,
`连续执行`, `继续跑`, or `一直做到卡住为止`.

In this mode:

- Still keep one task per commit
- After each completed task, immediately re-enter the loop for the next
  incomplete task
- Stop only when you hit a blocker, fail regression checks, exhaust the
  user-specified or script-specified task budget, or empty the backlog

### Mode C — Automation Loop Mode

Use this when the current prompt explicitly asks for unattended looping, or
when `execution.default_mode_after_approval` is `automation-loop`.

In this mode:

- Record plan approval if it was just granted
- Launch `./run-automation.sh` with the configured defaults unless the user
  supplied narrower limits
- Let the supervisor loop own subsequent sessions
- Do not manually continue coding tasks in the current interactive session after
  the supervisor is launched

## Mode Selection

1. Read `todo_app/architecture.md`, `todo_app/task.json`, and `todo_app/progress.md`.
2. If the architecture is missing, the task array is empty, or the plan is not approved, switch to Planning Gate mode.
3. If the latest user reply is a bare approval and `execution.bare_approval_starts_execution` is true, follow `execution.default_mode_after_approval`.
4. Otherwise choose Checkpoint Mode, Continuous Batch Mode, or Automation Loop Mode from the current prompt.

## Task Loop

Repeat this loop once in Checkpoint Mode, or repeatedly in Continuous Batch Mode:

1. Read `todo_app/architecture.md`, `todo_app/progress.md`, `git log --oneline -20`, and `todo_app/task.json`
2. Run `todo_app/init.sh`
3. Verify one or two previously passing flows still work
4. Pick the first task where `passes: false`
5. Implement only that task
6. Test thoroughly
7. Only after verification, flip that task to `passes: true`
8. Append a session entry to `progress.md`
9. Commit code + task status + progress in one commit
10. If blocked, document the blocker and stop without marking the task complete

## Testing Expectations

- Major UI work must be checked in a browser
- All changes should pass the repo's lint, build, and relevant test commands
- Do not mark a task complete until every step is verified

## Non-Negotiable Rules

1. No implementation before plan approval
2. One task per commit
3. Regression check before each new task
4. Never rewrite task titles, descriptions, or steps during normal coding
5. Never keep a second backlog or progress file in parallel
6. Leave the repo in a clean state for the next agent session or the next loop iteration

## When Work Is Blocked

If the task needs human input or an external dependency:

- Record what was completed in `progress.md`
- Describe the blocker clearly
- Leave the repo building and runnable if possible
- Do not mark the task complete
- Do not commit a misleading "done" state

## Platform Note

This workflow was generated for Claude Code. The process is the same across
agents; only the surrounding CLI changes.
