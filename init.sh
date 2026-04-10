#!/bin/bash
set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$PROJECT_ROOT"

echo "Initializing Realtime Workspace Todos..."

if [ -x "todo_app/init.sh" ]; then
  exec bash "todo_app/init.sh"
fi

echo "todo_app/init.sh not found. Run the scaffold task first."
exit 1
