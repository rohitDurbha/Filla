#!/usr/bin/env bash
# Double-click to start Filla on macOS. Keep this window open while applying.
cd "$(dirname "$0")"
if [ ! -d .venv ]; then
  echo "First run, setting things up (about a minute)..."
  # iCloud skips *.nosync, so the libraries stay on disk in a synced Documents
  python3 -m venv .venv.nosync
  ln -s .venv.nosync .venv
  ./.venv/bin/pip install -q -r server/requirements.txt
fi
cd server && exec ./run.sh
