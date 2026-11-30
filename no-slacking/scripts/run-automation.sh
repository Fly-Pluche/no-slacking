#!/bin/bash
# =============================================================================
# run-automation.sh — repeatedly launch batch coding sessions
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

MAX_RUNS=50
AGENT="auto"
DELAY=3
ARCHITECTURE_FILE="${NO_SLACKING_ARCHITECTURE_FILE:-architecture.md}"
TASK_FILE="${NO_SLACKING_TASK_FILE:-task.json}"
TASKS_PER_RUN="${NO_SLACKING_TASKS_PER_RUN:-3}"
MAX_RUNS_EXPLICIT=0
DELAY_EXPLICIT=0
TASKS_PER_RUN_EXPLICIT=0

usage() {
    cat <<EOF
run-automation.sh — repeatedly launch supervised coding sessions

Usage:
  bash run-automation.sh [OPTIONS]

Options:
  --max-runs N       Maximum number of agent sessions (default: task.json.execution.default_max_runs_after_approval or 50)
  --agent AGENT      claude|codex|auto (default: auto)
  --delay SEC        Seconds to wait between runs (default: task.json.execution.default_delay_seconds or 3)
  --task-file FILE   Task file to inspect (default: $TASK_FILE)
  --tasks-per-run N  Max tasks each session should try to finish (default: task.json.execution.default_tasks_per_run or $TASKS_PER_RUN)
  -h, --help         Show this help message
EOF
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
    jq -e '.tasks | arrays | length' "$TASK_FILE"
}

count_remaining() {
    jq -e '.tasks | arrays | map(select(.passes != true)) | length' "$TASK_FILE"
}

has_execution_policy() {
    jq -e 'has("execution")' "$TASK_FILE" >/dev/null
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
    claude -p \
        --dangerously-skip-permissions \
        --allowed-tools "Bash Edit Read Write Glob Grep Task WebSearch WebFetch mcp__playwright__*" <<EOF
Follow the workflow in CLAUDE.md in continuous batch mode.

- Read $ARCHITECTURE_FILE and $TASK_FILE before making changes
- This session is already supervised. Do not launch ./run-automation.sh again.
- Keep iterating tasks in backlog order
- Finish up to $TASKS_PER_RUN tasks in this session
- Run init.sh before coding and re-check regressions before each new task
- Keep one task per commit, but do not stop after the first completed task
- After each completed task, update the task file and progress log, commit, then continue
- Stop early if blocked, if regressions fail, or if the backlog is empty
EOF
}

run_codex() {
    codex -a never exec -s workspace-write \
        "Follow AGENTS.md in continuous batch mode. This session is already supervised. Do not launch ./run-automation.sh again. Read $ARCHITECTURE_FILE and $TASK_FILE, keep iterating backlog tasks in order, finish up to $TASKS_PER_RUN verified tasks in this session, keep one task per commit, update the task file and progress log after each task, and stop early if blocked, if regressions fail, or if the backlog is empty."
}

run_agent() {
    case "$AGENT" in
        claude)
            run_claude
            ;;
        codex)
            run_codex
            ;;
        *)
            echo "Unsupported agent: $AGENT" >&2
            return 1
            ;;
    esac
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --max-runs|--agent|--delay|--task-file|--tasks-per-run)
            if [[ -z ${2:-} || $2 == --* ]]; then
                echo "Missing value for $1" >&2
                exit 1
            fi
            ;;
    esac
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
    echo -e "${RED}Error:${NC} $TASK_FILE not found in $(pwd)" >&2
    echo "Run this script from the project root, or scaffold the harness first." >&2
    exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
    echo "Install jq to read $TASK_FILE before running automation." >&2
    exit 1
fi
if ! jq -se 'length == 1 and (.[0].tasks | type == "array")' "$TASK_FILE" >/dev/null; then
    echo "Expected one JSON object with a tasks array in $TASK_FILE." >&2
    exit 1
fi
if ! jq -e '.approval.status == "approved"' "$TASK_FILE" >/dev/null; then
    echo -e "${YELLOW}Warning:${NC} $TASK_FILE requires approval.status = approved." >&2
    echo "Review $ARCHITECTURE_FILE and $TASK_FILE with the user before starting unattended automation." >&2
    exit 1
fi

load_execution_defaults

case "$TASKS_PER_RUN" in
    ''|*[!0-9]*)
        echo -e "${RED}Error:${NC} --tasks-per-run must be a positive integer" >&2
        exit 1
        ;;
    0*)
        echo -e "${RED}Error:${NC} --tasks-per-run must be positive with no leading zero" >&2
        exit 1
        ;;
esac

case "$MAX_RUNS" in
    ''|*[!0-9]*)
        echo -e "${RED}Error:${NC} --max-runs must be a positive integer" >&2
        exit 1
        ;;
    0*)
        echo -e "${RED}Error:${NC} --max-runs must be positive with no leading zero" >&2
        exit 1
        ;;
esac

case "$DELAY" in
    ''|*[!0-9]*)
        echo -e "${RED}Error:${NC} --delay must be a non-negative integer" >&2
        exit 1
        ;;
esac

if [ "$AGENT" = "auto" ]; then
    AGENT=$(detect_agent)
    if [ -z "$AGENT" ]; then
        echo -e "${RED}Error:${NC} no supported agent CLI found." >&2
        echo "Install Claude Code or Codex, or pass --agent explicitly." >&2
        exit 1
    fi
fi

case "$AGENT" in
    claude|codex) ;;
    *) echo "Unsupported agent: $AGENT (expected claude, codex or auto)" >&2; exit 1 ;;
esac
if ! command -v "$AGENT" >/dev/null 2>&1; then
    echo "Required agent CLI not found: $AGENT" >&2
    exit 1
fi

TOTAL=$(count_total)
if [ "$TOTAL" -eq 0 ]; then
    echo -e "${YELLOW}Warning:${NC} $TASK_FILE has no tasks yet." >&2
    echo "Run the initializer workflow before starting unattended automation." >&2
    exit 1
fi

LOG_DIR="./automation-logs"
mkdir -p "$LOG_DIR"
MAIN_LOG="$LOG_DIR/automation-$(date +%Y%m%d_%H%M%S).log"

INITIAL_REMAINING=$(count_remaining)

echo ""
echo "========================================"
echo "  Long-Running Agent — Automation Loop"
echo "========================================"
echo ""

log "INFO" "Agent: $AGENT"
log "INFO" "Max runs: $MAX_RUNS"
log "INFO" "Architecture file: $ARCHITECTURE_FILE"
log "INFO" "Task file: $TASK_FILE"
if value=$(read_execution_string '.execution.default_mode_after_approval'); then
    log "INFO" "Execution default mode: $value"
fi
log "INFO" "Tasks per run: $TASKS_PER_RUN"
log "INFO" "Progress: $((TOTAL - INITIAL_REMAINING))/$TOTAL passing"
log "INFO" "Log: $MAIN_LOG"

for ((run = 1; run <= MAX_RUNS; run++)); do
    REMAINING_BEFORE=$(count_remaining)

    if [ "$REMAINING_BEFORE" -eq 0 ]; then
        log "SUCCESS" "All tasks completed before run $run"
        break
    fi

    log "PROGRESS" "Run $run of $MAX_RUNS"
    log "INFO" "Tasks remaining: $REMAINING_BEFORE"

    RUN_LOG="$LOG_DIR/run-${run}-$(date +%Y%m%d_%H%M%S).log"
    RUN_START=$(date +%s)

    set +e
    run_agent 2>&1 | tee "$RUN_LOG"
    run_status=("${PIPESTATUS[@]}")
    AGENT_EXIT=${run_status[0]}
    set -e

    if [ "${run_status[1]}" -ne 0 ]; then
        log "ERROR" "Could not write $RUN_LOG"
        exit 1
    fi

    RUN_END=$(date +%s)
    REMAINING_AFTER=$(count_remaining)
    COMPLETED_THIS_RUN=$((REMAINING_BEFORE - REMAINING_AFTER))

    if [ "$AGENT_EXIT" -eq 0 ]; then
        log "SUCCESS" "Run $run finished in $((RUN_END - RUN_START))s"
    else
        log "ERROR" "Run $run exited with code $AGENT_EXIT after $((RUN_END - RUN_START))s"
        exit "$AGENT_EXIT"
    fi

    if [ "$COMPLETED_THIS_RUN" -gt 0 ]; then
        log "SUCCESS" "Tasks completed this run: $COMPLETED_THIS_RUN"
    else
        log "WARNING" "No tasks completed this run"
    fi

    log "INFO" "Progress: $((TOTAL - REMAINING_AFTER))/$TOTAL passing"

    if [ "$COMPLETED_THIS_RUN" -le 0 ]; then
        log "WARNING" "Stopping because the batch made no progress"
        exit 1
    fi

    if [ "$run" -lt "$MAX_RUNS" ] && [ "$REMAINING_AFTER" -gt 0 ]; then
        log "INFO" "Waiting ${DELAY}s before next run..."
        sleep "$DELAY"
    fi
done

FINAL_REMAINING=$(count_remaining)
TOTAL_COMPLETED=$((INITIAL_REMAINING - FINAL_REMAINING))

echo ""
echo "========================================"
log "SUCCESS" "Automation finished"
log "INFO" "Tasks completed in this batch: $TOTAL_COMPLETED"
log "INFO" "Tasks remaining: $FINAL_REMAINING"
log "INFO" "Final progress: $((TOTAL - FINAL_REMAINING))/$TOTAL passing"

if [ "$FINAL_REMAINING" -eq 0 ]; then
    log "SUCCESS" "All tasks have been completed"
else
    log "WARNING" "Some tasks remain. Review automation-logs before running another batch."
fi
