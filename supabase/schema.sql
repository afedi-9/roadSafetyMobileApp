-- ============================================
-- DRIVE SMART GHANA - COMPLETE DATABASE SCHEMA
-- Supabase PostgreSQL Database
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable PostGIS for location queries
CREATE EXTENSION IF NOT EXISTS postgis;

-- ============================================
-- USERS TABLE
-- ============================================
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'driver', 'admin')),
  full_name TEXT NOT NULL,
  phone_number TEXT,
  avatar_url TEXT,
  
  -- Driver-specific fields
  license_number TEXT,
  vehicle_number TEXT,
  vehicle_type TEXT,
  date_of_birth DATE,
  
  -- Stats
  safety_score INTEGER DEFAULT 100 CHECK (safety_score >= 0 AND safety_score <= 100),
  total_trips INTEGER DEFAULT 0,
  total_reports INTEGER DEFAULT 0,
  total_distance_km DECIMAL DEFAULT 0,
  
  -- Verification
  is_verified BOOLEAN DEFAULT false,
  verified_at TIMESTAMP WITH TIME ZONE,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_login_at TIMESTAMP WITH TIME ZONE
);

-- Index for faster queries
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_safety_score ON users(safety_score DESC);

-- ============================================
-- TRIPS TABLE
-- ============================================
CREATE TABLE trips (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Trip details
  start_time TIMESTAMP WITH TIME ZONE NOT NULL,
  end_time TIMESTAMP WITH TIME ZONE,
  route TEXT,
  
  -- Metrics
  distance_km DECIMAL NOT NULL DEFAULT 0,
  duration_seconds INTEGER NOT NULL DEFAULT 0,
  avg_speed_kmh DECIMAL DEFAULT 0,
  max_speed_kmh DECIMAL DEFAULT 0,
  
  -- Safety
  safety_score INTEGER DEFAULT 100 CHECK (safety_score >= 0 AND safety_score <= 100),
  hazards_encountered INTEGER DEFAULT 0,
  speed_violations INTEGER DEFAULT 0,
  
  -- Location data
  start_location GEOGRAPHY(POINT),
  end_location GEOGRAPHY(POINT),
  waypoints JSONB DEFAULT '[]',
  
  -- Status
  status TEXT DEFAULT 'completed' CHECK (status IN ('active', 'completed', 'cancelled')),
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_trips_user_id ON trips(user_id);
CREATE INDEX idx_trips_start_time ON trips(start_time DESC);
CREATE INDEX idx_trips_status ON trips(status);
CREATE INDEX idx_trips_safety_score ON trips(safety_score DESC);

-- ============================================
-- HAZARDS TABLE
-- ============================================
CREATE TABLE hazards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  
  -- Hazard details
  type TEXT NOT NULL CHECK (type IN ('pothole', 'damage', 'debris', 'accident', 'flooding', 'other')),
  severity TEXT NOT NULL CHECK (severity IN ('low', 'medium', 'high')),
  description TEXT,
  
  -- Location
  location GEOGRAPHY(POINT) NOT NULL,
  latitude DECIMAL NOT NULL,
  longitude DECIMAL NOT NULL,
  address TEXT,
  
  -- Media
  photo_url TEXT,
  
  -- Reporter info
  reported_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Verification
  verified BOOLEAN DEFAULT false,
  verified_by UUID REFERENCES users(id),
  verified_at TIMESTAMP WITH TIME ZONE,
  
  -- Status
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'false_report', 'duplicate')),
  resolved_at TIMESTAMP WITH TIME ZONE,
  
  -- Engagement
  views_count INTEGER DEFAULT 0,
  reports_count INTEGER DEFAULT 1,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_hazards_location ON hazards USING GIST(location);
CREATE INDEX idx_hazards_type ON hazards(type);
CREATE INDEX idx_hazards_severity ON hazards(severity);
CREATE INDEX idx_hazards_status ON hazards(status);
CREATE INDEX idx_hazards_reported_by ON hazards(reported_by);
CREATE INDEX idx_hazards_created_at ON hazards(created_at DESC);

-- ============================================
-- EMERGENCY CONTACTS TABLE
-- ============================================
CREATE TABLE emergency_contacts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Contact details
  name TEXT NOT NULL,
  phone_number TEXT NOT NULL,
  relationship TEXT NOT NULL,
  is_primary BOOLEAN DEFAULT false,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_emergency_contacts_user_id ON emergency_contacts(user_id);
CREATE INDEX idx_emergency_contacts_primary ON emergency_contacts(user_id, is_primary);

-- Ensure only one primary contact per user (partial unique index)
CREATE UNIQUE INDEX idx_emergency_contacts_one_primary 
  ON emergency_contacts(user_id) 
  WHERE is_primary = true;

-- ============================================
-- EMERGENCY ALERTS TABLE
-- ============================================
CREATE TABLE emergency_alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Alert details
  message TEXT NOT NULL,
  location GEOGRAPHY(POINT),
  latitude DECIMAL,
  longitude DECIMAL,
  
  -- Status
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'resolved', 'cancelled')),
  resolved_at TIMESTAMP WITH TIME ZONE,
  
  -- Notifications sent
  contacts_notified INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_emergency_alerts_user_id ON emergency_alerts(user_id);
CREATE INDEX idx_emergency_alerts_status ON emergency_alerts(status);
CREATE INDEX idx_emergency_alerts_created_at ON emergency_alerts(created_at DESC);

-- ============================================
-- NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  
  -- Notification content
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('hazard', 'trip', 'emergency', 'system', 'achievement')),
  
  -- Related data
  related_id UUID,
  related_type TEXT,
  
  -- Status
  read BOOLEAN DEFAULT false,
  read_at TIMESTAMP WITH TIME ZONE,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(user_id, read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);

-- ============================================
-- SAFETY TIPS TABLE
-- ============================================
CREATE TABLE safety_tips (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  
  -- Tip details
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('general', 'weather', 'vehicle', 'emergency', 'driving')),
  icon TEXT,
  
  -- Status
  is_active BOOLEAN DEFAULT true,
  priority INTEGER DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index
CREATE INDEX idx_safety_tips_category ON safety_tips(category);
CREATE INDEX idx_safety_tips_active ON safety_tips(is_active, priority DESC);

-- RLS Policies
ALTER TABLE safety_tips ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view active safety tips" ON safety_tips
  FOR SELECT USING (is_active = true);

CREATE POLICY "Admins can view all safety tips" ON safety_tips
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can insert safety tips" ON safety_tips
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can update safety tips" ON safety_tips
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can delete safety tips" ON safety_tips
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- SYSTEM STATISTICS TABLE
-- ============================================
CREATE TABLE system_statistics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  
  -- Statistics
  total_users INTEGER DEFAULT 0,
  total_drivers INTEGER DEFAULT 0,
  total_trips INTEGER DEFAULT 0,
  total_hazards INTEGER DEFAULT 0,
  total_distance_km DECIMAL DEFAULT 0,
  avg_safety_score DECIMAL DEFAULT 100,
  
  -- Timestamps
  date DATE DEFAULT CURRENT_DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  UNIQUE(date)
);

-- ============================================
-- FUNCTIONS
-- ============================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to all tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_trips_updated_at BEFORE UPDATE ON trips
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_hazards_updated_at BEFORE UPDATE ON hazards
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_emergency_contacts_updated_at BEFORE UPDATE ON emergency_contacts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_emergency_alerts_updated_at BEFORE UPDATE ON emergency_alerts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_safety_tips_updated_at BEFORE UPDATE ON safety_tips
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Update user stats when trip is created
CREATE OR REPLACE FUNCTION update_user_stats_on_trip()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE users
  SET 
    total_trips = total_trips + 1,
    total_distance_km = total_distance_km + NEW.distance_km,
    safety_score = (safety_score + NEW.safety_score) / 2
  WHERE id = NEW.user_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_user_stats_on_trip
  AFTER INSERT ON trips
  FOR EACH ROW
  EXECUTE FUNCTION update_user_stats_on_trip();

-- Update user stats when hazard is created
CREATE OR REPLACE FUNCTION update_user_stats_on_hazard()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE users
  SET total_reports = total_reports + 1
  WHERE id = NEW.reported_by;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_user_stats_on_hazard
  AFTER INSERT ON hazards
  FOR EACH ROW
  EXECUTE FUNCTION update_user_stats_on_hazard();

-- Find nearby hazards function
CREATE OR REPLACE FUNCTION get_nearby_hazards(
  user_lat DECIMAL,
  user_lng DECIMAL,
  radius_meters INTEGER DEFAULT 5000
)
RETURNS TABLE (
  id UUID,
  type TEXT,
  severity TEXT,
  description TEXT,
  latitude DECIMAL,
  longitude DECIMAL,
  distance_meters DECIMAL,
  created_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    h.id,
    h.type,
    h.severity,
    h.description,
    h.latitude,
    h.longitude,
    ST_Distance(
      h.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
    ) AS distance_meters,
    h.created_at
  FROM hazards h
  WHERE 
    h.status = 'active'
    AND ST_DWithin(
      h.location,
      ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
      radius_meters
    )
  ORDER BY distance_meters ASC;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE trips ENABLE ROW LEVEL SECURITY;
ALTER TABLE hazards ENABLE ROW LEVEL SECURITY;
ALTER TABLE emergency_contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE emergency_alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE safety_tips ENABLE ROW LEVEL SECURITY;

-- Users can read their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Users can update their own data
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);

-- Users can insert their own profile during signup
CREATE POLICY "Users can insert own profile during signup" ON users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Helper function to check if user is admin (bypasses RLS to prevent recursion)
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT role = 'admin' 
    FROM users 
    WHERE id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Admins can view all users (using helper function to avoid recursion)
CREATE POLICY "Admins can view all users" ON users
  FOR SELECT USING (
    auth.uid() = id OR is_admin()
  );

-- Users can view their own trips
CREATE POLICY "Users can view own trips" ON trips
  FOR SELECT USING (auth.uid() = user_id);

-- Users can insert their own trips
CREATE POLICY "Users can insert own trips" ON trips
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Everyone can view active hazards
CREATE POLICY "Everyone can view active hazards" ON hazards
  FOR SELECT USING (status = 'active' OR reported_by = auth.uid());

-- Authenticated users can create hazards
CREATE POLICY "Authenticated users can create hazards" ON hazards
  FOR INSERT WITH CHECK (auth.uid() = reported_by);

-- Users can update their own hazards
CREATE POLICY "Users can update own hazards" ON hazards
  FOR UPDATE USING (auth.uid() = reported_by);

-- Admins can update all hazards
CREATE POLICY "Admins can update all hazards" ON hazards
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM users WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Users can manage their own emergency contacts
CREATE POLICY "Users can manage own emergency contacts" ON emergency_contacts
  FOR ALL USING (auth.uid() = user_id);

-- Users can view their own emergency alerts
CREATE POLICY "Users can view own emergency alerts" ON emergency_alerts
  FOR SELECT USING (auth.uid() = user_id);

-- Users can create their own emergency alerts
CREATE POLICY "Users can create own emergency alerts" ON emergency_alerts
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Users can view their own notifications
CREATE POLICY "Users can view own notifications" ON notifications
  FOR SELECT USING (auth.uid() = user_id);

-- Users can update their own notifications (mark as read)
CREATE POLICY "Users can update own notifications" ON notifications
  FOR UPDATE USING (auth.uid() = user_id);

-- Everyone can view active safety tips
CREATE POLICY "Everyone can view safety tips" ON safety_tips
  FOR SELECT USING (is_active = true);

-- ============================================
-- SEED DATA (Safety Tips)
-- ============================================

INSERT INTO safety_tips (title, content, category, priority) VALUES
('Check Your Speed', 'Always maintain safe speed limits. Excessive speed is a leading cause of road accidents.', 'driving', 10),
('Maintain Safe Distance', 'Keep at least 3 seconds following distance from the vehicle ahead.', 'driving', 9),
('Regular Vehicle Checks', 'Inspect your vehicle regularly - brakes, lights, tires, and fluid levels.', 'vehicle', 8),
('Weather Awareness', 'Reduce speed in rain, fog, or poor visibility conditions.', 'weather', 7),
('Emergency Kit', 'Keep an emergency kit in your vehicle: first aid, flashlight, water, and tools.', 'emergency', 6),
('Avoid Distractions', 'Never use phone while driving. Pull over safely if you need to make a call.', 'driving', 10),
('Wear Seatbelt', 'Always wear your seatbelt and ensure all passengers do the same.', 'general', 10),
('Night Driving', 'Use headlights properly and be extra cautious during night driving.', 'driving', 5);

-- ============================================
-- VIEWS FOR ANALYTICS
-- ============================================

-- User statistics view
CREATE OR REPLACE VIEW user_statistics AS
SELECT 
  role,
  COUNT(*) as user_count,
  AVG(safety_score) as avg_safety_score,
  SUM(total_trips) as total_trips,
  SUM(total_reports) as total_reports,
  SUM(total_distance_km) as total_distance_km
FROM users
GROUP BY role;

-- Daily hazard statistics
CREATE OR REPLACE VIEW daily_hazard_stats AS
SELECT 
  DATE(created_at) as date,
  type,
  severity,
  COUNT(*) as count
FROM hazards
GROUP BY DATE(created_at), type, severity
ORDER BY date DESC;

-- Top safe drivers
CREATE OR REPLACE VIEW top_safe_drivers AS
SELECT 
  id,
  full_name,
  email,
  safety_score,
  total_trips,
  total_distance_km
FROM users
WHERE role = 'driver' AND total_trips > 0
ORDER BY safety_score DESC, total_trips DESC
LIMIT 100;

-- ============================================
-- COMPLETED!
-- ============================================
