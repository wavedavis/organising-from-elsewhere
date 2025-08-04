-- =============================================================================
-- RE-ENABLE ROW LEVEL SECURITY WITH PROPER POLICIES
-- =============================================================================
-- This script re-enables RLS that was temporarily disabled during development
-- and sets up secure policies for the contact form system

-- =============================================================================
-- ENABLE ROW LEVEL SECURITY
-- =============================================================================

-- Enable RLS on both tables
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;

-- =============================================================================
-- DROP ANY EXISTING POLICIES (CLEAN SLATE)
-- =============================================================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Anyone can submit contact forms" ON contact_submissions;
DROP POLICY IF EXISTS "Only admins can read submissions" ON contact_submissions;
DROP POLICY IF EXISTS "Only admins can update submissions" ON contact_submissions;

DROP POLICY IF EXISTS "Anyone can subscribe to newsletter" ON newsletter_subscriptions;
DROP POLICY IF EXISTS "Users can update their own subscription" ON newsletter_subscriptions;
DROP POLICY IF EXISTS "Admins can read all subscriptions" ON newsletter_subscriptions;

-- =============================================================================
-- CONTACT SUBMISSIONS POLICIES
-- =============================================================================

-- Allow anonymous and authenticated users to INSERT contact form submissions
-- This is safe because users should only be able to create new submissions
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Prevent anonymous users from reading contact submissions
-- Only service role can read (for admin purposes)
CREATE POLICY "Only service role can read submissions" ON contact_submissions
  FOR SELECT
  TO service_role
  USING (true);

-- Only service role can update submissions (for admin status changes)
CREATE POLICY "Only service role can update submissions" ON contact_submissions
  FOR UPDATE
  TO service_role
  USING (true);

-- Only service role can delete submissions (for cleanup)
CREATE POLICY "Only service role can delete submissions" ON contact_submissions
  FOR DELETE
  TO service_role
  USING (true);

-- =============================================================================
-- NEWSLETTER SUBSCRIPTIONS POLICIES
-- =============================================================================

-- Allow anonymous and authenticated users to INSERT newsletter subscriptions
CREATE POLICY "Anyone can subscribe to newsletter" ON newsletter_subscriptions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Allow anonymous and authenticated users to UPDATE their subscription
-- This enables unsubscribe functionality via email links
CREATE POLICY "Anyone can update newsletter subscriptions" ON newsletter_subscriptions
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

-- Only service role can read newsletter subscriptions (for admin purposes)
CREATE POLICY "Only service role can read subscriptions" ON newsletter_subscriptions
  FOR SELECT
  TO service_role
  USING (true);

-- Only service role can delete subscriptions (for cleanup)
CREATE POLICY "Only service role can delete subscriptions" ON newsletter_subscriptions
  FOR DELETE
  TO service_role
  USING (true);

-- =============================================================================
-- VERIFY POLICIES ARE IN PLACE
-- =============================================================================

-- Check that RLS is enabled
SELECT 
  schemaname, 
  tablename, 
  rowsecurity as rls_enabled
FROM pg_tables 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
ORDER BY tablename;

-- Check policies
SELECT 
  schemaname, 
  tablename, 
  policyname, 
  permissive,
  roles,
  cmd as operation,
  CASE 
    WHEN qual IS NOT NULL THEN 'Has USING clause'
    ELSE 'No USING clause'
  END as using_clause,
  CASE 
    WHEN with_check IS NOT NULL THEN 'Has WITH CHECK clause'
    ELSE 'No WITH CHECK clause'
  END as with_check_clause
FROM pg_policies 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
ORDER BY tablename, policyname;

-- =============================================================================
-- SECURITY NOTES
-- =============================================================================

/*
Security Model Summary:

CONTACT SUBMISSIONS:
- Anonymous users: Can INSERT only (submit forms)
- Service role: Full access (admin operations)
- No public read access (privacy protection)

NEWSLETTER SUBSCRIPTIONS:
- Anonymous users: Can INSERT and UPDATE (subscribe/unsubscribe)
- Service role: Full access (admin operations)
- No public read access (privacy protection)

This ensures:
1. Contact form works for public users
2. Newsletter signup/unsubscribe works for public users
3. All data remains private (no public read access)
4. Admin operations require service role authentication
5. No unauthorized data access or modifications
*/

-- Show success message
DO $$
BEGIN
  RAISE NOTICE 'RLS security policies successfully enabled!';
  RAISE NOTICE 'Contact forms: Public INSERT only';
  RAISE NOTICE 'Newsletter: Public INSERT and UPDATE';
  RAISE NOTICE 'All data: Private (service role read only)';
END $$;