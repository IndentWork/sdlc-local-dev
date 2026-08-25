.PHONY: up down restart build migrate logs shell-api shell-db ps clean \
        service-start service-stop service-restart

# --- Full stack commands ---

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

# Tail logs from all services
logs:
	docker compose logs -f

# Show running containers and their status
ps:
	docker compose ps

# Wipe everything including the postgres volume (fresh start)
clean:
	docker compose down -v

# Run Alembic migrations manually (also runs automatically on startup)
migrate:
	docker compose exec control-plane uv run alembic upgrade head

# Open shell inside the API container
shell-api:
	docker compose exec control-plane bash

# Open psql inside the postgres container
shell-db:
	docker compose exec postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}


# --- Per-service commands ---
# Usage:
#   make service-start              → start all services
#   make service-start s=postgres   → start only postgres
#   make service-stop s=control-plane → stop only control-plane
#   make service-restart s=control-plane → restart only control-plane

service-start:
	docker compose up -d $(s)

service-stop:
	docker compose stop $(s)

service-restart:
	docker compose restart $(s)
