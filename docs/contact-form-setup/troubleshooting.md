# Contact Form Troubleshooting Guide

## Common Issues and Solutions

### Form Submission Issues

#### ❌ "There was an error sending your message"

**Symptoms**: Form shows error message, no data in database

**Possible Causes**:
1. **Missing environment variables**
   - Check `.env` file has `PUBLIC_SUPABASE_URL` and `PUBLIC_SUPABASE_ANON_KEY`
   - Verify variables are accessible in browser (check Network tab)

2. **RLS policy issues**
   - Check RLS policies allow anonymous inserts
   - Temporarily disable RLS for testing: `ALTER TABLE contact_submissions DISABLE ROW LEVEL SECURITY;`

3. **Database connection issues**
   - Verify Supabase project is running
   - Check API keys are valid in Supabase dashboard

**Solution Steps**:
```bash
# 1. Check environment variables
cat .env

# 2. Test Supabase connection
# Go to Supabase dashboard → API → JavaScript → Test API calls

# 3. Check RLS policies in SQL Editor
SELECT * FROM pg_policies WHERE tablename = 'contact_submissions';
```

#### ✅ Form submits but no email notification

**Symptoms**: Data appears in database, but no email received

**Possible Causes**:
1. **Edge Function not deployed or failing**
2. **Missing/invalid Resend API key**
3. **Email domain restrictions (test vs production)**

**Solution Steps**:
```bash
# 1. Check Edge Function deployment
supabase functions list

# 2. Check secrets
supabase secrets list

# 3. Check function logs
# Go to Supabase dashboard → Functions → send-notification-email → Logs
```

#### ❌ 403 Forbidden from Resend API

**Symptoms**: `"You can only send testing emails to your own email address"`

**Cause**: Using Resend test domain with unverified recipient email

**Solution**: 
- **Immediate**: Change recipient to your verified Resend email
- **Long-term**: Set up custom domain verification

### Email Configuration Issues

#### ❌ Resend API 403 Error

**Error Message**: `"You can only send testing emails to your own email address"`

**Cause**: Using `noreply@resend.dev` (test domain) can only send to verified email addresses

**Solutions**:
1. **Quick Fix**: Change recipient email in Edge Function:
   ```typescript
   to: 'your-verified-email@domain.com',
   ```

2. **Production Fix**: Set up custom domain:
   - Add domain in Resend dashboard
   - Set up DNS records
   - Change `from` address to use custom domain

#### ❌ Edge Function 500 Error

**Error Message**: `"Edge Function returned a non-2xx status code"`

**Debugging Steps**:
1. Check function logs in Supabase dashboard
2. Look for specific error messages
3. Common causes:
   - Missing `RESEND_API_KEY` secret
   - Invalid API key format
   - Network/timeout issues

### Database Issues

#### ❌ RLS Policy Violations

**Error**: `new row violates row-level security policy`

**Cause**: RLS policies don't allow the operation

**Solution**:
```sql
-- Check existing policies
SELECT * FROM pg_policies WHERE tablename = 'contact_submissions';

-- Recreate insert policy
DROP POLICY IF EXISTS "Anyone can submit contact forms" ON contact_submissions;
CREATE POLICY "Anyone can submit contact forms" ON contact_submissions
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);
```

#### ❌ Table doesn't exist

**Error**: `relation "contact_submissions" does not exist`

**Solution**: Run the database schema setup script from `database-schema.sql`

### Development Environment Issues

#### ❌ CORS Errors

**Error**: Cross-origin request blocked

**Cause**: Usually development server configuration

**Solution**: 
- Ensure Supabase project allows your development domain
- Check if using localhost vs 127.0.0.1 consistently

#### ❌ Build/Type Errors

**Error**: TypeScript compilation errors

**Common Fixes**:
```typescript
// Ensure proper typing for Supabase responses
const { data, error } = await supabase
  .from('contact_submissions')
  .insert(payload)
  .select()
  .single()

if (error) {
  throw new Error(error.message)
}
```

## Debugging Tools

### 1. Browser Developer Tools

**Network Tab**:
- Check API calls to Supabase
- Verify request payloads and responses
- Look for 4xx/5xx status codes

**Console Tab**:
- Check for JavaScript errors
- View our custom error logging

### 2. Supabase Dashboard

**Table Editor**:
- Verify data is being inserted
- Check data structure matches schema

**API Logs**:
- Monitor API usage and errors
- See real-time request logs

**Edge Functions**:
- View function deployment status
- Check function logs and errors

### 3. Resend Dashboard

**Logs Section**:
- See all email send attempts
- Check delivery status and errors
- Monitor API usage

### 4. CLI Commands

```bash
# Check Supabase connection
supabase status

# View function logs (if available locally)
supabase functions serve --debug

# Test database connection
supabase db reset --debug
```

## Testing Checklist

### Basic Form Functionality
- [ ] Form loads without errors
- [ ] Client-side validation works
- [ ] Required fields enforced
- [ ] Email format validation works
- [ ] Form submits successfully
- [ ] Success message displays
- [ ] Data appears in database

### Email Notifications
- [ ] Edge Function deploys successfully
- [ ] Resend API key is set
- [ ] Test email sends successfully
- [ ] Email content is properly formatted
- [ ] Sender/recipient addresses are correct

### Error Handling
- [ ] Network errors handled gracefully
- [ ] Database errors don't crash the form
- [ ] Email failures don't prevent form submission
- [ ] User sees appropriate error messages

## Performance Monitoring

### Key Metrics to Track
- Form submission success rate
- Email delivery success rate
- Average response time
- Error frequency by type

### Monitoring Queries
```sql
-- Submission success rate (last 24 hours)
SELECT 
  COUNT(*) as total_submissions,
  AVG(CASE WHEN created_at > NOW() - INTERVAL '1 hour' THEN 1 ELSE 0 END) as recent_rate
FROM contact_submissions 
WHERE created_at > NOW() - INTERVAL '24 hours';

-- Most common error patterns (check logs)
-- Look for patterns in Edge Function logs

-- Newsletter signup conversion rate
SELECT 
  COUNT(*) as total_submissions,
  SUM(CASE WHEN newsletter_signup THEN 1 ELSE 0 END) as newsletter_signups,
  ROUND(
    100.0 * SUM(CASE WHEN newsletter_signup THEN 1 ELSE 0 END) / COUNT(*), 
    2
  ) as conversion_rate_percent
FROM contact_submissions;
```