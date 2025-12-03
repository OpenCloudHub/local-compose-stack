-- =============================================================================
-- pgvector Extension Initialization
-- =============================================================================
-- This script runs automatically on first container startup.
-- It enables the pgvector extension for vector similarity search.
--
-- Usage in Python:
--   cur.execute("CREATE TABLE embeddings (id serial PRIMARY KEY, embedding vector(384));")
--   cur.execute("SELECT * FROM embeddings ORDER BY embedding <-> '[0.1, 0.2, ...]' LIMIT 5;")
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS vector;
