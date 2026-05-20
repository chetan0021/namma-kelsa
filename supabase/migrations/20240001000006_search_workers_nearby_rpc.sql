-- Migration: Create PostGIS RPC function search_workers_nearby
-- Requirements: 4.1, 4.2, 4.3, 4.7, 4.9
-- Callable via supabase.rpc('search_workers_nearby', {...})

CREATE OR REPLACE FUNCTION public.search_workers_nearby(
  p_lat       FLOAT,
  p_lng       FLOAT,
  p_skill     TEXT,
  p_radius_m  FLOAT DEFAULT 50000,
  p_limit     INT   DEFAULT 20
)
RETURNS TABLE (
  worker_id       UUID,
  full_name       TEXT,
  photo_url       TEXT,
  skills          TEXT[],
  average_rating  NUMERIC,
  hourly_rate     NUMERIC,
  distance_km     FLOAT
)
LANGUAGE sql STABLE AS $$
  SELECT
    wp.id,
    wp.full_name,
    wp.photo_url,
    wp.skills,
    wp.average_rating,
    wp.hourly_rate,
    ST_Distance(
      wp.location::geography,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography
    ) / 1000.0 AS distance_km
  FROM public.worker_profiles wp
  WHERE
    wp.is_available = true
    AND p_skill = ANY(wp.skills)
    AND ST_DWithin(
      wp.location::geography,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
      p_radius_m
    )
  ORDER BY distance_km ASC
  LIMIT p_limit;
$$;
