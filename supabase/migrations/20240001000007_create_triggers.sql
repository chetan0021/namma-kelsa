-- Migration: Create database triggers for rating recalculation and completed bookings count
-- Requirements: 8.5, 8.6

-- ─────────────────────────────────────────────────────────────────────────────
-- Trigger 1: Recalculate average rating after a new rating is inserted
-- Satisfies Requirement 8.5: When a new rating is submitted for a Worker,
-- the Worker_Service SHALL recalculate and update the Worker's average rating.
-- Satisfies Requirement 8.6: Average rating is the arithmetic mean of all
-- submitted ratings, rounded to two decimal places.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.recalculate_worker_rating()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  UPDATE public.worker_profiles
  SET average_rating = (
    SELECT ROUND(AVG(score)::NUMERIC, 2)
    FROM public.ratings
    WHERE worker_id = NEW.worker_id
  )
  WHERE id = NEW.worker_id;
  RETURN NEW;
END;
$$;

CREATE TRIGGER after_rating_insert
  AFTER INSERT ON public.ratings
  FOR EACH ROW EXECUTE FUNCTION public.recalculate_worker_rating();

-- ─────────────────────────────────────────────────────────────────────────────
-- Trigger 2: Increment completed bookings count when a booking transitions
-- to 'completed' status.
-- Satisfies the completed_bookings_count field on worker_profiles, displayed
-- on the Worker detail screen (Requirement 5.1).
-- ─────────────────────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.increment_completed_bookings()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    UPDATE public.worker_profiles
    SET completed_bookings_count = completed_bookings_count + 1
    WHERE id = NEW.worker_id;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER after_booking_completed
  AFTER UPDATE ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.increment_completed_bookings();
