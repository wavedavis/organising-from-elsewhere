-- =============================================================================
-- FINAL SECURE RLS POLICIES - WORKING CONFIGURATION
-- =============================================================================
-- Migration: 003
-- Description: Apply the final working RLS policies that allow form submission
--             while protecting user privacy
-- Date: 2025-08-04
-- Status: TESTED AND WORKING

-- Drop all existing policies to start clean
DO $$ 
DECLARE 
    r RECORD;
BEGIN
    FOR r IN 
        SELECT policyname, tablename 
        FROM pg_policies 
        WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON %I', r.policyname, r.tablename);
    END LOOP;
END $$;

-- Create secure policies - INSERT/UPDATE only for anon (no SELECT access)

-- Contact submissions: INSERT only for anonymous users
CREATE POLICY "Anonymous users can submit contact forms"
ON contact_submissions
FOR INSERT
TO anon
WITH CHECK (true);

-- Newsletter subscriptions: INSERT and UPDATE for subscribe/unsubscribe
CREATE POLICY "Anonymous users can subscribe to newsletter"
ON newsletter_subscriptions
FOR INSERT
TO anon
WITH CHECK (true);

CREATE POLICY "Anonymous users can update newsletter subscriptions"
ON newsletter_subscriptions
FOR UPDATE
TO anon
USING (true)
WITH CHECK (true);

-- Authenticated users get full access for admin management
CREATE POLICY "Authenticated users can manage contact submissions"
ON contact_submissions
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

CREATE POLICY "Authenticated users can manage newsletter subscriptions"
ON newsletter_subscriptions
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

-- Verify the setup
SELECT 
  tablename,
  policyname,
  roles,
  cmd as allowed_operations
FROM pg_policies 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
ORDER BY tablename, roles, cmd;