# Roadmap

This repo is the public face of a working production system. The full stack
runs in a private repository against a live database; what lands here is the
generalizable substrate — schema, design notes, eventually a sanitized fork of
the auto-doc engine and the boot trail orchestrator.

## Shipped

- **README.md** — architecture explainer with empirical validation. Covers
  premise, knowledge representation, attribution layer, phase chain, auto-
  generated documentation, boot trail, brain routing, codename system,
  inboxes, reproducible setup, and tested numbers.
- **schema/** — eight SQL files, run-in-order, that produce the canonical
  core: extensions, the triple store, the phase chain, the codename system
  with bundled wordlist, the attribution-trigger pattern, the per-corpus
  RLS preserved-chunks table, both inbox tables, and the boot-check table.
  All idempotent (`CREATE … IF NOT EXISTS`, `ON CONFLICT DO NOTHING`).

## Next

- **runbooks/from-zero-to-first-agent.md** — operator-facing walkthrough:
  apt-install Postgres + extensions, run the schema kit, configure
  `pg_hba.conf` for socket peer auth, create the first LOGIN role, write the
  first triple, watch the attribution trigger reject a forged source.
- **schema/09-house-warmth.sql** — optional: the shared-corpus pattern
  (a corpus that all members can write to, used for cross-agent context).
- **examples/** — sample queries demonstrating the canonical patterns:
  walking the phase chain, finding nearest-neighbor knowledge nodes by
  embedding, supersede-chain navigation, codename round-trip.

## Later

- **tools/auto-doc-engine/** — the Rust crate that renders deterministic
  markdown mirrors. Sanitization plan: the renderer emits a template with
  named placeholders (`{AGENT_ROSTER}`, `{SERVICES_TABLE}`, `{PORTS_LIST}`,
  `{ORIENTATION_CANON}`) instead of baking deployment specifics into the
  output. Two consumption paths:
    1. **Render-time substitution** — engine reads an optional per-deployment
       config (TOML), substitutes inline, emits a fully-rendered byte-stable
       `TRAIL.md`. Drift-detectable, hash-compare-skip preserved.
    2. **Read-time substitution** ("splat") — engine emits the template with
       placeholders intact; the boot orchestrator script does `cat TRAIL.md
       | <splat>` at session start, where `splat` is a small wrapper that
       expands placeholders from environment / config. Output is per-session,
       not artifact-stable, but the template is portable and a deployment
       can swap configs without re-rendering.
  Both paths supported. Public shippable shape is the placeholder template
  + a documented config schema.
- **tools/boot-trail/** — the eight-step orchestrator script. Needs path
  generalization (currently hardcodes a deployment-specific filesystem
  layout) and removal of references to specific agent personas.
- **runbooks/migration-from-markdown-to-database.md** — the playbook for the
  ingest pass that produced the empirical numbers in the README. Two-stage
  pipeline (markdown → triple candidates → attributed writes) with
  dispute-routing for ambiguous extractions.
- **runbooks/codename-generalization.md** — extending the codename system
  to additional tables (knowledge_nodes, sessions, ingest batches) using
  the same trigger pattern.
- **design/embedding-inception.md** — pre-chunking knowledge-node objects
  into typed placeholders and embedding fragments for retrieval-time
  ranking. The validation probe is in the README; the design notes will
  follow when the implementation lands.

## What this repo is NOT

- It is not a turnkey distribution. The brain-routing layer (llama.cpp
  config, model paths, classifier shim) is operational tooling that varies
  per host; bring your own. The chat backbone (Matrix homeserver or
  equivalent) is similarly a deployment choice.
- It is not a vendor pitch. There is no roadmap to "products." The point
  is the architecture, the schema, and the patterns — adapt them, fork
  them, contradict them.
- It does not mirror the private working tree row-for-row. Some columns
  on the live tables (deployment-specific reaction tracking, novel-writing
  metadata, family-tree fields) are domain extensions and stay private.

## Contributing

This is currently a one-operator project. If a piece of the schema or design
makes sense for your stack and you want to discuss extensions, open an issue.
PRs that generalize patterns further (more wordlists, alternative attribution
strategies, RLS variants) are welcome.
