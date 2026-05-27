# database

Database services for Apex IT Innovations applications. A single shared **Postgres 15** instance + **pgAdmin 4** admin panel on the `apex-internal` Docker network. Each Apex application owns its own database in this instance; cross-app access happens only through documented APIs, never direct DB joins.

## Services

### Postgres container

- **Port:** 5432
- **Network:** `apex-internal` (external — must exist before `docker compose up`)
- **Default credentials:** user `admin` / password `password` (for the shared `apex` DB used as a smoke-test target — real apps use per-app roles, see below)
- **Persistent storage:** `postgres-data` named volume mounted at `/var/lib/postgresql/data`. **Do not remove this volume — all app data lives there.**
- **Init scripts:** anything in `./init/*.sql` runs once on first container start (when the data directory is empty). Use this to create per-app databases + roles.

### Per-app databases

Each Apex application gets its own database + login role created via an init script. Current consumers:

| App | Database | Role | Init script |
|---|---|---|---|
| HIVE ([guzm0/hive-platform](https://github.com/guzm0/hive-platform)) | `hive` | `hive_app` | [`init/01-create-hive-db.sql`](./init/01-create-hive-db.sql) |

To add a new app, drop a `02-create-<app>-db.sql` (or higher number) into `./init/` and open a PR.

### pgAdmin container

Admin panel for browsing every database in the instance.

- **URL:** http://localhost:5050 (or `<host-ip>:5050` over the LAN)
- **Email:** connor.mckinnis@apexnc.org
- **Password:** password

## Operations

```bash
docker compose up -d          # start the stack
docker compose down           # stop (data persists in the volume)
docker compose down -v        # ⚠️  WIPES the postgres-data volume — DO NOT run in prod
docker compose logs -f db     # tail Postgres logs
pg_dump -h localhost -U hive_app hive > hive-backup-$(date +%F).sql
```

### Backups

Nightly `pg_dump <db>` for every per-app database is recommended; coordinate with each app team for the schedule + retention policy.
