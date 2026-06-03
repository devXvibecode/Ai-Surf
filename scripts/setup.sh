#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
echo "╔══════════════════════════════════╗"
echo "║     Odyssey Browser — Setup      ║"
echo "╚══════════════════════════════════╝"

# ── Server setup ──
echo ""
echo "[1/3] Setting up Python virtual environment..."
if [ ! -d "odyssey_server/venv" ]; then
    python3 -m venv odyssey_server/venv
    echo "      ✓ venv created"
else
    echo "      ✓ venv already exists"
fi

echo "[2/3] Installing Python dependencies..."
source odyssey_server/venv/bin/activate
pip install -q -r odyssey_server/requirements.txt
echo "      ✓ dependencies installed"

echo "[3/3] Creating .env if missing..."
if [ ! -f "odyssey_server/.env" ]; then
    cp odyssey_server/.env.example odyssey_server/.env
    echo "      ✓ .env created from .env.example"
    echo "      ⚠  Edit odyssey_server/.env and add your OpenAI API key!"
else
    echo "      ✓ .env already exists"
fi

echo ""
echo "╔══════════════════════════════════╗"
echo "║  Setup complete!                  ║"
echo "║                                   ║"
echo "║  Start server:                    ║"
echo "║    bash scripts/run.sh            ║"
echo "║                                   ║"
echo "║  Or manually:                     ║"
echo "║    source odyssey_server/venv/bin/activate  ║"
echo "║    uvicorn app.main:app --reload            ║"
echo "╚══════════════════════════════════╝"
