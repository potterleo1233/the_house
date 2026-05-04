-- 06-preserved-chunks.sql
-- Per-corpus transcript chunk store with row-level security.
--
-- Each user writes only their own corpus (corpus = CURRENT_USER) plus a
-- shared corpus called <shared_corpus> (rename to taste). The admin role
-- bypasses for backfills and migrations.
--
-- Cross-corpus SELECT is allowed (everyone reads everyone) — the contract
-- is on writes only.

CREATE TABLE IF NOT EXISTS public.preserved_chunks (
  id           bigserial PRIMARY KEY,
  corpus       text NOT NULL DEFAULT 'unknown',
  source_path  text NOT NULL,
  chunk_idx    integer NOT NULL,
  header_path  text,
  content      text NOT NULL,
  embedding    vector(1024),
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (corpus, source_path, chunk_idx)
);

CREATE INDEX IF NOT EXISTS idx_pc_corpus ON public.preserved_chunks (corpus);
CREATE INDEX IF NOT EXISTS idx_pc_corpus_embedding
  ON public.preserved_chunks
  USING hnsw (embedding vector_cosine_ops)
  WHERE corpus IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_pc_embedding
  ON public.preserved_chunks
  USING hnsw (embedding vector_cosine_ops);

-- Row-level security. Replace <admin_role> and <shared_corpus> with your names.
ALTER TABLE public.preserved_chunks ENABLE ROW LEVEL SECURITY;

CREATE POLICY pc_select_all ON public.preserved_chunks
  FOR SELECT USING (true);

CREATE POLICY pc_write_own_corpus ON public.preserved_chunks
  FOR INSERT WITH CHECK (
       corpus = CURRENT_USER
    OR corpus = '<shared_corpus>'
    OR pg_has_role(CURRENT_USER, '<admin_role>'::name, 'MEMBER')
  );

CREATE POLICY pc_update_own_corpus ON public.preserved_chunks
  FOR UPDATE USING (
       corpus = CURRENT_USER
    OR corpus = '<shared_corpus>'
    OR pg_has_role(CURRENT_USER, '<admin_role>'::name, 'MEMBER')
  );
