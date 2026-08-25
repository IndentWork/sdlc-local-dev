FROM python:3.11-slim

WORKDIR /app

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# Install dependencies from the control-plane pyproject.toml.
# Build context is set to ../sdlc-control-plane in docker-compose.yml,
# so paths here are relative to that directory.
COPY pyproject.toml uv.lock* ./

# git is required to install sdlc-shared from GitHub — not in slim image by default
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*

RUN uv sync --frozen --no-dev

# Run migrations then start FastAPI with hot reload.
# --reload watches /app for changes — no rebuild needed during development.
CMD ["sh", "-c", "uv run alembic upgrade head && uv run uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload"]
