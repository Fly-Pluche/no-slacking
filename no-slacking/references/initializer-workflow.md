# Initializer Workflow (Phase 1)

This is the workflow for the FIRST agent session on a new project. The goal is
to set up everything future coding sessions need to work effectively.

Defaults in this repo use `architecture.md`, `task.json`, and `progress.md`. If
the target repo already uses `task-list.json`, `progress.txt`, or another
established pair, preserve those filenames or migrate deliberately once. Do not
keep parallel backlog or progress files.

## Prerequisites

Before running the initializer, ensure:
- A project directory exists (can be empty)
- A requirements document is available (inline spec, `app-spec.txt`, or similar)
- Git is installed

## Step 1: Read the Project Specification

Read the requirements document thoroughly. This may be:
- An `app-spec.txt` or `app-spec.md` file in the project root
- A description provided in the user prompt
- An existing `task.json` with an approval block and empty tasks array (created
  by `setup-harness.sh`)

Understand the full scope before proceeding.

## Step 2: Draft architecture.md

Create `architecture.md` in the project root. This is the design baseline the
user approves before product implementation begins.

### Recommended sections

- Product summary and user goals
- Functional requirements
- Chosen stack and rationale
- System modules and responsibilities
- Data model and external integrations
- Delivery phases or milestones
- Risks, assumptions, and out-of-scope items

Write it so a human can challenge the design quickly.

## Step 3: Generate task.json

Create `task.json` in the project root. This is the single source of truth for
all work that needs to be done after the plan is approved.

### Format

```json
{
  "project": "Project Name",
  "spec": "One-paragraph project description",
  "approval": {
    "status": "needs-user-approval",
    "approved_by": null,
    "approved_at": null
  },
  "execution": {
    "bare_approval_starts_execution": true,
    "default_mode_after_approval": "continuous-batch",
    "default_tasks_per_run": 50,
    "default_max_runs_after_approval": 8,
    "default_delay_seconds": 3
  },
  "tasks": [
    {
      "id": 1,
      "title": "Short task title",
      "description": "What this task accomplishes and why",
      "steps": [
        "Concrete verification step 1",
        "Concrete verification step 2",
        "Concrete verification step 3"
      ],
      "passes": false
    }
  ]
}
```

### Task Design Guidelines

**Ordering:** Tasks are ordered by priority and dependency. Foundation tasks (project setup,
database schema, core libraries) come first. UI and integration tasks come later.

**Granularity:** Each task should be completable in a single agent session (roughly 10-30
minutes of work). If a task would take longer, split it into smaller tasks.

**Steps as acceptance criteria:** Each step should be a concrete, verifiable action.
Write steps as if a QA engineer will execute them. Examples:
- "Run `npm run build` and verify zero errors"
- "Navigate to /login and verify the form renders"
- "Submit the form with invalid email and verify error message appears"

**Coverage:** Cover the full spec exhaustively. Include:
- Infrastructure / setup tasks
- Data model / schema tasks
- API / backend logic tasks
- UI / frontend tasks
- Integration / end-to-end tasks
- Error handling and edge cases
- Polish and optimization tasks

**Task count:** For a typical full-stack app, expect 20-60 tasks. For a large application
with comprehensive testing, 100-200+ tasks. Scale to the project's complexity.

### Critical Rules for task.json

- ALL tasks start with `"passes": false`
- Keep `"approval.status": "needs-user-approval"` until the user explicitly
  approves the plan
- Record a small `execution` policy so the repo can interpret a bare approval
  reply consistently
- **NEVER** set `default_mode_after_approval` to `checkpoint`. Checkpoint mode
  is only for explicit per-prompt requests, never for the post-approval default.
  Use `continuous-batch` as the default so a bare approval reply keeps the agent
  working through the entire backlog in one session. Use `automation-loop` only
  when the backlog is large enough (30+ tasks) that multiple fresh sessions with
  a supervisor script are preferable.
- Set `default_tasks_per_run` to a value **equal to or greater than** the total
  number of tasks in the backlog so the agent does not stop mid-backlog after a
  bare approval. A safe default is 50.
- Keep `default_max_runs_after_approval` at 8 or higher for automation-loop
  mode; it is ignored in continuous-batch mode.
- **Do not lower** `default_tasks_per_run` or `default_max_runs_after_approval`
  below the values produced by `setup-harness.sh` unless the user explicitly
  requests a smaller batch.
- Task descriptions and steps are IMMUTABLE once created
- Tasks are NEVER removed from the list
- The ONLY permitted modification during normal coding is changing `"passes"`
  from `false` to `true`, plus recording approval metadata once the user
  approves
- If the task list is incomplete or malformed, repair it before resuming normal
  coding sessions

## Step 4: Ask the user to approve the plan

After writing `architecture.md` and `task.json`:

- Summarize the chosen architecture and task breakdown
- Ask the user whether the plan is reasonable
- If the user requests changes, revise the files and ask again
- Stop after the planning handoff; do not implement product code yet

Special case:

- If the user's next reply is a bare approval like `approve`, `approved`,
  `looks good`, `go ahead`, `可以`, `同意`, `开始`, or `继续`, record approval
  metadata and immediately start the default post-approval execution policy
  from `task.json.execution`

The approval gate is mandatory. Do not start coding, flip task status, or run
unattended automation until the plan is explicitly approved.

## Step 5: Create or refine init.sh

Create an `init.sh` script that bootstraps the development environment:

```bash
#!/bin/bash
set -e

echo "Initializing [Project Name]..."

# Install dependencies (adapt to your stack)
# npm install / pip install -r requirements.txt / bundle install / etc.

# Start development server in background
# npm run dev & / python manage.py runserver & / etc.

# Wait for server readiness
sleep 3

echo "Development server running at http://localhost:3000"
echo "Ready for development."
```

The script must be idempotent — safe to run multiple times. It should:
1. Install all dependencies
2. Start necessary services (dev server, database, etc.)
3. Wait for services to be ready
4. Print access URLs

## Step 6: Create Project Structure

Set up the initial project scaffolding based on the spec. For a typical web app:

```
project/
├── architecture.md
├── task.json
├── progress.md
├── init.sh
├── CLAUDE.md / AGENTS.md    (agent instructions)
├── src/                      (application source)
├── package.json              (or equivalent)
└── ...
```

Use standard conventions for the chosen tech stack. Install core dependencies.

## Step 7: Initial Git Commit

Initialize a git repository (if not already initialized) and make the first commit:

```bash
git init
git add .
git commit -m "Initial setup: architecture.md, task.json, init.sh, project structure"
```

This commit establishes the baseline. Future coding agents use git history to understand
what has been built so far.

## Step 8: Write First Progress Entry

Create `progress.md` with the first session entry:

```markdown
# Progress Log

## Session 1 — Initialization

### What was done
- Drafted architecture.md covering [scope summary]
- Created task.json with N tasks covering [scope summary]
- Set up project structure: [tech stack]
- Created init.sh for environment bootstrap
- Initial git commit

### Current status
- 0/N tasks passing
- Plan drafted and ready for explicit user approval before feature implementation

### Next session should
- Confirm whether architecture.md and task.json are approved
- If approved via a bare approval reply, record approval metadata and start the
  default post-approval execution batch
- If approved with a narrower instruction, follow that narrower execution mode
```

## Step 9 (Optional): Begin Implementation

Only after the user explicitly approves the planning artifacts, begin
implementing the first task by following the
[Coding Workflow](coding-workflow.md). It is better to leave a clean,
well-documented foundation than to rush into implementation without approval.

## Checklist

Before ending the initializer session, verify:

- [ ] `architecture.md` exists and reflects the current requirements
- [ ] `task.json` exists with all tasks, all marked `passes: false`
- [ ] `task.json` approval status is `needs-user-approval` until the user approves
- [ ] `init.sh` exists and is executable
- [ ] `progress.md` exists with the first entry
- [ ] Agent instruction file exists (CLAUDE.md / AGENTS.md)
- [ ] All files are committed to git
- [ ] The project can be started with `./init.sh` (test it) after approval-time stack setup
