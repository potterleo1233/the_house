-- 07-inboxes.sql
-- Two distinct inbox channels. Pick by direction:
--   driver_inbox  — human → system (operator notes; commands; "I'm online")
--   inbox         — agent ↔ agent  (structured mail between processes)
--
-- Both default sender to CURRENT_USER and (with the trigger from
-- 05-attribution.sql adapted) enforce equality at write time.

CREATE TABLE IF NOT EXISTS public.driver_inbox (
  id       serial PRIMARY KEY,
  ts       timestamp DEFAULT now(),
  sender   text DEFAULT CURRENT_USER,
  message  text,
  read_at  timestamp
);

CREATE TABLE IF NOT EXISTS public.inbox (
  id        serial PRIMARY KEY,
  target    text,         -- recipient agent name
  subject   text,
  body      text,
  source    text DEFAULT CURRENT_USER,
  ts        timestamp DEFAULT now(),
  vault_path text,
  shadow_ok integer DEFAULT 1
);

-- Sender attribution enforcement (mirrors knowledge_nodes pattern). Adapted
-- to use the column name used in each inbox table.

CREATE OR REPLACE FUNCTION public.enforce_inbox_sender()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_TABLE_NAME = 'driver_inbox' THEN
    IF NEW.sender IS DISTINCT FROM CURRENT_USER THEN
      RAISE EXCEPTION
        'driver_inbox.sender=% does not match CURRENT_USER=%', NEW.sender, CURRENT_USER;
    END IF;
  ELSIF TG_TABLE_NAME = 'inbox' THEN
    IF NEW.source IS DISTINCT FROM CURRENT_USER THEN
      RAISE EXCEPTION
        'inbox.source=% does not match CURRENT_USER=%', NEW.source, CURRENT_USER;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_driver_inbox_sender ON public.driver_inbox;
CREATE TRIGGER trg_driver_inbox_sender
  BEFORE INSERT OR UPDATE ON public.driver_inbox
  FOR EACH ROW EXECUTE FUNCTION public.enforce_inbox_sender();

DROP TRIGGER IF EXISTS trg_inbox_sender ON public.inbox;
CREATE TRIGGER trg_inbox_sender
  BEFORE INSERT OR UPDATE ON public.inbox
  FOR EACH ROW EXECUTE FUNCTION public.enforce_inbox_sender();
