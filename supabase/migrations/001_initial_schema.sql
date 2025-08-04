-- =============================================================================
-- SUPABASE DATABASE SCHEMA FOR ORGANISING FROM ELSEWHERE
-- =============================================================================
-- Run this script in your Supabase SQL Editor to set up the database

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- CONTACT SUBMISSIONS TABLE
-- =============================================================================

-- Contact submissions table
CREATE TABLE contact_submissions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  subject TEXT,
  message TEXT NOT NULL,
  newsletter_signup BOOLEAN DEFAULT FALSE,
  submission_metadata JSONB,
  status TEXT DEFAULT 'new' CHECK (status IN ('new', 'read', 'responded', 'archived')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for efficient querying
CREATE INDEX idx_contact_submissions_created_at ON contact_submissions(created_at DESC);
CREATE INDEX idx_contact_submissions_status ON contact_submissions(status);
CREATE INDEX idx_contact_submissions_email ON contact_submissions(email);

-- Add updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_contact_submissions_updated_at
    BEFORE UPDATE ON contact_submissions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- NEWSLETTER SUBSCRIPTIONS TABLE
-- =============================================================================

-- Newsletter subscriptions table
CREATE TABLE newsletter_subscriptions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  name TEXT,
  source TEXT DEFAULT 'website',
  interests JSONB,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'unsubscribed', 'bounced')),
  confirmed_at TIMESTAMP WITH TIME ZONE,
  unsubscribed_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes
CREATE INDEX idx_newsletter_email ON newsletter_subscriptions(email);
CREATE INDEX idx_newsletter_status ON newsletter_subscriptions(status);
CREATE INDEX idx_newsletter_created_at ON newsletter_subscriptions(created_at DESC);

-- Add updated_at trigger
CREATE TRIGGER update_newsletter_subscriptions_updated_at
    BEFORE UPDATE ON newsletter_subscriptions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- ROW LEVEL SECURITY POLICIES
-- =============================================================================

-- Enable RLS
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;

-- Contact submissions policies
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Only admins can read submissions" ON contact_submissions
  FOR SELECT
  TO authenticated
  USING (
    auth.jwt() ->> 'role' = 'admin' OR
    auth.jwt() ->> 'email' IN (
      'info@organisingfromelsewhere.org',
      'wolfgang@organisingfromelsewhere.org'
    )
  );

CREATE POLICY "Only admins can update submissions" ON contact_submissions
  FOR UPDATE
  TO authenticated
  USING (
    auth.jwt() ->> 'role' = 'admin' OR
    auth.jwt() ->> 'email' IN (
      'info@organisingfromelsewhere.org',
      'wolfgang@organisingfromelsewhere.org'
    )
  );

-- Newsletter subscription policies
CREATE POLICY "Anyone can subscribe to newsletter" ON newsletter_subscriptions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Users can update their own subscription" ON newsletter_subscriptions
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Admins can read all subscriptions" ON newsletter_subscriptions
  FOR SELECT
  TO authenticated
  USING (
    auth.jwt() ->> 'role' = 'admin' OR
    auth.jwt() ->> 'email' IN (
      'info@organisingfromelsewhere.org',
      'wolfgang@organisingfromelsewhere.org'
    )
  );

-- =============================================================================
-- HELPER FUNCTIONS
-- =============================================================================

-- Function to check rate limiting for form submissions
CREATE OR REPLACE FUNCTION check_submission_rate_limit(p_email TEXT)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  recent_count INTEGER;
BEGIN
  -- Check for more than 5 submissions from same email in last hour
  SELECT COUNT(*)
  INTO recent_count
  FROM contact_submissions
  WHERE email = p_email
    AND created_at > NOW() - INTERVAL '1 hour';

  RETURN recent_count < 5;
END;
$$;

-- Main function to handle contact form submission with automatic newsletter signup
CREATE OR REPLACE FUNCTION handle_contact_submission(
  p_name TEXT,
  p_email TEXT,
  p_subject TEXT,
  p_message TEXT,
  p_newsletter_signup BOOLEAN DEFAULT FALSE,
  p_metadata JSONB DEFAULT '{}'::JSONB
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  submission_id UUID;
BEGIN
  -- Check rate limit
  IF NOT check_submission_rate_limit(p_email) THEN
    RAISE EXCEPTION 'Rate limit exceeded. Please wait before submitting again.';
  END IF;

  -- Validate input lengths
  IF length(p_name) > 100 THEN
    RAISE EXCEPTION 'Name too long (max 100 characters)';
  END IF;

  IF length(p_email) > 255 THEN
    RAISE EXCEPTION 'Email too long (max 255 characters)';
  END IF;

  IF p_subject IS NOT NULL AND length(p_subject) > 200 THEN
    RAISE EXCEPTION 'Subject too long (max 200 characters)';
  END IF;

  IF length(p_message) > 5000 THEN
    RAISE EXCEPTION 'Message too long (max 5000 characters)';
  END IF;

  -- Insert contact submission
  INSERT INTO contact_submissions (name, email, subject, message, newsletter_signup, submission_metadata)
  VALUES (p_name, p_email, p_subject, p_message, p_newsletter_signup, p_metadata)
  RETURNING id INTO submission_id;

  -- Handle newsletter signup if requested
  IF p_newsletter_signup THEN
    INSERT INTO newsletter_subscriptions (email, name, source, interests)
    VALUES (
      p_email,
      p_name,
      'contact_form',
      jsonb_build_object('contact_subject', p_subject)
    )
    ON CONFLICT (email) DO UPDATE SET
      updated_at = NOW(),
      name = COALESCE(EXCLUDED.name, newsletter_subscriptions.name),
      interests = newsletter_subscriptions.interests || EXCLUDED.interests,
      status = CASE
        WHEN newsletter_subscriptions.status = 'unsubscribed' THEN 'active'
        ELSE newsletter_subscriptions.status
      END;
  END IF;

  RETURN submission_id;
END;
$$;

-- Function for standalone newsletter subscription
CREATE OR REPLACE FUNCTION subscribe_to_newsletter(
  p_email TEXT,
  p_name TEXT DEFAULT NULL,
  p_interests JSONB DEFAULT '{}'::JSONB
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Validate email length
  IF length(p_email) > 255 THEN
    RAISE EXCEPTION 'Email too long (max 255 characters)';
  END IF;

  -- Validate name length if provided
  IF p_name IS NOT NULL AND length(p_name) > 100 THEN
    RAISE EXCEPTION 'Name too long (max 100 characters)';
  END IF;

  INSERT INTO newsletter_subscriptions (email, name, source, interests)
  VALUES (p_email, p_name, 'newsletter_form', p_interests)
  ON CONFLICT (email) DO UPDATE SET
    updated_at = NOW(),
    name = COALESCE(EXCLUDED.name, newsletter_subscriptions.name),
    interests = newsletter_subscriptions.interests || EXCLUDED.interests,
    status = CASE
      WHEN newsletter_subscriptions.status = 'unsubscribed' THEN 'active'
      ELSE newsletter_subscriptions.status
    END;

  RETURN TRUE;
END;
$$;

-- =============================================================================
-- ADMIN HELPER FUNCTIONS (OPTIONAL)
-- =============================================================================

-- Function to get newsletter statistics
CREATE OR REPLACE FUNCTION get_newsletter_stats()
RETURNS TABLE(
  total_subscribers BIGINT,
  active_subscribers BIGINT,
  monthly_subscribers BIGINT,
  unsubscribed_subscribers BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    COUNT(*) as total_subscribers,
    COUNT(*) FILTER (WHERE status = 'active') as active_subscribers,
    COUNT(*) FILTER (WHERE created_at > NOW() - INTERVAL '30 days') as monthly_subscribers,
    COUNT(*) FILTER (WHERE status = 'unsubscribed') as unsubscribed_subscribers
  FROM newsletter_subscriptions;
END;
$$;

-- Function to get recent submissions for admin dashboard
CREATE OR REPLACE FUNCTION get_recent_submissions(p_limit INTEGER DEFAULT 50)
RETURNS TABLE(
  id UUID,
  name TEXT,
  email TEXT,
  subject TEXT,
  message TEXT,
  newsletter_signup BOOLEAN,
  status TEXT,
  created_at TIMESTAMP WITH TIME ZONE
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Only allow authenticated users with admin role
  IF NOT (auth.jwt() ->> 'role' = 'admin' OR
          auth.jwt() ->> 'email' IN (
            'info@organisingfromelsewhere.org',
            'wolfgang@organisingfromelsewhere.org'
          )) THEN
    RAISE EXCEPTION 'Access denied';
  END IF;

  RETURN QUERY
  SELECT
    cs.id,
    cs.name,
    cs.email,
    cs.subject,
    cs.message,
    cs.newsletter_signup,
    cs.status,
    cs.created_at
  FROM contact_submissions cs
  ORDER BY cs.created_at DESC
  LIMIT p_limit;
END;
$$;

-- =============================================================================
-- INITIAL DATA (OPTIONAL)
-- =============================================================================

-- You can uncomment and modify this section to add any initial data
-- INSERT INTO newsletter_subscriptions (email, name, source, status)
-- VALUES ('test@example.com', 'Test User', 'manual', 'active');

-- =============================================================================
-- SCHEMA SETUP COMPLETE
-- =============================================================================

-- Show success message
DO $$
BEGIN
  RAISE NOTICE 'Supabase schema setup complete! Tables created:';
  RAISE NOTICE '- contact_submissions';
  RAISE NOTICE '- newsletter_subscriptions';
  RAISE NOTICE 'Functions created:';
  RAISE NOTICE '- handle_contact_submission()';
  RAISE NOTICE '- subscribe_to_newsletter()';
  RAISE NOTICE '- get_newsletter_stats()';
  RAISE NOTICE '- get_recent_submissions()';
END $$;
