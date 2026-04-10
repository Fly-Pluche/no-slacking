#!/bin/bash
# =============================================================================
# setup-harness.sh — scaffold the no-slacking project harness
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

PROJECT_NAME=""
PROJECT_SPEC=""
PLATFORM="all"
TARGET_DIR="."
ARCHITECTURE_FILE="architecture.md"
TASK_FILE="task.json"
PROGRESS_FILE="progress.md"
FORCE=0
TASKS_PER_RUN=50

usage() {
    cat <<'EOF'
setup-harness.sh — scaffold the no-slacking project harness

Usage:
  bash setup-harness.sh [OPTIONS]

Options:
  --name NAME             Project name (default: target directory name)
  --spec SPEC             One-paragraph project summary
  --platform PLATFORM     claude|codex|all (default: all)
  --dir DIR               Target project directory (default: current directory)
  --architecture-file FILE Architecture file name (default: architecture.md)
  --task-file FILE        Task file name (default: task.json)
  --progress-file FILE    Progress log name (default: progress.md)
  --tasks-per-run N       Suggested batch size for automation prompts (default: 50)
  --force                 Overwrite existing harness files
  -h, --help              Show this help message
EOF
}

fail() {
    echo -e "${RED}Error:${NC} $*" >&2
    exit 1
}

info() {
    echo -e "${CYAN}[INFO]${NC} $*"
}

success() {
    echo -e "${GREEN}[OK]${NC} $*"
}

warn() {
    echo -e "${YELLOW}[SKIP]${NC} $*"
}

require_value() {
    local option="$1"
    local value="${2:-}"
    if [ -z "$value" ]; then
        fail "Missing value for ${option}"
    fi
}

json_escape() {
    if command -v python3 >/dev/null 2>&1; then
        python3 -c 'import json, sys; print(json.dumps(sys.argv[1]))' "$1"
    else
        printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
    fi
}

write_file() {
    local path="$1"
    local content="$2"

    if [ -e "$path" ] && [ "$FORCE" -ne 1 ]; then
        warn "$path already exists"
        return
    fi

    printf '%s\n' "$content" > "$path"
    success "Wrote $path"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --name)
            require_value "$1" "${2:-}"
            PROJECT_NAME="$2"
            shift 2
            ;;
        --spec)
            require_value "$1" "${2:-}"
            PROJECT_SPEC="$2"
            shift 2
            ;;
        --platform)
            require_value "$1" "${2:-}"
            PLATFORM="$2"
            shift 2
            ;;
        --dir)
            require_value "$1" "${2:-}"
            TARGET_DIR="$2"
            shift 2
            ;;
        --architecture-file)
            require_value "$1" "${2:-}"
            ARCHITECTURE_FILE="$2"
            shift 2
            ;;
        --task-file)
            require_value "$1" "${2:-}"
            TASK_FILE="$2"
            shift 2
            ;;
        --progress-file)
            require_value "$1" "${2:-}"
            PROGRESS_FILE="$2"
            shift 2
            ;;
        --tasks-per-run)
            require_value "$1" "${2:-}"
            TASKS_PER_RUN="$2"
            shift 2
            ;;
        --force)
            FORCE=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            fail "Unknown option: $1"
            ;;
    esac
done

mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR"

DEFAULT_NAME=$(basename "$(pwd)")
if [ -z "$PROJECT_NAME" ]; then
    if [ -t 0 ]; then
        read -r -p "Project name [$DEFAULT_NAME]: " PROJECT_NAME
        PROJECT_NAME="${PROJECT_NAME:-$DEFAULT_NAME}"
    else
        PROJECT_NAME="$DEFAULT_NAME"
    fi
fi

if [ -z "$PROJECT_SPEC" ] && [ -t 0 ]; then
    read -r -p "Project summary (optional): " PROJECT_SPEC
fi

case "$PLATFORM" in
    claude|codex|all) ;;
    *)
        fail "Unsupported --platform value: $PLATFORM (expected claude, codex, or all)"
        ;;
esac

case "$TASKS_PER_RUN" in
    ''|*[!0-9]*)
        fail "--tasks-per-run must be a positive integer"
        ;;
    0)
        fail "--tasks-per-run must be greater than 0"
        ;;
esac

TASK_JSON_PROJECT=$(json_escape "$PROJECT_NAME")
TASK_JSON_SPEC=$(json_escape "$PROJECT_SPEC")

task_file_content() {
    cat <<EOF
{
  "project": $TASK_JSON_PROJECT,
  "spec": $TASK_JSON_SPEC,
  "approval": {
    "status": "needs-user-approval",
    "approved_by": null,
    "approved_at": null
  },
  "execution": {
    "bare_approval_starts_execution": true,
    "default_mode_after_approval": "continuous-batch",
    "default_tasks_per_run": $TASKS_PER_RUN,
    "default_max_runs_after_approval": 8,
    "default_delay_seconds": 3
  },
  "tasks": []
}
EOF
}

architecture_file_content() {
    cat <<EOF
# $PROJECT_NAME Architecture

## Product Summary

- Replace this stub with the user-facing problem statement and the product goal.

## Requirements Snapshot

- Capture the key functional requirements from the prompt or spec.

## Proposed Stack

- List the chosen technologies and why they fit this project.

## System Design

- Describe the main modules, boundaries, data flow, and external integrations.

## Delivery Plan

- Explain the implementation phases that informed the task breakdown.

## Risks And Open Questions

- Record assumptions, tradeoffs, and anything the user should confirm before coding starts.

## Out Of Scope

- State what this version will not include.
EOF
}

progress_file_content() {
    cat <<EOF
# Progress Log

## Session 0 — Harness Scaffolded

### What was done
- Created \`$ARCHITECTURE_FILE\`, \`$TASK_FILE\`, \`$PROGRESS_FILE\`, \`init.sh\`, and \`run-automation.sh\`
- Generated repo-local workflow instructions for the selected agent platform(s)
- Left the repository ready for planning mode and later checkpoint, batch, or supervisor-loop mode

### Current status
- 0/0 tasks passing
- The harness exists, but the architecture and task plan still need user approval
- A bare approval reply should start the repo's default post-approval execution policy

### Next session should
- Read the product spec or requirements document
- Replace the stub in \`$ARCHITECTURE_FILE\` with the real architecture
- Populate \`$TASK_FILE\` with small, verifiable tasks and keep approval pending
- Ask the user to confirm the plan before implementation starts
- Customize \`init.sh\` for the actual stack before starting feature work
- Decide whether to run in checkpoint, continuous batch, or automation-loop mode after approval
- If the user only replies with approval, use the task file's default post-approval policy
EOF
}

init_file_content() {
    cat <<EOF
#!/bin/bash
set -euo pipefail

PROJECT_ROOT=\$(cd "\$(dirname "\$0")" && pwd)
cd "\$PROJECT_ROOT"

echo "Initializing $PROJECT_NAME..."

# 1) Install dependencies for your stack. Keep this idempotent.
# Examples:
#   npm install
#   pnpm install --frozen-lockfile
#   pip install -r requirements.txt

# 2) Start long-lived services only if they are not already running.
# Example:
#   if ! lsof -ti:3000 >/dev/null 2>&1; then
#     npm run dev > .no-slacking.dev.log 2>&1 &
#   fi

# 3) Wait for readiness and print the URLs that future sessions should use.
# Example:
#   echo "App ready at http://127.0.0.1:3000"

echo "Customize init.sh for your stack, then rerun it before coding."
EOF
}

automation_file_content() {
    cat <<EOF
#!/bin/bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

MAX_RUNS=50
AGENT=auto
DELAY=3
ARCHITECTURE_FILE="$ARCHITECTURE_FILE"
TASK_FILE="$TASK_FILE"
TASKS_PER_RUN=$TASKS_PER_RUN
MAX_RUNS_EXPLICIT=0
DELAY_EXPLICIT=0
TASKS_PER_RUN_EXPLICIT=0

usage() {
  cat <<'USAGE'
run-automation.sh — repeatedly launch supervised coding sessions

Usage:
  bash run-automation.sh [OPTIONS]

Options:
  --max-runs N       Maximum number of agent sessions (default: task.json.execution.default_max_runs_after_approval or 50)
  --agent AGENT      claude|codex|auto (default: auto)
  --delay SEC        Seconds to wait between runs (default: task.json.execution.default_delay_seconds or 3)
  --task-file FILE   Task file to inspect (default: $TASK_FILE)
  --tasks-per-run N  Max tasks each agent session should try to finish (default: task.json.execution.default_tasks_per_run or $TASKS_PER_RUN)
  -h, --help         Show this help message
USAGE
}

log() {
  local level="\$1"
  local message="\$2"
  local timestamp
  timestamp=\$(date '+%Y-%m-%d %H:%M:%S')
  echo "\${timestamp} [\${level}] \${message}" >> "\$MAIN_LOG"

  case "\$level" in
    INFO)     echo -e "\${BLUE}[INFO]\${NC} \${message}" ;;
    SUCCESS)  echo -e "\${GREEN}[SUCCESS]\${NC} \${message}" ;;
    WARNING)  echo -e "\${YELLOW}[WARNING]\${NC} \${message}" ;;
    ERROR)    echo -e "\${RED}[ERROR]\${NC} \${message}" ;;
    PROGRESS) echo -e "\${CYAN}[PROGRESS]\${NC} \${message}" ;;
  esac
}

count_total() {
  jq '.tasks | length' "\$TASK_FILE"
}

count_remaining() {
  jq '[.tasks[] | select(.passes != true)] | length' "\$TASK_FILE"
}

requires_approval() {
  jq -e 'has("approval")' "\$TASK_FILE" >/dev/null 2>&1
}

has_execution_policy() {
  jq -e 'has("execution")' "\$TASK_FILE" >/dev/null 2>&1
}

has_approved_plan() {
  if ! requires_approval; then
    return 0
  fi
  jq -e '.approval.status == "approved"' "\$TASK_FILE" >/dev/null 2>&1
}

read_execution_number() {
  local jq_expr="\$1"
  if ! has_execution_policy; then
    return 1
  fi

  local value
  value=\$(jq -r "\$jq_expr // empty" "\$TASK_FILE")
  case "\$value" in
    ''|*[!0-9]*)
      return 1
      ;;
    *)
      printf '%s\n' "\$value"
      return 0
      ;;
  esac
}

read_execution_string() {
  local jq_expr="\$1"
  if ! has_execution_policy; then
    return 1
  fi

  local value
  value=\$(jq -r "\$jq_expr // empty" "\$TASK_FILE")
  if [ -z "\$value" ] || [ "\$value" = "null" ]; then
    return 1
  fi

  printf '%s\n' "\$value"
}

load_execution_defaults() {
  local value

  if [ "\$TASKS_PER_RUN_EXPLICIT" -ne 1 ] && value=\$(read_execution_number '.execution.default_tasks_per_run'); then
    TASKS_PER_RUN="\$value"
  fi

  if [ "\$MAX_RUNS_EXPLICIT" -ne 1 ] && value=\$(read_execution_number '.execution.default_max_runs_after_approval'); then
    MAX_RUNS="\$value"
  fi

  if [ "\$DELAY_EXPLICIT" -ne 1 ] && value=\$(read_execution_number '.execution.default_delay_seconds'); then
    DELAY="\$value"
  fi
}

detect_agent() {
  if command -v claude >/dev/null 2>&1; then
    echo "claude"
  elif command -v codex >/dev/null 2>&1; then
    echo "codex"
  else
    echo ""
  fi
}

run_claude() {
  local prompt_file
  prompt_file=\$(mktemp)

  cat > "\$prompt_file" <<PROMPT
Follow the workflow in CLAUDE.md for one supervised continuous-batch session.

- Read $ARCHITECTURE_FILE and $TASK_FILE before making changes
- This session is already being supervised by ./run-automation.sh; do not launch it again
- Finish up to \$TASKS_PER_RUN tasks in this session
- Run init.sh before coding and re-check regressions before each new task
- Keep one task per commit, but do not stop after the first completed task
- After each completed task, update the task file and progress log, commit, then continue
- Stop early if blocked, if regressions fail, or if the backlog is empty
PROMPT

  set +e
  claude -p \\
    --dangerously-skip-permissions \\
    --allowed-tools "Bash Edit Read Write Glob Grep Task WebSearch WebFetch mcp__playwright__*" \\
    < "\$prompt_file"
  local exit_code=\$?
  set -e

  rm -f "\$prompt_file"
  return "\$exit_code"
}

run_codex() {
  codex exec -a never -s workspace-write \\
    "Follow AGENTS.md for one supervised continuous-batch session. Read $ARCHITECTURE_FILE and $TASK_FILE, do not launch ./run-automation.sh again because this session is already supervised, finish up to \$TASKS_PER_RUN verified tasks in this session, keep one task per commit, update the task file and progress log after each task, and stop early if blocked, if regressions fail, or if the backlog is empty."
}

while [[ \$# -gt 0 ]]; do
  case "\$1" in
    --max-runs)
      MAX_RUNS="\$2"
      MAX_RUNS_EXPLICIT=1
      shift 2
      ;;
    --agent)
      AGENT="\$2"
      shift 2
      ;;
    --delay)
      DELAY="\$2"
      DELAY_EXPLICIT=1
      shift 2
      ;;
    --task-file)
      TASK_FILE="\$2"
      shift 2
      ;;
    --tasks-per-run)
      TASKS_PER_RUN="\$2"
      TASKS_PER_RUN_EXPLICIT=1
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: \$1" >&2
      exit 1
      ;;
  esac
done

if [ ! -f "\$TASK_FILE" ]; then
  echo "Task file not found: \$TASK_FILE" >&2
  exit 1
fi

if ! has_approved_plan; then
  echo "The plan is not approved yet. Review $ARCHITECTURE_FILE and $TASK_FILE with the user before automation." >&2
  exit 1
fi

load_execution_defaults

case "\$TASKS_PER_RUN" in
  ''|*[!0-9]*)
    echo "--tasks-per-run must be a positive integer" >&2
    exit 1
    ;;
  0)
    echo "--tasks-per-run must be greater than 0" >&2
    exit 1
    ;;
esac

case "\$MAX_RUNS" in
  ''|*[!0-9]*)
    echo "--max-runs must be a positive integer" >&2
    exit 1
    ;;
  0)
    echo "--max-runs must be greater than 0" >&2
    exit 1
    ;;
esac

case "\$DELAY" in
  ''|*[!0-9]*)
    echo "--delay must be a non-negative integer" >&2
    exit 1
    ;;
esac

if [ "\$AGENT" = "auto" ]; then
  AGENT=\$(detect_agent)
  if [ -z "\$AGENT" ]; then
    echo "No supported agent CLI found. Install Claude Code or Codex." >&2
    exit 1
  fi
fi

if [ "\$(count_total)" -eq 0 ]; then
  echo "The backlog is still empty. Populate \$TASK_FILE before starting automation." >&2
  exit 1
fi

LOG_DIR="./automation-logs"
mkdir -p "\$LOG_DIR"
MAIN_LOG="\$LOG_DIR/automation-\$(date +%Y%m%d_%H%M%S).log"

initial_remaining=\$(count_remaining)

echo ""
echo "========================================"
echo "  Long-Running Agent — Automation Loop"
echo "========================================"
echo ""

log "INFO" "Agent: \$AGENT"
log "INFO" "Max runs: \$MAX_RUNS"
log "INFO" "Architecture file: $ARCHITECTURE_FILE"
log "INFO" "Task file: \$TASK_FILE"
if value=\$(read_execution_string '.execution.default_mode_after_approval'); then
  log "INFO" "Execution default mode: \$value"
fi
log "INFO" "Tasks per run: \$TASKS_PER_RUN"
log "INFO" "Progress: \$((\$(count_total) - initial_remaining))/\$(count_total) passing"
log "INFO" "Log: \$MAIN_LOG"

for ((run = 1; run <= MAX_RUNS; run++)); do
  remaining_before=\$(count_remaining)
  if [ "\$remaining_before" -eq 0 ]; then
    log "SUCCESS" "All tasks already pass."
    exit 0
  fi

  log "PROGRESS" "Run \$run of \$MAX_RUNS"
  log "INFO" "Tasks remaining: \$remaining_before"

  run_log="\$LOG_DIR/run-\${run}-\$(date +%Y%m%d_%H%M%S).log"
  run_start=\$(date +%s)

  set +e
  case "\$AGENT" in
    claude)
      run_claude > >(tee "\$run_log") 2>&1
      ;;
    codex)
      run_codex > >(tee "\$run_log") 2>&1
      ;;
    *)
      echo "Unsupported agent: \$AGENT" >&2
      exit 1
      ;;
  esac
  agent_exit=\$?
  set -e

  remaining_after=\$(count_remaining)
  run_end=\$(date +%s)
  completed_this_run=\$((remaining_before - remaining_after))

  if [ "\$agent_exit" -eq 0 ]; then
    log "SUCCESS" "Run \$run finished in \$((run_end - run_start))s"
  else
    log "WARNING" "Run \$run exited with code \$agent_exit after \$((run_end - run_start))s"
  fi

  if [ "\$completed_this_run" -gt 0 ]; then
    log "SUCCESS" "Tasks completed this run: \$completed_this_run"
  else
    log "WARNING" "No tasks completed this run"
  fi

  log "INFO" "Progress: \$((\$(count_total) - remaining_after))/\$(count_total) passing"

  if [ "\$remaining_after" -eq "\$remaining_before" ]; then
    log "WARNING" "No task finished in run \$run. Stop and inspect the repo state before retrying."
    exit 1
  fi

  if [ "\$remaining_after" -eq 0 ]; then
    log "SUCCESS" "All tasks completed."
    exit 0
  fi

  if [ "\$run" -lt "\$MAX_RUNS" ]; then
    log "INFO" "Waiting \$DELAY seconds before next run..."
    sleep "\$DELAY"
  fi
done

log "WARNING" "Reached max runs with \$(count_remaining) task(s) still incomplete."
exit 0
EOF
}

instruction_file_content() {
    local instruction_name="$1"
    cat <<EOF
# $PROJECT_NAME — Agent Workflow

This repository uses a long-running harness. The backlog is the source of truth
after the plan is approved. \`Task N is next\` means queue order only, not a
background job.

## Source Of Truth Files

- \`$ARCHITECTURE_FILE\` — approved system design and scope boundaries
- \`$TASK_FILE\` — ordered backlog with immutable task definitions
- \`$PROGRESS_FILE\` — cross-session handoff log
- \`init.sh\` — idempotent environment bootstrap

## Planning Gate

Before any product implementation:

1. Read the user prompt or requirements document
2. Write or update \`$ARCHITECTURE_FILE\`
3. Write or update \`$TASK_FILE\` with dependency-ordered tasks
4. Keep \`approval.status\` as \`needs-user-approval\` until the user explicitly approves
5. Summarize the plan and ask the user whether it is reasonable
6. Stop after asking for approval; do not implement product code yet

If the user asks for revisions, update the planning files and ask again.
Only after the user explicitly approves the plan should you set
\`approval.status\` to \`approved\`, record that approval in \`$PROGRESS_FILE\`,
and enter a coding mode.

If the user's approval reply is bare approval text with no narrower execution
instruction, such as \`approve\`, \`approved\`, \`looks good\`, \`go ahead\`,
\`可以\`, \`同意\`, \`开始\`, or \`继续\`, treat that as:

1. Approval to record in \`$TASK_FILE\`
2. Authorization to start the default post-approval execution policy from
   \`execution.default_mode_after_approval\`
3. Permission to spend up to \`execution.default_tasks_per_run\` tasks in that
   first session, or up to \`execution.default_max_runs_after_approval\`
   supervised sessions if the default mode is \`automation-loop\`

## Two Execution Modes

### Mode A — Checkpoint Mode

Use this **only** when the user's prompt explicitly asks for a single task.
**Never** use checkpoint as the result of a bare approval reply.

- Complete exactly one verified task
- Make exactly one task commit
- Stop and report cleanly

### Mode B — Continuous Batch Mode (default after bare approval)

Enter this mode when a bare approval triggers \`continuous-batch\`, or when the
prompt explicitly asks to continue, keep going, run continuously, process the
queue, work until blocked, or similar wording such as \`continuous\`, \`batch\`,
\`keep going\`, \`continue until blocked\`, \`连续执行\`, \`继续跑\`, or
\`一直做到卡住为止\`.

In this mode:

- Still keep one task per commit
- After each completed task, **immediately** re-enter the loop for the next
  incomplete task — do NOT stop after the first task
- Stop only when you hit a blocker, fail regression checks, exhaust the
  task budget from \`execution.default_tasks_per_run\`, or empty the backlog

### Mode C — Automation Loop Mode

Use this when the current prompt explicitly asks for unattended looping, or
when \`execution.default_mode_after_approval\` is \`automation-loop\`.

In this mode:

- Record plan approval if it was just granted
- Launch \`./run-automation.sh\` with the configured defaults unless the user
  supplied narrower limits
- Let the supervisor loop own subsequent sessions
- Do not manually continue coding tasks in the current interactive session after
  the supervisor is launched

## Mode Selection

1. Read \`$ARCHITECTURE_FILE\`, \`$TASK_FILE\`, and \`$PROGRESS_FILE\`.
2. If the architecture is missing, the task array is empty, or the plan is not approved, switch to Planning Gate mode.
3. If the latest user reply is a bare approval and \`execution.bare_approval_starts_execution\` is true, follow \`execution.default_mode_after_approval\`.
4. Otherwise choose Checkpoint Mode, Continuous Batch Mode, or Automation Loop Mode from the current prompt.

## Task Loop

Repeat this loop once in Checkpoint Mode, or **repeatedly** in Continuous Batch
Mode (keep looping back to step 1 after each commit until budget or blocker):

1. Read \`$ARCHITECTURE_FILE\`, \`$PROGRESS_FILE\`, \`git log --oneline -20\`, and \`$TASK_FILE\`
2. Run \`./init.sh\`
3. Verify one or two previously passing flows still work
4. Pick the first task where \`passes: false\`
5. Implement only that task
6. Test thoroughly
7. Only after verification, flip that task to \`passes: true\`
8. Append a session entry to \`$PROGRESS_FILE\`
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

- Record what was completed in \`$PROGRESS_FILE\`
- Describe the blocker clearly
- Leave the repo building and runnable if possible
- Do not mark the task complete
- Do not commit a misleading "done" state

## Platform Note

This workflow was generated for $instruction_name. The process is the same across
agents; only the surrounding CLI changes.
EOF
}

info "Setting up long-running harness in $(pwd)"
info "Architecture file: $ARCHITECTURE_FILE"
info "Task file: $TASK_FILE"
info "Progress file: $PROGRESS_FILE"
info "Platform: $PLATFORM"
info "Default tasks per session: $TASKS_PER_RUN"

write_file "$ARCHITECTURE_FILE" "$(architecture_file_content)"
write_file "$TASK_FILE" "$(task_file_content)"
write_file "$PROGRESS_FILE" "$(progress_file_content)"
write_file "init.sh" "$(init_file_content)"
write_file "run-automation.sh" "$(automation_file_content)"
chmod +x init.sh
chmod +x run-automation.sh

write_claude() {
    write_file "CLAUDE.md" "$(instruction_file_content "Claude Code")"
}

write_codex() {
    write_file "AGENTS.md" "$(instruction_file_content "Codex")"
}

case "$PLATFORM" in
    claude)
        write_claude
        ;;
    codex)
        write_codex
        ;;
    all)
        write_claude
        write_codex
        ;;
esac

if [ ! -d ".git" ]; then
    git init -q
    success "Initialized git repository"
else
    warn "Git repository already exists"
fi

echo ""
echo -e "${GREEN}Harness scaffold complete.${NC}"
echo "Next steps:"
echo "  1. Replace the stub in $ARCHITECTURE_FILE with the real architecture"
echo "  2. Populate $TASK_FILE from your product spec and keep approval pending"
echo "  3. Ask the user to approve the architecture and task plan"
echo "  4. After approval, customize init.sh for your stack and start coding"
echo "  5. For repeated unattended runs, use ./run-automation.sh --agent codex|claude"
