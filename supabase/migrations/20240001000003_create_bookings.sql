-- Migration: Create bookings table with RLS policies
-- Requirements: 5.2, 6.1, 7.1
-- Design: Database Schema — bookings

CREATE TABLE public.bookings (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id          UUID NOT NULL REFERENCES auth.users(id),
  worker_id            UUID NOT NULL REFERENCES auth.users(id),
  job_description      TEXT NOT NULL CHECK (char_length(job_description) BETWEEN 1 AND 300),
  preferred_date       DATE NOT NULL,
  preferred_start_time TIME NOT NULL,
  status               TEXT NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('pending','accepted','in_progress','completed','cancelled')),
  created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at           TIMESTAMPTZ
);

CREATE INDEX bookings_worker_id_idx    ON public.bookings (worker_id);
CREATE INDEX bookings_customer_id_idx  ON public.bookings (customer_id);
CREATE INDEX bookings_status_idx       ON public.bookings (status);

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "bookings_select_participant" ON public.bookings
  FOR SELECT USING (auth.uid() = customer_id OR auth.uid() = worker_id);

CREATE POLICY "bookings_insert_customer" ON public.bookings
  FOR INSERT WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "bookings_update_participant" ON public.bookings
  FOR UPDATE USING (auth.uid() = customer_id OR auth.uid() = worker_id);
