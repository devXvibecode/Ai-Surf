#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
PROJECT_ROOT=$(pwd)

echo "╔══════════════════════════════════╗"
echo "║     Odyssey Browser — Server     ║"
echo "╚══════════════════════════════════╝"
echo ""

# ── Activate virtual environment ──
VENV_DIR="$PROJECT_ROOT/odyssey_server/venv"
if [ ! -d "$VENV_DIR" ]; then
    echo "Creating virtual environment..."
    python3 -m venv "$VENV_DIR"
fi
source "$VENV_DIR/bin/activate"

# ── Install dependencies if needed ──
pip install -q -r "$PROJECT_ROOT/odyssey_server/requirements.txt"

# ── Ensure .env exists ──
if [ ! -f "$PROJECT_ROOT/odyssey_server/.env" ]; then
    cp "$PROJECT_ROOT/odyssey_server/.env.example" "$PROJECT_ROOT/odyssey_server/.env"
    echo ""
    echo "⚠  Created .env from .env.example"
    echo "   Edit odyssey_server/.env and add your OpenAI API key before chatting!"
    echo ""
fi

# ── Start server ──
echo "Starting server at http://0.0.0.0:8000"
echo "Health check: http://localhost:8000/health"
echo ""
cd "$PROJECT_ROOT/odyssey_server"
exec uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
