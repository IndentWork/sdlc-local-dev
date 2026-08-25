.PHONY: help up down restart build migrate logs shell-api shell-db ps clean \
        service-start service-stop service-restart

# Default target — show help
help:
	@echo ""
	@echo "SDLC Local Dev — available commands"
	@echo "====================================="
	@echo ""
	@echo "Full stack:"
	@echo "  make up                        Start all services in background"
	@echo "  make down                      Stop all services"
	@echo "  make build                     Rebuild images and start (after dependency changes)"
	@echo "  make restart                   Restart all services"
	@echo "  make clean                     Stop all services and wipe all data (fresh start)"
	@echo ""
	@echo "Logs & status:"
	@echo "  make logs                      Tail logs from all services"
	@echo "  make ps                        Show running containers and status"
	@echo ""
	@echo "Database:"
	@echo "  make migrate                   Run Alembic migrations manually"
	@echo "  make shell-db                  Open psql inside the postgres container"
	@echo ""
	@echo "Shells:"
	@echo "  make shell-api                 Open bash inside the control-plane container"
	@echo ""
	@echo "Per-service commands (use s=<service> to target one service):"
	@echo "  make service-start             Start all services"
	@echo "  make service-start s=postgres  Start only postgres"
	@echo "  make service-stop s=control-plane   Stop only control-plane"
	@echo "  make service-restart s=control-plane Restart only control-plane"
	@echo ""
	@echo "Services:"
	@echo "  postgres        PostgreSQL 16 — available at localhost:5432"
	@echo "  control-plane   FastAPI management API — available at localhost:8000"
	@echo "                  Swagger UI: http://localhost:8000/docs"
	@echo ""

# --- Full stack commands ---

up:
	docker compose up -d

down:
	docker compose down

build:
	docker compose up -d --build

restart:
	docker compose restart

logs:
	docker compose logs -f

ps:
	docker compose ps

clean:
	docker compose down -v

migrate:
	docker compose exec control-plane uv run alembic upgrade head

shell-api:
	docker compose exec control-plane bash

shell-db:
	docker compose exec postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}

# --- Per-service commands ---

service-start:
	docker compose up -d $(s)

service-stop:
	docker compose stop $(s)

service-restart:
	docker compose restart $(s)
