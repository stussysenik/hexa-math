#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Backend
echo ">> Setting up Python venv..."
python3 -m venv "$ROOT/backend/.venv"
"$ROOT/backend/.venv/bin/pip" install -q -r "$ROOT/backend/requirements.txt"

echo ">> Starting SymPy backend on :8100..."
"$ROOT/backend/.venv/bin/uvicorn" main:app --app-dir "$ROOT/backend" --port 8100 --reload &
BACKEND_PID=$!

# Web
echo ">> Open www/index.html in your browser"
echo "   Backend: http://127.0.0.1:8100"
echo "   Serve www/ with any static server, e.g.:"
echo "   python3 -m http.server 5173 -d $ROOT/www"

trap "kill $BACKEND_PID 2>/dev/null" EXIT
wait
