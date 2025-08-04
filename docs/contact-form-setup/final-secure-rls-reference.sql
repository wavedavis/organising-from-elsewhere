-- =============================================================================
-- FINAL SECURE RLS POLICIES (NO SELECT FOR ANON)
-- =============================================================================
-- Now that JavaScript doesn't use .select(), we can secure the policies

-- 1. Drop all existing policies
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

-- 2. Create secure policies - INSERT/UPDATE only for anon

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

-- Authenticated users get full access for admin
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

-- 3. Test the secure policies
SET ROLE anon;

-- Test contact form insert (should work)
INSERT INTO contact_submissions (name, email, subject, message, newsletter_signup)
VALUES ('Final Secure Test', 'finalsecure@example.com', 'Testing Final Security', 'Should work without SELECT', false);

-- Test newsletter operations (should work)
INSERT INTO newsletter_subscriptions (email, name, source)
VALUES ('finalsecure@example.com', 'Final Test', 'test');

UPDATE newsletter_subscriptions 
SET status = 'unsubscribed' 
WHERE email = 'finalsecure@example.com';

RESET ROLE;

-- Clean up test data
DELETE FROM contact_submissions WHERE email = 'finalsecure@example.com';
DELETE FROM newsletter_subscriptions WHERE email = 'finalsecure@example.com';

-- 4. Show final secure setup
SELECT 
  tablename,
  policyname,
  roles,
  cmd as allowed_operations
FROM pg_policies 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
ORDER BY tablename, roles, cmd;

DO $$
BEGIN
  RAISE NOTICE '=== FINAL SECURE RLS POLICIES APPLIED ===';
  RAISE NOTICE 'Anonymous users can:';
  RAISE NOTICE '- INSERT contact submissions (submit forms)';
  RAISE NOTICE '- INSERT/UPDATE newsletter subscriptions (subscribe/unsubscribe)';
  RAISE NOTICE '- NOT SELECT any data (complete privacy protection)';
  RAISE NOTICE '';
  RAISE NOTICE 'Authenticated users can:';
  RAISE NOTICE '- Full access to all data (admin management)';
  RAISE NOTICE '';
  RAISE NOTICE 'JavaScript code no longer uses .select() so this should work!';
END $$;