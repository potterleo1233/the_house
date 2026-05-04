-- 08-boot-check.sql
-- The trail-token table the orchestrator script reads at session start.
-- The trail itself is a shell script (not yet shipped in this repo) that
-- queries this table at each step, prints the token, and concatenates them
-- into a final passphrase only if all steps pass.
--
-- The shape: every step has a stable `key`, a token in `value`, prose in
-- `context`, and a hint at `next_step`. status = 'current' is the active
-- row; rows with other statuses are kept for audit / rollback.

CREATE TABLE IF NOT EXISTS public.boot_check (
  key       text NOT NULL,
  value     text NOT NULL,
  context   text NOT NULL,
  next_step text NOT NULL,
  status    text NOT NULL DEFAULT 'current'
              CHECK (status IN ('current', 'historical', 'superseded', 'disputed', 'retracted')),
  PRIMARY KEY (key, status)
);

-- Sample seed showing the shape. Replace with your own tokens / prose.
INSERT INTO public.boot_check (key, value, context, next_step) VALUES
  ('trail_start',
   'BRAVO',
   'Postgres reachable via socket peer auth.',
   'Run a knowledge-store query (step 2) to confirm read path is live.'),
  ('trail_knowledge',
   'CHARLIE',
   'Knowledge store responsive; embedding search live.',
   'Confirm chat backbone reachable (step 3).')
ON CONFLICT DO NOTHING;
