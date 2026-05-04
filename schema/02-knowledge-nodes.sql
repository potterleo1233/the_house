-- 02-knowledge-nodes.sql
-- The canonical triple store. Every fact, decision, project state, rule, and
-- snapshot lives here, distinguished by predicate. Trust evolves via the
-- supersede chain — never by mutating the row in place.
--
-- Conventions:
--   - subject:    namespace (e.g. 'house', 'project_X', 'operator')
--   - predicate:  relation kind (e.g. 'hard_requirement', 'noted', 'said',
--                 'supersedes', 'has_status')
--   - object:     the prose / value / link target
--   - trust_code: 'current' | 'superseded' | 'retracted' | 'disputed'
--   - agenda:     true iff this row is part of the active plan; false for
--                 reference, history, deferred, post-mortem
--
-- Speech-act predicates ('noted', 'said', 'observed') should never be
-- collapsed by synonym layers — they are append-only via the supersede chain.

CREATE TABLE IF NOT EXISTS public.knowledge_nodes (
  id           serial PRIMARY KEY,
  subject      text NOT NULL,
  predicate    text NOT NULL,
  object       text NOT NULL,

  -- Trust state. The supersede chain advances the row; the row itself does
  -- not lie — it stays in its trust_code with its original object value.
  trust_code   text NOT NULL DEFAULT 'current'
                 CHECK (trust_code IN ('current', 'superseded', 'retracted', 'disputed')),

  -- Active-plan vs reference. Filtered queries surface only agenda=true
  -- under a project subject when rendering "what is in flight."
  agenda       boolean NOT NULL DEFAULT true,

  -- Attribution. Defaulted to CURRENT_USER so every row carries the writer.
  -- The attribution trigger (see 05-attribution.sql) enforces equality.
  source_agent text NOT NULL DEFAULT CURRENT_USER,

  -- Supersede chain. Self-referential; both sides are nullable so the chain
  -- can be walked in either direction with WITH RECURSIVE.
  supersedes     integer REFERENCES public.knowledge_nodes(id),
  superseded_by  integer REFERENCES public.knowledge_nodes(id),

  -- Vector embedding for semantic search. Dimension matches the embedding
  -- model in use; substitute as needed.
  embedding    vector(1024),

  -- Optional partitioning (kept generic — replace with your own taxonomy).
  domain       text NOT NULL DEFAULT 'general',
  graph        text NOT NULL DEFAULT 'default',

  -- Audit timestamps.
  created_at   timestamptz NOT NULL DEFAULT now(),
  updated_at   timestamptz NOT NULL DEFAULT now()
);

-- Hot-path indexes.
CREATE INDEX IF NOT EXISTS idx_kn_subject_predicate
  ON public.knowledge_nodes (subject, predicate)
  WHERE trust_code = 'current';

CREATE INDEX IF NOT EXISTS idx_kn_subject_agenda_current
  ON public.knowledge_nodes (subject)
  WHERE trust_code = 'current' AND agenda = true;

CREATE INDEX IF NOT EXISTS idx_kn_supersedes
  ON public.knowledge_nodes (supersedes)
  WHERE supersedes IS NOT NULL;

-- Vector recall (HNSW + cosine similarity).
CREATE INDEX IF NOT EXISTS idx_kn_embedding
  ON public.knowledge_nodes
  USING hnsw (embedding vector_cosine_ops);

-- Fuzzy text search on object prose.
CREATE INDEX IF NOT EXISTS idx_kn_object_trgm
  ON public.knowledge_nodes
  USING gin (object gin_trgm_ops);
