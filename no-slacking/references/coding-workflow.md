# Coding Workflow (Phase 2)

This is the workflow for EVERY coding session after initialization. Each session
starts with a fresh context window and no memory of previous sessions.

Defaults in this repo use `architecture.md`, `task.json`, and `progress.md`. If
the target repo uses `task-list.json`, `progress.txt`, or another established
pair, keep the same invariants with those files instead of maintaining
duplicates.

Two execution modes are supported:

- **Checkpoint Mode**: complete one task perfectly, then stop cleanly
- **Continuous Batch Mode**: keep the same task loop, but continue into the
  next incomplete task when the current prompt explicitly asks to keep going
- **Automation Loop Mode**: launch a supervisor script that repeatedly starts
  fresh coding sessions and stores logs on disk

Special approval shortcut:

- If the immediately preceding planning step was waiting on approval and the
  user replies with bare approval text like `approve`, `approved`, `go ahead`,
  `可以`, `同意`, `开始`, or `继续`, treat that as approval plus authorization to
  start the repo's default post-approval execution policy from
  `task.json.execution`. **You MUST keep working** through the backlog according
  to that policy — do NOT stop after one task unless the policy is explicitly
  `checkpoint` (which should never be the default; see initializer-workflow.md).

If the task list is still empty, or if its approval status is not yet
`approved`, switch back to the [Initializer Workflow](initializer-workflow.md)
instead of starting normal coding.

Important: queued tasks are never background workers by themselves. They only
run when the current prompt asks for work, or when a bare approval reply
triggers the repo's configured post-approval policy. Prefer Continuous Batch
Mode as the default so the agent runs through the full backlog in one session.
Use Automation Loop Mode only for very large backlogs (30+ tasks) where
multiple fresh sessions with a supervisor script are preferable.

## Step 1: Get Your Bearings

Start every session by orienting yourself:

```bash
pwd
ls -la
git log --oneline -20
```

Read the progress file and task list to understand the current state:
- `architecture.md` — approved system design and scope boundaries
- `progress.md` — what previous sessions accomplished and what they recommend next
- `task.json` — which tasks are done (`passes: true`) and which remain

Count remaining work:

```bash
grep -c '"passes": false' task.json
```

## Step 2: Start the Environment

Run the init script:

```bash
chmod +x init.sh
./init.sh
```

If `init.sh` does not exist, start the development environment manually and document
the steps for the next session.

Wait for services to be fully ready before proceeding.

## Step 3: Regression Check

**MANDATORY before any new work.**

The previous session may have introduced bugs. Pick 1-2 core features that are marked
`passes: true` and verify they still work.

For web applications, use browser automation (Playwright/Puppeteer MCP) to:
1. Navigate to the app
2. Perform a basic user flow (e.g., login, create something, view it)
3. Verify the expected result

**If any regression is found:**
- Mark the affected task as `"passes": false` in task.json
- Fix the regression BEFORE starting new work
- This is the highest priority — broken existing features are worse than missing new ones

## Step 4: Choose The Next Task

Read `task.json` and select the next task where `passes: false`.

Selection criteria (in priority order):
1. **Dependencies first** — if Task B depends on Task A, do A first
2. **Foundation before features** — infrastructure, data models, and core APIs before UI
3. **Lowest ID first among equals** — when no dependency exists, follow task ID order
4. **Regressions before new work** — if a previously-passing task broke, fix it first

Announce which task you are working on. In Continuous Batch Mode, repeat this
selection step after each successful commit.

## Step 5: Implement

Read the task description and steps carefully. Implement the functionality to satisfy
ALL steps listed in the task.

Guidelines:
- Follow existing code patterns and conventions in the project
- Keep changes focused — only touch what is needed for this task
- If the task requires changes across multiple files, make them all
- Stay focused on this one task until it is either complete or blocked

## Step 6: Test Thoroughly

After implementation, verify ALL steps in the task definition.

### For UI Changes (pages, components, interactions)

**Browser testing is MANDATORY.** Use Playwright MCP, Puppeteer MCP, or equivalent:
- Navigate to the relevant page
- Perform all interactions described in the task steps
- Take screenshots at key points
- Verify visual appearance (no layout breaks, correct styling)
- Check for console errors

### For Backend/Logic Changes

- Run the test suite: `npm test` / `pytest` / equivalent
- Run the linter: `npm run lint` / equivalent
- Run the build: `npm run build` / equivalent
- Verify API endpoints with curl or the test framework

### For All Changes

These checks are always required:
- [ ] No TypeScript/lint errors
- [ ] Build succeeds
- [ ] Feature works as described in all task steps
- [ ] No regressions in related functionality

## Step 7: Update task.json

**ONLY after ALL steps are verified**, change the task status:

```json
"passes": false  →  "passes": true
```

**CRITICAL RULES:**
- Do NOT change `passes` to `true` unless every step is verified
- Do NOT modify the task title, description, or steps
- Do NOT remove any task from the list
- Do NOT add new tasks (that is the initializer's job)
- Do NOT implement product code until the plan approval is already recorded

## Step 8: Update progress.md

Append a new session entry:

```markdown
## Session N — Task: [task title]

### What was done
- [Specific changes: files created/modified, features implemented]

### Testing
- [How it was tested: browser screenshots, test results, build output]

### Issues encountered
- [Any problems found and how they were resolved]
- [Or "None"]

### Notes for next session
- [What to work on next]
- [Any known issues or tech debt]

### Current status
- X/Y tasks passing
```

Write this as if briefing a new engineer who has never seen the project.

## Step 9: Git Commit

Commit ALL changes in a single atomic commit:

```bash
git add .
git commit -m "[Task title] - completed

- [Key changes summary]
- Updated task.json: task #N marked as passing
- Updated progress.md with session notes"
```

**All changes for one task go in one commit:** source code, task.json, and progress.md.

## Step 10: Decide Whether To Continue Or Exit

After each task commit, decide whether to continue:

- **Checkpoint Mode**: stop here and report the result. Only use this mode when
  the user's prompt explicitly asks for a single task — never as the result of a
  bare approval reply.
- **Continuous Batch Mode**: **you MUST continue** to the next incomplete task
  as long as regression checks still pass, no blocker was hit, and the task
  budget from `execution.default_tasks_per_run` has not been reached. Do NOT
  stop after one task in this mode.
- **Post-approval default policy**: when the current session was started by a
  bare approval reply, follow `task.json.execution.default_mode_after_approval`.
  For `continuous-batch`, loop back to Step 3 immediately. For
  `automation-loop`, hand control to `./run-automation.sh` with its configured
  session and run limits.

**Critical**: a bare approval reply (e.g. `同意`, `approve`, `go ahead`) means
the user wants all remaining work to proceed. Stopping after the first task in
this scenario is a bug. The only valid reasons to stop in continuous-batch mode
are: (1) a regression check fails, (2) a task is blocked, (3) the task budget
is exhausted, or (4) the backlog is empty.

Automation Loop Mode uses the same per-task rules, but hands control to
`./run-automation.sh` so a supervisor loop can relaunch fresh sessions and keep
disk logs without stretching one interactive conversation indefinitely.

Before ending the session, verify:
- [ ] All modified code builds without errors
- [ ] The development server runs without crashes
- [ ] No uncommitted changes remain (`git status` is clean)
- [ ] progress.md has the current session entry
- [ ] task.json accurately reflects what passes

Leave the codebase in a state where the next agent or the next loop iteration
can immediately start working.

## Handling Blockers

If a task cannot be completed due to external dependencies:

**DO:**
- Record what you accomplished so far in progress.md
- Document the exact blocker and what is needed to resolve it
- Leave the codebase in a clean, building state
- Exit without committing partial task changes to task.json

**DO NOT:**
- Mark `passes: true` for an incomplete task
- Commit broken code
- Guess at solutions for things that require human input (API keys, credentials, etc.)

### Blocker Report Format

Add to progress.md:

```markdown
## Session N — BLOCKED: [task title]

### Blocker
- [Exact description of what is blocking progress]

### What was completed
- [Any partial work that was done]

### What is needed
1. [Specific action required from a human]
2. [Another specific action]

### Resume instructions
- After the blocker is resolved, the next session should [specific steps]
```

## Session Time Management

A single session has limited context. Budget your time:

- Steps 1-3 (orientation + environment + regression): ~15% of session
- Steps 4-6 (implement + test): ~65% of session
- Steps 7-10 (update + commit + cleanup): ~20% of session

If you sense the context is getting large, prioritize completing steps 7-10 to leave
a clean state. An unfinished but cleanly documented session is better than a half-done
commit.
