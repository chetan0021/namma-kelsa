-- Migration: Create worker_profiles table
-- Requirements: 2.1, 3.1, 4.1
-- Design: Database Schema — worker_profiles

CREATE TABLE public.worker_profiles (
  id                       UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name                TEXT NOT NULL,
  phone                    TEXT NOT NULL CHECK (phone ~ '^\+?[0-9]{7,15}$'),
  photo_url                TEXT,
  bio                      TEXT CHECK (char_length(bio) <= 500),
  skills                   TEXT[] NOT NULL,
  hourly_rate              NUMERIC(8,2) NOT NULL CHECK (hourly_rate BETWEEN 1 AND 99999),
  city                     TEXT NOT NULL,
  is_available             BOOLEAN NOT NULL DEFAULT false,
  average_rating           NUMERIC(3,2) NOT NULL DEFAULT 0.00,
  completed_bookings_count INTEGER NOT NULL DEFAULT 0,
  location                 GEOGRAPHY(POINT, 4326),
  updated_at               TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- GIST index for efficient PostGIS spatial queries (ST_DWithin, ST_Distance)
CREATE INDEX worker_profiles_location_idx
  ON public.worker_profiles USING GIST (location);

-- Partial index on is_available=true to speed up availability-filtered queries
CREATE INDEX worker_profiles_available_idx
  ON public.worker_profiles (is_available)
  WHERE is_available = true;

ALTER TABLE public.worker_profiles ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read worker profiles (needed for search)
CREATE POLICY "worker_profiles_select_all" ON public.worker_profiles
  FOR SELECT USING (auth.role() = 'authenticated');

-- Only the worker themselves can insert their own profile
CREATE POLICY "worker_profiles_insert_own" ON public.worker_profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Only the worker themselves can update their own profile
CREATE POLICY "worker_profiles_update_own" ON public.worker_profiles
  FOR UPDATE USING (auth.uid() = id);
