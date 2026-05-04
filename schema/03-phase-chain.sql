-- 03-phase-chain.sql
-- Project state as a DAG. Each phase points at its predecessor (and optionally
-- its successor) via self-referential FKs. Walk the chain with WITH RECURSIVE.
--
-- where_we_are and next_action hold the live planning state — these are the
-- canonical session-to-session handoff, not freeform notes.

CREATE SCHEMA IF NOT EXISTS house;

CREATE TABLE IF NOT EXISTS house.phase_state (
  id            serial PRIMARY KEY,
  phase_name    text NOT NULL,
  description   text NOT NULL,
  status        text NOT NULL DEFAULT 'not_started'
                  CHECK (status IN ('not_started', 'in_progress', 'blocked', 'done')),

  -- Live planning state.
  where_we_are  text,
  next_action   text,

  -- Chain pointers.
  prev_phase    integer REFERENCES house.phase_state(id),
  next_phase    integer REFERENCES house.phase_state(id),

  -- Optional cross-references.
  tool_pointers text[],
  git_hash      text,
  parent_plan   text,

  -- Codename column populated by 04-codename-system.sql trigger (added later).

  saved_at      timestamptz NOT NULL DEFAULT now(),
  created_at    timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_phase_status ON house.phase_state (status);
CREATE INDEX IF NOT EXISTS idx_phase_plan   ON house.phase_state (parent_plan);

-- Example: walk the chain from the root in order.
--
--   WITH RECURSIVE chain AS (
--     SELECT id, phase_name, status, where_we_are, next_action,
--            prev_phase, 0 AS chain_pos
--       FROM house.phase_state
--      WHERE prev_phase IS NULL
--     UNION ALL
--     SELECT p.id, p.phase_name, p.status, p.where_we_are, p.next_action,
--            p.prev_phase, c.chain_pos + 1
--       FROM house.phase_state p
--       JOIN chain c ON p.prev_phase = c.id
--   )
--   SELECT id, phase_name, status, where_we_are, next_action
--     FROM chain
--    ORDER BY chain_pos;
