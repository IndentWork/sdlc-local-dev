FROM python:3.11-slim

WORKDIR /app

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# Install dependencies from the control-plane pyproject.toml
# Volume mount will overlay /app with live code — deps are pre-installed in image
COPY ../sdlc-control-plane/pyproject.toml ../sdlc-control-plane/uv.lock* ./
RUN uv sync --frozen --no-dev

# Run migrations then start FastAPI with hot reload.
# --reload watches /app for changes — no rebuild needed during development.
CMD ["sh", "-c", "uv run alembic upgrade head && uv run uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload"]
