-- Migration: Create ratings table
-- Requirements: 8.2, 8.3
-- Design: Database Schema — ratings

CREATE TABLE public.ratings (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id   UUID NOT NULL UNIQUE REFERENCES public.bookings(id),
  worker_id    UUID NOT NULL REFERENCES auth.users(id),
  customer_id  UUID NOT NULL REFERENCES auth.users(id),
  score        SMALLINT NOT NULL CHECK (score BETWEEN 1 AND 5),
  review_text  TEXT CHECK (char_length(review_text) <= 300),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX ratings_worker_id_idx ON public.ratings (worker_id);

ALTER TABLE public.ratings ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read ratings (e.g. to display reviews on worker profiles)
CREATE POLICY "ratings_select_all_authenticated" ON public.ratings
  FOR SELECT USING (auth.role() = 'authenticated');

-- Only the customer who made the booking can insert a rating
CREATE POLICY "ratings_insert_customer" ON public.ratings
  FOR INSERT WITH CHECK (auth.uid() = customer_id);
