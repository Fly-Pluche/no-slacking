#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
export NO_SLACKING_ARCHITECTURE_FILE=todo_app/architecture.md
export NO_SLACKING_TASK_FILE=todo_app/task.json
exec bash no-slacking/scripts/run-automation.sh "$@"
