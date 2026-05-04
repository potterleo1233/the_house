# A self-hosted multi-agent knowledge stack: postgres-canonical, peer-attributed, locally-inferenced

> **What's here:** architecture explainer (this file), reproducible schema kit
> (`schema/`), and a roadmap for what's coming next (`ROADMAP.md`). The schema
> is shipped — eight idempotent SQL files that produce the canonical core
> against a fresh PostgreSQL 18+ database.

## Premise

The database is the single source of truth for durable agent memory; markdown is a regenerated mirror, never canon. Every fact, project state, communication channel, rule, and policy lives as rows. Files on disk that look authoritative are deterministic outputs of a generator that reads the database — and every such file carries an explicit notice declaring the database canonical.

## Knowledge representation

Triples in the shape `(subject, predicate, object)` augmented with a trust enum (`current` / `superseded` / `retracted`), a self-referential supersede chain, an agenda boolean separating active-plan rows from reference and history, and a vector column for pgvector search. Speech-act predicates (`noted`, `said`, `observed`) are excluded from synonym collapse — only the supersede chain advances them. Hard requirements, project descriptions, decisions, and resume snapshots all coexist in this single corpus, distinguished by predicate.

## Attribution layer

Every agent — including human operators — runs as a distinct Unix user mapped to a Postgres LOGIN role via socket peer authentication. A trigger on every member-writable table enforces equality between `current_user` and the row's authored-by column, raising on mismatch. Row-level security scopes write authority on per-corpus tables (each member writes its own corpus plus a shared corpus); a NOLOGIN group role grants cross-corpus reads. Admin DDL connects via TCP as the schema-owner role; member writes always traverse the socket. Privileged operations are deposited as scripts in a designated inbox directory and executed by the human operator from their own terminal — never by an agent.

## Phase chain

Project state is a DAG embedded in a single table via `prev_phase` / `next_phase` self-referential foreign keys; a recursive CTE walks chain-order. Each phase has structured `where_we_are` and `next_action` columns holding the live planning state — these are the canonical session-to-session handoff, not freeform notes.

## Auto-generated documentation

A Rust crate consumes the database and emits deterministic markdown mirrors. Renderers are hand-rolled string formatters (no template engine) over typed loaders returning strongly-shaped row structs. Output is hash-compare-skipped: if rendered content matches the on-disk sha256, the write is suppressed. A `check` command walks every known doc and exits nonzero on drift — a CI gate. The boot orientation trail consumes one of these renderers; the system explains itself to a fresh agent via documents the system itself produces.

## Boot trail

An eight-step verification runner confirming an agent can actually use the infrastructure: socket reachability, knowledge-store query, communication backbone, dashboard liveness, brain-routing config, internet egress, presence of orientation memories, and a tools-mastery section exercising every primary read path. Each step emits an ordered token; only a complete run yields the final passphrase. Failure halts the agent before any write.

## Brain routing

Three tiers behind a stable interface: a small CPU classifier (sub-second, scoring 1-10) decides routing; a primary local LLM (~30B-class mixture-of-experts, GPU-served via llama.cpp on Vulkan) handles conversational and tool-use work; a cloud-API fallback engages on classifier verdict or local-tier outage. A small embedding model on the same llama.cpp host serves vector queries. Override flags pin to a tier when a session demands it.

## Codename system

Memorable two-word handles are derived from a deterministic hash of stable per-row attributes (id and creation timestamp), looked up against an indexed wordlist table partitioned by part-of-speech, with mod-by-cardinality on the first two bytes of sha256. Storage, not math, makes the mapping bidirectional: codenames are materialized in a unique-indexed column populated by a BEFORE INSERT trigger so they cannot be omitted. Stable inputs survive renames; the codename does not migrate when a phase is rescoped.

## Inboxes

Two distinct tables: a human→system channel and an agent↔agent channel, both trigger-enforced on `sender = current_user`. The chat homeserver carries underlying transport for human conversation; the inbox tables sit above it providing structured, queryable, attributable mail.

## Reproducible setup

1. PostgreSQL with `pgvector`, `pg_trgm`, `btree_gin`; built-in `sha256()` for hashing.
2. Schema: triples table with vector column and trust/agenda/supersede metadata; a phase-chain table; a preserved-chunks table for transcript embeddings; a wordlist table; two inbox tables; a boot-check table for trail tokens.
3. `pg_hba` for socket peer auth; one LOGIN role per agent + a NOLOGIN house group; role-equals-`current_user` triggers on every member-writable table; RLS policies keying off `current_user`.
4. Per-agent Unix users with home-dir secrets at chmod 600; shared constants under a single shared filesystem root.
5. A chat homeserver and per-agent client identities for human-readable cross-agent communication.
6. A llama.cpp host serving three endpoints (chat, classifier, embeddings) on a single Vulkan-capable GPU; a small CPU-side classifier process; an SDK-mediated cloud fallback.
7. A reverse proxy with edge identity gating.
8. Systemd-user units for service lifecycle. No container runtime.
9. The auto-doc generator binary on `$PATH`; the boot-trail script consumes it.
10. The privileged-ops inbox convention from §3.

## Empirical validation

**Migration to single-source-of-truth.** A two-week ingest pass against accumulated session transcripts produced 2,324 attributed triple writes from 2,402 extraction candidates: 96.8% direct write, 0.7% routed to a manual-review queue, 0.0% errors, 100% sender attribution under peer-auth triggers. The knowledge-store cardinality went from 430 to 2,754 rows in a single coordinated pass.

**Boot trail liveness.** Eight-of-eight steps pass under multiple Unix-user contexts (admin role + member role); per-step token emission and final-passphrase concatenation both deterministic. Failure of any step halts the agent before any write is permitted.

**Auto-doc engine test surface.** Nine of nine integration + unit tests pass on a clean build: typed loader correctness, idempotent hash-compare-skip, atomic write semantics, drift detection. Rendered output is byte-stable across reruns — `sha256` of the canonical trail document matches across consecutive generations under unchanged DB state.

**Vector recall on the local embedding tier.** A controlled retrieval probe over eight pre-chunked sentences from a single triple object produced top-1 matches against three semantically distinct natural-language queries with cosine-similarity margins of 0.77 vs 0.60, 0.81 vs 0.53, and 0.50 vs 0.42 between hit and runner-up. The local embedding model is sufficient at the row-fragment granularity for retrieval-augmented rendering at generation time.

**Local-inference economics.** A multi-step refactor — read brief, edit a system-orientation script, re-execute the boot trail end-to-end, verify, commit — was completed by a local-inference agent on the ~30B primary tier, with attribution clean to the agent's Unix role via peer-auth and write-side trigger enforcement. Marginal inference cost: zero. Cloud-API fallback was engaged on the same day for a parallel architectural build whose context-window economics favored a frontier-tier model; the two-tier blend is what the routing layer is for.

**Codename namespace.** 108 adjectives × 252 nouns = 27,216 distinct two-word handles available; eleven phase rows backfilled deterministically with no collision; unique-index on the materialized column will surface a collision at insert time well below the birthday-paradox threshold.

## Current state

Active triples: ~2,800. Preserved chunks across six per-agent corpora: ~9,200 — fully vector-indexed. Phase chain: eleven phases tracked. Auto-doc renderers: two live (resume and trail), a third stubbed for the next milestone. Boot trail self-orients from the auto-doc trail output, replacing a hand-curated heredoc. Codename system live on the phase-chain table, generalizable to any table by repeating the trigger pattern.

The architectural bet: durable structure + attributed writes + deterministic mirrors + local inference yields a system that can be reasoned about at the row level, audited after the fact at arbitrary granularity, and operated at zero marginal inference cost for the bulk of routine work.
