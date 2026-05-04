-- 01-extensions.sql
-- Required extensions. Built-in sha256() in PG 11+ obviates pgcrypto.

CREATE EXTENSION IF NOT EXISTS vector;     -- pgvector (HNSW + cosine ops)
CREATE EXTENSION IF NOT EXISTS pg_trgm;    -- fuzzy text search via trigrams
CREATE EXTENSION IF NOT EXISTS btree_gin;  -- composite GIN indexes
