-- 05-attribution.sql
-- Per-row author attribution enforced at the database. Every member-writable
-- table has a column defaulting to CURRENT_USER, and a trigger that raises
-- if a write tries to set the column to anything other than CURRENT_USER.
--
-- This is the load-bearing piece. Without it, "the database knows who did
-- this" reduces to convention. With it, attribution is invariant.

-- ============================================================
-- Prerequisite: pg_hba.conf for socket peer authentication
-- ============================================================
--
-- This file does not modify pg_hba.conf (that requires a Postgres restart
-- and operator privileges outside SQL). The required entry pattern is:
--
--   # local <database> <user>           <auth-method>
--   local    all       <admin_role>      peer  map=admin_map
--   local    all       all              peer  map=member_map
--
-- Companion pg_ident.conf:
--
--   # MAPNAME       SYSTEM-USERNAME    PG-USERNAME
--   member_map      <unix_user_a>      <unix_user_a>
--   member_map      <unix_user_b>      <unix_user_b>
--   admin_map       <admin_unix_user>  <admin_role>
--
-- Each agent runs as a Unix user; that user maps 1:1 to a PG LOGIN role.
-- The admin role is the schema owner; admin DDL connects via TCP, member
-- writes always traverse the socket and therefore get peer-authed.

-- ============================================================
-- Per-table attribution trigger
-- ============================================================

-- Generic trigger function: enforces NEW.<author_column> = CURRENT_USER on
-- INSERT and UPDATE. Reusable across tables.
CREATE OR REPLACE FUNCTION public.enforce_source_agent_equals_current_user()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.source_agent IS DISTINCT FROM CURRENT_USER THEN
    RAISE EXCEPTION
      'attribution mismatch on table %: NEW.source_agent=% but CURRENT_USER=%',
      TG_TABLE_NAME, NEW.source_agent, CURRENT_USER;
  END IF;
  RETURN NEW;
END;
$$;

-- Apply to knowledge_nodes. Repeat the CREATE TRIGGER block for any other
-- member-writable table that has a source_agent column.
DROP TRIGGER IF EXISTS trg_kn_attribution ON public.knowledge_nodes;
CREATE TRIGGER trg_kn_attribution
  BEFORE INSERT OR UPDATE ON public.knowledge_nodes
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_source_agent_equals_current_user();

-- ============================================================
-- Role topology (template)
-- ============================================================
--
-- Replace the names with your own; <admin_role> owns the schema, member
-- roles are LOGIN with no schema-creation rights, and <house_group> is a
-- NOLOGIN group that grants cross-corpus reads.
--
--   CREATE ROLE <admin_role> WITH LOGIN SUPERUSER;            -- or NOSUPERUSER + GRANTs
--   CREATE ROLE <house_group> WITH NOLOGIN;
--   CREATE ROLE <unix_user_a> WITH LOGIN IN ROLE <house_group>;
--   CREATE ROLE <unix_user_b> WITH LOGIN IN ROLE <house_group>;
--
--   GRANT USAGE  ON SCHEMA public, house TO <house_group>;
--   GRANT SELECT ON ALL TABLES IN SCHEMA public, house TO <house_group>;
--   GRANT INSERT, UPDATE ON public.knowledge_nodes TO <house_group>;
--   ALTER DEFAULT PRIVILEGES IN SCHEMA public, house
--     GRANT SELECT ON TABLES TO <house_group>;
