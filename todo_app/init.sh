#!/bin/bash
set -euo pipefail

PROJECT_ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$PROJECT_ROOT"

PORT=3000
LOG_FILE=".todo-app.dev.log"
SESSION_NAME="todo_app_dev"
READY_TIMEOUT_SECONDS=60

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

if [ -f ".env.example" ] && [ ! -f ".env" ]; then
  cp ".env.example" ".env"
  echo "Created .env from .env.example"
fi

if [ -f "prisma.config.ts" ]; then
  echo "Generating Prisma client..."
  npm run db:generate

  if [ -d "prisma/migrations" ] && find "prisma/migrations" -mindepth 1 -maxdepth 1 -type d | grep -q .; then
    echo "Applying Prisma migrations..."
    npm run db:deploy
  fi
fi

app_ready() {
  curl -fsS --max-time 2 "http://127.0.0.1:$PORT" >/dev/null 2>&1
}

print_access_urls() {
  echo "App ready at http://127.0.0.1:$PORT"
  echo "Register: http://127.0.0.1:$PORT/register"
  echo "Login:    http://127.0.0.1:$PORT/login"
  echo "Todos:    http://127.0.0.1:$PORT/todos"
}

managed_session_exists() {
  local screen_list
  screen_list=$(screen -list 2>/dev/null || true)
  printf '%s\n' "$screen_list" | grep -q "[[:space:]]*[0-9]*\\.${SESSION_NAME}[[:space:]]"
}

port_in_use() {
  lsof -ti tcp:"$PORT" >/dev/null 2>&1
}

listener_pids() {
  lsof -ti tcp:"$PORT" 2>/dev/null || true
}

listeners_belong_to_project() {
  local pid
  local cwd
  local found=0

  for pid in $(listener_pids); do
    found=1
    cwd=$(lsof -a -p "$pid" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p' | head -n 1)

    if [ "$cwd" != "$PROJECT_ROOT" ]; then
      return 1
    fi
  done

  [ "$found" -eq 1 ]
}

wait_for_ready() {
  for _ in $(seq 1 "$READY_TIMEOUT_SECONDS"); do
    if app_ready; then
      print_access_urls
      return 0
    fi
    sleep 1
  done

  return 1
}

stop_managed_session() {
  if managed_session_exists; then
    echo "Stopping stale managed screen session $SESSION_NAME"
    screen -S "$SESSION_NAME" -X quit || true
  fi
}

wait_for_port_release() {
  for _ in $(seq 1 10); do
    if ! port_in_use; then
      return 0
    fi
    sleep 1
  done

  return 1
}

stop_stale_listener() {
  local pids
  pids=$(listener_pids)

  if [ -z "$pids" ]; then
    return 0
  fi

  echo "Stopping stale listener(s) on port $PORT: $pids"
  kill $pids >/dev/null 2>&1 || true

  if wait_for_port_release; then
    return 0
  fi

  pids=$(listener_pids)

  if [ -n "$pids" ]; then
    echo "Force-stopping stale listener(s) on port $PORT: $pids"
    kill -9 $pids >/dev/null 2>&1 || true
  fi

  wait_for_port_release
}

if managed_session_exists; then
  if app_ready; then
    echo "Dev server already running in screen session $SESSION_NAME"
    print_access_urls
    exit 0
  fi

  stop_managed_session

  if ! wait_for_port_release; then
    if ! stop_stale_listener; then
      echo "Managed screen session stopped, but port $PORT is still busy."
      echo "Free the port, then rerun init.sh."
      exit 1
    fi
  fi
fi

if port_in_use; then
  if app_ready; then
    echo "Port $PORT already serves the app. Reusing the existing listener."
    print_access_urls
    exit 0
  fi

  if listeners_belong_to_project; then
    if ! stop_stale_listener; then
      echo "A stale project listener is holding port $PORT, and it could not be stopped automatically."
      echo "Free the port, then rerun init.sh."
      exit 1
    fi

    echo "Starting dev server..."
    rm -f "$LOG_FILE"
    screen -dmS "$SESSION_NAME" zsh -lc "cd '$PROJECT_ROOT' && exec ./node_modules/.bin/next dev --hostname 127.0.0.1 > '$LOG_FILE' 2>&1"

    if wait_for_ready; then
      exit 0
    fi

    echo "Dev server did not become ready within 60 seconds."
    echo "Check $LOG_FILE for details."
    exit 1
  fi

  echo "Port $PORT is already in use by another process, but the app is not responding."
  echo "Free the port, then rerun init.sh."
  exit 1
fi

echo "Starting dev server..."
rm -f "$LOG_FILE"
screen -dmS "$SESSION_NAME" zsh -lc "cd '$PROJECT_ROOT' && exec ./node_modules/.bin/next dev --hostname 127.0.0.1 > '$LOG_FILE' 2>&1"

if wait_for_ready; then
  exit 0
fi

echo "Dev server did not become ready within 60 seconds."
echo "Check $LOG_FILE for details."
exit 1
