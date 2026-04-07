-- ═══════════════════════════════════════════════════════════════
--  CURBCREW — Complete Database Schema (AWS Edition)
--  Run in: Supabase Dashboard → SQL Editor → New Query
--
--  Changes from Google version:
--    • google_place_id → aws_place_id on garages table
--    • New: checkin_stats table for crowdsourced availability
--    • New: crowdsourced_availability() function
--    • Everything else identical
-- ═══════════════════════════════════════════════════════════════

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- ─── 1. PROFILES ───
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT UNIQUE NOT NULL,
  display_name TEXT NOT NULL,
  avatar_url TEXT,
  avatar_color TEXT DEFAULT '#22d3ee',
  is_pro BOOLEAN DEFAULT FALSE,
  subscription_id TEXT,
  subscription_expires_at TIMESTAMPTZ,
  stripe_customer_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username, display_name, avatar_url)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'username', 'user_' || LEFT(NEW.id::text, 8)),
    COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.raw_user_meta_data->>'full_name', 'New User'),
    COALESCE(NEW.raw_user_meta_data->>'avatar_url', NULL)
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ─── 2. GARAGES ───
CREATE TABLE public.garages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  address TEXT,
  lat DOUBLE PRECISION NOT NULL,
  lng DOUBLE PRECISION NOT NULL,
  location GEOGRAPHY(POINT, 4326),
  total_spots INTEGER NOT NULL DEFAULT 0,
  levels INTEGER DEFAULT 1,
  rate TEXT,
  hours TEXT,
  type TEXT DEFAULT 'garage',      -- 'garage' | 'lot'
  rating NUMERIC(2,1),
  aws_place_id TEXT UNIQUE,        -- AWS Location Service Place ID
  city_data_id TEXT,               -- Municipal data source ID
  source TEXT,                     -- 'aws_places' | 'city_data' | 'seed' | 'manual'
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION public.update_garage_location()
RETURNS TRIGGER AS $$
BEGIN
  NEW.location := ST_SetSRID(ST_MakePoint(NEW.lng, NEW.lat), 4326)::geography;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_garage_location
  BEFORE INSERT OR UPDATE OF lat, lng ON public.garages
  FOR EACH ROW EXECUTE FUNCTION public.update_garage_location();

CREATE INDEX idx_garages_location ON public.garages USING GIST (location);
CREATE INDEX idx_garages_aws_place_id ON public.garages (aws_place_id);

-- ─── 3. STREET ZONES ───
CREATE TABLE public.street_zones (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  street_name TEXT NOT NULL,
  block_range TEXT,
  restrictions TEXT,
  has_meters BOOLEAN DEFAULT FALSE,
  total_spots INTEGER DEFAULT 0,
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  location GEOGRAPHY(POINT, 4326),
  city_data_id TEXT UNIQUE,
  source TEXT,
  sweep_schedule TEXT,
  permit_zone TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION public.update_street_zone_location()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.lat IS NOT NULL AND NEW.lng IS NOT NULL THEN
    NEW.location := ST_SetSRID(ST_MakePoint(NEW.lng, NEW.lat), 4326)::geography;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_street_zone_location
  BEFORE INSERT OR UPDATE OF lat, lng ON public.street_zones
  FOR EACH ROW EXECUTE FUNCTION public.update_street_zone_location();

CREATE INDEX idx_street_zones_location ON public.street_zones USING GIST (location);

-- ─── 4. AVAILABILITY SNAPSHOTS ───
CREATE TABLE public.availability_snapshots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  garage_id UUID REFERENCES public.garages(id) ON DELETE CASCADE,
  street_zone_id UUID REFERENCES public.street_zones(id) ON DELETE CASCADE,
  estimated_available INTEGER NOT NULL,
  estimated_total INTEGER NOT NULL,
  popularity_score INTEGER,
  source TEXT DEFAULT 'heuristic',  -- 'heuristic' | 'crowdsourced' | 'sensor'
  captured_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT has_target CHECK (
    (garage_id IS NOT NULL AND street_zone_id IS NULL) OR
    (garage_id IS NULL AND street_zone_id IS NOT NULL)
  )
);

CREATE INDEX idx_avail_garage ON public.availability_snapshots (garage_id, captured_at DESC);
CREATE INDEX idx_avail_street ON public.availability_snapshots (street_zone_id, captured_at DESC);

-- ─── 5. CHECKIN STATS (crowdsourced availability — replaces Popular Times) ───
-- Every time a user parks or leaves, we record it.
-- Over time this builds a "Popular Times"-like dataset owned by CurbCrew.
CREATE TABLE public.checkin_stats (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  garage_id UUID NOT NULL REFERENCES public.garages(id) ON DELETE CASCADE,
  day_of_week SMALLINT NOT NULL,   -- 0=Sun, 6=Sat
  hour_of_day SMALLINT NOT NULL,   -- 0-23
  checkins INTEGER DEFAULT 0,      -- cars parked this hour
  checkouts INTEGER DEFAULT 0,     -- cars left this hour
  sample_count INTEGER DEFAULT 0,  -- how many weeks of data
  avg_occupancy_pct NUMERIC(5,2),  -- rolling average occupancy %
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT valid_day CHECK (day_of_week BETWEEN 0 AND 6),
  CONSTRAINT valid_hour CHECK (hour_of_day BETWEEN 0 AND 23),
  CONSTRAINT unique_slot UNIQUE (garage_id, day_of_week, hour_of_day)
);

CREATE INDEX idx_checkin_garage ON public.checkin_stats (garage_id, day_of_week, hour_of_day);

-- ─── 6. FRIENDSHIPS ───
CREATE TABLE public.friendships (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  friend_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT no_self_friend CHECK (user_id != friend_id),
  CONSTRAINT unique_friendship UNIQUE (user_id, friend_id)
);

CREATE INDEX idx_friendships_user ON public.friendships (user_id, status);
CREATE INDEX idx_friendships_friend ON public.friendships (friend_id, status);

-- ─── 7. PARKING SESSIONS ───
CREATE TABLE public.parking_sessions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  garage_id UUID REFERENCES public.garages(id),
  street_zone_id UUID REFERENCES public.street_zones(id),
  level TEXT,
  spot TEXT,
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  started_at TIMESTAMPTZ DEFAULT NOW(),
  ended_at TIMESTAMPTZ,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_one_active_session ON public.parking_sessions (user_id) WHERE is_active = TRUE;
CREATE INDEX idx_sessions_user ON public.parking_sessions (user_id, is_active);
CREATE INDEX idx_sessions_garage ON public.parking_sessions (garage_id) WHERE is_active = TRUE;

-- Auto-update checkin_stats when a parking session starts or ends
CREATE OR REPLACE FUNCTION public.update_checkin_stats()
RETURNS TRIGGER AS $$
DECLARE
  dow SMALLINT;
  hod SMALLINT;
BEGIN
  IF NEW.garage_id IS NULL THEN RETURN NEW; END IF;

  dow := EXTRACT(DOW FROM NOW());
  hod := EXTRACT(HOUR FROM NOW());

  -- Session started
  IF TG_OP = 'INSERT' AND NEW.is_active = TRUE THEN
    INSERT INTO public.checkin_stats (garage_id, day_of_week, hour_of_day, checkins, sample_count)
    VALUES (NEW.garage_id, dow, hod, 1, 1)
    ON CONFLICT (garage_id, day_of_week, hour_of_day)
    DO UPDATE SET checkins = checkin_stats.checkins + 1,
                  sample_count = checkin_stats.sample_count + 1,
                  updated_at = NOW();
  END IF;

  -- Session ended
  IF TG_OP = 'UPDATE' AND OLD.is_active = TRUE AND NEW.is_active = FALSE THEN
    INSERT INTO public.checkin_stats (garage_id, day_of_week, hour_of_day, checkouts, sample_count)
    VALUES (NEW.garage_id, dow, hod, 1, 1)
    ON CONFLICT (garage_id, day_of_week, hour_of_day)
    DO UPDATE SET checkouts = checkin_stats.checkouts + 1,
                  sample_count = checkin_stats.sample_count + 1,
                  updated_at = NOW();
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER track_checkin_stats
  AFTER INSERT OR UPDATE OF is_active ON public.parking_sessions
  FOR EACH ROW EXECUTE FUNCTION public.update_checkin_stats();

-- ─── 8. SAVED LOCATIONS ───
CREATE TABLE public.saved_locations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  garage_id UUID REFERENCES public.garages(id),
  street_zone_id UUID REFERENCES public.street_zones(id),
  nickname TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_saved_user ON public.saved_locations (user_id);

-- ─── 9. NOTIFICATIONS ───
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT,
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notif_user ON public.notifications (user_id, is_read, created_at DESC);


-- ═══════════════════════════════════════════════════════════════
--  ROW LEVEL SECURITY
-- ═══════════════════════════════════════════════════════════════

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.garages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.street_zones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.availability_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.checkin_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Profiles
CREATE POLICY "Public profiles readable" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Users update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Garages (public read, service role writes)
CREATE POLICY "Garages public read" ON public.garages FOR SELECT USING (true);
CREATE POLICY "Garages service write" ON public.garages FOR ALL USING (auth.role() = 'service_role');

-- Street zones
CREATE POLICY "Street zones public read" ON public.street_zones FOR SELECT USING (true);
CREATE POLICY "Street zones service write" ON public.street_zones FOR ALL USING (auth.role() = 'service_role');

-- Availability snapshots
CREATE POLICY "Availability public read" ON public.availability_snapshots FOR SELECT USING (true);
CREATE POLICY "Availability service write" ON public.availability_snapshots FOR ALL USING (auth.role() = 'service_role');

-- Checkin stats (public read for availability, service writes via trigger)
CREATE POLICY "Checkin stats public read" ON public.checkin_stats FOR SELECT USING (true);
CREATE POLICY "Checkin stats service write" ON public.checkin_stats FOR ALL USING (auth.role() = 'service_role');

-- Friendships
CREATE POLICY "Users see own friendships" ON public.friendships FOR SELECT USING (auth.uid() = user_id OR auth.uid() = friend_id);
CREATE POLICY "Users create friendships" ON public.friendships FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users update own friendships" ON public.friendships FOR UPDATE USING (auth.uid() = friend_id);
CREATE POLICY "Users delete own friendships" ON public.friendships FOR DELETE USING (auth.uid() = user_id OR auth.uid() = friend_id);

-- Parking sessions
CREATE POLICY "Users manage own sessions" ON public.parking_sessions FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Friends see active sessions" ON public.parking_sessions FOR SELECT USING (
  is_active = TRUE AND EXISTS (
    SELECT 1 FROM public.friendships
    WHERE status = 'accepted'
    AND ((user_id = auth.uid() AND friend_id = parking_sessions.user_id)
      OR (friend_id = auth.uid() AND user_id = parking_sessions.user_id))
  )
);

-- Saved locations & notifications
CREATE POLICY "Users manage saved locations" ON public.saved_locations FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users see own notifications" ON public.notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users update own notifications" ON public.notifications FOR UPDATE USING (auth.uid() = user_id);


-- ═══════════════════════════════════════════════════════════════
--  REALTIME
-- ═══════════════════════════════════════════════════════════════

ALTER PUBLICATION supabase_realtime ADD TABLE public.parking_sessions;
ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
ALTER PUBLICATION supabase_realtime ADD TABLE public.friendships;


-- ═══════════════════════════════════════════════════════════════
--  HELPER FUNCTIONS
-- ═══════════════════════════════════════════════════════════════

-- Nearby garages (PostGIS radius query)
CREATE OR REPLACE FUNCTION public.nearby_garages(
  user_lat DOUBLE PRECISION, user_lng DOUBLE PRECISION, radius_meters INTEGER DEFAULT 2000
) RETURNS SETOF public.garages AS $$
BEGIN
  RETURN QUERY
  SELECT g.* FROM public.garages g
  WHERE g.is_active = TRUE
    AND ST_DWithin(g.location, ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography, radius_meters)
  ORDER BY g.location <-> ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography;
END;
$$ LANGUAGE plpgsql;

-- Latest availability snapshot
CREATE OR REPLACE FUNCTION public.latest_availability(target_garage_id UUID)
RETURNS TABLE(estimated_available INTEGER, estimated_total INTEGER, popularity_score INTEGER, captured_at TIMESTAMPTZ) AS $$
BEGIN
  RETURN QUERY
  SELECT a.estimated_available, a.estimated_total, a.popularity_score, a.captured_at
  FROM public.availability_snapshots a WHERE a.garage_id = target_garage_id
  ORDER BY a.captured_at DESC LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- Crowdsourced availability estimate for a garage right now
-- Blends checkin_stats history with time-of-day heuristics
CREATE OR REPLACE FUNCTION public.crowdsourced_availability(target_garage_id UUID)
RETURNS TABLE(estimated_available INTEGER, confidence TEXT) AS $$
DECLARE
  dow SMALLINT := EXTRACT(DOW FROM NOW());
  hod SMALLINT := EXTRACT(HOUR FROM NOW());
  stats RECORD;
  garage RECORD;
  heuristic_busy NUMERIC;
  crowd_busy NUMERIC;
  final_busy NUMERIC;
  avail INTEGER;
  conf TEXT;
BEGIN
  SELECT * INTO garage FROM public.garages WHERE id = target_garage_id;
  IF NOT FOUND THEN RETURN; END IF;

  SELECT * INTO stats FROM public.checkin_stats
  WHERE garage_id = target_garage_id AND day_of_week = dow AND hour_of_day = hod;

  -- Time-of-day heuristic (fallback)
  IF dow IN (0, 6) THEN
    heuristic_busy := CASE WHEN hod BETWEEN 10 AND 16 THEN 0.55 ELSE 0.25 END;
  ELSE
    heuristic_busy := CASE
      WHEN hod BETWEEN 7 AND 9 THEN 0.70
      WHEN hod BETWEEN 11 AND 13 THEN 0.80
      WHEN hod BETWEEN 16 AND 18 THEN 0.75
      WHEN hod >= 20 OR hod <= 5 THEN 0.10
      ELSE 0.45 END;
  END IF;

  IF stats IS NOT NULL AND stats.sample_count >= 5 THEN
    -- Enough crowdsourced data — weight it heavily
    crowd_busy := COALESCE(stats.avg_occupancy_pct / 100.0, heuristic_busy);
    final_busy := (crowd_busy * 0.7) + (heuristic_busy * 0.3);
    conf := 'high';
  ELSIF stats IS NOT NULL AND stats.sample_count >= 2 THEN
    -- Some data — blend evenly
    crowd_busy := COALESCE(stats.avg_occupancy_pct / 100.0, heuristic_busy);
    final_busy := (crowd_busy * 0.4) + (heuristic_busy * 0.6);
    conf := 'medium';
  ELSE
    -- No crowdsourced data — pure heuristic
    final_busy := heuristic_busy;
    conf := 'low';
  END IF;

  avail := GREATEST(0, ROUND(garage.total_spots * (1.0 - final_busy)));
  RETURN QUERY SELECT avail, conf;
END;
$$ LANGUAGE plpgsql;

-- Friends with active parking sessions
CREATE OR REPLACE FUNCTION public.friends_with_sessions(current_user_id UUID)
RETURNS TABLE(
  friend_id UUID, display_name TEXT, username TEXT, avatar_color TEXT,
  is_parked BOOLEAN, garage_name TEXT, session_level TEXT, session_spot TEXT,
  session_started_at TIMESTAMPTZ, session_lat DOUBLE PRECISION, session_lng DOUBLE PRECISION
) AS $$
BEGIN
  RETURN QUERY
  SELECT p.id, p.display_name, p.username, p.avatar_color,
    (ps.id IS NOT NULL), g.name, ps.level, ps.spot, ps.started_at, ps.lat, ps.lng
  FROM public.friendships f
  JOIN public.profiles p ON (CASE WHEN f.user_id = current_user_id THEN f.friend_id ELSE f.user_id END = p.id)
  LEFT JOIN public.parking_sessions ps ON ps.user_id = p.id AND ps.is_active = TRUE
  LEFT JOIN public.garages g ON ps.garage_id = g.id
  WHERE f.status = 'accepted' AND (f.user_id = current_user_id OR f.friend_id = current_user_id)
  ORDER BY (ps.id IS NOT NULL) DESC, p.display_name;
END;
$$ LANGUAGE plpgsql;

-- Cleanup old snapshots (call via pg_cron or Edge Function)
CREATE OR REPLACE FUNCTION public.cleanup_old_snapshots() RETURNS void AS $$
BEGIN DELETE FROM public.availability_snapshots WHERE captured_at < NOW() - INTERVAL '24 hours'; END;
$$ LANGUAGE plpgsql;
