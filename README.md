# Odyssey Browser

AI-powered, goal-driven browser. Android-first, open-source.

```
"What would you like to accomplish?"
```

## Quick Start (Termux / Linux)

```bash
# 1. One-time setup — creates venv, installs deps
cd odyssey-browser
bash scripts/setup.sh

# 2. Start the server (auto-activates venv)
bash scripts/run.sh

# 3. In another terminal, start Flutter app
#    (install Flutter first — see below)
# cd odyssey_app && flutter pub get && flutter run
```

That's it. Server starts at `http://0.0.0.0:8000`.
Health check: `curl http://localhost:8000/health`

## Flutter on Termux (Phone)

```bash
pkg install clang cmake ninja pkg-config gtk3
pkg install flutter  # if available in your repo

# Or download manually:
# https://docs.flutter.dev/get-started/install/linux/android
# Then: export PATH="$PATH:$HOME/flutter/bin"
```

Once installed:
```bash
cd odyssey_app
flutter pub get
flutter run
```

## Architecture

```
┌─────────────────────────────────┐
│        Flutter App (Android)     │
│  ┌─────────┐ ┌───────────────┐  │
│  │ Chat UI │ │ Browser Wkspc │  │
│  └────┬────┘ └───────┬───────┘  │
│       │              │          │
│  ┌────▼──────────────▼───────┐  │
│  │     AI Service Provider    │  │
│  │  (Abstraction Layer)       │  │
│  └────┬──────────────┬───────┘  │
│       │              │          │
│  ┌────▼───┐   ┌──────▼────┐   │
│  │ OpenAI │   │ Server    │   │
│  │ Direct │   │ (REST/WS) │   │
│  └────────┘   └──────┬────┘   │
└──────────────────────┼─────────┘
                       │
┌──────────────────────▼─────────┐
│      FastAPI Server             │
│  ┌──────────┐ ┌────────────┐   │
│  │ AI Router│ │ SQLite DB  │   │
│  └────┬─────┘ └────────────┘   │
│  ┌────▼─────┐                  │
│  │ Providers│                  │
│  │ OAI/Anth │                  │
│  └──────────┘                  │
└────────────────────────────────┘
```

## Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter, Riverpod, GoRouter |
| Backend | FastAPI, SQLModel, httpx |
| Database | SQLite (async via aiosqlite) |
| AI Router | Strategy pattern, provider-agnostic |
| State | Riverpod (compile-safe, testable) |

## Project Structure

```
odyssey-browser/
├── odyssey_app/          # Flutter mobile app
│   └── lib/
│       ├── app/          # App shell, theme, router
│       ├── core/         # AI, network, storage, settings
│       └── features/     # Chat, workspace, planner, tasks, settings
└── odyssey_server/       # FastAPI backend
    ├── app/
    │   ├── api/          # REST + WebSocket routes
    │   ├── core/ai/      # AI provider abstraction
    │   ├── db/           # SQLite models + connection
    │   └── models/       # Pydantic schemas
    ├── scripts/
    │   ├── run.sh        # Start server (auto venv)
    │   └── setup.sh      # One-time setup
    └── .env.example
```

## Phase 1 — What's Included

- Flutter app with Riverpod state management
- GoRouter navigation (Home → Chat → Settings)
- AI Abstraction Layer (OpenAI provider implemented)
- Chat UI with streaming responses and markdown
- Hive-based conversation persistence
- FastAPI server with REST + WebSocket endpoints
- SQLite database with full schema (8 tables)
- Settings screen (server URL, AI provider, API keys)

## API Endpoints

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/health` | Health check |
| POST | `/api/v1/chat/completions` | Non-streaming chat |
| WS | `/api/v1/ws/chat` | Streaming chat |
| GET | `/api/v1/settings` | Get server settings |
| PUT | `/api/v1/settings` | Update server settings |

## Design Decisions

- **Riverpod over BLoC**: Compile-safe providers, no BuildContext dependency, async-native, better streaming support.
- **FastAPI over Django**: Lighter weight, Python-native async for WebSocket streaming, Pydantic validation built-in.
- **SQLite over Postgres**: Zero infrastructure, single-file, good enough for single-user. Migrates up easily.
- **Clean Architecture**: May feel heavy for MVP, but prevents spaghetti when features grow.
- **WebSocket for streaming**: Lower latency than SSE for bidirectional communication; single connection handles send + receive.
