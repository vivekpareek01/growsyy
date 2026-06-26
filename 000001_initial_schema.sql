-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ============================================
-- 1. CITIES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS cities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  state TEXT NOT NULL,
  country TEXT NOT NULL DEFAULT 'India',
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  image_url TEXT,
  business_count INTEGER DEFAULT 0,
  is_featured BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cities_slug ON cities(slug);
CREATE INDEX IF NOT EXISTS idx_cities_featured ON cities(is_featured) WHERE is_featured = true;

-- ============================================
-- 2. CATEGORIES TABLE (Hierarchical)
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT,
  parent_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  icon TEXT,
  color TEXT,
  image_url TEXT,
  business_count INTEGER DEFAULT 0,
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_categories_slug ON categories(slug);
CREATE INDEX IF NOT EXISTS idx_categories_parent ON categories(parent_id);
CREATE INDEX IF NOT EXISTS idx_categories_active ON categories(is_active) WHERE is_active = true;
CREATE INDEX IF NOT EXISTS idx_categories_name_trgm ON categories USING gin(name gin_trgm_ops);

-- ============================================
-- 3. PROFILES TABLE (Extends auth.users)
-- ============================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  avatar_url TEXT,
  bio TEXT,
  city TEXT,
  role TEXT NOT NULL DEFAULT 'visitor' CHECK (role IN ('visitor', 'business_owner', 'moderator', 'admin', 'super_admin')),
  phone TEXT,
  is_email_verified BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_profiles_user_id ON profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);

-- ============================================
-- 4. SUBSCRIPTION PLANS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS subscription_plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT,
  price_monthly DECIMAL(10, 2) NOT NULL,
  price_yearly DECIMAL(10, 2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'INR',
  features JSONB DEFAULT '[]'::jsonb,
  max_listings INTEGER DEFAULT 1,
  max_photos INTEGER DEFAULT 5,
  max_branches INTEGER DEFAULT 1,
  includes_analytics BOOLEAN DEFAULT false,
  includes_priority BOOLEAN DEFAULT false,
  includes_badge BOOLEAN DEFAULT false,
  is_active BOOLEAN DEFAULT true,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- 5. BUSINESSES TABLE (Main Listing)
-- ============================================
CREATE TABLE IF NOT EXISTS businesses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  tagline TEXT,
  description TEXT,
  category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
  city_id UUID NOT NULL REFERENCES cities(id) ON DELETE RESTRICT,
  owner_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  address TEXT NOT NULL,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  phone TEXT,
  whatsapp TEXT,
  email TEXT,
  website TEXT,
  established_year INTEGER,
  is_verified BOOLEAN DEFAULT false,
  is_premium BOOLEAN DEFAULT false,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'suspended')),
  view_count INTEGER DEFAULT 0,
  click_count INTEGER DEFAULT 0,
  lead_count INTEGER DEFAULT 0,
  avg_rating DECIMAL(2, 1) DEFAULT 0,
  review_count INTEGER DEFAULT 0,
  cover_image TEXT,
  logo TEXT,
  gst_number TEXT,
  meta_title TEXT,
  meta_description TEXT,
  seo_keywords TEXT[],
  fts_document tsvector GENERATED ALWAYS AS (
    to_tsvector('english', 
      coalesce(name, '') || ' ' || 
      coalesce(description, '') || ' ' || 
      coalesce(tagline, '') || ' ' ||
      coalesce(address, '')
    )
  ) STORED,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_businesses_slug ON businesses(slug);
CREATE INDEX IF NOT EXISTS idx_businesses_category ON businesses(category_id);
CREATE INDEX IF NOT EXISTS idx_businesses_city ON businesses(city_id);
CREATE INDEX IF NOT EXISTS idx_businesses_owner ON businesses(owner_id);
CREATE INDEX IF NOT EXISTS idx_businesses_status ON businesses(status);
CREATE INDEX IF NOT EXISTS idx_businesses_verified ON businesses(is_verified) WHERE is_verified = true;
CREATE INDEX IF NOT EXISTS idx_businesses_premium ON businesses(is_premium) WHERE is_premium = true;
CREATE INDEX IF NOT EXISTS idx_businesses_fts ON businesses USING gin(fts_document);
CREATE INDEX IF NOT EXISTS idx_businesses_name_trgm ON businesses USING gin(name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_businesses_coords ON businesses USING gist(point(longitude, latitude));

-- ============================================
-- 6. BUSINESS BRANCHES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_branches (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  phone TEXT,
  is_primary BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_branches_business ON business_branches(business_id);

-- ============================================
-- 7. BUSINESS HOURS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_hours (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
  open_time TIME,
  close_time TIME,
  is_closed BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(business_id, day_of_week)
);

CREATE INDEX IF NOT EXISTS idx_hours_business ON business_hours(business_id);

-- ============================================
-- 8. BUSINESS PHOTOS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_photos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  url TEXT NOT NULL,
  caption TEXT,
  is_cover BOOLEAN DEFAULT false,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_photos_business ON business_photos(business_id);

-- ============================================
-- 9. BUSINESS SERVICES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_services (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  price_min DECIMAL(10, 2),
  price_max DECIMAL(10, 2),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_services_business ON business_services(business_id);

-- ============================================
-- 10. REVIEWS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title TEXT,
  content TEXT NOT NULL,
  photos TEXT[] DEFAULT '{}',
  owner_response TEXT,
  owner_responded_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  helpful_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reviews_business ON reviews(business_id);
CREATE INDEX IF NOT EXISTS idx_reviews_user ON reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_reviews_status ON reviews(status);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON reviews(rating);

-- ============================================
-- 11. REVIEW REPORTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS review_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
  reporter_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reason TEXT NOT NULL,
  details TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'dismissed')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_review_reports_review ON review_reports(review_id);

-- ============================================
-- 12. FAVORITES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS favorites (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, business_id)
);

CREATE INDEX IF NOT EXISTS idx_favorites_user ON favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_business ON favorites(business_id);

-- ============================================
-- 13. LEADS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS leads (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  type TEXT NOT NULL CHECK (type IN ('phone_call', 'whatsapp', 'email', 'contact_form', 'website_click')),
  source TEXT,
  name TEXT,
  email TEXT,
  phone TEXT,
  message TEXT,
  status TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'contacted', 'converted', 'lost')),
  score INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_leads_business ON leads(business_id);
CREATE INDEX IF NOT EXISTS idx_leads_user ON leads(user_id);
CREATE INDEX IF NOT EXISTS idx_leads_type ON leads(type);

-- ============================================
-- 14. PAYMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID REFERENCES businesses(id) ON DELETE SET NULL,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  subscription_id UUID,
  amount DECIMAL(10, 2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'INR',
  gst_amount DECIMAL(10, 2) DEFAULT 0,
  total_amount DECIMAL(10, 2) NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
  razorpay_order_id TEXT,
  razorpay_payment_id TEXT,
  invoice_number TEXT UNIQUE,
  gst_number TEXT,
  billing_address TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_payments_user ON payments(user_id);
CREATE INDEX IF NOT EXISTS idx_payments_business ON payments(business_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON payments(status);

-- ============================================
-- 15. BUSINESS SUBSCRIPTIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_subscriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  plan_id UUID NOT NULL REFERENCES subscription_plans(id) ON DELETE RESTRICT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('active', 'cancelled', 'expired', 'pending')),
  billing_cycle TEXT NOT NULL CHECK (billing_cycle IN ('monthly', 'yearly')),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  auto_renew BOOLEAN DEFAULT true,
  razorpay_subscription_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_business ON business_subscriptions(business_id);
CREATE INDEX IF NOT EXISTS idx_subscriptions_status ON business_subscriptions(status);

-- ============================================
-- 16. NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('review', 'lead', 'subscription', 'claim', 'system', 'verification')),
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  data JSONB,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(is_read) WHERE is_read = false;

-- ============================================
-- 17. BUSINESS REPORTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS business_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  reporter_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  reason TEXT NOT NULL,
  details TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'dismissed')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_business_reports_business ON business_reports(business_id);

-- ============================================
-- 18. COOKIE CONSENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS cookie_consents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  session_id TEXT NOT NULL,
  necessary BOOLEAN DEFAULT true,
  analytics BOOLEAN DEFAULT false,
  marketing BOOLEAN DEFAULT false,
  preferences BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cookie_consents_session ON cookie_consents(session_id);

-- ============================================
-- 19. BLOG POSTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS blog_posts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  excerpt TEXT,
  content TEXT NOT NULL,
  cover_image TEXT,
  category TEXT,
  tags TEXT[] DEFAULT '{}',
  author_id UUID NOT NULL REFERENCES profiles(id) ON DELETE RESTRICT,
  status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  view_count INTEGER DEFAULT 0,
  meta_title TEXT,
  meta_description TEXT,
  published_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_blog_posts_slug ON blog_posts(slug);
CREATE INDEX IF NOT EXISTS idx_blog_posts_status ON blog_posts(status);
CREATE INDEX IF NOT EXISTS idx_blog_posts_published ON blog_posts(published_at);

-- ============================================
-- 20. FAQS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS faqs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  category TEXT,
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_faqs_active ON faqs(is_active) WHERE is_active = true;

-- ============================================
-- 21. NEWSLETTER SUBSCRIBERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS newsletter_subscribers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT NOT NULL UNIQUE,
  name TEXT,
  is_confirmed BOOLEAN DEFAULT false,
  confirmation_token TEXT NOT NULL,
  unsubscribe_token TEXT NOT NULL,
  subscribed_at TIMESTAMPTZ DEFAULT NOW(),
  unsubscribed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_newsletter_email ON newsletter_subscribers(email);

-- ============================================
-- 22. AUDIT LOGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  old_data JSONB,
  new_data JSONB,
  ip_address INET,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at);

-- ============================================
-- 23. API KEYS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS api_keys (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  key_hash TEXT NOT NULL,
  key_prefix TEXT NOT NULL,
  permissions TEXT[] DEFAULT '{}',
  last_used_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_api_keys_user ON api_keys(user_id);
CREATE INDEX IF NOT EXISTS idx_api_keys_prefix ON api_keys(key_prefix);

-- ============================================
-- 24. CLAIM REQUESTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS claim_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  documents TEXT[] DEFAULT '{}',
  message TEXT,
  admin_notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_claims_business ON claim_requests(business_id);
CREATE INDEX IF NOT EXISTS idx_claims_status ON claim_requests(status);

-- ============================================
-- 25. SEARCH ANALYTICS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS search_analytics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  query TEXT NOT NULL,
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  results_count INTEGER DEFAULT 0,
  clicked_business_id UUID REFERENCES businesses(id) ON DELETE SET NULL,
  session_id TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_search_query ON search_analytics(query);
CREATE INDEX IF NOT EXISTS idx_search_created ON search_analytics(created_at);

-- ============================================
-- TRIGGERS
-- ============================================

-- Update timestamps trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Drop and recreate triggers (idempotent)
DROP TRIGGER IF EXISTS update_businesses_updated_at ON businesses;
CREATE TRIGGER update_businesses_updated_at
  BEFORE UPDATE ON businesses
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_reviews_updated_at ON reviews;
CREATE TRIGGER update_reviews_updated_at
  BEFORE UPDATE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_profiles_updated_at ON profiles;
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_blog_posts_updated_at ON blog_posts;
CREATE TRIGGER update_blog_posts_updated_at
  BEFORE UPDATE ON blog_posts
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_claim_requests_updated_at ON claim_requests;
CREATE TRIGGER update_claim_requests_updated_at
  BEFORE UPDATE ON claim_requests
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_cookie_consents_updated_at ON cookie_consents;
CREATE TRIGGER update_cookie_consents_updated_at
  BEFORE UPDATE ON cookie_consents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Update business stats on review change
CREATE OR REPLACE FUNCTION update_business_review_stats()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.status = 'approved' THEN
    UPDATE businesses 
    SET review_count = review_count + 1,
        avg_rating = (avg_rating * review_count + NEW.rating) / (review_count + 1)
    WHERE id = NEW.business_id;
  ELSIF TG_OP = 'DELETE' AND OLD.status = 'approved' THEN
    UPDATE businesses 
    SET review_count = GREATEST(0, review_count - 1),
        avg_rating = CASE 
          WHEN review_count <= 1 THEN 0 
          ELSE (avg_rating * review_count - OLD.rating) / GREATEST(1, review_count - 1) 
        END
    WHERE id = OLD.business_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status != 'approved' AND NEW.status = 'approved' THEN
    UPDATE businesses 
    SET review_count = review_count + 1,
        avg_rating = (avg_rating * review_count + NEW.rating) / (review_count + 1)
    WHERE id = NEW.business_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status = 'approved' AND NEW.status != 'approved' THEN
    UPDATE businesses 
    SET review_count = GREATEST(0, review_count - 1),
        avg_rating = CASE 
          WHEN review_count <= 1 THEN 0 
          ELSE (avg_rating * review_count - OLD.rating) / GREATEST(1, review_count - 1) 
        END
    WHERE id = OLD.business_id;
  END IF;
  RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_business_stats_on_review ON reviews;
CREATE TRIGGER update_business_stats_on_review
  AFTER INSERT OR UPDATE OR DELETE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_business_review_stats();

-- Update city business count
CREATE OR REPLACE FUNCTION update_city_business_count()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.status = 'approved' THEN
    UPDATE cities SET business_count = business_count + 1 WHERE id = NEW.city_id;
  ELSIF TG_OP = 'DELETE' AND OLD.status = 'approved' THEN
    UPDATE cities SET business_count = GREATEST(0, business_count - 1) WHERE id = OLD.city_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status != 'approved' AND NEW.status = 'approved' THEN
    UPDATE cities SET business_count = business_count + 1 WHERE id = NEW.city_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status = 'approved' AND NEW.status != 'approved' THEN
    UPDATE cities SET business_count = GREATEST(0, business_count - 1) WHERE id = OLD.city_id;
  END IF;
  RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_city_count_on_business ON businesses;
CREATE TRIGGER update_city_count_on_business
  AFTER INSERT OR UPDATE OR DELETE ON businesses
  FOR EACH ROW EXECUTE FUNCTION update_city_business_count();

-- Update category business count
CREATE OR REPLACE FUNCTION update_category_business_count()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.status = 'approved' THEN
    UPDATE categories SET business_count = business_count + 1 WHERE id = NEW.category_id;
  ELSIF TG_OP = 'DELETE' AND OLD.status = 'approved' THEN
    UPDATE categories SET business_count = GREATEST(0, business_count - 1) WHERE id = OLD.category_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status != 'approved' AND NEW.status = 'approved' THEN
    UPDATE categories SET business_count = business_count + 1 WHERE id = NEW.category_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.status = 'approved' AND NEW.status != 'approved' THEN
    UPDATE categories SET business_count = GREATEST(0, business_count - 1) WHERE id = OLD.category_id;
  END IF;
  RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_category_count_on_business ON businesses;
CREATE TRIGGER update_category_count_on_business
  AFTER INSERT OR UPDATE OR DELETE ON businesses
  FOR EACH ROW EXECUTE FUNCTION update_category_business_count();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Helper function to check admin status
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM profiles 
    WHERE user_id = auth.uid() 
    AND role IN ('admin', 'super_admin')
  );
END;
$$ language 'plpgsql' SECURITY DEFINER;

-- Enable RLS on all tables
ALTER TABLE cities ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE subscription_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE review_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE business_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE cookie_consents ENABLE ROW LEVEL SECURITY;
ALTER TABLE blog_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE faqs ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscribers ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE api_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE claim_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE search_analytics ENABLE ROW LEVEL SECURITY;

-- ============================================
-- POLICIES (Idempotent - DROP IF EXISTS)
-- ============================================

-- CITIES: Public read
DROP POLICY IF EXISTS cities_select_public ON cities;
CREATE POLICY cities_select_public ON cities FOR SELECT USING (true);

-- CATEGORIES: Public read
DROP POLICY IF EXISTS categories_select_public ON categories;
CREATE POLICY categories_select_public ON categories FOR SELECT USING (true);

-- PROFILES: Users read own, public read limited
DROP POLICY IF EXISTS profiles_select_own ON profiles;
CREATE POLICY profiles_select_own ON profiles FOR SELECT USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS profiles_update_own ON profiles;
CREATE POLICY profiles_update_own ON profiles FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS profiles_insert_own ON profiles;
CREATE POLICY profiles_insert_own ON profiles FOR INSERT WITH CHECK (auth.uid() = user_id);

-- SUBSCRIPTION PLANS: Public read
DROP POLICY IF EXISTS plans_select_public ON subscription_plans;
CREATE POLICY plans_select_public ON subscription_plans FOR SELECT USING (true);

-- BUSINESSES: Public read approved, owners full access
DROP POLICY IF EXISTS businesses_select_public ON businesses;
CREATE POLICY businesses_select_public ON businesses FOR SELECT USING (status = 'approved' OR owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS businesses_insert_owner ON businesses;
CREATE POLICY businesses_insert_owner ON businesses FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM profiles WHERE user_id = auth.uid() AND role IN ('business_owner', 'admin', 'super_admin')));

DROP POLICY IF EXISTS businesses_update_owner ON businesses;
CREATE POLICY businesses_update_owner ON businesses FOR UPDATE USING (owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS businesses_delete_owner ON businesses;
CREATE POLICY businesses_delete_owner ON businesses FOR DELETE USING (owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

-- BUSINESS BRANCHES: Public read, owner write
DROP POLICY IF EXISTS branches_select_public ON business_branches;
CREATE POLICY branches_select_public ON business_branches FOR SELECT USING (true);

DROP POLICY IF EXISTS branches_write_owner ON business_branches;
CREATE POLICY branches_write_owner ON business_branches FOR ALL USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = business_branches.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

-- BUSINESS HOURS: Public read, owner write
DROP POLICY IF EXISTS hours_select_public ON business_hours;
CREATE POLICY hours_select_public ON business_hours FOR SELECT USING (true);

DROP POLICY IF EXISTS hours_write_owner ON business_hours;
CREATE POLICY hours_write_owner ON business_hours FOR ALL USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = business_hours.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

-- BUSINESS PHOTOS: Public read, owner write
DROP POLICY IF EXISTS photos_select_public ON business_photos;
CREATE POLICY photos_select_public ON business_photos FOR SELECT USING (true);

DROP POLICY IF EXISTS photos_write_owner ON business_photos;
CREATE POLICY photos_write_owner ON business_photos FOR ALL USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = business_photos.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

-- BUSINESS SERVICES: Public read, owner write
DROP POLICY IF EXISTS services_select_public ON business_services;
CREATE POLICY services_select_public ON business_services FOR SELECT USING (true);

DROP POLICY IF EXISTS services_write_owner ON business_services;
CREATE POLICY services_write_owner ON business_services FOR ALL USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = business_services.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

-- REVIEWS: Public read approved, authenticated write
DROP POLICY IF EXISTS reviews_select_public ON reviews;
CREATE POLICY reviews_select_public ON reviews FOR SELECT USING (status = 'approved' OR user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS reviews_insert_auth ON reviews;
CREATE POLICY reviews_insert_auth ON reviews FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS reviews_update_own ON reviews;
CREATE POLICY reviews_update_own ON reviews FOR UPDATE USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS reviews_delete_own ON reviews;
CREATE POLICY reviews_delete_own ON reviews FOR DELETE USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

-- REVIEW REPORTS: Admin only read, auth insert
DROP POLICY IF EXISTS review_reports_select_admin ON review_reports;
CREATE POLICY review_reports_select_admin ON review_reports FOR SELECT USING (is_admin() OR reporter_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()));

DROP POLICY IF EXISTS review_reports_insert_auth ON review_reports;
CREATE POLICY review_reports_insert_auth ON review_reports FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- FAVORITES: User own
DROP POLICY IF EXISTS favorites_user_own ON favorites;
CREATE POLICY favorites_user_own ON favorites FOR ALL USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()));

-- LEADS: Business owner read, auth insert
DROP POLICY IF EXISTS leads_select_owner ON leads;
CREATE POLICY leads_select_owner ON leads FOR SELECT USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = leads.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

DROP POLICY IF EXISTS leads_insert_auth ON leads;
CREATE POLICY leads_insert_auth ON leads FOR INSERT WITH CHECK (true);

-- PAYMENTS: Admin read, user own
DROP POLICY IF EXISTS payments_select_admin ON payments;
CREATE POLICY payments_select_admin ON payments FOR SELECT USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS payments_insert_admin ON payments;
CREATE POLICY payments_insert_admin ON payments FOR INSERT WITH CHECK (is_admin());

-- BUSINESS SUBSCRIPTIONS: Owner read, admin all
DROP POLICY IF EXISTS subscriptions_select_owner ON business_subscriptions;
CREATE POLICY subscriptions_select_owner ON business_subscriptions FOR SELECT USING (EXISTS (SELECT 1 FROM businesses b WHERE b.id = business_subscriptions.business_id AND b.owner_id IN (SELECT id FROM profiles WHERE user_id = auth.uid())) OR is_admin());

DROP POLICY IF EXISTS subscriptions_admin_all ON business_subscriptions;
CREATE POLICY subscriptions_admin_all ON business_subscriptions FOR ALL USING (is_admin());

-- NOTIFICATIONS: User own
DROP POLICY IF EXISTS notifications_user_own ON notifications;
CREATE POLICY notifications_user_own ON notifications FOR ALL USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()));

-- BUSINESS REPORTS: Admin read, auth insert
DROP POLICY IF EXISTS business_reports_select_admin ON business_reports;
CREATE POLICY business_reports_select_admin ON business_reports FOR SELECT USING (is_admin() OR reporter_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()));

DROP POLICY IF EXISTS business_reports_insert_auth ON business_reports;
CREATE POLICY business_reports_insert_auth ON business_reports FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- COOKIE CONSENTS: Session based
DROP POLICY IF EXISTS cookie_consents_session ON cookie_consents;
CREATE POLICY cookie_consents_session ON cookie_consents FOR ALL USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR session_id = COALESCE(current_setting('app.session_id', true), ''));

-- BLOG POSTS: Public read published, admin all
DROP POLICY IF EXISTS blog_posts_select_public ON blog_posts;
CREATE POLICY blog_posts_select_public ON blog_posts FOR SELECT USING (status = 'published' OR is_admin());

DROP POLICY IF EXISTS blog_posts_admin_all ON blog_posts;
CREATE POLICY blog_posts_admin_all ON blog_posts FOR ALL USING (is_admin());

-- FAQS: Public read
DROP POLICY IF EXISTS faqs_select_public ON faqs;
CREATE POLICY faqs_select_public ON faqs FOR SELECT USING (true);

DROP POLICY IF EXISTS faqs_admin_all ON faqs;
CREATE POLICY faqs_admin_all ON faqs FOR ALL USING (is_admin());

-- NEWSLETTER SUBSCRIBERS: Admin read, public insert
DROP POLICY IF EXISTS newsletter_select_admin ON newsletter_subscribers;
CREATE POLICY newsletter_select_admin ON newsletter_subscribers FOR SELECT USING (is_admin());

DROP POLICY IF EXISTS newsletter_insert_public ON newsletter_subscribers;
CREATE POLICY newsletter_insert_public ON newsletter_subscribers FOR INSERT WITH CHECK (true);

-- AUDIT LOGS: Admin only
DROP POLICY IF EXISTS audit_logs_admin ON audit_logs;
CREATE POLICY audit_logs_admin ON audit_logs FOR ALL USING (is_admin());

-- API KEYS: User own, admin all
DROP POLICY IF EXISTS api_keys_user_own ON api_keys;
CREATE POLICY api_keys_user_own ON api_keys FOR ALL USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

-- CLAIM REQUESTS: User own, admin all
DROP POLICY IF EXISTS claims_select_user ON claim_requests;
CREATE POLICY claims_select_user ON claim_requests FOR SELECT USING (user_id IN (SELECT id FROM profiles WHERE user_id = auth.uid()) OR is_admin());

DROP POLICY IF EXISTS claims_insert_auth ON claim_requests;
CREATE POLICY claims_insert_auth ON claim_requests FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

DROP POLICY IF EXISTS claims_admin_all ON claim_requests;
CREATE POLICY claims_admin_all ON claim_requests FOR ALL USING (is_admin());

-- SEARCH ANALYTICS: Admin only
DROP POLICY IF EXISTS search_analytics_admin ON search_analytics;
CREATE POLICY search_analytics_admin ON search_analytics FOR ALL USING (is_admin());

-- ============================================
-- SEED DATA
-- ============================================

-- Seed Cities (Rajasthan & Major India)
INSERT INTO cities (name, slug, state, is_featured) VALUES
  ('Jaipur', 'jaipur', 'Rajasthan', true),
  ('Jodhpur', 'jodhpur', 'Rajasthan', true),
  ('Udaipur', 'udaipur', 'Rajasthan', true),
  ('Kota', 'kota', 'Rajasthan', false),
  ('Ajmer', 'ajmer', 'Rajasthan', false),
  ('Bikaner', 'bikaner', 'Rajasthan', false),
  ('Alwar', 'alwar', 'Rajasthan', false),
  ('Bharatpur', 'bharatpur', 'Rajasthan', false),
  ('Sikar', 'sikar', 'Rajasthan', false),
  ('Pali', 'pali', 'Rajasthan', false),
  ('Delhi', 'delhi', 'Delhi', true),
  ('Mumbai', 'mumbai', 'Maharashtra', true),
  ('Bangalore', 'bangalore', 'Karnataka', true),
  ('Hyderabad', 'hyderabad', 'Telangana', true),
  ('Chennai', 'chennai', 'Tamil Nadu', true),
  ('Kolkata', 'kolkata', 'West Bengal', true),
  ('Pune', 'pune', 'Maharashtra', true),
  ('Ahmedabad', 'ahmedabad', 'Gujarat', true),
  ('Surat', 'surat', 'Gujarat', false),
  ('Lucknow', 'lucknow', 'Uttar Pradesh', true)
ON CONFLICT (slug) DO NOTHING;

-- Seed Categories
INSERT INTO categories (name, slug, description, icon, color, sort_order) VALUES
  ('Restaurants', 'restaurants', 'Fine dining, cafes, and food outlets', 'utensils', '#ef4444', 1),
  ('Hotels', 'hotels', 'Hotels, resorts, and guest houses', 'hotel', '#3b82f6', 2),
  ('Hospitals', 'hospitals', 'Hospitals, clinics, and healthcare', 'stethoscope', '#22c55e', 3),
  ('Schools', 'schools', 'Schools, colleges, and coaching', 'graduation-cap', '#f59e0b', 4),
  ('Automobile', 'automobile', 'Car dealers, service centers, and showrooms', 'car', '#6366f1', 5),
  ('Real Estate', 'real-estate', 'Property dealers, builders, and agents', 'home', '#8b5cf6', 6),
  ('Electronics', 'electronics', 'Mobile shops, appliance stores, and repair', 'smartphone', '#06b6d4', 7),
  ('Fashion', 'fashion', 'Clothing stores, boutiques, and tailors', 'shirt', '#ec4899', 8),
  ('Fitness', 'fitness', 'Gyms, yoga centers, and sports clubs', 'dumbbell', '#14b8a6', 9),
  ('Beauty & Spa', 'beauty-spa', 'Salons, spas, and beauty parlors', 'sparkles', '#f97316', 10),
  ('Home Services', 'home-services', 'Plumbers, electricians, and carpenters', 'wrench', '#84cc16', 11),
  ('Travel', 'travel', 'Travel agencies and tour operators', 'plane', '#0ea5e9', 12),
  ('Banks', 'banks', 'Banks, ATMs, and financial services', 'landmark', '#64748b', 13),
  ('Shopping', 'shopping', 'Malls, supermarkets, and retail stores', 'shopping-bag', '#d946ef', 14),
  ('Entertainment', 'entertainment', 'Cinemas, gaming zones, and event venues', 'film', '#f43f5e', 15)
ON CONFLICT (slug) DO NOTHING;

-- Seed Subscription Plans
INSERT INTO subscription_plans (name, slug, description, price_monthly, price_yearly, features, max_listings, max_photos, max_branches, includes_analytics, includes_priority, includes_badge, sort_order) VALUES
  ('Free', 'free', 'Get started with basic listing', 0, 0, '["1 business listing","5 photos","Basic profile","Standard search placement"]'::jsonb, 1, 5, 1, false, false, false, 1),
  ('Starter', 'starter', 'Perfect for small businesses', 499, 4990, '["3 business listings","15 photos per listing","Basic analytics","Priority support","Contact form leads"]'::jsonb, 3, 15, 2, true, false, false, 2),
  ('Pro', 'pro', 'For growing businesses', 1499, 14990, '["10 business listings","50 photos per listing","Advanced analytics","Priority search placement","Verified badge","WhatsApp integration","Multi-branch support"]'::jsonb, 10, 50, 5, true, true, true, 3),
  ('Premium', 'premium', 'Enterprise-grade solution', 4999, 49990, '["Unlimited listings","200 photos per listing","Full analytics suite","Top search placement","Premium verified badge","Dedicated account manager","API access","Custom branding"]'::jsonb, 50, 200, 20, true, true, true, 4)
ON CONFLICT (slug) DO NOTHING;

-- Seed FAQs
INSERT INTO faqs (question, answer, category, sort_order) VALUES
  ('How do I list my business on Growsyy?', 'Simply sign up as a Business Owner, complete your profile, and use the listing wizard to add your business details, photos, and services.', 'general', 1),
  ('Is Growsyy free to use?', 'Yes! We offer a Free plan with basic listing features. Upgrade to Starter, Pro, or Premium for advanced features.', 'pricing', 2),
  ('How does the verification process work?', 'Our team reviews each listing for authenticity. Verified businesses get a blue checkmark badge and higher search rankings.', 'verification', 3),
  ('Can I manage multiple business locations?', 'Yes, Pro and Premium plans support multiple branches. You can add and manage all locations from your owner dashboard.', 'features', 4),
  ('How do I contact a business?', 'You can call directly, send a WhatsApp message, or fill out the contact form on any business listing page.', 'general', 5),
  ('What payment methods are accepted?', 'We accept all major credit/debit cards, UPI, net banking, and wallets through our secure Razorpay integration.', 'billing', 6)
ON CONFLICT DO NOTHING;
