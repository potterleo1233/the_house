# Schema

Eight files that, run in order against a fresh PostgreSQL 18+ database, produce
the canonical core of the architecture described in the project README.

## Prerequisites

- PostgreSQL 18+ with `superuser` access for extension creation
- The `vector`, `pg_trgm`, and `btree_gin` extension packages installed on the
  host (e.g. `apt install postgresql-18-pgvector postgresql-contrib`)
- A target database. Convention used in this kit: `mydb`. Substitute freely.

## Run order

```bash
DB=mydb
for f in 01-extensions.sql \
         02-knowledge-nodes.sql \
         03-phase-chain.sql \
         04-codename-system.sql \
         05-attribution.sql \
         06-preserved-chunks.sql \
         07-inboxes.sql \
         08-boot-check.sql; do
  psql -d "$DB" -v ON_ERROR_STOP=1 -f "schema/$f"
done
```

## What each file does

- **01-extensions.sql** — installs `vector` (pgvector), `pg_trgm`, `btree_gin`.
- **02-knowledge-nodes.sql** — the canonical triple store. `(subject, predicate,
  object)` plus trust enum, supersede chain, agenda flag, embedding, and a
  `CURRENT_USER`-defaulted `source_agent` column for attribution.
- **03-phase-chain.sql** — `house` schema and `house.phase_state` with
  `prev_phase` / `next_phase` self-FKs forming a chain DAG.
- **04-codename-system.sql** — wordlist table, generator function (mod-by-card
  on `sha256` first two bytes), `code` column on `phase_state` populated by a
  `BEFORE INSERT` trigger. Wordlist seed bundled inline (Apache 2.0).
- **05-attribution.sql** — the trigger pattern that enforces
  `row.source_agent = CURRENT_USER` on every member-writable table. Includes a
  template for adding the same enforcement to your own tables.
- **06-preserved-chunks.sql** — vector-indexed transcript-chunk corpus map with
  per-corpus row-level security. Demonstrates the RLS pattern: each user
  writes only their own corpus + a shared corpus; an admin role bypasses.
- **07-inboxes.sql** — two channels (`driver_inbox` for human↔system, `inbox`
  for agent↔agent), both with `CURRENT_USER`-defaulted sender columns.
- **08-boot-check.sql** — the trail-token table that the orchestrator script
  reads at session start.

## Adapt to your deployment

Each file declares its assumed role names and corpus names at the top. Search
for the placeholders (e.g. `<admin_role>`, `<shared_corpus>`) and replace once
per file before running. The `pg_hba.conf` patterns required for the
attribution layer are documented in **05-attribution.sql** as commented
guidance — applying them needs a Postgres restart and is left for the operator.

## What is NOT included here

- The Rust auto-doc engine (deferred — needs sanitization to remove specific
  agent names and a personal-context row reference)
- The boot-trail orchestration script (deferred — needs path/agent
  generalization)
- The brain-routing layer (`llama.cpp` config, model paths, classifier shim) —
  this is operational tooling and varies per host

These will land in subsequent commits to this repo.
