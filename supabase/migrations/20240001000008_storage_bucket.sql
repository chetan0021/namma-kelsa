-- Migration: Configure Supabase Storage bucket `profile-photos`
-- Requirements: 2.5, 2.7, 2.8
-- Creates a public bucket for worker profile photos with MIME type and size restrictions,
-- and applies RLS policies for authenticated uploads and public reads.

-- ── Bucket configuration ─────────────────────────────────────────────────────
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'profile-photos',
  'profile-photos',
  true,
  5242880,  -- 5 MB in bytes
  ARRAY['image/jpeg', 'image/png']
)
ON CONFLICT (id) DO UPDATE SET
  public            = EXCLUDED.public,
  file_size_limit   = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- ── RLS policies on storage.objects ──────────────────────────────────────────

-- Allow authenticated users to upload photos only into their own folder
-- (path must start with their auth.uid())
CREATE POLICY "storage_upload_own" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'profile-photos'
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Allow public read access to all profile photos (bucket is public)
CREATE POLICY "storage_read_public" ON storage.objects
  FOR SELECT USING (bucket_id = 'profile-photos');
