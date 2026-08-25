.PHONY: up down restart logs migrate shell-api shell-db ps build

# Start all services in background
up:
	docker compose up -d

# Stop all services
down:
	docker compose down

# Rebuild images and start (use after dependency changes)
build:
	docker compose up -d --build

# Restart all services
restart:
	docker compose restart

# Run Alembic migrations manually (also runs automatically on startup)
migrate:
	docker compose exec control-plane uv run alembic upgrade head

# Tail logs from all services
logs:
	docker compose logs -f

# Tail logs from one service: make logs-api or make logs-db
logs-api:
	docker compose logs -f control-plane

logs-db:
	docker compose logs -f postgres

# Open shell inside the API container
shell-api:
	docker compose exec control-plane bash

# Open psql inside the postgres container
shell-db:
	docker compose exec postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}

# Show running containers and their status
ps:
	docker compose ps

# Wipe everything including the postgres volume (fresh start)
clean:
	docker compose down -v
