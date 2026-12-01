#!/usr/bin/env bash
# Start (or restart) the Filla server.
# Frees the port first, so a suspended or orphaned old server never blocks
# a restart, then runs uvicorn. Stop with Ctrl+C.
#
# Auto-reload is off by default. A reload kills any tailor that is running,
# and iCloud touching files in a synced Documents folder looks like a code
# change, so the server kept restarting by itself. While editing the server
# code, start it with ./run.sh --reload (or FILLA_RELOAD=1).

set -e
cd "$(dirname "$0")"

echo "Starting Filla..."

# Activate the project venv first, so every python3 below is the venv one.
for venv in ../.venv/bin/activate .venv/bin/activate; do
  if [ -f "$venv" ]; then
    # shellcheck disable=SC1090
    source "$venv"
    # A venv made by uv or with --without-pip has no pip. Editors then fail
    # every time they list packages, so put pip back once.
    if ! python3 -m pip --version >/dev/null 2>&1; then
      echo "Adding pip to the virtual environment."
      python3 -m ensurepip --upgrade >/dev/null 2>&1 || true
    fi
    break
  fi
done

PORT="${FILLA_PORT:-$(python3 -c "
import yaml
print(yaml.safe_load(open('../config.yaml'))['server'].get('port', 8765))
" 2>/dev/null || echo 8765)}"

# -n and -P skip hostname and port name lookups. Without them lsof can hang
# for a long time on a slow or offline network. -sTCP:LISTEN only matches the
# old server itself, so Chrome connections to the port are never killed.
PIDS=$(lsof -nP -ti tcp:"$PORT" -sTCP:LISTEN 2>/dev/null || true)
if [ -n "$PIDS" ]; then
  echo "Port $PORT is held by process(es) $PIDS, freeing it."
  kill -9 $PIDS 2>/dev/null || true
  sleep 0.3
fi

echo "Filla server on http://127.0.0.1:$PORT (Ctrl+C to stop)"
RELOAD=()
if [ "${1:-}" = "--reload" ] || [ "${FILLA_RELOAD:-0}" = "1" ]; then
  RELOAD=(--reload)
  echo "Auto-reload is on, code changes restart the server."
fi
exec python3 -m uvicorn app:app --host 127.0.0.1 --port "$PORT" "${RELOAD[@]}"
