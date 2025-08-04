# Migration Guide for Contact Form Setup

This guide explains how to apply the contact form database setup to a new Supabase project.

## Quick Setup (Recommended)

If you're setting up from scratch, follow these steps in order:

### 1. Database Setup
Run the migrations in your Supabase SQL Editor in this order:

```sql
-- 1. Initial schema (tables and basic structure)
-- Copy and paste: supabase/migrations/001_initial_schema.sql

-- 2. Enable RLS and set permissions  
-- Copy and paste: supabase/migrations/002_enable_rls_security.sql

-- 3. Apply final secure RLS policies
-- Copy and paste: supabase/migrations/003_final_secure_rls.sql
```

### 2. Edge Function Setup
```bash
# Deploy the email notification function
supabase functions deploy send-notification-email

# Set your Resend API key
supabase secrets set RESEND_API_KEY=your_resend_api_key
```

### 3. Environment Variables
Update your `.env` file:
```
PUBLIC_SUPABASE_URL=your_project_url
PUBLIC_SUPABASE_ANON_KEY=your_anon_key
```

## Migration from Existing Setup

If you're migrating from an older version:

### From Basic Schema to Secure RLS
```sql
-- Run this if you have basic tables but need secure RLS
-- Copy and paste: supabase/migrations/003_final_secure_rls.sql
```

### Troubleshooting Failed Setups
If you have broken RLS policies from debugging:

1. **Reset everything**: 
   ```sql
   -- Disable RLS temporarily
   ALTER TABLE contact_submissions DISABLE ROW LEVEL SECURITY;
   ALTER TABLE newsletter_subscriptions DISABLE ROW LEVEL SECURITY;
   
   -- Drop all policies
   -- (See troubleshooting.md for complete reset script)
   ```

2. **Apply clean setup**:
   ```sql
   -- Re-enable RLS
   ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;
   ALTER TABLE newsletter_subscriptions ENABLE ROW LEVEL SECURITY;
   
   -- Apply working policies
   -- Copy and paste: supabase/migrations/003_final_secure_rls.sql
   ```

## Verification

After setup, verify everything works:

### 1. Test Database Access
```sql
-- This should work (anon can insert)
SET ROLE anon;
INSERT INTO contact_submissions (name, email, subject, message, newsletter_signup)
VALUES ('Test', 'test@example.com', 'Test', 'Testing setup', false);
RESET ROLE;

-- Clean up
DELETE FROM contact_submissions WHERE email = 'test@example.com';
```

### 2. Test API Access
```bash
# This should return [{"count":0}] or similar
curl -X GET 'https://your-project.supabase.co/rest/v1/contact_submissions?select=count' \
  -H "apikey: your_anon_key" \
  -H "Authorization: Bearer your_anon_key"
```

### 3. Test Contact Form
- Submit a test form on your website
- Check that data appears in your database
- Verify email notification is sent

## File Structure

After setup, your file structure should be:

```
supabase/
├── functions/
│   └── send-notification-email/
│       └── index.ts                    # Email notification Edge Function
└── migrations/
    ├── 001_initial_schema.sql          # Database tables and structure
    ├── 002_enable_rls_security.sql     # Basic RLS setup
    └── 003_final_secure_rls.sql        # Final working RLS policies

docs/contact-form-setup/
├── WORKING-SETUP.md                    # Final configuration reference
├── MIGRATION-GUIDE.md                  # This file
├── implementation-guide.md             # Detailed setup guide
├── troubleshooting.md                  # Common issues
└── [other documentation files]
```

## Support

If you encounter issues:

1. **Check**: `WORKING-SETUP.md` for the final working configuration
2. **Debug**: Use `troubleshooting.md` for common problems  
3. **Verify**: Ensure all migrations are applied in order
4. **Test**: Use the verification steps above to isolate issues