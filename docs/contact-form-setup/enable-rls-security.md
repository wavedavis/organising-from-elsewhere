# Re-enable RLS Security

During development, Row Level Security (RLS) was temporarily disabled to troubleshoot issues. Now that the contact form is working, we should re-enable RLS with proper security policies.

## Why Re-enable RLS?

**Security**: Without RLS, anyone with your database URL could potentially read all contact submissions and newsletter subscriptions.

**Privacy**: Contact form data should be private - only admins should be able to read submissions.

**Best Practice**: RLS is a fundamental security feature that should always be enabled in production.

## Current Status

❌ **RLS Status**: Currently DISABLED on both tables
⚠️ **Security Risk**: All data is publicly readable with database credentials
✅ **Form Functionality**: Working perfectly (will continue to work after RLS is enabled)

## Security Policy Design

### Contact Submissions Table
- ✅ **Public INSERT**: Anonymous users can submit contact forms
- ❌ **Public SELECT**: No public read access (privacy protection)
- ❌ **Public UPDATE**: No public updates (prevent tampering)
- ❌ **Public DELETE**: No public deletes (prevent data loss)
- ✅ **Service Role**: Full admin access for management

### Newsletter Subscriptions Table  
- ✅ **Public INSERT**: Anonymous users can subscribe
- ✅ **Public UPDATE**: Anonymous users can unsubscribe via email links
- ❌ **Public SELECT**: No public read access (privacy protection)
- ❌ **Public DELETE**: No public deletes (prevent data loss)
- ✅ **Service Role**: Full admin access for management

## How to Enable

### Option 1: Run the Migration Script (Recommended)

```bash
# In your Supabase SQL Editor, run:
# supabase/migrations/002_enable_rls_security.sql
```

### Option 2: Manual SQL Commands

```sql
-- Enable RLS
ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;

-- Contact form policies
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT TO anon, authenticated WITH CHECK (true);

-- Newsletter policies  
CREATE POLICY "Anyone can subscribe to newsletter" ON newsletter_subscriptions
  FOR INSERT TO anon, authenticated WITH CHECK (true);

CREATE POLICY "Anyone can update newsletter subscriptions" ON newsletter_subscriptions
  FOR UPDATE TO anon, authenticated USING (true) WITH CHECK (true);

-- Admin-only read access
CREATE POLICY "Only service role can read submissions" ON contact_submissions
  FOR SELECT TO service_role USING (true);

CREATE POLICY "Only service role can read subscriptions" ON newsletter_subscriptions
  FOR SELECT TO service_role USING (true);
```

## Testing After RLS Enable

### 1. Test Contact Form
- Submit a test contact form
- ✅ Should work normally
- ✅ Should store data in database
- ✅ Should send email notification

### 2. Test Database Access
- Try querying `contact_submissions` table directly with anon key
- ❌ Should be blocked (no SELECT policy for anon)
- ✅ Admin queries with service role should work

### 3. Test Newsletter Functions
- Test newsletter signup
- Test newsletter unsubscribe
- ✅ Both should work normally

## Troubleshooting

### If Contact Form Breaks After RLS

**Symptom**: Form submissions fail with 401/403 errors

**Cause**: INSERT policy not working correctly

**Fix**:
```sql
-- Check if policy exists
SELECT * FROM pg_policies WHERE tablename = 'contact_submissions';

-- Recreate INSERT policy if needed
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT TO anon, authenticated WITH CHECK (true);
```

### If Newsletter Signup Breaks

**Symptom**: Newsletter checkbox fails

**Fix**:
```sql
-- Ensure newsletter INSERT policy exists
CREATE POLICY "Anyone can subscribe to newsletter" ON newsletter_subscriptions
  FOR INSERT TO anon, authenticated WITH CHECK (true);
```

## Verification Commands

```sql
-- Check RLS status
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions');

-- Check policies
SELECT tablename, policyname, cmd, roles 
FROM pg_policies 
WHERE tablename IN ('contact_submissions', 'newsletter_subscriptions')
ORDER BY tablename, policyname;

-- Test INSERT access (should work)
INSERT INTO contact_submissions (name, email, message, newsletter_signup)
VALUES ('RLS Test', 'rlstest@example.com', 'Testing RLS policies', false);

-- Test SELECT access (should fail for anon)
SELECT * FROM contact_submissions LIMIT 1;
```

## After Enabling RLS

1. ✅ **Security**: Data is now properly protected
2. ✅ **Functionality**: Contact form continues to work
3. ✅ **Privacy**: Submissions are private to admins only
4. ✅ **Best Practice**: Following Supabase security guidelines

## Admin Access

To read contact submissions as an admin, you'll need to:
- Use the service role key (not the anon key)
- Or build an admin interface that authenticates users
- Or use the Supabase dashboard Table Editor