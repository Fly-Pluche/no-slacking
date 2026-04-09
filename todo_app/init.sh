#!/bin/bash
set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$PROJECT_ROOT"

PORT=3000
LOG_FILE=".todo-app.dev.log"
SESSION_NAME="todo_app_dev"

echo "Initializing Todo App..."

if [ ! -f package.json ]; then
  echo "package.json not found. Scaffold the app before running init.sh."
  exit 1
fi

echo "Installing dependencies..."
npm install

if [ ! -x "./node_modules/.bin/next" ]; then
  echo "Next.js executable not found after dependency install."
  exit 1
fi

app_ready() {
  curl -fsS "http://127.0.0.1:$PORT" >/dev/null 2>&1
}

SCREEN_LIST=$(screen -list 2>/dev/null || true)

if printf '%s\n' "$SCREEN_LIST" | grep -q "[[:space:]]*[0-9]*\\.${SESSION_NAME}[[:space:]]"; then
  echo "Dev server already running in screen session $SESSION_NAME"
else
  if lsof -ti tcp:"$PORT" >/dev/null 2>&1; then
    echo "Port $PORT is already in use. Reusing the existing listener."
  else
    echo "Starting dev server..."
    screen -dmS "$SESSION_NAME" zsh -lc "cd '$PROJECT_ROOT' && exec ./node_modules/.bin/next dev --hostname 127.0.0.1 > '$LOG_FILE' 2>&1"
  fi
fi

for _ in $(seq 1 60); do
  if app_ready; then
    echo "App ready at http://127.0.0.1:$PORT"
    exit 0
  fi
  sleep 1
done

echo "Dev server did not become ready within 60 seconds."
echo "Check $LOG_FILE for details."
exit 1
