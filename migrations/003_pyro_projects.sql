-- ═══════════════════════════════════════════════════════════════════
-- Etch — Pyro Previs: projects saved to an account
-- ═══════════════════════════════════════════════════════════════════
-- Run this in Supabase Dashboard → SQL Editor. Safe to run twice.
--
-- 1. pyro_projects: one row per saved project (cues, positions, songs,
--    settings as JSON). Each user sees only their own rows.
-- 2. Storage bucket "pyro" (private): audio and stage models, kept under
--    a folder named after the user's id. Each user reaches only their
--    own folder.
-- ═══════════════════════════════════════════════════════════════════

CREATE TABLE IF NOT EXISTS pyro_projects (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name       TEXT NOT NULL,
  data       JSONB NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, name)
);

ALTER TABLE pyro_projects ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "pyro_projects own rows" ON pyro_projects;
CREATE POLICY "pyro_projects own rows" ON pyro_projects
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

INSERT INTO storage.buckets (id, name, public)
VALUES ('pyro', 'pyro', false)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "pyro files own folder" ON storage.objects;
CREATE POLICY "pyro files own folder" ON storage.objects
  FOR ALL TO authenticated
  USING (bucket_id = 'pyro' AND (storage.foldername(name))[1] = auth.uid()::text)
  WITH CHECK (bucket_id = 'pyro' AND (storage.foldername(name))[1] = auth.uid()::text);
