# sdlc-local-dev

Everything needed to run the SDLC platform locally in Docker. Self-contained — all configuration and setup lives inside this repo; source code is picked up from sibling repos.

## Prerequisites

Clone this repo alongside `sdlc-control-plane`:

```
project/
├── sdlc-local-dev/         ← this repo
└── sdlc-control-plane/     ← code mounted into the local container
```

## Quick start

```bash
cd sdlc-local-dev
cp .env.example .env
make service-start
```

- FastAPI: http://localhost:8000
- Swagger UI: http://localhost:8000/docs
- PostgreSQL: localhost:5432

Test it:
```bash
curl http://localhost:8000/health
```

## Make commands

Run `make help` for the full list. Common ones:

| Command | Purpose |
|---|---|
| `make up` | Start all services |
| `make down` | Stop all services |
| `make build` | Rebuild images (after dependency changes) |
| `make clean` | Wipe all data (fresh start) |
| `make logs` | Tail logs from all services |
| `make shell-db` | psql inside postgres container |
| `make shell-api` | bash inside control-plane container |
| `make service-start s=postgres` | Start only postgres |
| `make service-stop s=control-plane` | Stop only control-plane |

## Layout

```
sdlc-local-dev/
├── docker-compose.yml         Services + volume mounts
├── Makefile                   Wrapper commands
├── .env                       Local config (gitignored)
├── .env.example               Template
├── postgres/
│   └── init.sql               Runs on first postgres start
│                              Creates id-sdlc-base-dev user (Azure Managed Identity locally)
├── mocks/
│   └── azure/
│       └── identity.py        Fake DefaultAzureCredential — returns POSTGRES_PASSWORD as token
│                              Mounted via PYTHONPATH so app code doesn't need to change
└── dockerfiles/
    └── control-plane.Dockerfile
                               Uses python:3.11 + uv + alembic + uvicorn --reload
```

## How it stays isolated from sibling repos

**Rule:** all setup, mocks, and glue live inside `sdlc-local-dev`. Sibling repos are never modified for local dev.

Three mechanisms make this work:

1. **PYTHONPATH override** — `mocks/` is mounted at `/mocks` and put first on Python's import path. When `app/db.py` runs `from azure.identity import DefaultAzureCredential`, it loads our fake instead of the real Azure SDK. Zero changes to the app.

2. **PostgreSQL init.sql** — creates the `id-sdlc-base-dev` user (which is a Managed Identity in Azure, but a normal PostgreSQL user locally) before migrations run. So the exact same Alembic migrations run identically in both environments.

3. **Live code mount** — `../sdlc-control-plane` is mounted at `/app` in the container. Edit code → uvicorn `--reload` picks it up instantly. No rebuild.

## Adding a new service

Steps:
1. Add a service to `docker-compose.yml`
2. Add its Dockerfile to `dockerfiles/`
3. If it uses Azure services (Key Vault, Service Bus, etc.), add a mock in `mocks/`
4. If it needs pre-created PostgreSQL objects, add SQL to `postgres/init.sql`
