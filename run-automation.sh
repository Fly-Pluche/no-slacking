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
ARCHITECTURE_FILE="todo_app/architecture.md"
TASK_FILE="todo_app/task.json"
TASKS_PER_RUN=3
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
  --task-file FILE   Task file to inspect (default: task.json)
  --tasks-per-run N  Max tasks each agent session should try to finish (default: task.json.execution.default_tasks_per_run or 3)
  -h, --help         Show this help message
USAGE
}

log() {
  local level="$1"
  local message="$2"
  local timestamp
  timestamp=$(date '+%Y-%m-%d %H:%M:%S')
  echo "${timestamp} [${level}] ${message}" >> "$MAIN_LOG"

  case "$level" in
    INFO)     echo -e "${BLUE}[INFO]${NC} ${message}" ;;
    SUCCESS)  echo -e "${GREEN}[SUCCESS]${NC} ${message}" ;;
    WARNING)  echo -e "${YELLOW}[WARNING]${NC} ${message}" ;;
    ERROR)    echo -e "${RED}[ERROR]${NC} ${message}" ;;
    PROGRESS) echo -e "${CYAN}[PROGRESS]${NC} ${message}" ;;
  esac
}

count_total() {
  jq '.tasks | length' "$TASK_FILE"
}

count_remaining() {
  jq '[.tasks[] | select(.passes != true)] | length' "$TASK_FILE"
}

requires_approval() {
  jq -e 'has("approval")' "$TASK_FILE" >/dev/null 2>&1
}

has_execution_policy() {
  jq -e 'has("execution")' "$TASK_FILE" >/dev/null 2>&1
}

has_approved_plan() {
  if ! requires_approval; then
    return 0
  fi
  jq -e '.approval.status == "approved"' "$TASK_FILE" >/dev/null 2>&1
}

read_execution_number() {
  local jq_expr="$1"
  if ! has_execution_policy; then
    return 1
  fi

  local value
  value=$(jq -r "$jq_expr // empty" "$TASK_FILE")
  case "$value" in
    ''|*[!0-9]*)
      return 1
      ;;
    *)
      printf '%s\n' "$value"
      return 0
      ;;
  esac
}

read_execution_string() {
  local jq_expr="$1"
  if ! has_execution_policy; then
    return 1
  fi

  local value
  value=$(jq -r "$jq_expr // empty" "$TASK_FILE")
  if [ -z "$value" ] || [ "$value" = "null" ]; then
    return 1
  fi

  printf '%s\n' "$value"
}

load_execution_defaults() {
  local value

  if [ "$TASKS_PER_RUN_EXPLICIT" -ne 1 ] && value=$(read_execution_number '.execution.default_tasks_per_run'); then
    TASKS_PER_RUN="$value"
  fi

  if [ "$MAX_RUNS_EXPLICIT" -ne 1 ] && value=$(read_execution_number '.execution.default_max_runs_after_approval'); then
    MAX_RUNS="$value"
  fi

  if [ "$DELAY_EXPLICIT" -ne 1 ] && value=$(read_execution_number '.execution.default_delay_seconds'); then
    DELAY="$value"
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
  prompt_file=$(mktemp)

  cat > "$prompt_file" <<PROMPT
Follow the workflow in CLAUDE.md for one supervised continuous-batch session.

- The product lives in todo_app/. Read todo_app/architecture.md and todo_app/task.json before making changes
- This session is already being supervised by ./run-automation.sh; do not launch it again
- Finish up to $TASKS_PER_RUN tasks in this session
- Run todo_app/init.sh before coding and re-check regressions before each new task
- Keep one task per commit, but do not stop after the first completed task
- After each completed task, update todo_app/task.json and todo_app/progress.md, commit, then continue
- Stop early if blocked, if regressions fail, or if the backlog is empty
PROMPT

  set +e
  claude -p \
    --dangerously-skip-permissions \
    --allowed-tools "Bash Edit Read Write Glob Grep Task WebSearch WebFetch mcp__playwright__*" \
    < "$prompt_file"
  local exit_code=$?
  set -e

  rm -f "$prompt_file"
  return "$exit_code"
}

run_codex() {
  codex exec -a never -s workspace-write \
    "Follow AGENTS.md for one supervised continuous-batch session. The product lives in todo_app/. Read todo_app/architecture.md and todo_app/task.json, do not launch ./run-automation.sh again because this session is already supervised, finish up to $TASKS_PER_RUN verified tasks in this session, run todo_app/init.sh before coding, keep one task per commit, update todo_app/task.json and todo_app/progress.md after each task, and stop early if blocked, if regressions fail, or if the backlog is empty."
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --max-runs)
      MAX_RUNS="$2"
      MAX_RUNS_EXPLICIT=1
      shift 2
      ;;
    --agent)
      AGENT="$2"
      shift 2
      ;;
    --delay)
      DELAY="$2"
      DELAY_EXPLICIT=1
      shift 2
      ;;
    --task-file)
      TASK_FILE="$2"
      shift 2
      ;;
    --tasks-per-run)
      TASKS_PER_RUN="$2"
      TASKS_PER_RUN_EXPLICIT=1
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [ ! -f "$TASK_FILE" ]; then
  echo "Task file not found: $TASK_FILE" >&2
  exit 1
fi

if ! has_approved_plan; then
  echo "The plan is not approved yet. Review architecture.md and task.json with the user before automation." >&2
  exit 1
fi

load_execution_defaults

case "$TASKS_PER_RUN" in
  ''|*[!0-9]*)
    echo "--tasks-per-run must be a positive integer" >&2
    exit 1
    ;;
  0)
    echo "--tasks-per-run must be greater than 0" >&2
    exit 1
    ;;
esac

case "$MAX_RUNS" in
  ''|*[!0-9]*)
    echo "--max-runs must be a positive integer" >&2
    exit 1
    ;;
  0)
    echo "--max-runs must be greater than 0" >&2
    exit 1
    ;;
esac

case "$DELAY" in
  ''|*[!0-9]*)
    echo "--delay must be a non-negative integer" >&2
    exit 1
    ;;
esac

if [ "$AGENT" = "auto" ]; then
  AGENT=$(detect_agent)
  if [ -z "$AGENT" ]; then
    echo "No supported agent CLI found. Install Claude Code or Codex." >&2
    exit 1
  fi
fi

if [ "$(count_total)" -eq 0 ]; then
  echo "The backlog is still empty. Populate $TASK_FILE before starting automation." >&2
  exit 1
fi

LOG_DIR="./automation-logs"
mkdir -p "$LOG_DIR"
MAIN_LOG="$LOG_DIR/automation-$(date +%Y%m%d_%H%M%S).log"

initial_remaining=$(count_remaining)

echo ""
echo "========================================"
echo "  Long-Running Agent — Automation Loop"
echo "========================================"
echo ""

log "INFO" "Agent: $AGENT"
log "INFO" "Max runs: $MAX_RUNS"
log "INFO" "Architecture file: architecture.md"
log "INFO" "Task file: $TASK_FILE"
if value=$(read_execution_string '.execution.default_mode_after_approval'); then
  log "INFO" "Execution default mode: $value"
fi
log "INFO" "Tasks per run: $TASKS_PER_RUN"
log "INFO" "Progress: $(($(count_total) - initial_remaining))/$(count_total) passing"
log "INFO" "Log: $MAIN_LOG"

for ((run = 1; run <= MAX_RUNS; run++)); do
  remaining_before=$(count_remaining)
  if [ "$remaining_before" -eq 0 ]; then
    log "SUCCESS" "All tasks already pass."
    exit 0
  fi

  log "PROGRESS" "Run $run of $MAX_RUNS"
  log "INFO" "Tasks remaining: $remaining_before"

  run_log="$LOG_DIR/run-${run}-$(date +%Y%m%d_%H%M%S).log"
  run_start=$(date +%s)

  set +e
  case "$AGENT" in
    claude)
      run_claude > >(tee "$run_log") 2>&1
      ;;
    codex)
      run_codex > >(tee "$run_log") 2>&1
      ;;
    *)
      echo "Unsupported agent: $AGENT" >&2
      exit 1
      ;;
  esac
  agent_exit=$?
  set -e

  remaining_after=$(count_remaining)
  run_end=$(date +%s)
  completed_this_run=$((remaining_before - remaining_after))

  if [ "$agent_exit" -eq 0 ]; then
    log "SUCCESS" "Run $run finished in $((run_end - run_start))s"
  else
    log "WARNING" "Run $run exited with code $agent_exit after $((run_end - run_start))s"
  fi

  if [ "$completed_this_run" -gt 0 ]; then
    log "SUCCESS" "Tasks completed this run: $completed_this_run"
  else
    log "WARNING" "No tasks completed this run"
  fi

  log "INFO" "Progress: $(($(count_total) - remaining_after))/$(count_total) passing"

  if [ "$remaining_after" -eq "$remaining_before" ]; then
    log "WARNING" "No task finished in run $run. Stop and inspect the repo state before retrying."
    exit 1
  fi

  if [ "$remaining_after" -eq 0 ]; then
    log "SUCCESS" "All tasks completed."
    exit 0
  fi

  if [ "$run" -lt "$MAX_RUNS" ]; then
    log "INFO" "Waiting $DELAY seconds before next run..."
    sleep "$DELAY"
  fi
done

log "WARNING" "Reached max runs with $(count_remaining) task(s) still incomplete."
exit 0
